;; EVShare - Decentralized EV Fleet Sharing Platform
;; A blockchain-powered carpool credits system for peer-to-peer electric vehicle sharing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-credits (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-trip-not-available (err u106))
(define-constant err-invalid-rating (err u107))
(define-constant err-contract-paused (err u108))
(define-constant err-not-driver (err u109))
(define-constant err-vehicle-unavailable (err u110))
(define-constant err-invalid-amount (err u111))
(define-constant err-trip-already-booked (err u112))
(define-constant err-trip-already-completed (err u113))

;; Data Variables
(define-data-var total-credits-issued uint u0)
(define-data-var total-trips-created uint u0)
(define-data-var total-drivers-registered uint u0)
(define-data-var total-vehicles-registered uint u0)
(define-data-var credit-purchase-rate uint u100)
(define-data-var minimum-trip-credits uint u10)
(define-data-var platform-fee-percentage uint u5)
(define-data-var contract-paused bool false)

;; Data Maps

;; Credit balances for users
(define-map credit-balances
  principal
  uint
)

;; Driver profiles
(define-map drivers
  principal
  {
    license-number: (string-ascii 50),
    registered-at: uint,
    total-trips: uint,
    rating-sum: uint,
    rating-count: uint,
    is-active: bool
  }
)

;; Vehicle registry
(define-map vehicles
  uint
  {
    owner: principal,
    make-model: (string-ascii 100),
    license-plate: (string-ascii 20),
    battery-capacity: uint,
    current-mileage: uint,
    is-available: bool,
    registered-at: uint
  }
)

;; Trip offers
(define-map trips
  uint
  {
    driver: principal,
    vehicle-id: uint,
    origin: (string-ascii 100),
    destination: (string-ascii 100),
    departure-time: uint,
    available-seats: uint,
    credit-price: uint,
    status: (string-ascii 20),
    passenger: (optional principal),
    created-at: uint,
    completed-at: (optional uint)
  }
)

;; Trip ratings
(define-map trip-ratings
  uint
  {
    rating: uint,
    comment: (string-ascii 200),
    rated-by: principal,
    rated-at: uint
  }
)

;; Vehicle ownership tracking
(define-map driver-vehicles
  principal
  (list 10 uint)
)

;; Read-only functions

(define-read-only (get-credit-balance (user principal))
  (default-to u0 (map-get? credit-balances user))
)

(define-read-only (get-driver-info (driver principal))
  (map-get? drivers driver)
)

(define-read-only (get-vehicle-info (vehicle-id uint))
  (map-get? vehicles vehicle-id)
)

(define-read-only (get-trip-info (trip-id uint))
  (map-get? trips trip-id)
)

(define-read-only (get-trip-rating (trip-id uint))
  (map-get? trip-ratings trip-id)
)

(define-read-only (get-driver-rating (driver principal))
  (match (map-get? drivers driver)
    driver-data
      (if (> (get rating-count driver-data) u0)
        (ok (/ (get rating-sum driver-data) (get rating-count driver-data)))
        (ok u0)
      )
    err-not-found
  )
)

(define-read-only (get-platform-stats)
  (ok {
    total-credits: (var-get total-credits-issued),
    total-trips: (var-get total-trips-created),
    total-drivers: (var-get total-drivers-registered),
    total-vehicles: (var-get total-vehicles-registered),
    credit-rate: (var-get credit-purchase-rate),
    platform-fee: (var-get platform-fee-percentage)
  })
)

(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

;; Private functions

(define-private (check-contract-active)
  (if (var-get contract-paused)
    err-contract-paused
    (ok true)
  )
)

;; Public functions

;; Driver registration
(define-public (register-driver (license-number (string-ascii 50)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? drivers caller)) err-already-exists)
    (try! (check-contract-active))
    (map-set drivers caller {
      license-number: license-number,
      registered-at: stacks-block-height,
      total-trips: u0,
      rating-sum: u0,
      rating-count: u0,
      is-active: true
    })
    (var-set total-drivers-registered (+ (var-get total-drivers-registered) u1))
    (ok true)
  )
)

;; Update driver status
(define-public (update-driver-status (is-active bool))
  (let
    (
      (caller tx-sender)
      (driver-data (unwrap! (map-get? drivers caller) err-not-found))
    )
    (try! (check-contract-active))
    (map-set drivers caller
      (merge driver-data { is-active: is-active })
    )
    (ok true)
  )
)

;; Purchase credits
(define-public (purchase-credits (amount uint))
  (let
    (
      (caller tx-sender)
      (current-balance (get-credit-balance caller))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (try! (check-contract-active))
    (map-set credit-balances caller (+ current-balance amount))
    (var-set total-credits-issued (+ (var-get total-credits-issued) amount))
    (ok true)
  )
)

;; Transfer credits
(define-public (transfer-credits (recipient principal) (amount uint))
  (let
    (
      (sender tx-sender)
      (sender-balance (get-credit-balance sender))
      (recipient-balance (get-credit-balance recipient))
    )
    (asserts! (>= sender-balance amount) err-insufficient-credits)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (check-contract-active))
    (map-set credit-balances sender (- sender-balance amount))
    (map-set credit-balances recipient (+ recipient-balance amount))
    (ok true)
  )
)

;; Register vehicle
(define-public (register-vehicle 
    (make-model (string-ascii 100))
    (license-plate (string-ascii 20))
    (battery-capacity uint)
    (current-mileage uint)
  )
  (let
    (
      (caller tx-sender)
      (vehicle-id (+ (var-get total-vehicles-registered) u1))
    )
    (asserts! (is-some (map-get? drivers caller)) err-not-driver)
    (try! (check-contract-active))
    (map-set vehicles vehicle-id {
      owner: caller,
      make-model: make-model,
      license-plate: license-plate,
      battery-capacity: battery-capacity,
      current-mileage: current-mileage,
      is-available: true,
      registered-at: stacks-block-height
    })
    (var-set total-vehicles-registered vehicle-id)
    (ok vehicle-id)
  )
)

;; Update vehicle status
(define-public (update-vehicle-status (vehicle-id uint) (is-available bool))
  (let
    (
      (caller tx-sender)
      (vehicle-data (unwrap! (map-get? vehicles vehicle-id) err-not-found))
    )
    (asserts! (is-eq caller (get owner vehicle-data)) err-unauthorized)
    (try! (check-contract-active))
    (map-set vehicles vehicle-id
      (merge vehicle-data { is-available: is-available })
    )
    (ok true)
  )
)

;; Update vehicle mileage
(define-public (update-vehicle-mileage (vehicle-id uint) (new-mileage uint))
  (let
    (
      (caller tx-sender)
      (vehicle-data (unwrap! (map-get? vehicles vehicle-id) err-not-found))
    )
    (asserts! (is-eq caller (get owner vehicle-data)) err-unauthorized)
    (try! (check-contract-active))
    (map-set vehicles vehicle-id
      (merge vehicle-data { current-mileage: new-mileage })
    )
    (ok true)
  )
)

;; Create trip offer
(define-public (create-trip
    (vehicle-id uint)
    (origin (string-ascii 100))
    (destination (string-ascii 100))
    (departure-time uint)
    (available-seats uint)
    (credit-price uint)
  )
  (let
    (
      (caller tx-sender)
      (trip-id (+ (var-get total-trips-created) u1))
      (vehicle-data (unwrap! (map-get? vehicles vehicle-id) err-not-found))
      (driver-data (unwrap! (map-get? drivers caller) err-not-driver))
    )
    (asserts! (is-eq caller (get owner vehicle-data)) err-unauthorized)
    (asserts! (get is-available vehicle-data) err-vehicle-unavailable)
    (asserts! (get is-active driver-data) err-invalid-status)
    (asserts! (>= credit-price (var-get minimum-trip-credits)) err-invalid-amount)
    (try! (check-contract-active))
    (map-set trips trip-id {
      driver: caller,
      vehicle-id: vehicle-id,
      origin: origin,
      destination: destination,
      departure-time: departure-time,
      available-seats: available-seats,
      credit-price: credit-price,
      status: "available",
      passenger: none,
      created-at: stacks-block-height,
      completed-at: none
    })
    (var-set total-trips-created trip-id)
    (ok trip-id)
  )
)

;; Book trip
(define-public (book-trip (trip-id uint))
  (let
    (
      (caller tx-sender)
      (trip-data (unwrap! (map-get? trips trip-id) err-not-found))
      (passenger-balance (get-credit-balance caller))
      (trip-price (get credit-price trip-data))
    )
    (asserts! (is-eq (get status trip-data) "available") err-trip-not-available)
    (asserts! (>= passenger-balance trip-price) err-insufficient-credits)
    (asserts! (> (get available-seats trip-data) u0) err-trip-not-available)
    (try! (check-contract-active))
    (map-set credit-balances caller (- passenger-balance trip-price))
    (map-set trips trip-id
      (merge trip-data {
        status: "booked",
        passenger: (some caller),
        available-seats: (- (get available-seats trip-data) u1)
      })
    )
    (ok true)
  )
)

;; Complete trip
(define-public (complete-trip (trip-id uint))
  (let
    (
      (caller tx-sender)
      (trip-data (unwrap! (map-get? trips trip-id) err-not-found))
      (driver (get driver trip-data))
      (driver-balance (get-credit-balance driver))
      (trip-price (get credit-price trip-data))
      (platform-fee (/ (* trip-price (var-get platform-fee-percentage)) u100))
      (driver-payment (- trip-price platform-fee))
      (driver-data (unwrap! (map-get? drivers driver) err-not-driver))
    )
    (asserts! (is-eq caller driver) err-unauthorized)
    (asserts! (is-eq (get status trip-data) "booked") err-invalid-status)
    (try! (check-contract-active))
    (map-set credit-balances driver (+ driver-balance driver-payment))
    (map-set trips trip-id
      (merge trip-data {
        status: "completed",
        completed-at: (some stacks-block-height)
      })
    )
    (map-set drivers driver
      (merge driver-data {
        total-trips: (+ (get total-trips driver-data) u1)
      })
    )
    (ok true)
  )
)

;; Cancel trip
(define-public (cancel-trip (trip-id uint))
  (let
    (
      (caller tx-sender)
      (trip-data (unwrap! (map-get? trips trip-id) err-not-found))
      (passenger (unwrap! (get passenger trip-data) err-not-found))
      (passenger-balance (get-credit-balance passenger))
      (trip-price (get credit-price trip-data))
    )
    (asserts! (or (is-eq caller (get driver trip-data)) (is-eq caller passenger)) err-unauthorized)
    (asserts! (is-eq (get status trip-data) "booked") err-invalid-status)
    (try! (check-contract-active))
    (map-set credit-balances passenger (+ passenger-balance trip-price))
    (map-set trips trip-id
      (merge trip-data {
        status: "cancelled",
        passenger: none,
        available-seats: (+ (get available-seats trip-data) u1)
      })
    )
    (ok true)
  )
)

;; Rate trip
(define-public (rate-trip (trip-id uint) (rating uint) (comment (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (trip-data (unwrap! (map-get? trips trip-id) err-not-found))
      (passenger (unwrap! (get passenger trip-data) err-not-found))
      (driver (get driver trip-data))
      (driver-data (unwrap! (map-get? drivers driver) err-not-driver))
    )
    (asserts! (is-eq caller passenger) err-unauthorized)
    (asserts! (is-eq (get status trip-data) "completed") err-invalid-status)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (try! (check-contract-active))
    (map-set trip-ratings trip-id {
      rating: rating,
      comment: comment,
      rated-by: caller,
      rated-at: stacks-block-height
    })
    (map-set drivers driver
      (merge driver-data {
        rating-sum: (+ (get rating-sum driver-data) rating),
        rating-count: (+ (get rating-count driver-data) u1)
      })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (set-credit-purchase-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set credit-purchase-rate new-rate)
    (ok true)
  )
)

(define-public (set-minimum-trip-credits (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set minimum-trip-credits new-minimum)
    (ok true)
  )
)

(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u20) err-invalid-amount)
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; title: evshare
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

