;; title: license-verifier
;; version: 1.0.0
;; summary: Contractor compliance verification smart contract
;; description: Verify contractor licenses, confirm insurance coverage, validate bonds, 
;;              track expiration dates, and ensure compliance for construction projects

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-expired (err u104))
(define-constant err-invalid-data (err u105))
(define-constant err-insufficient-coverage (err u106))

;; Status constants
(define-constant status-active u1)
(define-constant status-expired u2)
(define-constant status-suspended u3)
(define-constant status-pending u4)

;; Data Variables
(define-data-var total-contractors uint u0)
(define-data-var total-licenses uint u0)
(define-data-var total-verifications uint u0)
(define-data-var min-insurance-coverage uint u1000000) ;; $1M minimum coverage
(define-data-var min-bond-amount uint u500000) ;; $500K minimum bond

;; Data Maps

;; Contractor profiles
(define-map contractors
  principal
  {
    business-name: (string-ascii 100),
    registration-number: (string-ascii 50),
    contact-email: (string-ascii 100),
    is-verified: bool,
    registered-at: uint,
    status: uint
  }
)

;; License records
(define-map licenses
  { contractor: principal, license-id: uint }
  {
    license-number: (string-ascii 50),
    license-type: (string-ascii 50),
    issuing-authority: (string-ascii 100),
    issue-date: uint,
    expiration-date: uint,
    status: uint,
    verified-by: (optional principal),
    verified-at: (optional uint)
  }
)

;; Insurance records
(define-map insurance-policies
  { contractor: principal, policy-id: uint }
  {
    policy-number: (string-ascii 50),
    policy-type: (string-ascii 50),
    provider: (string-ascii 100),
    coverage-amount: uint,
    start-date: uint,
    expiration-date: uint,
    status: uint,
    verified-at: (optional uint)
  }
)

;; Bond records
(define-map bonds
  { contractor: principal, bond-id: uint }
  {
    bond-number: (string-ascii 50),
    bond-type: (string-ascii 50),
    bonding-agency: (string-ascii 100),
    bond-amount: uint,
    issue-date: uint,
    expiration-date: uint,
    status: uint,
    verified-at: (optional uint)
  }
)

;; Track counts per contractor
(define-map contractor-license-count principal uint)
(define-map contractor-insurance-count principal uint)
(define-map contractor-bond-count principal uint)

;; Compliance verification records
(define-map compliance-checks
  { contractor: principal, check-id: uint }
  {
    check-date: uint,
    license-valid: bool,
    insurance-valid: bool,
    bond-valid: bool,
    overall-compliant: bool,
    checked-by: principal,
    notes: (string-ascii 200)
  }
)

;; Public Functions

;; Register a new contractor
(define-public (register-contractor 
  (business-name (string-ascii 100))
  (registration-number (string-ascii 50))
  (contact-email (string-ascii 100)))
  (let
    (
      (contractor tx-sender)
    )
    (asserts! (is-none (map-get? contractors contractor)) err-already-exists)
    (asserts! (> (len business-name) u0) err-invalid-data)
    (asserts! (> (len registration-number) u0) err-invalid-data)
    
    (map-set contractors contractor {
      business-name: business-name,
      registration-number: registration-number,
      contact-email: contact-email,
      is-verified: false,
      registered-at: stacks-block-height,
      status: status-pending
    })
    
    (var-set total-contractors (+ (var-get total-contractors) u1))
    (ok true)
  )
)

;; Add or update license information
(define-public (add-license
  (license-number (string-ascii 50))
  (license-type (string-ascii 50))
  (issuing-authority (string-ascii 100))
  (issue-date uint)
  (expiration-date uint))
  (let
    (
      (contractor tx-sender)
      (license-count (default-to u0 (map-get? contractor-license-count contractor)))
      (new-license-id (+ license-count u1))
    )
    (asserts! (is-some (map-get? contractors contractor)) err-not-found)
    (asserts! (> expiration-date issue-date) err-invalid-data)
    (asserts! (> (len license-number) u0) err-invalid-data)
    
    (map-set licenses { contractor: contractor, license-id: new-license-id } {
      license-number: license-number,
      license-type: license-type,
      issuing-authority: issuing-authority,
      issue-date: issue-date,
      expiration-date: expiration-date,
      status: status-active,
      verified-by: none,
      verified-at: none
    })
    
    (map-set contractor-license-count contractor new-license-id)
    (var-set total-licenses (+ (var-get total-licenses) u1))
    (ok new-license-id)
  )
)

;; Add or update insurance policy
(define-public (add-insurance
  (policy-number (string-ascii 50))
  (policy-type (string-ascii 50))
  (provider (string-ascii 100))
  (coverage-amount uint)
  (start-date uint)
  (expiration-date uint))
  (let
    (
      (contractor tx-sender)
      (insurance-count (default-to u0 (map-get? contractor-insurance-count contractor)))
      (new-policy-id (+ insurance-count u1))
    )
    (asserts! (is-some (map-get? contractors contractor)) err-not-found)
    (asserts! (>= coverage-amount (var-get min-insurance-coverage)) err-insufficient-coverage)
    (asserts! (> expiration-date start-date) err-invalid-data)
    
    (map-set insurance-policies { contractor: contractor, policy-id: new-policy-id } {
      policy-number: policy-number,
      policy-type: policy-type,
      provider: provider,
      coverage-amount: coverage-amount,
      start-date: start-date,
      expiration-date: expiration-date,
      status: status-active,
      verified-at: (some stacks-block-height)
    })
    
    (map-set contractor-insurance-count contractor new-policy-id)
    (ok new-policy-id)
  )
)

;; Add or update bond information
(define-public (add-bond
  (bond-number (string-ascii 50))
  (bond-type (string-ascii 50))
  (bonding-agency (string-ascii 100))
  (bond-amount uint)
  (issue-date uint)
  (expiration-date uint))
  (let
    (
      (contractor tx-sender)
      (bond-count (default-to u0 (map-get? contractor-bond-count contractor)))
      (new-bond-id (+ bond-count u1))
    )
    (asserts! (is-some (map-get? contractors contractor)) err-not-found)
    (asserts! (>= bond-amount (var-get min-bond-amount)) err-insufficient-coverage)
    (asserts! (> expiration-date issue-date) err-invalid-data)
    
    (map-set bonds { contractor: contractor, bond-id: new-bond-id } {
      bond-number: bond-number,
      bond-type: bond-type,
      bonding-agency: bonding-agency,
      bond-amount: bond-amount,
      issue-date: issue-date,
      expiration-date: expiration-date,
      status: status-active,
      verified-at: (some stacks-block-height)
    })
    
    (map-set contractor-bond-count contractor new-bond-id)
    (ok new-bond-id)
  )
)

;; Verify contractor compliance
(define-public (verify-compliance
  (contractor principal)
  (license-id uint)
  (policy-id uint)
  (bond-id uint)
  (notes (string-ascii 200)))
  (let
    (
      (license-data (unwrap! (map-get? licenses { contractor: contractor, license-id: license-id }) err-not-found))
      (insurance-data (unwrap! (map-get? insurance-policies { contractor: contractor, policy-id: policy-id }) err-not-found))
      (bond-data (unwrap! (map-get? bonds { contractor: contractor, bond-id: bond-id }) err-not-found))
      (license-valid (and (is-eq (get status license-data) status-active) (> (get expiration-date license-data) stacks-block-height)))
      (insurance-valid (and (is-eq (get status insurance-data) status-active) (> (get expiration-date insurance-data) stacks-block-height)))
      (bond-valid (and (is-eq (get status bond-data) status-active) (> (get expiration-date bond-data) stacks-block-height)))
      (overall-compliant (and license-valid (and insurance-valid bond-valid)))
      (check-count (default-to u0 (map-get? contractor-license-count contractor)))
    )
    (asserts! (is-some (map-get? contractors contractor)) err-not-found)
    
    (map-set compliance-checks { contractor: contractor, check-id: check-count } {
      check-date: stacks-block-height,
      license-valid: license-valid,
      insurance-valid: insurance-valid,
      bond-valid: bond-valid,
      overall-compliant: overall-compliant,
      checked-by: tx-sender,
      notes: notes
    })
    
    ;; Update contractor verification status
    (if overall-compliant
      (map-set contractors contractor (merge (unwrap-panic (map-get? contractors contractor)) { is-verified: true, status: status-active }))
      true
    )
    
    (var-set total-verifications (+ (var-get total-verifications) u1))
    (ok overall-compliant)
  )
)

;; Update license status (admin function)
(define-public (update-license-status
  (contractor principal)
  (license-id uint)
  (new-status uint))
  (let
    (
      (license-data (unwrap! (map-get? licenses { contractor: contractor, license-id: license-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (or (is-eq new-status status-active) (or (is-eq new-status status-expired) (is-eq new-status status-suspended))) err-invalid-data)
    
    (map-set licenses { contractor: contractor, license-id: license-id }
      (merge license-data { 
        status: new-status, 
        verified-by: (some tx-sender),
        verified-at: (some stacks-block-height)
      })
    )
    (ok true)
  )
)

;; Update minimum insurance coverage requirement
(define-public (set-min-insurance-coverage (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set min-insurance-coverage new-minimum)
    (ok true)
  )
)

;; Update minimum bond amount requirement
(define-public (set-min-bond-amount (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set min-bond-amount new-minimum)
    (ok true)
  )
)

;; Read-Only Functions

;; Get contractor profile
(define-read-only (get-contractor (contractor principal))
  (ok (map-get? contractors contractor))
)

;; Get license information
(define-read-only (get-license (contractor principal) (license-id uint))
  (ok (map-get? licenses { contractor: contractor, license-id: license-id }))
)

;; Get insurance policy information
(define-read-only (get-insurance (contractor principal) (policy-id uint))
  (ok (map-get? insurance-policies { contractor: contractor, policy-id: policy-id }))
)

;; Get bond information
(define-read-only (get-bond (contractor principal) (bond-id uint))
  (ok (map-get? bonds { contractor: contractor, bond-id: bond-id }))
)

;; Check if license is currently valid
(define-read-only (check-license-validity (contractor principal) (license-id uint))
  (let
    (
      (license-data (unwrap! (map-get? licenses { contractor: contractor, license-id: license-id }) err-not-found))
    )
    (ok (and 
      (is-eq (get status license-data) status-active)
      (> (get expiration-date license-data) stacks-block-height)
    ))
  )
)

;; Check if insurance is currently valid
(define-read-only (check-insurance-validity (contractor principal) (policy-id uint))
  (let
    (
      (insurance-data (unwrap! (map-get? insurance-policies { contractor: contractor, policy-id: policy-id }) err-not-found))
    )
    (ok (and 
      (is-eq (get status insurance-data) status-active)
      (> (get expiration-date insurance-data) stacks-block-height)
      (>= (get coverage-amount insurance-data) (var-get min-insurance-coverage))
    ))
  )
)

;; Check if bond is currently valid
(define-read-only (check-bond-validity (contractor principal) (bond-id uint))
  (let
    (
      (bond-data (unwrap! (map-get? bonds { contractor: contractor, bond-id: bond-id }) err-not-found))
    )
    (ok (and 
      (is-eq (get status bond-data) status-active)
      (> (get expiration-date bond-data) stacks-block-height)
      (>= (get bond-amount bond-data) (var-get min-bond-amount))
    ))
  )
)

;; Get contractor status summary
(define-read-only (get-contractor-status (contractor principal))
  (let
    (
      (contractor-data (unwrap! (map-get? contractors contractor) err-not-found))
      (license-count (default-to u0 (map-get? contractor-license-count contractor)))
      (insurance-count (default-to u0 (map-get? contractor-insurance-count contractor)))
      (bond-count (default-to u0 (map-get? contractor-bond-count contractor)))
    )
    (ok {
      is-verified: (get is-verified contractor-data),
      status: (get status contractor-data),
      license-count: license-count,
      insurance-count: insurance-count,
      bond-count: bond-count
    })
  )
)

;; Get compliance check result
(define-read-only (get-compliance-check (contractor principal) (check-id uint))
  (ok (map-get? compliance-checks { contractor: contractor, check-id: check-id }))
)

;; Get total statistics
(define-read-only (get-statistics)
  (ok {
    total-contractors: (var-get total-contractors),
    total-licenses: (var-get total-licenses),
    total-verifications: (var-get total-verifications),
    min-insurance-coverage: (var-get min-insurance-coverage),
    min-bond-amount: (var-get min-bond-amount)
  })
)

;; Get minimum requirements
(define-read-only (get-requirements)
  (ok {
    min-insurance-coverage: (var-get min-insurance-coverage),
    min-bond-amount: (var-get min-bond-amount)
  })
)

;; Check if contractor has all required credentials
(define-read-only (has-complete-credentials (contractor principal))
  (let
    (
      (license-count (default-to u0 (map-get? contractor-license-count contractor)))
      (insurance-count (default-to u0 (map-get? contractor-insurance-count contractor)))
      (bond-count (default-to u0 (map-get? contractor-bond-count contractor)))
    )
    (ok (and (> license-count u0) (and (> insurance-count u0) (> bond-count u0))))
  )
)

