
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1))
(define-constant ERR-INVALID-FARM (err u2))
(define-constant ERR-INVALID-ASSESSMENT (err u3))
(define-constant ERR-INSUFFICIENT-FUNDS (err u4))

(define-map farms
  { farm-id: uint }
  {
    owner: principal,
    location: (string-ascii 100),
    crop-type: (string-ascii 50),
    acreage: uint,
    established-at: uint
  }
)

(define-map vulnerability-assessments
  { assessment-id: uint }
  {
    farm-id: uint,
    risk-level: (string-ascii 20),
    temperature-impact: uint,
    precipitation-impact: uint,
    biodiversity-score: uint,
    assessment-date: uint
  }
)

(define-map adaptation-strategies
  { strategy-id: uint }
  {
    farm-id: uint,
    strategy-name: (string-ascii 100),
    implementation-cost: uint,
    expected-yield-improvement: uint,
    status: (string-ascii 20)
  }
)

(define-data-var farm-counter uint u0)
(define-data-var assessment-counter uint u0)
(define-data-var strategy-counter uint u0)
(define-data-var total-funds uint u0)

(define-public (register-farm
  (location (string-ascii 100))
  (crop-type (string-ascii 50))
  (acreage uint)
)
  (begin
    (asserts! (> acreage u0) ERR-INVALID-FARM)
    (let (
      (farm-id (var-get farm-counter))
    )
      (map-insert farms
        { farm-id: farm-id }
        {
          owner: tx-sender,
          location: location,
          crop-type: crop-type,
          acreage: acreage,
          established-at: u0
        }
      )
      (var-set farm-counter (+ farm-id u1))
      (ok farm-id)
    )
  )
)

(define-public (create-vulnerability-assessment
  (farm-id uint)
  (risk-level (string-ascii 20))
  (temp-impact uint)
  (precip-impact uint)
  (biodiversity uint)
)
  (begin
    (asserts! (is-some (map-get? farms { farm-id: farm-id })) ERR-INVALID-FARM)
    (asserts! (<= temp-impact u100) ERR-INVALID-ASSESSMENT)
    (asserts! (<= precip-impact u100) ERR-INVALID-ASSESSMENT)
    (let (
      (assessment-id (var-get assessment-counter))
    )
      (map-insert vulnerability-assessments
        { assessment-id: assessment-id }
        {
          farm-id: farm-id,
          risk-level: risk-level,
          temperature-impact: temp-impact,
          precipitation-impact: precip-impact,
          biodiversity-score: biodiversity,
          assessment-date: u0
        }
      )
      (var-set assessment-counter (+ assessment-id u1))
      (ok assessment-id)
    )
  )
)

(define-public (propose-adaptation-strategy
  (farm-id uint)
  (strategy-name (string-ascii 100))
  (implementation-cost uint)
  (yield-improvement uint)
)
  (begin
    (asserts! (is-some (map-get? farms { farm-id: farm-id })) ERR-INVALID-FARM)
    (asserts! (> implementation-cost u0) ERR-INVALID-ASSESSMENT)
    (let (
      (strategy-id (var-get strategy-counter))
    )
      (map-insert adaptation-strategies
        { strategy-id: strategy-id }
        {
          farm-id: farm-id,
          strategy-name: strategy-name,
          implementation-cost: implementation-cost,
          expected-yield-improvement: yield-improvement,
          status: "proposed"
        }
      )
      (var-set strategy-counter (+ strategy-id u1))
      (ok strategy-id)
    )
  )
)

(define-public (approve-strategy (strategy-id uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (let ((strategy (map-get? adaptation-strategies { strategy-id: strategy-id })))
      (asserts! (is-some strategy) ERR-INVALID-ASSESSMENT)
      (map-set adaptation-strategies
        { strategy-id: strategy-id }
        (merge (unwrap! strategy ERR-INVALID-ASSESSMENT)
          { status: "approved" }
        )
      )
      (ok true)
    )
  )
)

(define-public (contribute-funds)
  (begin
    (var-set total-funds (+ (var-get total-funds) u1))
    (ok (var-get total-funds))
  )
)

(define-read-only (get-farm (farm-id uint))
  (map-get? farms { farm-id: farm-id })
)

(define-read-only (get-assessment (assessment-id uint))
  (map-get? vulnerability-assessments { assessment-id: assessment-id })
)

(define-read-only (get-strategy (strategy-id uint))
  (map-get? adaptation-strategies { strategy-id: strategy-id })
)

(define-read-only (get-farm-count)
  (ok (var-get farm-counter))
)

(define-read-only (get-total-funds)
  (ok (var-get total-funds))
)

