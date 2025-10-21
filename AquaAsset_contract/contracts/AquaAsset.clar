;; AquaAsset - Water Scarcity Index & Water Rights Tokenization
;; A comprehensive smart contract for tokenizing desalination technology,
;; water rights markets, and conservation infrastructure

;; ============================================
;; TRAITS
;; ============================================

;; SIP-010 fungible token trait for water rights tokens
(define-trait sip010-trait
  (
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri () (response (optional (string-utf8 256)) uint))
  )
)

;; ============================================
;; CONSTANTS
;; ============================================

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-AMOUNT (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-ASSET-NOT-FOUND (err u103))
(define-constant ERR-ASSET-ALREADY-EXISTS (err u104))
(define-constant ERR-INVALID-SCARCITY-INDEX (err u105))
(define-constant ERR-MARKET-CLOSED (err u106))
(define-constant ERR-INVALID-PRICE (err u107))
(define-constant ERR-LISTING-NOT-FOUND (err u108))
(define-constant ERR-CANNOT-BUY-OWN-LISTING (err u109))
(define-constant ERR-INVALID-PARAMETERS (err u110))

;; Token configuration
(define-constant TOKEN-NAME "AquaAsset Water Rights")
(define-constant TOKEN-SYMBOL "AQUA")
(define-constant TOKEN-DECIMALS u6)

;; Scarcity index scale (0-1000, where 1000 = extreme scarcity)
(define-constant MAX-SCARCITY-INDEX u1000)
(define-constant MIN-SCARCITY-INDEX u0)

;; ============================================
;; DATA VARIABLES
;; ============================================

;; Total supply of water rights tokens
(define-data-var total-supply uint u0)

;; Market status
(define-data-var market-open bool true)

;; Global water scarcity index
(define-data-var global-scarcity-index uint u500)

;; Counter for asset IDs
(define-data-var next-asset-id uint u1)

;; Counter for listing IDs
(define-data-var next-listing-id uint u1)

;; ============================================
;; DATA MAPS
;; ============================================

;; Water rights token balances
(define-map balances principal uint)

;; Desalination infrastructure assets
(define-map desalination-assets
  uint
  {
    owner: principal,
    capacity-liters-per-day: uint,
    efficiency-rating: uint, ;; 0-100
    location: (string-ascii 100),
    operational: bool,
    water-rights-generated: uint
  }
)

;; Water rights listings in the marketplace
(define-map water-rights-listings
  uint
  {
    seller: principal,
    amount: uint,
    price-per-unit: uint,
    asset-id: uint,
    active: bool
  }
)

;; Conservation projects
(define-map conservation-projects
  uint
  {
    initiator: principal,
    description: (string-ascii 256),
    target-water-saved-liters: uint,
    current-water-saved-liters: uint,
    scarcity-impact-reduction: uint, ;; Expected reduction in scarcity index
    funding-required: uint,
    funding-received: uint,
    active: bool
  }
)

;; Regional scarcity indices
(define-map regional-scarcity
  (string-ascii 100)
  uint
)

;; Approved operators for managing assets
(define-map operators
  {owner: principal, operator: principal}
  bool
)

;; ============================================
;; PRIVATE FUNCTIONS
;; ============================================

;; Check if caller is contract owner
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Check if caller is authorized (owner or operator)
(define-private (is-authorized (owner principal))
  (or
    (is-eq tx-sender owner)
    (default-to false (map-get? operators {owner: owner, operator: tx-sender}))
  )
)

;; Calculate water rights based on desalination capacity and efficiency
(define-private (calculate-water-rights (capacity uint) (efficiency uint))
  (/ (* capacity efficiency) u100)
)

;; ============================================
;; READ-ONLY FUNCTIONS
;; ============================================

;; SIP-010 standard functions
(define-read-only (get-name)
  (ok TOKEN-NAME)
)

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL)
)

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS)
)

(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? balances account)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-read-only (get-token-uri)
  (ok (some u"https://aquaasset.io/metadata"))
)

;; Get global scarcity index
(define-read-only (get-global-scarcity-index)
  (ok (var-get global-scarcity-index))
)

;; Get regional scarcity index
(define-read-only (get-regional-scarcity (location (string-ascii 100)))
  (ok (default-to (var-get global-scarcity-index) (map-get? regional-scarcity location)))
)

;; Get desalination asset details
(define-read-only (get-desalination-asset (asset-id uint))
  (ok (map-get? desalination-assets asset-id))
)

;; Get water rights listing details
(define-read-only (get-listing (listing-id uint))
  (ok (map-get? water-rights-listings listing-id))
)

;; Get conservation project details
(define-read-only (get-conservation-project (project-id uint))
  (ok (map-get? conservation-projects project-id))
)

;; Check if market is open
(define-read-only (is-market-open)
  (ok (var-get market-open))
)

;; Check operator status
(define-read-only (is-operator (owner principal) (operator principal))
  (ok (default-to false (map-get? operators {owner: owner, operator: operator})))
)

;; ============================================
;; PUBLIC FUNCTIONS - TOKEN MANAGEMENT
;; ============================================

;; Transfer water rights tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    (let
      (
        (sender-balance (default-to u0 (map-get? balances sender)))
      )
      (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)

      ;; Update balances
      (map-set balances sender (- sender-balance amount))
      (map-set balances recipient (+ (default-to u0 (map-get? balances recipient)) amount))

      (ok true)
    )
  )
)

;; Mint water rights tokens (only contract owner)
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    (map-set balances recipient (+ (default-to u0 (map-get? balances recipient)) amount))
    (var-set total-supply (+ (var-get total-supply) amount))

    (ok true)
  )
)

;; ============================================
;; PUBLIC FUNCTIONS - DESALINATION ASSETS
;; ============================================

;; Register a new desalination infrastructure asset
(define-public (register-desalination-asset
  (capacity-liters-per-day uint)
  (efficiency-rating uint)
  (location (string-ascii 100)))
  (let
    (
      (asset-id (var-get next-asset-id))
      (water-rights (calculate-water-rights capacity-liters-per-day efficiency-rating))
    )
    (asserts! (and (> capacity-liters-per-day u0) (<= efficiency-rating u100)) ERR-INVALID-PARAMETERS)

    ;; Create asset record
    (map-set desalination-assets asset-id
      {
        owner: tx-sender,
        capacity-liters-per-day: capacity-liters-per-day,
        efficiency-rating: efficiency-rating,
        location: location,
        operational: true,
        water-rights-generated: water-rights
      }
    )

    ;; Mint water rights tokens to asset owner
    (map-set balances tx-sender (+ (default-to u0 (map-get? balances tx-sender)) water-rights))
    (var-set total-supply (+ (var-get total-supply) water-rights))

    ;; Increment asset ID counter
    (var-set next-asset-id (+ asset-id u1))

    (ok asset-id)
  )
)

;; Update operational status of desalination asset
(define-public (update-asset-status (asset-id uint) (operational bool))
  (let
    (
      (asset (unwrap! (map-get? desalination-assets asset-id) ERR-ASSET-NOT-FOUND))
    )
    (asserts! (is-authorized (get owner asset)) ERR-NOT-AUTHORIZED)

    (map-set desalination-assets asset-id
      (merge asset {operational: operational})
    )

    (ok true)
  )
)

;; ============================================
;; PUBLIC FUNCTIONS - WATER RIGHTS MARKETPLACE
;; ============================================

;; Create a listing to sell water rights
(define-public (create-listing (amount uint) (price-per-unit uint) (asset-id uint))
  (let
    (
      (listing-id (var-get next-listing-id))
      (seller-balance (default-to u0 (map-get? balances tx-sender)))
    )
    (asserts! (var-get market-open) ERR-MARKET-CLOSED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (> price-per-unit u0) ERR-INVALID-PRICE)
    (asserts! (>= seller-balance amount) ERR-INSUFFICIENT-BALANCE)

    ;; Lock seller's tokens
    (map-set balances tx-sender (- seller-balance amount))

    ;; Create listing
    (map-set water-rights-listings listing-id
      {
        seller: tx-sender,
        amount: amount,
        price-per-unit: price-per-unit,
        asset-id: asset-id,
        active: true
      }
    )

    (var-set next-listing-id (+ listing-id u1))

    (ok listing-id)
  )
)

;; Purchase water rights from a listing
(define-public (buy-listing (listing-id uint))
  (let
    (
      (listing (unwrap! (map-get? water-rights-listings listing-id) ERR-LISTING-NOT-FOUND))
      (total-price (* (get amount listing) (get price-per-unit listing)))
    )
    (asserts! (get active listing) ERR-LISTING-NOT-FOUND)
    (asserts! (not (is-eq tx-sender (get seller listing))) ERR-CANNOT-BUY-OWN-LISTING)

    ;; Transfer payment to seller
    (try! (stx-transfer? total-price tx-sender (get seller listing)))

    ;; Transfer water rights to buyer
    (map-set balances tx-sender
      (+ (default-to u0 (map-get? balances tx-sender)) (get amount listing)))

    ;; Deactivate listing
    (map-set water-rights-listings listing-id
      (merge listing {active: false})
    )

    (ok true)
  )
)

;; Cancel a listing
(define-public (cancel-listing (listing-id uint))
  (let
    (
      (listing (unwrap! (map-get? water-rights-listings listing-id) ERR-LISTING-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get seller listing)) ERR-NOT-AUTHORIZED)
    (asserts! (get active listing) ERR-LISTING-NOT-FOUND)

    ;; Return tokens to seller
    (map-set balances (get seller listing)
      (+ (default-to u0 (map-get? balances (get seller listing))) (get amount listing)))

    ;; Deactivate listing
    (map-set water-rights-listings listing-id
      (merge listing {active: false})
    )

    (ok true)
  )
)

;; ============================================
;; PUBLIC FUNCTIONS - CONSERVATION PROJECTS
;; ============================================

;; Create a conservation project
(define-public (create-conservation-project
  (description (string-ascii 256))
  (target-water-saved-liters uint)
  (scarcity-impact-reduction uint)
  (funding-required uint))
  (let
    (
      (project-id (var-get next-asset-id))
    )
    (asserts! (> target-water-saved-liters u0) ERR-INVALID-PARAMETERS)
    (asserts! (<= scarcity-impact-reduction MAX-SCARCITY-INDEX) ERR-INVALID-SCARCITY-INDEX)

    (map-set conservation-projects project-id
      {
        initiator: tx-sender,
        description: description,
        target-water-saved-liters: target-water-saved-liters,
        current-water-saved-liters: u0,
        scarcity-impact-reduction: scarcity-impact-reduction,
        funding-required: funding-required,
        funding-received: u0,
        active: true
      }
    )

    (var-set next-asset-id (+ project-id u1))

    (ok project-id)
  )
)

;; Fund a conservation project
(define-public (fund-conservation-project (project-id uint) (amount uint))
  (let
    (
      (project (unwrap! (map-get? conservation-projects project-id) ERR-ASSET-NOT-FOUND))
    )
    (asserts! (get active project) ERR-INVALID-PARAMETERS)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    ;; Transfer funding
    (try! (stx-transfer? amount tx-sender (get initiator project)))

    ;; Update project funding
    (map-set conservation-projects project-id
      (merge project {funding-received: (+ (get funding-received project) amount)})
    )

    (ok true)
  )
)

;; Update conservation project progress
(define-public (update-conservation-progress (project-id uint) (water-saved-liters uint))
  (let
    (
      (project (unwrap! (map-get? conservation-projects project-id) ERR-ASSET-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get initiator project)) ERR-NOT-AUTHORIZED)
    (asserts! (get active project) ERR-INVALID-PARAMETERS)

    (map-set conservation-projects project-id
      (merge project {current-water-saved-liters: water-saved-liters})
    )

    (ok true)
  )
)

;; ============================================
;; PUBLIC FUNCTIONS - GOVERNANCE (OWNER ONLY)
;; ============================================

;; Update global scarcity index
(define-public (update-global-scarcity-index (new-index uint))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-index MAX-SCARCITY-INDEX) ERR-INVALID-SCARCITY-INDEX)

    (var-set global-scarcity-index new-index)
    (ok true)
  )
)

;; Update regional scarcity index
(define-public (update-regional-scarcity (location (string-ascii 100)) (index uint))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (<= index MAX-SCARCITY-INDEX) ERR-INVALID-SCARCITY-INDEX)

    (map-set regional-scarcity location index)
    (ok true)
  )
)

;; Toggle market open/closed
(define-public (set-market-status (open bool))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set market-open open)
    (ok true)
  )
)

;; Set operator authorization
(define-public (set-operator (operator principal) (authorized bool))
  (begin
    (map-set operators {owner: tx-sender, operator: operator} authorized)
    (ok true)
  )
)
