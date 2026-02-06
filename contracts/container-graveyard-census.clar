;; title: container-graveyard-census
;; version: 1.0.0
;; summary: Inventories tupperware collecting mold in back of fridge
;; description: Tracks meal prep containers from Sunday optimism to forgotten fridge resident

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-days (err u105))

;; Container status constants
(define-constant status-fresh "fresh")
(define-constant status-aging "aging")
(define-constant status-forgotten "forgotten")
(define-constant status-disposed "disposed")
(define-constant status-consumed "consumed")

;; Data Variables
(define-data-var container-id-nonce uint u0)
(define-data-var total-containers-created uint u0)
(define-data-var total-containers-forgotten uint u0)
(define-data-var total-containers-disposed uint u0)
(define-data-var total-containers-consumed uint u0)

;; Data Maps
(define-map containers
  { container-id: uint }
  {
    owner: principal,
    label: (string-ascii 50),
    prep-date: uint,
    intended-consumption-days: uint,
    status: (string-ascii 20),
    last-checked: uint,
    location: (string-ascii 50),
    disposed-date: (optional uint),
    consumed-date: (optional uint)
  }
)

(define-map user-container-count
  { owner: principal }
  { count: uint }
)

(define-map user-stats
  { owner: principal }
  {
    total-created: uint,
    total-forgotten: uint,
    total-disposed: uint,
    total-consumed: uint,
    success-rate: uint
  }
)

;; Private Functions

(define-private (is-valid-status (status (string-ascii 20)))
  (or
    (is-eq status status-fresh)
    (is-eq status status-aging)
    (is-eq status status-forgotten)
    (is-eq status status-disposed)
    (is-eq status status-consumed)
  )
)

(define-private (calculate-success-rate (consumed uint) (total uint))
  (if (is-eq total u0)
    u0
    (/ (* consumed u100) total)
  )
)

(define-private (update-global-stats (old-status (string-ascii 20)) (new-status (string-ascii 20)))
  (begin
    (if (is-eq new-status status-forgotten)
      (var-set total-containers-forgotten (+ (var-get total-containers-forgotten) u1))
      true
    )
    (if (is-eq new-status status-disposed)
      (var-set total-containers-disposed (+ (var-get total-containers-disposed) u1))
      true
    )
    (if (is-eq new-status status-consumed)
      (var-set total-containers-consumed (+ (var-get total-containers-consumed) u1))
      true
    )
    true
  )
)

;; Public Functions

(define-public (register-container (label (string-ascii 50)) (intended-days uint) (location (string-ascii 50)))
  (let
    (
      (new-id (+ (var-get container-id-nonce) u1))
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (> intended-days u0) err-invalid-days)
    (asserts! (<= intended-days u365) err-invalid-days)
    
    (map-set containers
      { container-id: new-id }
      {
        owner: caller,
        label: label,
        prep-date: current-block,
        intended-consumption-days: intended-days,
        status: status-fresh,
        last-checked: current-block,
        location: location,
        disposed-date: none,
        consumed-date: none
      }
    )
    
    (var-set container-id-nonce new-id)
    (var-set total-containers-created (+ (var-get total-containers-created) u1))
    
    (match (map-get? user-container-count { owner: caller })
      existing-count (map-set user-container-count { owner: caller } { count: (+ (get count existing-count) u1) })
      (map-set user-container-count { owner: caller } { count: u1 })
    )
    
    (match (map-get? user-stats { owner: caller })
      existing-stats (map-set user-stats { owner: caller }
        {
          total-created: (+ (get total-created existing-stats) u1),
          total-forgotten: (get total-forgotten existing-stats),
          total-disposed: (get total-disposed existing-stats),
          total-consumed: (get total-consumed existing-stats),
          success-rate: (get success-rate existing-stats)
        }
      )
      (map-set user-stats { owner: caller }
        {
          total-created: u1,
          total-forgotten: u0,
          total-disposed: u0,
          total-consumed: u0,
          success-rate: u0
        }
      )
    )
    
    (ok new-id)
  )
)

(define-public (update-status (container-id uint) (new-status (string-ascii 20)))
  (let
    (
      (container-data (unwrap! (map-get? containers { container-id: container-id }) err-not-found))
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (is-eq (get owner container-data) caller) err-unauthorized)
    (asserts! (is-valid-status new-status) err-invalid-status)
    
    (let
      (
        (old-status (get status container-data))
        (updated-disposed (if (is-eq new-status status-disposed) (some current-block) (get disposed-date container-data)))
        (updated-consumed (if (is-eq new-status status-consumed) (some current-block) (get consumed-date container-data)))
      )
      
      (map-set containers
        { container-id: container-id }
        (merge container-data
          {
            status: new-status,
            last-checked: current-block,
            disposed-date: updated-disposed,
            consumed-date: updated-consumed
          }
        )
      )
      
      (update-global-stats old-status new-status)
      
      (match (map-get? user-stats { owner: caller })
        existing-stats
          (let
            (
              (new-forgotten (if (is-eq new-status status-forgotten) (+ (get total-forgotten existing-stats) u1) (get total-forgotten existing-stats)))
              (new-disposed (if (is-eq new-status status-disposed) (+ (get total-disposed existing-stats) u1) (get total-disposed existing-stats)))
              (new-consumed (if (is-eq new-status status-consumed) (+ (get total-consumed existing-stats) u1) (get total-consumed existing-stats)))
              (total (get total-created existing-stats))
            )
            (map-set user-stats { owner: caller }
              {
                total-created: total,
                total-forgotten: new-forgotten,
                total-disposed: new-disposed,
                total-consumed: new-consumed,
                success-rate: (calculate-success-rate new-consumed total)
              }
            )
          )
        true
      )
      
      (ok true)
    )
  )
)

(define-public (check-container (container-id uint))
  (let
    (
      (container-data (unwrap! (map-get? containers { container-id: container-id }) err-not-found))
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (is-eq (get owner container-data) caller) err-unauthorized)
    
    (map-set containers
      { container-id: container-id }
      (merge container-data { last-checked: current-block })
    )
    
    (ok current-block)
  )
)

;; Read-Only Functions

(define-read-only (get-container (container-id uint))
  (ok (map-get? containers { container-id: container-id }))
)

(define-read-only (get-container-status (container-id uint))
  (match (map-get? containers { container-id: container-id })
    container-data (ok (get status container-data))
    err-not-found
  )
)

(define-read-only (get-user-container-count (owner principal))
  (match (map-get? user-container-count { owner: owner })
    count-data (ok (get count count-data))
    (ok u0)
  )
)

(define-read-only (get-user-stats (owner principal))
  (ok (map-get? user-stats { owner: owner }))
)

(define-read-only (get-global-stats)
  (ok {
    total-created: (var-get total-containers-created),
    total-forgotten: (var-get total-containers-forgotten),
    total-disposed: (var-get total-containers-disposed),
    total-consumed: (var-get total-containers-consumed),
    global-success-rate: (calculate-success-rate (var-get total-containers-consumed) (var-get total-containers-created))
  })
)

(define-read-only (days-since-prep (container-id uint))
  (match (map-get? containers { container-id: container-id })
    container-data (ok (- stacks-block-height (get prep-date container-data)))
    err-not-found
  )
)

(define-read-only (is-overdue (container-id uint))
  (match (map-get? containers { container-id: container-id })
    container-data
      (let
        (
          (days-passed (- stacks-block-height (get prep-date container-data)))
          (intended-days (get intended-consumption-days container-data))
        )
        (ok (> days-passed intended-days))
      )
    err-not-found
  )
)

(define-read-only (get-current-nonce)
  (ok (var-get container-id-nonce))
)
