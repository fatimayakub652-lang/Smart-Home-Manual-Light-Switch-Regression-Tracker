;; routine-cascade-failure-simulator
;; Simulates how one broken routine can collapse the entire smart home automation stack
;; This contract models interdependent automation chains and failure propagation patterns

;; ========================================
;; Constants
;; ========================================

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-max-depth-reached (err u104))
(define-constant err-circular-dependency (err u105))

;; Failure severity levels
(define-constant severity-low u1)
(define-constant severity-medium u2)
(define-constant severity-high u3)
(define-constant severity-critical u4)

;; Maximum dependency depth to prevent infinite loops
(define-constant max-dependency-depth u10)
(define-constant max-routines-per-user u100)

;; ========================================
;; Data Variables
;; ========================================

(define-data-var total-routines uint u0)
(define-data-var total-simulations uint u0)
(define-data-var total-cascade-failures uint u0)
(define-data-var system-health-score uint u100)

;; ========================================
;; Data Maps
;; ========================================

;; Define smart home routines
(define-map routines
  { routine-id: uint }
  {
    owner: principal,
    name: (string-ascii 50),
    description: (string-ascii 200),
    priority: uint,
    is-active: bool,
    failure-count: uint,
    last-execution: uint,
    health-status: uint
  }
)

;; Track routine dependencies (A depends on B)
(define-map routine-dependencies
  { routine-id: uint, dependency-index: uint }
  {
    depends-on-routine-id: uint,
    is-critical: bool,
    failure-impact: uint
  }
)

;; Track cascade failure simulations
(define-map cascade-simulations
  { simulation-id: uint }
  {
    initiator: principal,
    trigger-routine-id: uint,
    affected-routines: uint,
    severity-level: uint,
    propagation-depth: uint,
    timestamp: uint,
    recovery-time-estimate: uint
  }
)

;; User routine ownership tracking
(define-map user-routine-count
  { user: principal }
  { count: uint }
)

;; Failure history for analytics
(define-map failure-history
  { failure-id: uint }
  {
    routine-id: uint,
    failure-type: (string-ascii 50),
    timestamp: uint,
    cascaded-from: uint,
    impact-score: uint
  }
)

;; System resilience metrics
(define-map resilience-metrics
  { metric-id: uint }
  {
    timestamp: uint,
    total-active-routines: uint,
    failure-rate: uint,
    avg-recovery-time: uint,
    system-stability: uint
  }
)

;; ========================================
;; Private Functions
;; ========================================

;; Calculate cascade impact based on dependencies
(define-private (calculate-impact (routine-id uint) (base-severity uint))
  (let
    (
      (routine-data (unwrap! (map-get? routines { routine-id: routine-id }) u0))
      (priority (get priority routine-data))
      (failure-count (get failure-count routine-data))
    )
    (+ base-severity (* priority u2) failure-count)
  )
)

;; Determine if dependency is critical
(define-private (is-critical-dependency (routine-id uint) (dep-index uint))
  (match (map-get? routine-dependencies { routine-id: routine-id, dependency-index: dep-index })
    dep-data (get is-critical dep-data)
    false
  )
)

;; Calculate system health degradation
(define-private (calculate-health-degradation (failed-routines uint) (total-routines-count uint))
  (if (> total-routines-count u0)
    (- u100 (/ (* failed-routines u100) total-routines-count))
    u100
  )
)

;; Estimate recovery time based on cascade depth
(define-private (estimate-recovery-time (depth uint) (affected-count uint))
  (+ (* depth u300) (* affected-count u100))
)

;; Get routine count for user
(define-private (get-user-routine-count (user principal))
  (default-to u0 (get count (map-get? user-routine-count { user: user })))
)

;; ========================================
;; Read-Only Functions
;; ========================================

;; Get routine details
(define-read-only (get-routine (routine-id uint))
  (map-get? routines { routine-id: routine-id })
)

;; Get routine dependency
(define-read-only (get-dependency (routine-id uint) (dep-index uint))
  (map-get? routine-dependencies { routine-id: routine-id, dependency-index: dep-index })
)

;; Get cascade simulation results
(define-read-only (get-simulation (simulation-id uint))
  (map-get? cascade-simulations { simulation-id: simulation-id })
)

;; Get failure history entry
(define-read-only (get-failure-record (failure-id uint))
  (map-get? failure-history { failure-id: failure-id })
)

;; Get system resilience metrics
(define-read-only (get-resilience-metrics (metric-id uint))
  (map-get? resilience-metrics { metric-id: metric-id })
)

;; Get global system statistics
(define-read-only (get-system-stats)
  (ok {
    total-routines: (var-get total-routines),
    total-simulations: (var-get total-simulations),
    total-cascade-failures: (var-get total-cascade-failures),
    system-health: (var-get system-health-score)
  })
)

;; Check if adding dependency would create circular reference
(define-read-only (would-create-cycle (routine-id uint) (depends-on uint))
  (ok (is-eq routine-id depends-on))
)

;; ========================================
;; Public Functions
;; ========================================

;; Create a new smart home routine
(define-public (create-routine (name (string-ascii 50)) (description (string-ascii 200)) (priority uint))
  (let
    (
      (routine-id (var-get total-routines))
      (user-count (get-user-routine-count tx-sender))
    )
    (asserts! (< user-count max-routines-per-user) err-invalid-input)
    (asserts! (> priority u0) err-invalid-input)
    (asserts! (<= priority u10) err-invalid-input)
    
    ;; Create routine
    (map-set routines
      { routine-id: routine-id }
      {
        owner: tx-sender,
        name: name,
        description: description,
        priority: priority,
        is-active: true,
        failure-count: u0,
        last-execution: stacks-block-height,
        health-status: u100
      }
    )
    
    ;; Update counters
    (map-set user-routine-count
      { user: tx-sender }
      { count: (+ user-count u1) }
    )
    (var-set total-routines (+ routine-id u1))
    
    (ok routine-id)
  )
)

;; Add a dependency relationship between routines
(define-public (add-dependency (routine-id uint) (depends-on-id uint) (dep-index uint) (is-critical bool) (impact uint))
  (let
    (
      (routine-data (unwrap! (map-get? routines { routine-id: routine-id }) err-not-found))
    )
    (asserts! (is-eq (get owner routine-data) tx-sender) err-owner-only)
    (asserts! (not (is-eq routine-id depends-on-id)) err-circular-dependency)
    (asserts! (is-some (map-get? routines { routine-id: depends-on-id })) err-not-found)
    
    (ok (map-set routine-dependencies
      { routine-id: routine-id, dependency-index: dep-index }
      {
        depends-on-routine-id: depends-on-id,
        is-critical: is-critical,
        failure-impact: impact
      }
    ))
  )
)

;; Simulate a cascade failure starting from a specific routine
(define-public (simulate-cascade-failure (trigger-routine-id uint) (initial-severity uint))
  (let
    (
      (simulation-id (var-get total-simulations))
      (trigger-routine (unwrap! (map-get? routines { routine-id: trigger-routine-id }) err-not-found))
      (impact-score (calculate-impact trigger-routine-id initial-severity))
      ;; Simplified cascade calculation - in real scenario would recursively check dependencies
      (affected-count (+ u1 (* initial-severity u2)))
      (propagation-depth (if (<= initial-severity max-dependency-depth) initial-severity max-dependency-depth))
      (recovery-estimate (estimate-recovery-time propagation-depth affected-count))
    )
    (asserts! (get is-active trigger-routine) err-invalid-input)
    (asserts! (>= initial-severity severity-low) err-invalid-input)
    (asserts! (<= initial-severity severity-critical) err-invalid-input)
    
    ;; Record simulation
    (map-set cascade-simulations
      { simulation-id: simulation-id }
      {
        initiator: tx-sender,
        trigger-routine-id: trigger-routine-id,
        affected-routines: affected-count,
        severity-level: initial-severity,
        propagation-depth: propagation-depth,
        timestamp: stacks-block-height,
        recovery-time-estimate: recovery-estimate
      }
    )
    
    ;; Update system health
    (let
      (
        (new-health (calculate-health-degradation affected-count (var-get total-routines)))
      )
      (var-set system-health-score new-health)
    )
    
    ;; Update counters
    (var-set total-simulations (+ simulation-id u1))
    (var-set total-cascade-failures (+ (var-get total-cascade-failures) affected-count))
    
    (ok simulation-id)
  )
)

;; Record an actual failure occurrence
(define-public (record-failure (routine-id uint) (failure-type (string-ascii 50)) (cascaded-from uint) (impact uint))
  (let
    (
      (routine-data (unwrap! (map-get? routines { routine-id: routine-id }) err-not-found))
      (failure-id (var-get total-cascade-failures))
      (new-failure-count (+ (get failure-count routine-data) u1))
    )
    (asserts! (is-eq (get owner routine-data) tx-sender) err-owner-only)
    
    ;; Update routine failure count
    (map-set routines
      { routine-id: routine-id }
      (merge routine-data { failure-count: new-failure-count })
    )
    
    ;; Record failure history
    (map-set failure-history
      { failure-id: failure-id }
      {
        routine-id: routine-id,
        failure-type: failure-type,
        timestamp: stacks-block-height,
        cascaded-from: cascaded-from,
        impact-score: impact
      }
    )
    
    (var-set total-cascade-failures (+ failure-id u1))
    (ok failure-id)
  )
)

;; Toggle routine active status
(define-public (toggle-routine (routine-id uint))
  (let
    (
      (routine-data (unwrap! (map-get? routines { routine-id: routine-id }) err-not-found))
    )
    (asserts! (is-eq (get owner routine-data) tx-sender) err-owner-only)
    
    (ok (map-set routines
      { routine-id: routine-id }
      (merge routine-data { is-active: (not (get is-active routine-data)) })
    ))
  )
)

;; Update routine health status
(define-public (update-routine-health (routine-id uint) (health uint))
  (let
    (
      (routine-data (unwrap! (map-get? routines { routine-id: routine-id }) err-not-found))
    )
    (asserts! (is-eq (get owner routine-data) tx-sender) err-owner-only)
    (asserts! (<= health u100) err-invalid-input)
    
    (ok (map-set routines
      { routine-id: routine-id }
      (merge routine-data { health-status: health, last-execution: stacks-block-height })
    ))
  )
)

;; Record resilience metrics snapshot
(define-public (record-resilience-snapshot (active-routines uint) (failure-rate uint) (avg-recovery uint))
  (let
    (
      (metric-id (var-get total-simulations))
      (stability (- u100 (if (<= failure-rate u100) failure-rate u100)))
    )
    (ok (map-set resilience-metrics
      { metric-id: metric-id }
      {
        timestamp: stacks-block-height,
        total-active-routines: active-routines,
        failure-rate: failure-rate,
        avg-recovery-time: avg-recovery,
        system-stability: stability
      }
    ))
  )
)

;; Admin function to reset system health
(define-public (reset-system-health)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set system-health-score u100))
  )
)

