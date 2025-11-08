;; title: port-logistics-coordinator
;; version: 1.0.0
;; summary: Smart contract for managing marine port logistics operations
;; description: Coordinates vessel scheduling, berth allocation, container tracking, and cargo operations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-berth-occupied (err u105))
(define-constant err-invalid-capacity (err u106))
(define-constant err-invalid-time (err u107))
(define-constant err-container-not-available (err u108))
(define-constant err-vessel-not-berthed (err u109))

;; Data Variables
(define-data-var total-vessels uint u0)
(define-data-var total-containers uint u0)
(define-data-var total-berths uint u10)
(define-data-var port-authority principal contract-owner)

;; Data Maps

;; Vessel information
(define-map vessels
  { vessel-id: uint }
  {
    name: (string-ascii 50),
    capacity: uint,
    operator: principal,
    status: (string-ascii 20),
    berth-id: (optional uint),
    eta: uint,
    etd: uint,
    registered-at: uint
  }
)

;; Berth allocation
(define-map berths
  { berth-id: uint }
  {
    capacity: uint,
    occupied: bool,
    vessel-id: (optional uint),
    allocated-from: uint,
    allocated-until: uint
  }
)

;; Container tracking
(define-map containers
  { container-id: (string-ascii 20) }
  {
    container-type: (string-ascii 10),
    cargo-description: (string-ascii 100),
    vessel-id: uint,
    status: (string-ascii 20),
    registered-by: principal,
    loaded-at: (optional uint)
  }
)

;; Operator permissions
(define-map authorized-operators
  { operator: principal }
  { authorized: bool }
)

;; Loading operations tracking
(define-map loading-operations
  { operation-id: uint }
  {
    vessel-id: uint,
    container-id: (string-ascii 20),
    operator: principal,
    timestamp: uint,
    completed: bool
  }
)

(define-data-var operation-nonce uint u0)

;; Public Functions

;; Initialize berths
(define-public (initialize-berth (berth-id uint) (capacity uint))
  (begin
    (asserts! (is-eq tx-sender (var-get port-authority)) err-owner-only)
    (asserts! (> capacity u0) err-invalid-capacity)
    (ok (map-set berths
      { berth-id: berth-id }
      {
        capacity: capacity,
        occupied: false,
        vessel-id: none,
        allocated-from: u0,
        allocated-until: u0
      }
    ))
  )
)

;; Register a new vessel
(define-public (register-vessel (vessel-id uint) (name (string-ascii 50)) (capacity uint) (operator principal) (eta uint) (etd uint))
  (begin
    (asserts! (is-authorized-operator tx-sender) err-unauthorized)
    (asserts! (is-none (map-get? vessels { vessel-id: vessel-id })) err-already-exists)
    (asserts! (> capacity u0) err-invalid-capacity)
    (asserts! (< eta etd) err-invalid-time)
    
    (map-set vessels
      { vessel-id: vessel-id }
      {
        name: name,
        capacity: capacity,
        operator: operator,
        status: "scheduled",
        berth-id: none,
        eta: eta,
        etd: etd,
        registered-at: block-height
      }
    )
    (var-set total-vessels (+ (var-get total-vessels) u1))
    (ok vessel-id)
  )
)

;; Allocate berth to vessel
(define-public (allocate-berth (berth-id uint) (vessel-id uint) (from-time uint) (until-time uint))
  (let
    (
      (berth (unwrap! (map-get? berths { berth-id: berth-id }) err-not-found))
      (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (var-get port-authority)) err-owner-only)
    (asserts! (not (get occupied berth)) err-berth-occupied)
    (asserts! (< from-time until-time) err-invalid-time)
    (asserts! (is-eq (get status vessel) "scheduled") err-invalid-status)
    
    ;; Update berth
    (map-set berths
      { berth-id: berth-id }
      (merge berth {
        occupied: true,
        vessel-id: (some vessel-id),
        allocated-from: from-time,
        allocated-until: until-time
      })
    )
    
    ;; Update vessel
    (map-set vessels
      { vessel-id: vessel-id }
      (merge vessel {
        status: "berthed",
        berth-id: (some berth-id)
      })
    )
    
    (ok berth-id)
  )
)

;; Update vessel status
(define-public (update-vessel-status (vessel-id uint) (new-status (string-ascii 20)))
  (let
    (
      (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) err-not-found))
    )
    (asserts! (is-authorized-operator tx-sender) err-unauthorized)
    
    (map-set vessels
      { vessel-id: vessel-id }
      (merge vessel { status: new-status })
    )
    
    (ok true)
  )
)

;; Release berth when vessel departs
(define-public (release-berth (berth-id uint) (vessel-id uint))
  (let
    (
      (berth (unwrap! (map-get? berths { berth-id: berth-id }) err-not-found))
      (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (var-get port-authority)) err-owner-only)
    (asserts! (get occupied berth) err-not-found)
    (asserts! (is-eq (get vessel-id berth) (some vessel-id)) err-unauthorized)
    
    ;; Update berth
    (map-set berths
      { berth-id: berth-id }
      {
        capacity: (get capacity berth),
        occupied: false,
        vessel-id: none,
        allocated-from: u0,
        allocated-until: u0
      }
    )
    
    ;; Update vessel status
    (map-set vessels
      { vessel-id: vessel-id }
      (merge vessel {
        status: "departed",
        berth-id: none
      })
    )
    
    (ok true)
  )
)

;; Register a container
(define-public (register-container (container-id (string-ascii 20)) (container-type (string-ascii 10)) (cargo-description (string-ascii 100)) (vessel-id uint))
  (begin
    (asserts! (is-authorized-operator tx-sender) err-unauthorized)
    (asserts! (is-none (map-get? containers { container-id: container-id })) err-already-exists)
    (asserts! (is-some (map-get? vessels { vessel-id: vessel-id })) err-not-found)
    
    (map-set containers
      { container-id: container-id }
      {
        container-type: container-type,
        cargo-description: cargo-description,
        vessel-id: vessel-id,
        status: "registered",
        registered-by: tx-sender,
        loaded-at: none
      }
    )
    
    (var-set total-containers (+ (var-get total-containers) u1))
    (ok container-id)
  )
)

;; Load container onto vessel
(define-public (load-container (container-id (string-ascii 20)) (vessel-id uint))
  (let
    (
      (container (unwrap! (map-get? containers { container-id: container-id }) err-not-found))
      (vessel (unwrap! (map-get? vessels { vessel-id: vessel-id }) err-not-found))
      (operation-id (var-get operation-nonce))
    )
    (asserts! (is-authorized-operator tx-sender) err-unauthorized)
    (asserts! (is-eq (get vessel-id container) vessel-id) err-unauthorized)
    (asserts! (is-eq (get status container) "registered") err-container-not-available)
    (asserts! (is-eq (get status vessel) "berthed") err-vessel-not-berthed)
    
    ;; Update container status
    (map-set containers
      { container-id: container-id }
      (merge container {
        status: "loaded",
        loaded-at: (some block-height)
      })
    )
    
    ;; Record loading operation
    (map-set loading-operations
      { operation-id: operation-id }
      {
        vessel-id: vessel-id,
        container-id: container-id,
        operator: tx-sender,
        timestamp: block-height,
        completed: true
      }
    )
    
    (var-set operation-nonce (+ operation-id u1))
    (ok operation-id)
  )
)

;; Update container status
(define-public (update-container-status (container-id (string-ascii 20)) (new-status (string-ascii 20)))
  (let
    (
      (container (unwrap! (map-get? containers { container-id: container-id }) err-not-found))
    )
    (asserts! (is-authorized-operator tx-sender) err-unauthorized)
    
    (map-set containers
      { container-id: container-id }
      (merge container { status: new-status })
    )
    
    (ok true)
  )
)

;; Authorize operator
(define-public (authorize-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender (var-get port-authority)) err-owner-only)
    (ok (map-set authorized-operators
      { operator: operator }
      { authorized: true }
    ))
  )
)

;; Revoke operator authorization
(define-public (revoke-operator (operator principal))
  (begin
    (asserts! (is-eq tx-sender (var-get port-authority)) err-owner-only)
    (ok (map-set authorized-operators
      { operator: operator }
      { authorized: false }
    ))
  )
)

;; Read-only Functions

;; Get vessel information
(define-read-only (get-vessel-info (vessel-id uint))
  (map-get? vessels { vessel-id: vessel-id })
)

;; Get berth status
(define-read-only (get-berth-status (berth-id uint))
  (map-get? berths { berth-id: berth-id })
)

;; Get container information
(define-read-only (get-container-info (container-id (string-ascii 20)))
  (map-get? containers { container-id: container-id })
)

;; Get loading operation details
(define-read-only (get-loading-operation (operation-id uint))
  (map-get? loading-operations { operation-id: operation-id })
)

;; Get total vessels count
(define-read-only (get-total-vessels)
  (ok (var-get total-vessels))
)

;; Get total containers count
(define-read-only (get-total-containers)
  (ok (var-get total-containers))
)

;; Get port authority
(define-read-only (get-port-authority)
  (ok (var-get port-authority))
)

;; Check if operator is authorized
(define-read-only (is-operator-authorized (operator principal))
  (default-to false (get authorized (map-get? authorized-operators { operator: operator })))
)

;; Private Functions

;; Check if caller is authorized operator or port authority
(define-private (is-authorized-operator (caller principal))
  (or
    (is-eq caller (var-get port-authority))
    (default-to false (get authorized (map-get? authorized-operators { operator: caller })))
  )
)

