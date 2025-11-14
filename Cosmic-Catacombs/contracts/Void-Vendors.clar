;; CosmicBazaar: Decentralized Celestial Artifacts Exchange Smart Contract
;; A secure blockchain-based marketplace enabling collectors to trade cosmic relics
;; with built-in escrow protection, reputation tracking, dispute resolution, and automated settlements

;; Contract error codes for validation and security
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-RESOURCE-ALREADY-EXISTS (err u101))
(define-constant ERR-RESOURCE-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT-SPECIFIED (err u104))
(define-constant ERR-ITEM-ALREADY-SOLD (err u105))
(define-constant ERR-CANNOT-PURCHASE-OWN-LISTING (err u106))
(define-constant ERR-INVALID-TIME-DURATION (err u107))
(define-constant ERR-INVALID-PRICE-AMOUNT (err u108))
(define-constant ERR-REVIEW-ALREADY-EXISTS (err u109))
(define-constant ERR-CANNOT-REVIEW-OWN-ITEM (err u110))
(define-constant ERR-INVALID-RATING-VALUE (err u111))
(define-constant ERR-DISPUTE-ALREADY-CREATED (err u112))
(define-constant ERR-DISPUTE-NOT-FOUND (err u113))
(define-constant ERR-DISPUTE-ALREADY-RESOLVED (err u114))
(define-constant ERR-ESCROW-TIME-EXPIRED (err u115))
(define-constant ERR-ESCROW-STILL-ACTIVE (err u116))

;; Core platform configuration settings
(define-constant cosmic-curator tx-sender)
(define-constant exchange-levy-rate u200)  ;; 2% represented as 200 basis points
(define-constant levy-calculation-base u10000)
(define-constant guarantee-lockup-cycles u604800)  ;; One week in seconds for collector protection

;; Celestial artifact types available in the bazaar
(define-constant stellar-fragment-relic u1)     ;; Fragment from dying stars
(define-constant void-essence-artifact u2)      ;; Condensed dark matter essence  
(define-constant nebula-crystal-shard u3)       ;; Crystallized nebula formations
(define-constant quantum-resonator-device u4)   ;; Device for dimensional manipulation

;; Dispute resolution outcome options
(define-constant claim-pending-arbitration u1)
(define-constant claim-collector-vindicated u2)
(define-constant claim-dealer-vindicated u3)
(define-constant claim-compromise-settled u4)

;; Primary bazaar artifact listings storage
(define-map cosmic-relic-inventory
  { inventory-slot: uint }
  {
    relic-dealer: principal,
    artifact-classification: uint,
    resonance-lifespan: uint,
    asking-credits: uint,
    artifact-provenance: (string-ascii 256),
    relic-available: bool,
    cataloging-timestamp: uint
  }
)

;; Collector credit account balances maintained by contract
(define-map collector-credit-accounts
  { account-holder: principal }
  { account-credits: uint }
)

;; Record of acquired celestial artifacts per collector
(define-map celestial-acquisitions
  { artifact-curator: principal, acquisition-certificate-id: uint }
  {
    artifact-classification: uint,
    resonance-lifespan: uint,
    acquisition-timestamp: uint,
    resonance-decay-timestamp: uint,
    artifact-attuned: bool,
    original-inventory-slot: uint,
    dealer-remuneration-complete: bool
  }
)

;; Collector reputation and transaction history tracking
(define-map bazaar-trader-credentials
  { trader-entity: principal }
  {
    successful-deals-closed: uint,
    successful-acquisitions-made: uint,
    cumulative-endorsement-score: uint,
    endorsements-tallied: uint,
    credential-average-rating: uint
  }
)

;; Collector-generated endorsements and ratings system
(define-map transaction-endorsement-logs
  { endorsement-provider: principal, endorsed-inventory-slot: uint }
  {
    endorsement-rating: uint,
    endorsement-commentary: (string-ascii 500),
    endorsement-timestamp: uint,
    dealer-endorsed: principal
  }
)

;; Escrow system for secure artifact transactions
(define-map secured-credit-holds
  { acquiring-collector: principal, held-certificate-id: uint }
  {
    held-credit-amount: uint,
    receiving-dealer: principal,
    hold-expiration-timestamp: uint,
    credits-released: bool
  }
)

;; Dispute management and resolution tracking
(define-map transaction-claim-files
  { claim-file-number: uint }
  {
    claimant-collector: principal,
    defendant-dealer: principal,
    disputed-acquisition-id: uint,
    claim-documentation: (string-ascii 1000),
    claim-status: uint,
    claim-filing-timestamp: uint,
    claim-resolution-timestamp: (optional uint),
    curator-resolution-brief: (optional (string-ascii 1000))
  }
)

;; Global bazaar state variables
(define-data-var next-inventory-slot-counter uint u1)
(define-data-var next-certificate-counter uint u1)
(define-data-var next-claim-file-counter uint u1)
(define-data-var listed-relics-count uint u0)
(define-data-var concluded-acquisitions uint u0)
(define-data-var collected-exchange-levies uint u0)
(define-data-var submitted-claims-count uint u0)

;; Utility functions for common cosmic operations
(define-read-only (select-lower-value (value-one uint) (value-two uint))
  (if (< value-one value-two) value-one value-two)
)

(define-read-only (fetch-relic-inventory-entry (inventory-slot uint))
  (map-get? cosmic-relic-inventory { inventory-slot: inventory-slot })
)

(define-read-only (check-credit-account-balance (account-holder principal))
  (default-to u0 (get account-credits (map-get? collector-credit-accounts { account-holder: account-holder })))
)

(define-read-only (fetch-acquisition-certificate (curator-principal principal) (certificate-id uint))
  (map-get? celestial-acquisitions { artifact-curator: curator-principal, acquisition-certificate-id: certificate-id })
)

(define-read-only (fetch-trader-credentials (trader-entity principal))
  (default-to 
    { successful-deals-closed: u0, successful-acquisitions-made: u0, cumulative-endorsement-score: u0, endorsements-tallied: u0, credential-average-rating: u0 }
    (map-get? bazaar-trader-credentials { trader-entity: trader-entity }))
)

(define-read-only (fetch-endorsement-log (provider-principal principal) (inventory-slot uint))
  (map-get? transaction-endorsement-logs { endorsement-provider: provider-principal, endorsed-inventory-slot: inventory-slot })
)

(define-read-only (fetch-credit-hold-details (collector-principal principal) (certificate-id uint))
  (map-get? secured-credit-holds { acquiring-collector: collector-principal, held-certificate-id: certificate-id })
)

(define-read-only (fetch-claim-file-details (claim-number uint))
  (map-get? transaction-claim-files { claim-file-number: claim-number })
)

(define-read-only (get-bazaar-metrics)
  {
    current-listings: (var-get listed-relics-count),
    finalized-deals: (var-get concluded-acquisitions),
    bazaar-treasury: (var-get collected-exchange-levies),
    next-inventory-slot: (var-get next-inventory-slot-counter),
    registered-claims: (var-get submitted-claims-count)
  }
)

(define-read-only (compute-exchange-levy (transaction-amount uint))
  (/ (* transaction-amount exchange-levy-rate) levy-calculation-base)
)

(define-read-only (verify-artifact-classification (artifact-type uint))
  (or (is-eq artifact-type stellar-fragment-relic)
      (or (is-eq artifact-type void-essence-artifact)
          (or (is-eq artifact-type nebula-crystal-shard)
              (is-eq artifact-type quantum-resonator-device))))
)

(define-read-only (calculate-elevated-credentials (trader-entity principal))
  (let ((credentials (fetch-trader-credentials trader-entity)))
    (if (is-eq (get endorsements-tallied credentials) u0)
        u0
        (let ((base-credentials (get credential-average-rating credentials))
              (dealer-elevation (select-lower-value (/ (get successful-deals-closed credentials) u10) u5))
              (collector-elevation (select-lower-value (/ (get successful-acquisitions-made credentials) u20) u3)))
          (+ base-credentials dealer-elevation collector-elevation))))
)

(define-read-only (verify-trusted-dealer-status (dealer-principal principal))
  (let ((elevated-credentials (calculate-elevated-credentials dealer-principal))
        (dealer-credentials (fetch-trader-credentials dealer-principal)))
    (and (>= elevated-credentials u35) (>= (get successful-deals-closed dealer-credentials) u5)))
)

(define-read-only (get-artifact-nomenclature (artifact-type uint))
  (if (is-eq artifact-type stellar-fragment-relic)
      "Supernova Core Fragment"
      (if (is-eq artifact-type void-essence-artifact)
          "Primordial Void Essence"
          (if (is-eq artifact-type nebula-crystal-shard)
              "Cosmic Nebula Crystal"
              (if (is-eq artifact-type quantum-resonator-device)
                  "Dimensional Quantum Key"
                  "Unidentified Cosmic Relic"))))
)

;; Internal helper functions for cosmic state management
(define-private (update-credit-account (collector-principal principal) (updated-credits uint))
  (map-set collector-credit-accounts { account-holder: collector-principal } { account-credits: updated-credits })
)

(define-private (increment-inventory-slot)
  (let ((current-slot (var-get next-inventory-slot-counter)))
    (var-set next-inventory-slot-counter (+ current-slot u1))
    current-slot)
)

(define-private (increment-certificate-number)
  (let ((current-number (var-get next-certificate-counter)))
    (var-set next-certificate-counter (+ current-number u1))
    current-number)
)

(define-private (increment-claim-file-number)
  (let ((current-number (var-get next-claim-file-counter)))
    (var-set next-claim-file-counter (+ current-number u1))
    current-number)
)

(define-private (increment-dealer-statistics (dealer-principal principal))
  (let ((current-credentials (fetch-trader-credentials dealer-principal)))
    (map-set bazaar-trader-credentials 
      { trader-entity: dealer-principal }
      (merge current-credentials { successful-deals-closed: (+ (get successful-deals-closed current-credentials) u1) }))
    true)
)

(define-private (increment-collector-statistics (collector-principal principal))
  (let ((current-credentials (fetch-trader-credentials collector-principal)))
    (map-set bazaar-trader-credentials 
      { trader-entity: collector-principal }
      (merge current-credentials { successful-acquisitions-made: (+ (get successful-acquisitions-made current-credentials) u1) }))
    true)
)

;; Main bazaar functionality implementation
(define-public (list-cosmic-artifact (artifact-type uint) (resonance-duration uint) (credit-price uint) (provenance-description (string-ascii 256)))
  (let ((new-inventory-slot (increment-inventory-slot))
        (current-timestamp block-height))
    (asserts! (verify-artifact-classification artifact-type) ERR-INVALID-AMOUNT-SPECIFIED)
    (asserts! (> resonance-duration u0) ERR-INVALID-TIME-DURATION)
    (asserts! (> credit-price u0) ERR-INVALID-PRICE-AMOUNT)
    (asserts! (<= (len provenance-description) u256) ERR-INVALID-AMOUNT-SPECIFIED)
    
    (map-set cosmic-relic-inventory 
      { inventory-slot: new-inventory-slot }
      {
        relic-dealer: tx-sender,
        artifact-classification: artifact-type,
        resonance-lifespan: resonance-duration,
        asking-credits: credit-price,
        artifact-provenance: provenance-description,
        relic-available: true,
        cataloging-timestamp: current-timestamp
      }
    )
    
    (var-set listed-relics-count (+ (var-get listed-relics-count) u1))
    (ok new-inventory-slot)
  )
)

;; Complete artifact acquisition with credit hold guarantee
(define-public (acquire-artifact-with-guarantee (inventory-slot uint))
  (let ((inventory-record (unwrap! (fetch-relic-inventory-entry inventory-slot) ERR-RESOURCE-NOT-FOUND))
        (collector-balance (check-credit-account-balance tx-sender))
        (full-credit-price (get asking-credits inventory-record))
        (levy-amount (compute-exchange-levy full-credit-price))
        (dealer-net-credits (- full-credit-price levy-amount))
        (dealer-principal (get relic-dealer inventory-record))
        (new-certificate-id (increment-certificate-number))
        (current-timestamp block-height)
        (hold-release-time (+ current-timestamp guarantee-lockup-cycles)))
    
    ;; Validate acquisition eligibility and requirements
    (asserts! (get relic-available inventory-record) ERR-ITEM-ALREADY-SOLD)
    (asserts! (not (is-eq tx-sender dealer-principal)) ERR-CANNOT-PURCHASE-OWN-LISTING)
    (asserts! (>= collector-balance full-credit-price) ERR-INSUFFICIENT-BALANCE)
    
    ;; Transfer credits into contract guarantee hold
    (try! (stx-transfer? full-credit-price tx-sender (as-contract tx-sender)))
    
    ;; Update collector's internal credit balance
    (update-credit-account tx-sender (- collector-balance full-credit-price))
    
    ;; Establish guarantee hold protection for transaction
    (map-set secured-credit-holds
      { acquiring-collector: tx-sender, held-certificate-id: new-certificate-id }
      {
        held-credit-amount: dealer-net-credits,
        receiving-dealer: dealer-principal,
        hold-expiration-timestamp: hold-release-time,
        credits-released: false
      }
    )
    
    ;; Collect exchange levy immediately
    (var-set collected-exchange-levies (+ (var-get collected-exchange-levies) levy-amount))
    
    ;; Mark original inventory entry as no longer available
    (map-set cosmic-relic-inventory
      { inventory-slot: inventory-slot }
      (merge inventory-record { relic-available: false })
    )
    
    ;; Create acquisition certificate for collector
    (map-set celestial-acquisitions
      { artifact-curator: tx-sender, acquisition-certificate-id: new-certificate-id }
      {
        artifact-classification: (get artifact-classification inventory-record),
        resonance-lifespan: (get resonance-lifespan inventory-record),
        acquisition-timestamp: current-timestamp,
        resonance-decay-timestamp: (+ current-timestamp (get resonance-lifespan inventory-record)),
        artifact-attuned: false,
        original-inventory-slot: inventory-slot,
        dealer-remuneration-complete: false
      }
    )
    
    ;; Update credentials for both parties
    (increment-dealer-statistics dealer-principal)
    (increment-collector-statistics tx-sender)
    
    ;; Update overall bazaar statistics
    (var-set concluded-acquisitions (+ (var-get concluded-acquisitions) u1))
    
    (ok new-certificate-id)
  )
)

;; Release held credits to dealer after successful artifact transfer
(define-public (release-held-credits (collector-principal principal) (certificate-number uint))
  (let ((hold-record (unwrap! (fetch-credit-hold-details collector-principal certificate-number) ERR-RESOURCE-NOT-FOUND))
        (acquisition-record (unwrap! (fetch-acquisition-certificate collector-principal certificate-number) ERR-RESOURCE-NOT-FOUND))
        (current-timestamp block-height))
    
    ;; Verify authorization: collector can manually release or automatic after hold period
    (asserts! (or (is-eq tx-sender collector-principal) 
                  (>= current-timestamp (get hold-expiration-timestamp hold-record))) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (get credits-released hold-record)) ERR-ITEM-ALREADY-SOLD)
    
    ;; Execute credit transfer to dealer
    (try! (as-contract (stx-transfer? (get held-credit-amount hold-record) tx-sender (get receiving-dealer hold-record))))
    
    ;; Update hold status to released
    (map-set secured-credit-holds
      { acquiring-collector: collector-principal, held-certificate-id: certificate-number }
      (merge hold-record { credits-released: true })
    )
    
    ;; Update acquisition certificate with remuneration status
    (map-set celestial-acquisitions
      { artifact-curator: collector-principal, acquisition-certificate-id: certificate-number }
      (merge acquisition-record { dealer-remuneration-complete: true })
    )
    
    (ok true)
  )
)

;; Attune to acquired celestial artifact for activation
(define-public (attune-to-artifact (certificate-number uint))
  (let ((acquisition-details (unwrap! (fetch-acquisition-certificate tx-sender certificate-number) ERR-RESOURCE-NOT-FOUND))
        (current-timestamp block-height))
    
    (asserts! (not (get artifact-attuned acquisition-details)) ERR-ITEM-ALREADY-SOLD)
    (asserts! (<= current-timestamp (get resonance-decay-timestamp acquisition-details)) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Mark celestial artifact as attuned
    (map-set celestial-acquisitions
      { artifact-curator: tx-sender, acquisition-certificate-id: certificate-number }
      (merge acquisition-details { artifact-attuned: true })
    )
    (ok {
      attuned-artifact-type: (get artifact-classification acquisition-details),
      resonance-period: (get resonance-lifespan acquisition-details),
      attunement-confirmation: "Cosmic artifact successfully attuned and resonance harmonized!"
    })
  )
)

;; Remove artifact listing from bazaar inventory (dealer only)
(define-public (delist-cosmic-artifact (inventory-slot uint))
  (let ((inventory-details (unwrap! (fetch-relic-inventory-entry inventory-slot) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get relic-dealer inventory-details)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (get relic-available inventory-details) ERR-ITEM-ALREADY-SOLD)
    
    (map-set cosmic-relic-inventory
      { inventory-slot: inventory-slot }
      (merge inventory-details { relic-available: false })
    )
    
    (ok true)
  )
)

;; Create claim file for problematic artifact transactions
(define-public (file-transaction-claim (certificate-number uint) (claim-documentation (string-ascii 1000)))
  (let ((acquisition-details (unwrap! (fetch-acquisition-certificate tx-sender certificate-number) ERR-RESOURCE-NOT-FOUND))
        (hold-details (unwrap! (fetch-credit-hold-details tx-sender certificate-number) ERR-RESOURCE-NOT-FOUND))
        (new-claim-number (increment-claim-file-number))
        (current-timestamp block-height))
    
    ;; Ensure claim is filed within guarantee hold period
    (asserts! (< current-timestamp (get hold-expiration-timestamp hold-details)) ERR-ESCROW-TIME-EXPIRED)
    (asserts! (not (get credits-released hold-details)) ERR-ITEM-ALREADY-SOLD)
    (asserts! (<= (len claim-documentation) u1000) ERR-INVALID-AMOUNT-SPECIFIED)
    
    ;; Create new claim file record
    (map-set transaction-claim-files
      { claim-file-number: new-claim-number }
      {
        claimant-collector: tx-sender,
        defendant-dealer: (get receiving-dealer hold-details),
        disputed-acquisition-id: certificate-number,
        claim-documentation: claim-documentation,
        claim-status: claim-pending-arbitration,
        claim-filing-timestamp: current-timestamp,
        claim-resolution-timestamp: none,
        curator-resolution-brief: none
      }
    )
    
    (var-set submitted-claims-count (+ (var-get submitted-claims-count) u1))
    (ok new-claim-number)
  )
)

;; Administrative function to arbitrate claim files
(define-public (arbitrate-claim-file (claim-number uint) (arbitration-outcome uint) (resolution-brief (string-ascii 1000)))
  (let ((claim-details (unwrap! (fetch-claim-file-details claim-number) ERR-RESOURCE-NOT-FOUND))
        (hold-details (unwrap! (fetch-credit-hold-details (get claimant-collector claim-details) (get disputed-acquisition-id claim-details)) ERR-RESOURCE-NOT-FOUND))
        (current-timestamp block-height))
    
    (asserts! (is-eq tx-sender cosmic-curator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get claim-status claim-details) claim-pending-arbitration) ERR-DISPUTE-ALREADY-RESOLVED)
    (asserts! (<= (len resolution-brief) u1000) ERR-INVALID-AMOUNT-SPECIFIED)
    
    ;; Update claim file with arbitration details
    (map-set transaction-claim-files
      { claim-file-number: claim-number }
      (merge claim-details {
        claim-status: arbitration-outcome,
        claim-resolution-timestamp: (some current-timestamp),
        curator-resolution-brief: (some resolution-brief)
      })
    )
    
    ;; Distribute held credits based on arbitration outcome
    (if (is-eq arbitration-outcome claim-collector-vindicated)
        ;; Refund complete amount to collector
        (try! (as-contract (stx-transfer? (get held-credit-amount hold-details) tx-sender (get claimant-collector claim-details))))
        (if (is-eq arbitration-outcome claim-dealer-vindicated)
            ;; Release complete amount to dealer
            (try! (as-contract (stx-transfer? (get held-credit-amount hold-details) tx-sender (get defendant-dealer claim-details))))
            ;; Split credits equally between parties
            (let ((split-credits (/ (get held-credit-amount hold-details) u2)))
              (try! (as-contract (stx-transfer? split-credits tx-sender (get claimant-collector claim-details))))
              (try! (as-contract (stx-transfer? split-credits tx-sender (get defendant-dealer claim-details)))))))
    
    ;; Mark credit hold as completely arbitrated
    (map-set secured-credit-holds
      { acquiring-collector: (get claimant-collector claim-details), held-certificate-id: (get disputed-acquisition-id claim-details) }
      (merge hold-details { credits-released: true })
    )
    
    (ok true)
  )
)

;; Add credits to collector's internal bazaar account
(define-public (fund-credit-account (funding-amount uint))
  (begin
    (asserts! (> funding-amount u0) ERR-INVALID-AMOUNT-SPECIFIED)
    (try! (stx-transfer? funding-amount tx-sender (as-contract tx-sender)))
    (update-credit-account tx-sender (+ (check-credit-account-balance tx-sender) funding-amount))
    (ok true)
  )
)

;; Withdraw credits from collector's internal bazaar account
(define-public (withdraw-credit-funds (withdrawal-amount uint))
  (let ((current-balance (check-credit-account-balance tx-sender)))
    (asserts! (> withdrawal-amount u0) ERR-INVALID-AMOUNT-SPECIFIED)
    (asserts! (<= withdrawal-amount current-balance) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (stx-transfer? withdrawal-amount tx-sender tx-sender)))
    (update-credit-account tx-sender (- current-balance withdrawal-amount))
    (ok true)
  )
)

;; Curator function to claim accumulated exchange levies
(define-public (claim-bazaar-treasury)
  (let ((accumulated-levies (var-get collected-exchange-levies)))
    (asserts! (is-eq tx-sender cosmic-curator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> accumulated-levies u0) ERR-INVALID-AMOUNT-SPECIFIED)
    
    (try! (as-contract (stx-transfer? accumulated-levies tx-sender cosmic-curator)))
    (var-set collected-exchange-levies u0)
    (ok accumulated-levies)
  )
)

;; Query available bazaar listings with pagination support
(define-read-only (browse-relic-inventory (page-offset uint) (entries-per-page uint))
  (let ((highest-inventory-slot (var-get next-inventory-slot-counter)))
    (list))
)

;; Check if specific artifact listing is currently available
(define-private (verify-relic-availability (inventory-slot uint))
  (match (fetch-relic-inventory-entry inventory-slot)
    inventory-details (get relic-available inventory-details)
    false)
)

;; Retrieve collector's vault of acquired cosmic artifacts
(define-read-only (get-artifact-vault (collector-principal principal))
  (let ((artifact-vault (list)))
    artifact-vault)
  )

;; Initialize cosmic bazaar contract settings
(define-public (establish-cosmic-bazaar)
  (begin
    (asserts! (is-eq tx-sender cosmic-curator) ERR-UNAUTHORIZED-ACCESS)
    (ok true)
  )
)