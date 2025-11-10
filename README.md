# 🧱 BitBazaar – Decentralized Commerce Protocol

---

## 📜 Overview

**BitBazaar** is a **trustless, peer-to-peer marketplace protocol** built on the **Stacks blockchain**, inheriting Bitcoin’s security via its **proof-of-transfer (PoX)** consensus mechanism.

The protocol enables **sovereign digital commerce** where participants maintain **full custody** of their assets while engaging in **decentralized trade**, **auctions**, and **reputation-based trust systems** — all enforced by **Clarity smart contracts** and anchored to Bitcoin’s immutable ledger.

---

## 🏗️ System Overview

BitBazaar serves as the foundational layer for **sovereign commerce** on Bitcoin Layer 2. It enables developers, merchants, and users to build **marketplace frontends**, **aggregators**, or **commerce dApps** using open smart contract primitives.

### Key Features

* 🛒 **Decentralized Listings** – Sellers can list digital assets or services with custom pricing.
* 💰 **Trustless Payments** – Buyers purchase directly through atomic STX transfers.
* ⚖️ **Automated Auctions** – Native auction flow with automatic fund settlement.
* ⭐ **Reputation System** – Decentralized review and rating mechanism for sellers.
* 🗂️ **Categorical Taxonomy** – Items are organized into user-defined categories for easier discovery.
* 🔐 **Full Custody Commerce** – Users never relinquish control of their funds until execution.

---

## 🧩 Contract Architecture

The BitBazaar contract is structured around **modular data maps** and **well-defined public entry points**. Each component handles a specific aspect of the marketplace while maintaining immutability and verifiability.

### **1. Data Maps**

| Map               | Purpose                        | Key                    | Value                                                              |
| ----------------- | ------------------------------ | ---------------------- | ------------------------------------------------------------------ |
| `items`           | Primary marketplace ledger     | `{ id: uint }`         | `{ seller, price, status, highest-bid, highest-bidder, end-time }` |
| `reviews`         | Seller reputation and feedback | `{ seller, reviewer }` | `{ rating, comment }`                                              |
| `item-categories` | Item classification metadata   | `{ id }`               | `{ category }`                                                     |

---

### **2. Constants & Error Codes**

To standardize error handling and state transitions, the protocol defines the following constants:

| Constant               | Description              |
| ---------------------- | ------------------------ |
| `ERR_ITEM_NOT_FOUND`   | Listing not found        |
| `ERR_ITEM_UNAVAILABLE` | Item cannot be purchased |
| `ERR_AUCTION_ACTIVE`   | Auction not yet ended    |
| `ERR_INVALID_RATING`   | Rating outside 1–5 range |
| `ERR_UNAUTHORIZED`     | Action not permitted     |
| `ERR_INVALID_PRICE`    | Invalid price (≤ 0)      |
| `ERR_INVALID_ID`       | Invalid item identifier  |

| Status            | Meaning                      |
| ----------------- | ---------------------------- |
| `STATUS_LISTED`   | Item is active and available |
| `STATUS_SOLD`     | Item has been sold           |
| `STATUS_CANCELED` | Listing canceled or expired  |

---

### **3. Public Functions**

| Function                               | Description                                  |
| -------------------------------------- | -------------------------------------------- |
| `list-item (id price)`                 | Creates a new listing in the marketplace     |
| `buy-item (id)`                        | Executes an atomic purchase via STX transfer |
| `end-auction (id)`                     | Finalizes an auction and transfers proceeds  |
| `leave-review (seller rating comment)` | Submits or updates a seller review           |
| `set-item-category (id category)`      | Assigns or updates an item’s category        |

---

### **4. Read-Only Functions**

| Function                 | Returns         | Description                              |
| ------------------------ | --------------- | ---------------------------------------- |
| `get-item-details (id)`  | Item metadata   | Retrieves full listing details           |
| `get-item-category (id)` | Category string | Returns the assigned category            |
| `get-review (seller)`    | Review record   | Fetches review left by caller for seller |

---

## 🔄 Data Flow Overview

### **Listing & Purchase Flow**

1. **Seller lists item**
   → `list-item(id, price)` creates a record in `items` map with `STATUS_LISTED`.

2. **Buyer purchases item**
   → `buy-item(id)` validates item state, transfers STX atomically, and updates status to `STATUS_SOLD`.

3. **Funds Settlement**
   → Funds are sent directly from **buyer → seller**; no intermediaries or custodians.

---

### **Auction Flow**

1. Seller configures an auction listing (future enhancement via external call pattern).
2. Bidders submit bids tracked via `highest-bid` and `highest-bidder`.
3. `end-auction(id)` settles funds when auction expires (`stacks-block-height ≥ end-time`).
4. If no valid bids exist, listing is marked `STATUS_CANCELED`.

---

### **Reputation Flow**

1. Buyer calls `leave-review(seller, rating, comment)`.
2. Rating (1–5) and optional feedback stored in `reviews` map.
3. Ratings can later be aggregated off-chain for profile building and ranking.

---

## ⚙️ Example Usage (Clarity CLI / Clarinet)

```clarity
;; Seller lists an item
(contract-call? .bitbazaar list-item u1 u5000000)

;; Buyer purchases item #1
(contract-call? .bitbazaar buy-item u1)

;; Buyer leaves a review for the seller
(contract-call? .bitbazaar leave-review 'ST3ABC... u5 (some "Excellent seller!"))

;; Retrieve item details
(contract-call? .bitbazaar get-item-details u1)
```

---

## 🔒 Security & Trust Model

* **Custodial Independence:** All transfers occur atomically; funds are never held by the contract.
* **Bitcoin Settlement:** Every transaction ultimately anchors to Bitcoin via PoX consensus.
* **Immutable Records:** Listings, reviews, and auctions are fully transparent and tamper-resistant.
* **Minimal Attack Surface:** No external calls or mutable shared state beyond protocol-defined maps.

---

## 🧠 Future Extensions

* NFT and fungible token listings (`SIP-009`, `SIP-010` compliance)
* Dispute resolution via DAO or arbiter contract
* Multi-currency marketplace support
* On-chain analytics and category indexing

---

## 📘 License

**MIT License** — Open for public use, extension, and improvement.
Developers are encouraged to fork and integrate BitBazaar’s primitives into broader Bitcoin commerce ecosystems.

---

## 🪙 Built For the Sovereign Individual

BitBazaar embodies the ethos of **self-sovereignty**, **open trade**, and **Bitcoin-secured commerce**.
No intermediaries. No gatekeepers. Just **peer-to-peer exchange**, secured by **proof-of-work truth**.
