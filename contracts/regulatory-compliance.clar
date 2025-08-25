;; Regulatory Compliance Contract
;; Handles permit management, compliance tracking, and regulatory oversight

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-PERMIT-EXISTS (err u501))
(define-constant ERR-PERMIT-NOT-FOUND (err u502))
(define-constant ERR-INVALID-STATUS (err u503))
(define-constant ERR-PERMIT-EXPIRED (err u504))

;; Data Variables
(define-data-var next-permit-id uint u1)

;; Data Maps
(define-map permits
  { permit-id: uint }
  {
    holder: principal,
    permit-type: (string-ascii 50),
    permit-number: (string-ascii 100),
    issuing-authority: (string-ascii 100),
    issue-date: uint,
    expiry-date: uint,
    status: (string-ascii 20),
    conditions: (string-ascii 500),
    created-at: uint,
    updated-at: uint
  }
)

(define-map permit-by-holder-type
  { holder: principal, permit-type: (string-ascii 50) }
  { permit-id: uint }
)

(define-map compliance-requirements
  { requirement-id: (string-ascii 50) }
  {
    description: (string-ascii 500),
    mandatory: bool,
    renewal-period-days: uint,
    created-at: uint
  }
)

(define-map compliance-status
  { holder: principal, requirement-id: (string-ascii 50) }
  {
    status: (string-ascii 20),
    last-checked: uint,
    next-check: uint,
    notes: (string-ascii 500)
  }
)

(define-map authorized-authorities
  { authority: principal }
  { authorized: bool, name: (string-ascii 100) }
)

;; Authorization Functions
(define-public (add-authorized-authority (authority principal) (name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-authorities { authority: authority } { authorized: true, name: name }))
  )
)

(define-private (is-authorized-authority (authority principal))
  (default-to false (get authorized (map-get? authorized-authorities { authority: authority })))
)

;; Compliance Requirements Management
(define-public (add-compliance-requirement
  (requirement-id (string-ascii 50))
  (description (string-ascii 500))
  (mandatory bool)
  (renewal-period-days uint)
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set compliance-requirements
      { requirement-id: requirement-id }
      {
        description: description,
        mandatory: mandatory,
        renewal-period-days: renewal-period-days,
        created-at: current-time
      }
    )
    (ok true)
  )
)

;; Permit Management
(define-public (issue-permit
  (holder principal)
  (permit-type (string-ascii 50))
  (permit-number (string-ascii 100))
  (issuing-authority (string-ascii 100))
  (expiry-date uint)
  (conditions (string-ascii 500))
)
  (let
    (
      (permit-id (var-get next-permit-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (is-authorized-authority tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? permit-by-holder-type { holder: holder, permit-type: permit-type })) ERR-PERMIT-EXISTS)

    (map-set permits
      { permit-id: permit-id }
      {
        holder: holder,
        permit-type: permit-type,
        permit-number: permit-number,
        issuing-authority: issuing-authority,
        issue-date: current-time,
        expiry-date: expiry-date,
        status: "active",
        conditions: conditions,
        created-at: current-time,
        updated-at: current-time
      }
    )

    (map-set permit-by-holder-type
      { holder: holder, permit-type: permit-type }
      { permit-id: permit-id }
    )

    (var-set next-permit-id (+ permit-id u1))
    (ok permit-id)
  )
)

;; Permit Renewal
(define-public (renew-permit (permit-id uint) (new-expiry-date uint))
  (let
    (
      (permit-data (unwrap! (map-get? permits { permit-id: permit-id }) ERR-PERMIT-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (is-authorized-authority tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status permit-data) "active") ERR-INVALID-STATUS)

    (map-set permits
      { permit-id: permit-id }
      (merge permit-data {
        expiry-date: new-expiry-date,
        status: "active",
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Permit Suspension/Revocation
(define-public (update-permit-status (permit-id uint) (new-status (string-ascii 20)))
  (let
    (
      (permit-data (unwrap! (map-get? permits { permit-id: permit-id }) ERR-PERMIT-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    (asserts! (is-authorized-authority tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-eq new-status "active") (is-eq new-status "suspended") (is-eq new-status "revoked")) ERR-INVALID-STATUS)

    (map-set permits
      { permit-id: permit-id }
      (merge permit-data {
        status: new-status,
        updated-at: current-time
      })
    )
    (ok true)
  )
)

;; Compliance Status Tracking
(define-public (update-compliance-status
  (holder principal)
  (requirement-id (string-ascii 50))
  (status (string-ascii 20))
  (notes (string-ascii 500))
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (requirement-data (unwrap! (map-get? compliance-requirements { requirement-id: requirement-id }) ERR-PERMIT-NOT-FOUND))
      (next-check (+ current-time (* (get renewal-period-days requirement-data) u86400))) ;; Convert days to seconds
    )
    (asserts! (is-authorized-authority tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-eq status "compliant") (is-eq status "non-compliant") (is-eq status "pending")) ERR-INVALID-STATUS)

    (map-set compliance-status
      { holder: holder, requirement-id: requirement-id }
      {
        status: status,
        last-checked: current-time,
        next-check: next-check,
        notes: notes
      }
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-permit (permit-id uint))
  (map-get? permits { permit-id: permit-id })
)

(define-read-only (get-permit-by-holder-type (holder principal) (permit-type (string-ascii 50)))
  (match (map-get? permit-by-holder-type { holder: holder, permit-type: permit-type })
    permit-info (map-get? permits { permit-id: (get permit-id permit-info) })
    none
  )
)

(define-read-only (get-compliance-requirement (requirement-id (string-ascii 50)))
  (map-get? compliance-requirements { requirement-id: requirement-id })
)

(define-read-only (get-compliance-status (holder principal) (requirement-id (string-ascii 50)))
  (map-get? compliance-status { holder: holder, requirement-id: requirement-id })
)

(define-read-only (is-permit-valid (permit-id uint))
  (match (map-get? permits { permit-id: permit-id })
    permit-data (and
      (is-eq (get status permit-data) "active")
      (> (get expiry-date permit-data) (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    false
  )
)

(define-read-only (check-holder-compliance (holder principal))
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; This would need to be expanded to check all requirements for a holder
    ;; For now, returns a basic compliance check
    true
  )
)

(define-read-only (get-next-permit-id)
  (var-get next-permit-id)
)
