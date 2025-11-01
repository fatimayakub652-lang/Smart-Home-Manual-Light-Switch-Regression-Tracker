;; voice-command-latency-vs-limb-movement-threshold
;; Determines when saying "turn on light" becomes slower than using your finger to flip a switch
;; This contract tracks voice command latencies and compares them to physical switch actuation times

;; ========================================
;; Constants
;; ========================================

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-threshold-not-met (err u104))

;; Default thresholds in milliseconds
(define-constant default-voice-latency u3000)
(define-constant default-switch-time u500)
(define-constant frustration-multiplier u2)

;; ========================================
;; Data Variables
;; ========================================

(define-data-var total-commands uint u0)
(define-data-var total-switch-flips uint u0)
(define-data-var global-threshold-breaches uint u0)
(define-data-var system-enabled bool true)

;; ========================================
;; Data Maps
;; ========================================

;; Track individual voice command measurements
(define-map voice-commands
  { command-id: uint }
  {
    user: principal,
    command-text: (string-ascii 100),
    timestamp: uint,
    latency: uint,
    device-id: (string-ascii 50),
    success: bool
  }
)

;; Track physical switch actuations
(define-map switch-actuations
  { actuation-id: uint }
  {
    user: principal,
    timestamp: uint,
    duration: uint,
    device-id: (string-ascii 50),
    manual-override: bool
  }
)

;; User-specific statistics
(define-map user-stats
  { user: principal }
  {
    total-voice-commands: uint,
    total-switch-flips: uint,
    avg-voice-latency: uint,
    avg-switch-time: uint,
    frustration-level: uint,
    threshold-crossed: bool
  }
)

;; Device performance tracking
(define-map device-performance
  { device-id: (string-ascii 50) }
  {
    total-commands: uint,
    avg-latency: uint,
    failure-count: uint,
    last-command-time: uint
  }
)

;; Threshold configurations per user
(define-map user-thresholds
  { user: principal }
  {
    max-acceptable-latency: uint,
    switch-time-baseline: uint,
    tolerance-factor: uint
  }
)

;; ========================================
;; Private Functions
;; ========================================

;; Calculate if threshold has been breached
(define-private (check-threshold-breach (voice-latency uint) (switch-time uint))
  (> voice-latency (* switch-time frustration-multiplier))
)

;; Update user frustration level
(define-private (calculate-frustration (voice-latency uint) (switch-time uint))
  (if (> voice-latency switch-time)
    (/ (* (- voice-latency switch-time) u100) switch-time)
    u0
  )
)

;; Get or create default user stats
(define-private (get-user-stats-or-default (user principal))
  (default-to
    {
      total-voice-commands: u0,
      total-switch-flips: u0,
      avg-voice-latency: u0,
      avg-switch-time: u0,
      frustration-level: u0,
      threshold-crossed: false
    }
    (map-get? user-stats { user: user })
  )
)

;; Update device performance metrics
(define-private (update-device-metrics (device-id (string-ascii 50)) (latency uint) (success bool))
  (let
    (
      (current-perf (default-to
        { total-commands: u0, avg-latency: u0, failure-count: u0, last-command-time: u0 }
        (map-get? device-performance { device-id: device-id })
      ))
      (new-total (+ (get total-commands current-perf) u1))
      (new-avg (/ (+ (* (get avg-latency current-perf) (get total-commands current-perf)) latency) new-total))
      (new-failures (if success (get failure-count current-perf) (+ (get failure-count current-perf) u1)))
    )
    (map-set device-performance
      { device-id: device-id }
      {
        total-commands: new-total,
        avg-latency: new-avg,
        failure-count: new-failures,
        last-command-time: stacks-block-height
      }
    )
  )
)

;; ========================================
;; Read-Only Functions
;; ========================================

;; Get voice command details
(define-read-only (get-voice-command (command-id uint))
  (map-get? voice-commands { command-id: command-id })
)

;; Get switch actuation details
(define-read-only (get-switch-actuation (actuation-id uint))
  (map-get? switch-actuations { actuation-id: actuation-id })
)

;; Get user statistics
(define-read-only (get-user-statistics (user principal))
  (ok (get-user-stats-or-default user))
)

;; Get device performance
(define-read-only (get-device-stats (device-id (string-ascii 50)))
  (map-get? device-performance { device-id: device-id })
)

;; Get user threshold configuration
(define-read-only (get-user-threshold (user principal))
  (default-to
    {
      max-acceptable-latency: default-voice-latency,
      switch-time-baseline: default-switch-time,
      tolerance-factor: frustration-multiplier
    }
    (map-get? user-thresholds { user: user })
  )
)

;; Check if user has crossed threshold
(define-read-only (has-crossed-threshold (user principal))
  (ok (get threshold-crossed (get-user-stats-or-default user)))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-commands: (var-get total-commands),
    total-switch-flips: (var-get total-switch-flips),
    threshold-breaches: (var-get global-threshold-breaches),
    system-enabled: (var-get system-enabled)
  })
)

;; ========================================
;; Public Functions
;; ========================================

;; Record a voice command execution
(define-public (record-voice-command (command-text (string-ascii 100)) (latency uint) (device-id (string-ascii 50)) (success bool))
  (let
    (
      (command-id (var-get total-commands))
      (user-data (get-user-stats-or-default tx-sender))
      (threshold-config (get-user-threshold tx-sender))
      (new-total-commands (+ (get total-voice-commands user-data) u1))
      (new-avg-latency (/ (+ (* (get avg-voice-latency user-data) (get total-voice-commands user-data)) latency) new-total-commands))
      (is-breach (check-threshold-breach latency (get switch-time-baseline threshold-config)))
    )
    ;; Store command record
    (map-set voice-commands
      { command-id: command-id }
      {
        user: tx-sender,
        command-text: command-text,
        timestamp: stacks-block-height,
        latency: latency,
        device-id: device-id,
        success: success
      }
    )
    ;; Update user statistics
    (map-set user-stats
      { user: tx-sender }
      (merge user-data {
        total-voice-commands: new-total-commands,
        avg-voice-latency: new-avg-latency,
        frustration-level: (calculate-frustration latency (get avg-switch-time user-data)),
        threshold-crossed: (or (get threshold-crossed user-data) is-breach)
      })
    )
    ;; Update device metrics
    (update-device-metrics device-id latency success)
    ;; Update global counters
    (var-set total-commands (+ command-id u1))
    (if is-breach
      (var-set global-threshold-breaches (+ (var-get global-threshold-breaches) u1))
      true
    )
    (ok command-id)
  )
)

;; Record a manual switch flip
(define-public (record-switch-flip (duration uint) (device-id (string-ascii 50)) (manual-override bool))
  (let
    (
      (actuation-id (var-get total-switch-flips))
      (user-data (get-user-stats-or-default tx-sender))
      (new-total-flips (+ (get total-switch-flips user-data) u1))
      (new-avg-time (/ (+ (* (get avg-switch-time user-data) (get total-switch-flips user-data)) duration) new-total-flips))
    )
    ;; Store actuation record
    (map-set switch-actuations
      { actuation-id: actuation-id }
      {
        user: tx-sender,
        timestamp: stacks-block-height,
        duration: duration,
        device-id: device-id,
        manual-override: manual-override
      }
    )
    ;; Update user statistics
    (map-set user-stats
      { user: tx-sender }
      (merge user-data {
        total-switch-flips: new-total-flips,
        avg-switch-time: new-avg-time
      })
    )
    ;; Update global counter
    (var-set total-switch-flips (+ actuation-id u1))
    (ok actuation-id)
  )
)

;; Configure user-specific thresholds
(define-public (set-user-threshold (max-latency uint) (switch-baseline uint) (tolerance uint))
  (begin
    (asserts! (> max-latency u0) err-invalid-input)
    (asserts! (> switch-baseline u0) err-invalid-input)
    (asserts! (> tolerance u0) err-invalid-input)
    (ok (map-set user-thresholds
      { user: tx-sender }
      {
        max-acceptable-latency: max-latency,
        switch-time-baseline: switch-baseline,
        tolerance-factor: tolerance
      }
    ))
  )
)

;; Admin function to toggle system
(define-public (toggle-system)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set system-enabled (not (var-get system-enabled))))
  )
)

;; Reset user statistics
(define-public (reset-user-stats)
  (ok (map-set user-stats
    { user: tx-sender }
    {
      total-voice-commands: u0,
      total-switch-flips: u0,
      avg-voice-latency: u0,
      avg-switch-time: u0,
      frustration-level: u0,
      threshold-crossed: false
    }
  ))
)

