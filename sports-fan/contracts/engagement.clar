;; Sports Fan Engagement Rewards Contract
;; A comprehensive system for tracking and rewarding fan engagement

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-points (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-inactive (err u106))

;; Data Variables
(define-data-var total-fans uint u0)
(define-data-var total-rewards-claimed uint u0)
(define-data-var points-per-attendance uint u100)
(define-data-var points-per-social-share uint u50)
(define-data-var points-per-purchase uint u10)

;; Data Maps
(define-map fans
  principal
  {
    points: uint,
    total-earned: uint,
    attendance-count: uint,
    social-shares: uint,
    purchases: uint,
    registered-at: uint,
    active: bool
  }
)

(define-map teams
  uint
  {
    name: (string-ascii 50),
    active: bool,
    total-fans: uint
  }
)

(define-map fan-teams
  { fan: principal, team-id: uint }
  { joined-at: uint }
)

(define-map rewards
  uint
  {
    name: (string-ascii 100),
    description: (string-ascii 200),
    points-required: uint,
    available: uint,
    total-claimed: uint,
    active: bool
  }
)

(define-map reward-claims
  { fan: principal, reward-id: uint }
  { claimed-at: uint, quantity: uint }
)

(define-map events
  uint
  {
    name: (string-ascii 100),
    team-id: uint,
    date: uint,
    points-multiplier: uint,
    active: bool
  }
)

(define-map event-attendance
  { fan: principal, event-id: uint }
  { attended-at: uint, points-earned: uint }
)

;; Private Functions
(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

;; Read-Only Functions
(define-read-only (get-fan-info (fan principal))
  (ok (map-get? fans fan))
)

(define-read-only (get-fan-points (fan principal))
  (ok (get points (default-to 
    { points: u0, total-earned: u0, attendance-count: u0, social-shares: u0, 
      purchases: u0, registered-at: u0, active: false }
    (map-get? fans fan))))
)

(define-read-only (get-team-info (team-id uint))
  (ok (map-get? teams team-id))
)

(define-read-only (get-reward-info (reward-id uint))
  (ok (map-get? rewards reward-id))
)

(define-read-only (get-event-info (event-id uint))
  (ok (map-get? events event-id))
)

(define-read-only (get-total-fans)
  (ok (var-get total-fans))
)

(define-read-only (get-reward-claim (fan principal) (reward-id uint))
  (ok (map-get? reward-claims { fan: fan, reward-id: reward-id }))
)

(define-read-only (check-event-attendance (fan principal) (event-id uint))
  (ok (map-get? event-attendance { fan: fan, event-id: event-id }))
)

(define-read-only (is-fan-registered (fan principal))
  (ok (is-some (map-get? fans fan)))
)

;; Public Functions - Fan Management
(define-public (register-fan)
  (let ((existing-fan (map-get? fans tx-sender)))
    (if (is-some existing-fan)
      err-already-exists
      (begin
        (map-set fans tx-sender {
          points: u0,
          total-earned: u0,
          attendance-count: u0,
          social-shares: u0,
          purchases: u0,
          registered-at: block-height,
          active: true
        })
        (var-set total-fans (+ (var-get total-fans) u1))
        (ok true)
      )
    )
  )
)

(define-public (join-team (team-id uint))
  (let (
    (fan-data (unwrap! (map-get? fans tx-sender) err-not-found))
    (team-data (unwrap! (map-get? teams team-id) err-not-found))
  )
    (asserts! (get active fan-data) err-inactive)
    (asserts! (get active team-data) err-inactive)
    (map-set fan-teams { fan: tx-sender, team-id: team-id } { joined-at: block-height })
    (map-set teams team-id (merge team-data { total-fans: (+ (get total-fans team-data) u1) }))
    (ok true)
  )
)

;; Public Functions - Engagement Tracking
(define-public (record-attendance (event-id uint))
  (let (
    (fan-data (unwrap! (map-get? fans tx-sender) err-not-found))
    (event-data (unwrap! (map-get? events event-id) err-not-found))
    (base-points (var-get points-per-attendance))
    (multiplier (get points-multiplier event-data))
    (points-earned (* base-points multiplier))
  )
    (asserts! (get active fan-data) err-inactive)
    (asserts! (get active event-data) err-inactive)
    (asserts! (is-none (map-get? event-attendance { fan: tx-sender, event-id: event-id })) err-already-exists)
    
    (map-set event-attendance 
      { fan: tx-sender, event-id: event-id }
      { attended-at: block-height, points-earned: points-earned }
    )
    
    (map-set fans tx-sender (merge fan-data {
      points: (+ (get points fan-data) points-earned),
      total-earned: (+ (get total-earned fan-data) points-earned),
      attendance-count: (+ (get attendance-count fan-data) u1)
    }))
    (ok points-earned)
  )
)

(define-public (record-social-share)
  (let ((fan-data (unwrap! (map-get? fans tx-sender) err-not-found))
        (points-earned (var-get points-per-social-share)))
    (asserts! (get active fan-data) err-inactive)
    (map-set fans tx-sender (merge fan-data {
      points: (+ (get points fan-data) points-earned),
      total-earned: (+ (get total-earned fan-data) points-earned),
      social-shares: (+ (get social-shares fan-data) u1)
    }))
    (ok points-earned)
  )
)

(define-public (record-purchase (amount uint))
  (let ((fan-data (unwrap! (map-get? fans tx-sender) err-not-found))
        (points-earned (* amount (var-get points-per-purchase))))
    (asserts! (get active fan-data) err-inactive)
    (asserts! (> amount u0) err-invalid-amount)
    (map-set fans tx-sender (merge fan-data {
      points: (+ (get points fan-data) points-earned),
      total-earned: (+ (get total-earned fan-data) points-earned),
      purchases: (+ (get purchases fan-data) u1)
    }))
    (ok points-earned)
  )
)

;; Public Functions - Rewards
(define-public (redeem-reward (reward-id uint))
  (let (
    (fan-data (unwrap! (map-get? fans tx-sender) err-not-found))
    (reward-data (unwrap! (map-get? rewards reward-id) err-not-found))
    (points-required (get points-required reward-data))
  )
    (asserts! (get active fan-data) err-inactive)
    (asserts! (get active reward-data) err-inactive)
    (asserts! (>= (get points fan-data) points-required) err-insufficient-points)
    (asserts! (> (get available reward-data) u0) err-not-found)
    
    (map-set fans tx-sender (merge fan-data {
      points: (- (get points fan-data) points-required)
    }))
    
    (map-set rewards reward-id (merge reward-data {
      available: (- (get available reward-data) u1),
      total-claimed: (+ (get total-claimed reward-data) u1)
    }))
    
    (let ((existing-claim (map-get? reward-claims { fan: tx-sender, reward-id: reward-id })))
      (map-set reward-claims 
        { fan: tx-sender, reward-id: reward-id }
        { 
          claimed-at: block-height, 
          quantity: (+ (default-to u0 (get quantity existing-claim)) u1)
        }
      )
    )
    
    (var-set total-rewards-claimed (+ (var-get total-rewards-claimed) u1))
    (ok true)
  )
)

;; Admin Functions
(define-public (create-team (team-id uint) (name (string-ascii 50)))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-none (map-get? teams team-id)) err-already-exists)
    (map-set teams team-id { name: name, active: true, total-fans: u0 })
    (ok true)
  )
)

(define-public (create-reward (reward-id uint) (name (string-ascii 100)) 
                               (description (string-ascii 200)) (points-required uint) (available uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-none (map-get? rewards reward-id)) err-already-exists)
    (map-set rewards reward-id {
      name: name,
      description: description,
      points-required: points-required,
      available: available,
      total-claimed: u0,
      active: true
    })
    (ok true)
  )
)

(define-public (create-event (event-id uint) (name (string-ascii 100)) 
                              (team-id uint) (date uint) (points-multiplier uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-none (map-get? events event-id)) err-already-exists)
    (asserts! (is-some (map-get? teams team-id)) err-not-found)
    (map-set events event-id {
      name: name,
      team-id: team-id,
      date: date,
      points-multiplier: points-multiplier,
      active: true
    })
    (ok true)
  )
)

(define-public (update-points-config (attendance uint) (social uint) (purchase uint))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set points-per-attendance attendance)
    (var-set points-per-social-share social)
    (var-set points-per-purchase purchase)
    (ok true)
  )
)

(define-public (toggle-fan-status (fan principal))
  (let ((fan-data (unwrap! (map-get? fans fan) err-not-found)))
    (asserts! (is-contract-owner) err-owner-only)
    (map-set fans fan (merge fan-data { active: (not (get active fan-data)) }))
    (ok true)
  )
)

(define-public (toggle-reward-status (reward-id uint))
  (let ((reward-data (unwrap! (map-get? rewards reward-id) err-not-found)))
    (asserts! (is-contract-owner) err-owner-only)
    (map-set rewards reward-id (merge reward-data { active: (not (get active reward-data)) }))
    (ok true)
  )
)