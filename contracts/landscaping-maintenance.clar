;; Landscaping Maintenance Contract
;; Coordinates care of grass, flowers, and shrubs in public spaces

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-STATUS (err u104))

;; Data Variables
(define-data-var next-maintenance-id uint u1)
(define-data-var next-zone-id uint u1)
(define-data-var contract-admin principal CONTRACT-OWNER)
(define-data-var seasonal-budget uint u100000)

;; Data Maps
(define-map maintenance-zones uint {
  name: (string-ascii 50),
  location: (string-ascii 100),
  size-sqft: uint,
  vegetation-type: (string-ascii 30),
  maintenance-frequency: uint,
  assigned-contractor: (optional principal),
  last-maintenance: (optional uint),
  next-scheduled: (optional uint),
  seasonal-requirements: (string-ascii 100),
  water-requirements: uint,
  status: (string-ascii 20)
})

(define-map maintenance-activities uint {
  zone-id: uint,
  activity-type: (string-ascii 30),
  scheduled-date: uint,
  contractor: principal,
  status: (string-ascii 20),
  estimated-cost: uint,
  actual-cost: (optional uint),
  completion-date: (optional uint),
  quality-rating: (optional uint),
  notes: (string-ascii 200),
  weather-dependent: bool
})

(define-map authorized-contractors principal bool)
(define-map contractor-specialties principal (string-ascii 50))
(define-map seasonal-schedules (string-ascii 10) (list 20 uint))

;; Authorization Functions
(define-private (is-admin (user principal))
  (is-eq user (var-get contract-admin))
)

(define-private (is-contractor (user principal))
  (default-to false (map-get? authorized-contractors user))
)

(define-private (is-authorized (user principal))
  (or (is-admin user) (is-contractor user))
)

;; Administrative Functions
(define-public (set-admin (new-admin principal))
  (begin
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (var-set contract-admin new-admin)
    (ok true)
  )
)

(define-public (authorize-contractor (contractor principal) (specialty (string-ascii 50)))
  (begin
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (map-set authorized-contractors contractor true)
    (map-set contractor-specialties contractor specialty)
    (ok true)
  )
)

(define-public (set-seasonal-budget (budget uint))
  (begin
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> budget u0) ERR-INVALID-INPUT)
    (var-set seasonal-budget budget)
    (ok true)
  )
)

;; Zone Management Functions
(define-public (create-maintenance-zone (name (string-ascii 50)) (location (string-ascii 100)) (size-sqft uint) (vegetation-type (string-ascii 30)))
  (let ((zone-id (var-get next-zone-id)))
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> size-sqft u0) ERR-INVALID-INPUT)

    (map-set maintenance-zones zone-id {
      name: name,
      location: location,
      size-sqft: size-sqft,
      vegetation-type: vegetation-type,
      maintenance-frequency: u4,
      assigned-contractor: none,
      last-maintenance: none,
      next-scheduled: none,
      seasonal-requirements: "",
      water-requirements: u3,
      status: "active"
    })

    (var-set next-zone-id (+ zone-id u1))
    (ok zone-id)
  )
)

(define-public (assign-zone-contractor (zone-id uint) (contractor principal))
  (let ((zone-data (unwrap! (map-get? maintenance-zones zone-id) ERR-NOT-FOUND)))
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-contractor contractor) ERR-INVALID-INPUT)

    (map-set maintenance-zones zone-id
      (merge zone-data { assigned-contractor: (some contractor) })
    )
    (ok true)
  )
)

(define-public (update-zone-requirements (zone-id uint) (seasonal-requirements (string-ascii 100)) (water-requirements uint))
  (let ((zone-data (unwrap! (map-get? maintenance-zones zone-id) ERR-NOT-FOUND)))
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= water-requirements u1) (<= water-requirements u5)) ERR-INVALID-INPUT)

    (map-set maintenance-zones zone-id
      (merge zone-data {
        seasonal-requirements: seasonal-requirements,
        water-requirements: water-requirements
      })
    )
    (ok true)
  )
)

;; Maintenance Activity Functions
(define-public (schedule-maintenance (zone-id uint) (activity-type (string-ascii 30)) (scheduled-date uint) (contractor principal))
  (let ((maintenance-id (var-get next-maintenance-id))
        (zone-data (unwrap! (map-get? maintenance-zones zone-id) ERR-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-contractor contractor) ERR-INVALID-INPUT)
    (asserts! (> scheduled-date block-height) ERR-INVALID-INPUT)

    (map-set maintenance-activities maintenance-id {
      zone-id: zone-id,
      activity-type: activity-type,
      scheduled-date: scheduled-date,
      contractor: contractor,
      status: "scheduled",
      estimated-cost: u0,
      actual-cost: none,
      completion-date: none,
      quality-rating: none,
      notes: "",
      weather-dependent: true
    })

    (var-set next-maintenance-id (+ maintenance-id u1))
    (ok maintenance-id)
  )
)

(define-public (update-maintenance-status (maintenance-id uint) (new-status (string-ascii 20)))
  (let ((activity-data (unwrap! (map-get? maintenance-activities maintenance-id) ERR-NOT-FOUND)))
    (asserts! (is-authorized tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-eq new-status "in-progress") (is-eq new-status "completed") (is-eq new-status "postponed")) ERR-INVALID-INPUT)

    (map-set maintenance-activities maintenance-id
      (merge activity-data {
        status: new-status,
        completion-date: (if (is-eq new-status "completed") (some block-height) none)
      })
    )
    (ok true)
  )
)

(define-public (record-maintenance-cost (maintenance-id uint) (actual-cost uint))
  (let ((activity-data (unwrap! (map-get? maintenance-activities maintenance-id) ERR-NOT-FOUND)))
    (asserts! (is-contractor tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq tx-sender (get contractor activity-data)) ERR-NOT-AUTHORIZED)

    (map-set maintenance-activities maintenance-id
      (merge activity-data { actual-cost: (some actual-cost) })
    )
    (ok true)
  )
)

(define-public (rate-maintenance-quality (maintenance-id uint) (rating uint))
  (let ((activity-data (unwrap! (map-get? maintenance-activities maintenance-id) ERR-NOT-FOUND)))
    (asserts! (is-admin tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-INPUT)
    (asserts! (is-eq (get status activity-data) "completed") ERR-INVALID-STATUS)

    (map-set maintenance-activities maintenance-id
      (merge activity-data { quality-rating: (some rating) })
    )
    (ok true)
  )
)

;; Query Functions
(define-read-only (get-maintenance-zone (zone-id uint))
  (map-get? maintenance-zones zone-id)
)

(define-read-only (get-maintenance-activity (maintenance-id uint))
  (map-get? maintenance-activities maintenance-id)
)

(define-read-only (get-contractor-specialty (contractor principal))
  (map-get? contractor-specialties contractor)
)

(define-read-only (get-seasonal-budget)
  (var-get seasonal-budget)
)

(define-read-only (get-next-zone-id)
  (var-get next-zone-id)
)

(define-read-only (get-next-maintenance-id)
  (var-get next-maintenance-id)
)
