;; Fertilizer Subsidy Tracking Contract
;; A comprehensive system for tracking and managing fertilizer subsidies to farmers
;; Provides transparent, immutable tracking of subsidy distributions

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_FARMER_NOT_FOUND (err u101))
(define-constant ERR_FARMER_EXISTS (err u102))
(define-constant ERR_NOT_VERIFIED (err u103))
(define-constant ERR_INSUFFICIENT_BALANCE (err u104))
(define-constant ERR_INVALID_AMOUNT (err u105))
(define-constant ERR_INVALID_INPUT (err u106))
(define-constant ERR_ALLOCATION_EXISTS (err u107))
(define-constant ERR_NO_ALLOCATION (err u108))
(define-constant ERR_ALREADY_CLAIMED (err u109))

;; Data Variables
(define-data-var total-subsidy-pool uint u0)
(define-data-var total-farmers uint u0)
(define-data-var total-verified-farmers uint u0)
(define-data-var total-distributed uint u0)
(define-data-var contract-admin principal CONTRACT_OWNER)
(define-data-var subsidy-rate uint u1000) ;; subsidy per acre in micro-STX
(define-data-var max-subsidy-per-farmer uint u10000000) ;; maximum subsidy per farmer

;; Data Maps
;; Farmer profiles with registration and verification status
(define-map farmers
  { farmer-id: uint }
  {
    principal: principal,
    name: (string-ascii 100),
    location: (string-ascii 100),
    farm-size: uint,
    verified: bool,
    registration-block: uint,
    verification-block: (optional uint)
  }
)

;; Subsidy allocations for each farmer
(define-map subsidy-allocations
  { farmer-id: uint }
  {
    allocated-amount: uint,
    claimed-amount: uint,
    allocation-block: uint,
    last-claim-block: (optional uint),
    status: (string-ascii 20) ;; "allocated", "partially-claimed", "fully-claimed"
  }
)

;; Distribution history for audit trail
(define-map distribution-history
  { distribution-id: uint }
  {
    farmer-id: uint,
    amount: uint,
    distribution-block: uint,
    transaction-type: (string-ascii 20) ;; "allocation" or "claim"
  }
)

;; Admin settings and configurations
(define-map admin-settings
  { setting: (string-ascii 50) }
  { value: uint }
)

;; Counter for distribution IDs
(define-data-var next-distribution-id uint u1)

;; Private Functions

;; Check if caller is admin
(define-private (is-admin (caller principal))
  (is-eq caller (var-get contract-admin))
)

;; Validate farmer ID
(define-private (is-valid-farmer-id (farmer-id uint))
  (and (> farmer-id u0) (<= farmer-id u999999))
)

;; Validate amount
(define-private (is-valid-amount (amount uint))
  (and (> amount u0) (<= amount (var-get max-subsidy-per-farmer)))
)

;; Calculate subsidy amount based on farm size
(define-private (calculate-subsidy (farm-size uint))
  (let ((rate (var-get subsidy-rate))
        (calculated (* farm-size rate))
        (max-amount (var-get max-subsidy-per-farmer)))
    (if (<= calculated max-amount)
        calculated
        max-amount
    )
  )
)

;; Record distribution in history
(define-private (record-distribution (farmer-id uint) (amount uint) (tx-type (string-ascii 20)))
  (let ((dist-id (var-get next-distribution-id)))
    (map-set distribution-history
      { distribution-id: dist-id }
      {
        farmer-id: farmer-id,
        amount: amount,
        distribution-block: stacks-block-height,
        transaction-type: tx-type
      }
    )
    (var-set next-distribution-id (+ dist-id u1))
    (ok dist-id)
  )
)

;; Public Functions

;; Register a new farmer in the system
(define-public (register-farmer (farmer-id uint) (name (string-ascii 100)) (location (string-ascii 100)) (farm-size uint))
  (let ((existing-farmer (map-get? farmers { farmer-id: farmer-id })))
    (asserts! (is-valid-farmer-id farmer-id) ERR_INVALID_INPUT)
    (asserts! (> (len name) u0) ERR_INVALID_INPUT)
    (asserts! (> (len location) u0) ERR_INVALID_INPUT)
    (asserts! (> farm-size u0) ERR_INVALID_INPUT)
    (asserts! (is-none existing-farmer) ERR_FARMER_EXISTS)
    
    ;; Register the farmer
    (map-set farmers
      { farmer-id: farmer-id }
      {
        principal: tx-sender,
        name: name,
        location: location,
        farm-size: farm-size,
        verified: false,
        registration-block: stacks-block-height,
        verification-block: none
      }
    )
    
    ;; Update total farmers count
    (var-set total-farmers (+ (var-get total-farmers) u1))
    
    (ok farmer-id)
  )
)

;; Verify a farmer's eligibility (admin only)
(define-public (verify-farmer (farmer-id uint))
  (let ((farmer (unwrap! (map-get? farmers { farmer-id: farmer-id }) ERR_FARMER_NOT_FOUND)))
    (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
    (asserts! (not (get verified farmer)) ERR_INVALID_INPUT)
    
    ;; Update farmer verification status
    (map-set farmers
      { farmer-id: farmer-id }
      (merge farmer {
        verified: true,
        verification-block: (some stacks-block-height)
      })
    )
    
    ;; Update verified farmers count
    (var-set total-verified-farmers (+ (var-get total-verified-farmers) u1))
    
    (ok farmer-id)
  )
)

;; Allocate subsidy to verified farmers (admin only)
(define-public (allocate-subsidy (farmer-id uint))
  (let ((farmer (unwrap! (map-get? farmers { farmer-id: farmer-id }) ERR_FARMER_NOT_FOUND))
        (existing-allocation (map-get? subsidy-allocations { farmer-id: farmer-id }))
        (farm-size (get farm-size farmer))
        (subsidy-amount (calculate-subsidy farm-size)))
    
    (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get verified farmer) ERR_NOT_VERIFIED)
    (asserts! (is-none existing-allocation) ERR_ALLOCATION_EXISTS)
    (asserts! (> subsidy-amount u0) ERR_INVALID_AMOUNT)
    
    ;; Create subsidy allocation
    (map-set subsidy-allocations
      { farmer-id: farmer-id }
      {
        allocated-amount: subsidy-amount,
        claimed-amount: u0,
        allocation-block: stacks-block-height,
        last-claim-block: none,
        status: "allocated"
      }
    )
    
    ;; Update total subsidy pool
    (var-set total-subsidy-pool (+ (var-get total-subsidy-pool) subsidy-amount))
    
    ;; Record distribution history
    (unwrap! (record-distribution farmer-id subsidy-amount "allocation") ERR_INVALID_INPUT)
    
    (ok subsidy-amount)
  )
)

;; Allow farmers to claim their allocated subsidies
(define-public (claim-subsidy (farmer-id uint) (amount uint))
  (let ((farmer (unwrap! (map-get? farmers { farmer-id: farmer-id }) ERR_FARMER_NOT_FOUND))
        (allocation (unwrap! (map-get? subsidy-allocations { farmer-id: farmer-id }) ERR_NO_ALLOCATION))
        (farmer-principal (get principal farmer))
        (allocated-amount (get allocated-amount allocation))
        (claimed-amount (get claimed-amount allocation))
        (available-amount (- allocated-amount claimed-amount))
        (new-claimed-amount (+ claimed-amount amount)))
    
    (asserts! (is-eq tx-sender farmer-principal) ERR_UNAUTHORIZED)
    (asserts! (is-valid-amount amount) ERR_INVALID_AMOUNT)
    (asserts! (<= amount available-amount) ERR_INSUFFICIENT_BALANCE)
    (asserts! (> available-amount u0) ERR_ALREADY_CLAIMED)
    
    ;; Update allocation status
    (let ((new-status (if (is-eq new-claimed-amount allocated-amount)
                         "fully-claimed"
                         "partially-claimed")))
      (map-set subsidy-allocations
        { farmer-id: farmer-id }
        (merge allocation {
          claimed-amount: new-claimed-amount,
          last-claim-block: (some stacks-block-height),
          status: new-status
        })
      )
    )
    
    ;; Update total distributed
    (var-set total-distributed (+ (var-get total-distributed) amount))
    
    ;; Record distribution history
    (unwrap! (record-distribution farmer-id amount "claim") ERR_INVALID_INPUT)
    
    (ok amount)
  )
)

;; Update farmer profile information
(define-public (update-farmer-info (farmer-id uint) (name (string-ascii 100)) (location (string-ascii 100)))
  (let ((farmer (unwrap! (map-get? farmers { farmer-id: farmer-id }) ERR_FARMER_NOT_FOUND))
        (farmer-principal (get principal farmer)))
    
    (asserts! (is-eq tx-sender farmer-principal) ERR_UNAUTHORIZED)
    (asserts! (> (len name) u0) ERR_INVALID_INPUT)
    (asserts! (> (len location) u0) ERR_INVALID_INPUT)
    
    ;; Update farmer information
    (map-set farmers
      { farmer-id: farmer-id }
      (merge farmer {
        name: name,
        location: location
      })
    )
    
    (ok farmer-id)
  )
)

;; Administrative function to set subsidy rate
(define-public (set-subsidy-rate (new-rate uint))
  (begin
    (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
    (asserts! (> new-rate u0) ERR_INVALID_AMOUNT)
    (var-set subsidy-rate new-rate)
    (ok new-rate)
  )
)

;; Administrative function to set maximum subsidy per farmer
(define-public (set-max-subsidy (new-max uint))
  (begin
    (asserts! (is-admin tx-sender) ERR_UNAUTHORIZED)
    (asserts! (> new-max u0) ERR_INVALID_AMOUNT)
    (var-set max-subsidy-per-farmer new-max)
    (ok new-max)
  )
)

;; Read-Only Functions

;; Get farmer profile and subsidy information
(define-read-only (get-farmer-info (farmer-id uint))
  (match (map-get? farmers { farmer-id: farmer-id })
    farmer-data (let ((allocation (map-get? subsidy-allocations { farmer-id: farmer-id })))
      (ok {
        farmer: farmer-data,
        allocation: allocation
      })
    )
    ERR_FARMER_NOT_FOUND
  )
)

;; Get total subsidies in the system
(define-read-only (get-total-subsidies)
  (ok {
    total-pool: (var-get total-subsidy-pool),
    total-distributed: (var-get total-distributed),
    remaining: (- (var-get total-subsidy-pool) (var-get total-distributed))
  })
)

;; Check farmer's available subsidy balance
(define-read-only (get-farmer-balance (farmer-id uint))
  (match (map-get? subsidy-allocations { farmer-id: farmer-id })
    allocation (let ((allocated (get allocated-amount allocation))
                    (claimed (get claimed-amount allocation)))
      (ok {
        allocated: allocated,
        claimed: claimed,
        available: (- allocated claimed),
        status: (get status allocation)
      })
    )
    ERR_NO_ALLOCATION
  )
)

;; Get distribution history entry
(define-read-only (get-distribution-history (distribution-id uint))
  (match (map-get? distribution-history { distribution-id: distribution-id })
    history (ok history)
    ERR_FARMER_NOT_FOUND
  )
)

;; Get overall system statistics
(define-read-only (get-system-stats)
  (ok {
    total-farmers: (var-get total-farmers),
    verified-farmers: (var-get total-verified-farmers),
    total-subsidy-pool: (var-get total-subsidy-pool),
    total-distributed: (var-get total-distributed),
    subsidy-rate: (var-get subsidy-rate),
    max-subsidy-per-farmer: (var-get max-subsidy-per-farmer),
    contract-admin: (var-get contract-admin),
    current-block: stacks-block-height
  })
)

;; Get admin settings
(define-read-only (get-admin-settings)
  (ok {
    subsidy-rate: (var-get subsidy-rate),
    max-subsidy-per-farmer: (var-get max-subsidy-per-farmer),
    contract-admin: (var-get contract-admin)
  })
)

