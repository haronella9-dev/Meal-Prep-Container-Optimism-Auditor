;; title: grocery-to-garbage-time-delta
;; version: 1.0.0
;; summary: Measures hours between 'eating healthy this week' and throwing out produce
;; description: Tracks the gap between optimistic grocery purchases and realistic food waste disposal

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-disposed (err u202))
(define-constant err-invalid-freshness (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-not-yet-disposed (err u205))

;; Item status constants
(define-constant item-status-fresh "fresh")
(define-constant item-status-wilting "wilting")
(define-constant item-status-spoiled "spoiled")
(define-constant item-status-disposed "disposed")
(define-constant item-status-consumed "consumed")

;; Data Variables
(define-data-var item-id-nonce uint u0)
(define-data-var total-items-purchased uint u0)
(define-data-var total-items-wasted uint u0)
(define-data-var total-items-consumed uint u0)
(define-data-var total-waste-blocks uint u0)
(define-data-var healthy-declarations uint u0)

;; Data Maps
(define-map grocery-items
  { item-id: uint }
  {
    owner: principal,
    item-name: (string-ascii 50),
    purchase-date: uint,
    expected-freshness-days: uint,
    category: (string-ascii 30),
    status: (string-ascii 20),
    disposed-date: (optional uint),
    consumed-date: (optional uint),
    waste-blocks: (optional uint)
  }
)

(define-map user-grocery-stats
  { owner: principal }
  {
    total-purchased: uint,
    total-wasted: uint,
    total-consumed: uint,
    total-waste-blocks: uint,
    average-waste-time: uint,
    waste-rate: uint,
    declarations-made: uint
  }
)

(define-map healthy-eating-declarations
  { owner: principal, declaration-id: uint }
  {
    declaration-date: uint,
    declaration-text: (string-ascii 100),
    items-purchased-after: uint,
    items-wasted-after: uint
  }
)

(define-map user-declaration-count
  { owner: principal }
  { count: uint }
)

;; Private Functions

(define-private (calculate-waste-rate (wasted uint) (total uint))
  (if (is-eq total u0)
    u0
    (/ (* wasted u100) total)
  )
)

(define-private (calculate-average-waste-time (total-blocks uint) (items-wasted uint))
  (if (is-eq items-wasted u0)
    u0
    (/ total-blocks items-wasted)
  )
)

(define-private (is-valid-item-status (status (string-ascii 20)))
  (or
    (is-eq status item-status-fresh)
    (is-eq status item-status-wilting)
    (is-eq status item-status-spoiled)
    (is-eq status item-status-disposed)
    (is-eq status item-status-consumed)
  )
)

;; Public Functions

(define-public (log-purchase (item-name (string-ascii 50)) (expected-freshness-days uint) (category (string-ascii 30)))
  (let
    (
      (new-id (+ (var-get item-id-nonce) u1))
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (> expected-freshness-days u0) err-invalid-freshness)
    (asserts! (<= expected-freshness-days u30) err-invalid-freshness)
    
    (map-set grocery-items
      { item-id: new-id }
      {
        owner: caller,
        item-name: item-name,
        purchase-date: current-block,
        expected-freshness-days: expected-freshness-days,
        category: category,
        status: item-status-fresh,
        disposed-date: none,
        consumed-date: none,
        waste-blocks: none
      }
    )
    
    (var-set item-id-nonce new-id)
    (var-set total-items-purchased (+ (var-get total-items-purchased) u1))
    
    (match (map-get? user-grocery-stats { owner: caller })
      existing-stats (map-set user-grocery-stats { owner: caller }
        {
          total-purchased: (+ (get total-purchased existing-stats) u1),
          total-wasted: (get total-wasted existing-stats),
          total-consumed: (get total-consumed existing-stats),
          total-waste-blocks: (get total-waste-blocks existing-stats),
          average-waste-time: (get average-waste-time existing-stats),
          waste-rate: (get waste-rate existing-stats),
          declarations-made: (get declarations-made existing-stats)
        }
      )
      (map-set user-grocery-stats { owner: caller }
        {
          total-purchased: u1,
          total-wasted: u0,
          total-consumed: u0,
          total-waste-blocks: u0,
          average-waste-time: u0,
          waste-rate: u0,
          declarations-made: u0
        }
      )
    )
    
    (ok new-id)
  )
)

(define-public (record-disposal (item-id uint))
  (let
    (
      (item-data (unwrap! (map-get? grocery-items { item-id: item-id }) err-not-found))
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (is-eq (get owner item-data) caller) err-unauthorized)
    (asserts! (is-none (get disposed-date item-data)) err-already-disposed)
    
    (let
      (
        (waste-time (- current-block (get purchase-date item-data)))
      )
      
      (map-set grocery-items
        { item-id: item-id }
        (merge item-data
          {
            status: item-status-disposed,
            disposed-date: (some current-block),
            waste-blocks: (some waste-time)
          }
        )
      )
      
      (var-set total-items-wasted (+ (var-get total-items-wasted) u1))
      (var-set total-waste-blocks (+ (var-get total-waste-blocks) waste-time))
      
      (match (map-get? user-grocery-stats { owner: caller })
        existing-stats
          (let
            (
              (new-wasted (+ (get total-wasted existing-stats) u1))
              (new-waste-blocks (+ (get total-waste-blocks existing-stats) waste-time))
              (total-purchased (get total-purchased existing-stats))
            )
            (map-set user-grocery-stats { owner: caller }
              {
                total-purchased: total-purchased,
                total-wasted: new-wasted,
                total-consumed: (get total-consumed existing-stats),
                total-waste-blocks: new-waste-blocks,
                average-waste-time: (calculate-average-waste-time new-waste-blocks new-wasted),
                waste-rate: (calculate-waste-rate new-wasted total-purchased),
                declarations-made: (get declarations-made existing-stats)
              }
            )
          )
        true
      )
      
      (ok waste-time)
    )
  )
)

(define-public (record-consumption (item-id uint))
  (let
    (
      (item-data (unwrap! (map-get? grocery-items { item-id: item-id }) err-not-found))
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (is-eq (get owner item-data) caller) err-unauthorized)
    
    (map-set grocery-items
      { item-id: item-id }
      (merge item-data
        {
          status: item-status-consumed,
          consumed-date: (some current-block)
        }
      )
    )
    
    (var-set total-items-consumed (+ (var-get total-items-consumed) u1))
    
    (match (map-get? user-grocery-stats { owner: caller })
      existing-stats
        (let
          (
            (new-consumed (+ (get total-consumed existing-stats) u1))
          )
          (map-set user-grocery-stats { owner: caller }
            (merge existing-stats { total-consumed: new-consumed })
          )
        )
      true
    )
    
    (ok true)
  )
)

(define-public (declare-healthy-eating (declaration-text (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
      (declaration-count (default-to u0 (get count (map-get? user-declaration-count { owner: caller }))))
      (new-declaration-id (+ declaration-count u1))
    )
    
    (map-set healthy-eating-declarations
      { owner: caller, declaration-id: new-declaration-id }
      {
        declaration-date: current-block,
        declaration-text: declaration-text,
        items-purchased-after: u0,
        items-wasted-after: u0
      }
    )
    
    (map-set user-declaration-count { owner: caller } { count: new-declaration-id })
    
    (var-set healthy-declarations (+ (var-get healthy-declarations) u1))
    
    (match (map-get? user-grocery-stats { owner: caller })
      existing-stats (map-set user-grocery-stats { owner: caller }
        (merge existing-stats { declarations-made: (+ (get declarations-made existing-stats) u1) })
      )
      (map-set user-grocery-stats { owner: caller }
        {
          total-purchased: u0,
          total-wasted: u0,
          total-consumed: u0,
          total-waste-blocks: u0,
          average-waste-time: u0,
          waste-rate: u0,
          declarations-made: u1
        }
      )
    )
    
    (ok new-declaration-id)
  )
)

(define-public (update-item-status (item-id uint) (new-status (string-ascii 20)))
  (let
    (
      (item-data (unwrap! (map-get? grocery-items { item-id: item-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner item-data) caller) err-unauthorized)
    (asserts! (is-valid-item-status new-status) err-invalid-freshness)
    
    (map-set grocery-items
      { item-id: item-id }
      (merge item-data { status: new-status })
    )
    
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-item (item-id uint))
  (ok (map-get? grocery-items { item-id: item-id }))
)

(define-read-only (get-item-waste-time (item-id uint))
  (match (map-get? grocery-items { item-id: item-id })
    item-data
      (match (get waste-blocks item-data)
        waste-time (ok waste-time)
        err-not-yet-disposed
      )
    err-not-found
  )
)

(define-read-only (get-user-stats (owner principal))
  (ok (map-get? user-grocery-stats { owner: owner }))
)

(define-read-only (get-global-stats)
  (ok {
    total-purchased: (var-get total-items-purchased),
    total-wasted: (var-get total-items-wasted),
    total-consumed: (var-get total-items-consumed),
    total-waste-blocks: (var-get total-waste-blocks),
    global-waste-rate: (calculate-waste-rate (var-get total-items-wasted) (var-get total-items-purchased)),
    total-declarations: (var-get healthy-declarations)
  })
)

(define-read-only (get-declaration (owner principal) (declaration-id uint))
  (ok (map-get? healthy-eating-declarations { owner: owner, declaration-id: declaration-id }))
)

(define-read-only (days-since-purchase (item-id uint))
  (match (map-get? grocery-items { item-id: item-id })
    item-data (ok (- stacks-block-height (get purchase-date item-data)))
    err-not-found
  )
)

(define-read-only (is-expired (item-id uint))
  (match (map-get? grocery-items { item-id: item-id })
    item-data
      (let
        (
          (days-passed (- stacks-block-height (get purchase-date item-data)))
          (expected-days (get expected-freshness-days item-data))
        )
        (ok (> days-passed expected-days))
      )
    err-not-found
  )
)

(define-read-only (get-current-nonce)
  (ok (var-get item-id-nonce))
)

(define-read-only (get-user-declaration-count (owner principal))
  (match (map-get? user-declaration-count { owner: owner })
    count-data (ok (get count count-data))
    (ok u0)
  )
)
