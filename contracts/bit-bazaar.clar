;; Title: BitBazaar - Decentralized Commerce Protocol
;;
;; Summary: A trustless peer-to-peer marketplace leveraging Bitcoin's security through Stacks Layer 2
;;
;; Description: BitBazaar enables sovereign commerce on Bitcoin's Layer 2, providing a robust 
;; decentralized marketplace where users maintain full custody while trading digital assets. 
;; The protocol implements automated escrow, reputation systems, and categorical organization,
;; all secured by Bitcoin's proof-of-work consensus. Built for the sovereign individual.

;; ============================================
;; Constants & Error Codes
;; ============================================

(define-constant ERR_ITEM_NOT_FOUND (err u1))
(define-constant ERR_ITEM_UNAVAILABLE (err u2))
(define-constant ERR_AUCTION_ACTIVE (err u3))
(define-constant ERR_INVALID_RATING (err u4))
(define-constant ERR_UNAUTHORIZED (err u5))
(define-constant ERR_INVALID_PRICE (err u6))
(define-constant ERR_INVALID_ID (err u7))

(define-constant STATUS_LISTED u0)
(define-constant STATUS_SOLD u1)
(define-constant STATUS_CANCELED u2)

;; ============================================
;; Data Maps - Core Marketplace Storage
;; ============================================

;; Primary marketplace ledger tracking all listed items
;; Maintains item ownership, pricing, and transaction state
(define-map items
    { id: uint }
    { 
        seller: principal, 
        price: uint, 
        status: uint,
        highest-bid: uint,
        highest-bidder: principal,
        end-time: uint
    }
)

;; Reputation system for building trust in decentralized commerce
;; Enables community-driven seller accountability
(define-map reviews
    { seller: principal, reviewer: principal }
    { 
        rating: uint, 
        comment: (optional (string-utf8 500))
    }
)

;; Categorical taxonomy for marketplace organization
;; Facilitates discovery and filtering of listed items
(define-map item-categories
    { id: uint }
    { category: (string-ascii 64) }
)

;; ============================================
;; Public Functions - Marketplace Operations
;; ============================================

;; Creates a new marketplace listing with specified price
;; @param id: Unique identifier for the item
;; @param price: Asking price in microSTX
(define-public (list-item (id uint) (price uint))
    (begin
        ;; Validate inputs
        (asserts! (> id u0) ERR_INVALID_ID)
        (asserts! (> price u0) ERR_INVALID_PRICE)
        
        (map-set items 
            { id: id } 
            { 
                seller: tx-sender, 
                price: price, 
                status: STATUS_LISTED,
                highest-bid: u0,
                highest-bidder: tx-sender,
                end-time: u0
            }
        )
        (ok true)
    )
)

;; Executes purchase transaction with atomic token transfer
;; @param id: Identifier of item to purchase
(define-public (buy-item (id uint))
    (begin
        ;; Validate input
        (asserts! (> id u0) ERR_INVALID_ID)
        
        (let ((item-info (unwrap! (map-get? items { id: id }) ERR_ITEM_NOT_FOUND)))
            (if (is-eq (get status item-info) STATUS_LISTED)
            (begin
                ;; Execute trustless payment to seller
                (try! (stx-transfer? 
                    (get price item-info)
                    tx-sender 
                    (get seller item-info)
                ))
                ;; Update item state to sold
                (map-set items 
                    { id: id } 
                    (merge item-info { 
                        status: STATUS_SOLD,
                        highest-bidder: tx-sender
                    })
                )
                (ok true)
            )
            ERR_ITEM_UNAVAILABLE
            )
        )
    )
)

;; Finalizes auction and transfers proceeds to seller
;; @param id: Identifier of auctioned item
(define-public (end-auction (id uint))
    (begin
        ;; Validate input
        (asserts! (> id u0) ERR_INVALID_ID)
        
        (let ((item-info (unwrap! (map-get? items { id: id }) ERR_ITEM_NOT_FOUND)))
            (if (>= stacks-block-height (get end-time item-info))
            (begin
                ;; Process winning bid if exists
                (if (> (get highest-bid item-info) u0)
                    (begin
                        (try! (stx-transfer? 
                            (get highest-bid item-info)
                            (get highest-bidder item-info)
                            (get seller item-info)
                        ))
                        (map-set items 
                            { id: id } 
                            (merge item-info { 
                                status: STATUS_SOLD,
                                price: (get highest-bid item-info)
                            })
                        )
                        (ok true)
                    )
                    ;; No bids received - mark as canceled
                    (begin
                        (map-set items 
                            { id: id } 
                            (merge item-info { status: STATUS_CANCELED })
                        )
                        (ok true)
                    )
                )
            )
            ERR_AUCTION_ACTIVE
            )
        )
    )
)

;; Records seller reputation through community feedback
;; @param seller: Principal address being reviewed
;; @param rating: Score from 1-5 stars
;; @param comment: Optional written feedback
(define-public (leave-review 
    (seller principal) 
    (rating uint) 
    (comment (optional (string-utf8 500))))
    (let (
        (validated-rating rating)
        (validated-seller seller)
        (validated-comment comment)
    )
        ;; Validate rating range
        (asserts! (and (>= validated-rating u1) (<= validated-rating u5)) ERR_INVALID_RATING)
        
        (map-set reviews 
            { seller: validated-seller, reviewer: tx-sender } 
            { rating: validated-rating, comment: validated-comment }
        )
        (ok true)
    )
)

;; Assigns categorical metadata to marketplace item
;; @param id: Item identifier
;; @param category: Category classification string
(define-public (set-item-category 
    (id uint) 
    (category (string-ascii 64)))
    (begin
        ;; Validate input
        (asserts! (> id u0) ERR_INVALID_ID)
        
        (let ((item-info (unwrap! (map-get? items { id: id }) ERR_ITEM_NOT_FOUND)))
            (if (is-eq (get status item-info) STATUS_LISTED)
                (begin
                    (map-set item-categories 
                        { id: id } 
                        { category: category }
                    )
                    (ok true)
                )
                ERR_ITEM_UNAVAILABLE
            )
        )
    )
)

;; ============================================
;; Read-Only Functions - Data Queries
;; ============================================

;; Retrieves review data for specific seller-reviewer pair
;; @param seller: Seller principal address
(define-read-only (get-review (seller principal))
    (ok (map-get? reviews { seller: seller, reviewer: tx-sender }))
)

;; Fetches detailed information for specific item
;; @param id: Item identifier
(define-read-only (get-item-details (id uint))
    (ok (map-get? items { id: id }))
)

;; Returns category classification for item
;; @param id: Item identifier
(define-read-only (get-item-category (id uint))
    (ok (map-get? item-categories { id: id }))
)