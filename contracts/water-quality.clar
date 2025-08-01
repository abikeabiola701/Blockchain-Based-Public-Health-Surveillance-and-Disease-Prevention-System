;; Water Quality Testing Contract
;; Monitors drinking water safety and alerts authorities to contamination

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-INVALID-INPUT (err u501))
(define-constant ERR-SOURCE-NOT-FOUND (err u502))
(define-constant ERR-TEST-NOT-FOUND (err u503))
(define-constant CONTAMINATION-THRESHOLD u10)
(define-constant CRITICAL-CONTAMINATION-THRESHOLD u50)

;; Data Variables
(define-data-var next-test-id uint u1)
(define-data-var total-tests uint u0)
(define-data-var total-sources uint u0)

;; Data Maps
(define-map authorized-testers principal bool)
(define-map water-sources (string-ascii 50) {
  source-name: (string-ascii 100),
  source-type: (string-ascii 30),
  zone-id: uint,
  latitude: int,
  longitude: int,
  capacity: uint,
  installation-date: uint,
  status: (string-ascii 20),
  last-test: uint,
  risk-level: (string-ascii 10)
})
(define-map water-quality-tests uint {
  source-id: (string-ascii 50),
  test-date: uint,
  ph-level: uint,
  chlorine-level: uint,
  fluoride-level: uint,
  bacteria-count: uint,
  lead-level: uint,
  nitrate-level: uint,
  turbidity: uint,
  temperature: int,
  tester: principal,
  test-type: (string-ascii 20),
  compliance-status: (string-ascii 20)
})
(define-map contamination-alerts uint {
  source-id: (string-ascii 50),
  zone-id: uint,
  contaminant-type: (string-ascii 30),
  contamination-level: uint,
  alert-date: uint,
  severity: (string-ascii 10),
  affected-population: uint,
  advisory-type: (string-ascii 30),
  status: (string-ascii 20)
})
(define-map water-standards (string-ascii 30) {
  safe-min: uint,
  safe-max: uint,
  warning-threshold: uint,
  critical-threshold: uint,
  unit: (string-ascii 10)
})
(define-map source-compliance {source-id: (string-ascii 50), period: (string-ascii 10)} {
  total-tests: uint,
  passed-tests: uint,
  compliance-rate: uint,
  last-updated: uint
})

;; Authorization Functions
(define-public (authorize-tester (tester principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set authorized-testers tester true))
  )
)

(define-public (revoke-tester (tester principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-delete authorized-testers tester))
  )
)

;; Water Source Management
(define-public (register-water-source (source-id (string-ascii 50)) (source-name (string-ascii 100)) (source-type (string-ascii 30)) (zone-id uint) (latitude int) (longitude int) (capacity uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> zone-id u0) ERR-INVALID-INPUT)
    (asserts! (> capacity u0) ERR-INVALID-INPUT)
    (asserts! (and (>= latitude -90000000) (<= latitude 90000000)) ERR-INVALID-INPUT)
    (asserts! (and (>= longitude -180000000) (<= longitude 180000000)) ERR-INVALID-INPUT)

    (map-set water-sources source-id {
      source-name: source-name,
      source-type: source-type,
      zone-id: zone-id,
      latitude: latitude,
      longitude: longitude,
      capacity: capacity,
      installation-date: block-height,
      status: "active",
      last-test: u0,
      risk-level: "low"
    })

    (var-set total-sources (+ (var-get total-sources) u1))
    (ok source-id)
  )
)

(define-public (update-source-status (source-id (string-ascii 50)) (status (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (let ((source-info (unwrap! (map-get? water-sources source-id) ERR-SOURCE-NOT-FOUND)))
      (ok (map-set water-sources source-id (merge source-info {status: status})))
    )
  )
)

;; Water Quality Standards Management
(define-public (set-water-standards (parameter (string-ascii 30)) (safe-min uint) (safe-max uint) (warning-threshold uint) (critical-threshold uint) (unit (string-ascii 10)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= safe-min safe-max) ERR-INVALID-INPUT)
    (ok (map-set water-standards parameter {
      safe-min: safe-min,
      safe-max: safe-max,
      warning-threshold: warning-threshold,
      critical-threshold: critical-threshold,
      unit: unit
    }))
  )
)

;; Water Quality Testing
(define-public (record-water-test (source-id (string-ascii 50)) (ph-level uint) (chlorine-level uint) (fluoride-level uint) (bacteria-count uint) (lead-level uint) (nitrate-level uint) (turbidity uint) (temperature int) (test-type (string-ascii 20)))
  (let (
    (test-id (var-get next-test-id))
    (is-authorized (default-to false (map-get? authorized-testers tx-sender)))
    (source-exists (is-some (map-get? water-sources source-id)))
    (compliance-status (determine-compliance-status ph-level chlorine-level bacteria-count lead-level))
  )
    (asserts! (or is-authorized (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (asserts! source-exists ERR-SOURCE-NOT-FOUND)
    (asserts! (and (>= ph-level u0) (<= ph-level u1400)) ERR-INVALID-INPUT) ;; pH 0-14 * 100
    (asserts! (and (>= temperature -10) (<= temperature 40)) ERR-INVALID-INPUT)

    ;; Record the test
    (map-set water-quality-tests test-id {
      source-id: source-id,
      test-date: block-height,
      ph-level: ph-level,
      chlorine-level: chlorine-level,
      fluoride-level: fluoride-level,
      bacteria-count: bacteria-count,
      lead-level: lead-level,
      nitrate-level: nitrate-level,
      turbidity: turbidity,
      temperature: temperature,
      tester: tx-sender,
      test-type: test-type,
      compliance-status: compliance-status
    })

    ;; Update source information
    (let ((source-info (unwrap! (map-get? water-sources source-id) ERR-SOURCE-NOT-FOUND)))
      (map-set water-sources source-id (merge source-info {
        last-test: block-height,
        risk-level: (if (is-eq compliance-status "failed") "high" "low")
      }))
    )

    ;; Update compliance tracking
    (update-compliance-tracking source-id compliance-status)

    ;; Update counters
    (var-set next-test-id (+ test-id u1))
    (var-set total-tests (+ (var-get total-tests) u1))

    ;; Check for contamination alerts
    (begin
      (if (or (> bacteria-count CONTAMINATION-THRESHOLD) (> lead-level CONTAMINATION-THRESHOLD))
        (let ((source-info (unwrap! (map-get? water-sources source-id) ERR-SOURCE-NOT-FOUND)))
          (unwrap! (issue-contamination-alert source-id (get zone-id source-info) bacteria-count lead-level) ERR-INVALID-INPUT)
        )
        u0
      )
      (ok test-id)
    )
  )
)

;; Helper function to determine compliance status
(define-private (determine-compliance-status (ph-level uint) (chlorine-level uint) (bacteria-count uint) (lead-level uint))
  (if (or (< ph-level u650) (> ph-level u850)
          (> bacteria-count u0)
          (> lead-level u15))
    "failed"
    (if (or (< ph-level u700) (> ph-level u800)
            (< chlorine-level u20) (> chlorine-level u400))
      "marginal"
      "passed"))
)

;; Helper function to update compliance tracking
(define-private (update-compliance-tracking (source-id (string-ascii 50)) (compliance-status (string-ascii 20)))
  (let (
    (current-compliance (default-to {total-tests: u0, passed-tests: u0, compliance-rate: u0, last-updated: u0}
                                   (map-get? source-compliance {source-id: source-id, period: "monthly"})))
    (new-total (+ (get total-tests current-compliance) u1))
    (new-passed (if (is-eq compliance-status "passed")
                   (+ (get passed-tests current-compliance) u1)
                   (get passed-tests current-compliance)))
    (new-rate (if (> new-total u0) (/ (* new-passed u100) new-total) u0))
  )
    (map-set source-compliance {source-id: source-id, period: "monthly"} {
      total-tests: new-total,
      passed-tests: new-passed,
      compliance-rate: new-rate,
      last-updated: block-height
    })
    true
  )
)

;; Contamination Alert Management
(define-private (issue-contamination-alert (source-id (string-ascii 50)) (zone-id uint) (bacteria-count uint) (lead-level uint))
  (let (
    (alert-id (var-get next-test-id))
    (contamination-level (if (> bacteria-count lead-level) bacteria-count lead-level))
    (severity (if (>= contamination-level CRITICAL-CONTAMINATION-THRESHOLD) "critical" "high"))
    (advisory-type (if (> bacteria-count CONTAMINATION-THRESHOLD) "boil-water" "do-not-drink"))
    (source-info (unwrap! (map-get? water-sources source-id) ERR-SOURCE-NOT-FOUND))
    (affected-population (/ (get capacity source-info) u1000)) ;; Estimate based on capacity
  )
    (map-set contamination-alerts alert-id {
      source-id: source-id,
      zone-id: zone-id,
      contaminant-type: (if (> bacteria-count lead-level) "bacteria" "lead"),
      contamination-level: contamination-level,
      alert-date: block-height,
      severity: severity,
      affected-population: affected-population,
      advisory-type: advisory-type,
      status: "active"
    })
    (ok alert-id)
  )
)

(define-public (update-alert-status (alert-id uint) (status (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (let ((alert-info (unwrap! (map-get? contamination-alerts alert-id) ERR-TEST-NOT-FOUND)))
      (ok (map-set contamination-alerts alert-id (merge alert-info {status: status})))
    )
  )
)

;; Read-only Functions
(define-read-only (get-water-source-info (source-id (string-ascii 50)))
  (map-get? water-sources source-id)
)

(define-read-only (get-water-quality-test (test-id uint))
  (map-get? water-quality-tests test-id)
)

(define-read-only (get-contamination-alert (alert-id uint))
  (map-get? contamination-alerts alert-id)
)

(define-read-only (get-water-standards (parameter (string-ascii 30)))
  (map-get? water-standards parameter)
)

(define-read-only (get-source-compliance (source-id (string-ascii 50)) (period (string-ascii 10)))
  (map-get? source-compliance {source-id: source-id, period: period})
)

(define-read-only (get-total-tests)
  (var-get total-tests)
)

(define-read-only (get-total-sources)
  (var-get total-sources)
)

(define-read-only (is-tester-authorized (tester principal))
  (default-to false (map-get? authorized-testers tester))
)

(define-read-only (is-ph-safe (ph-level uint))
  (and (>= ph-level u650) (<= ph-level u850))
)

(define-read-only (is-bacteria-safe (bacteria-count uint))
  (is-eq bacteria-count u0)
)

(define-read-only (is-lead-safe (lead-level uint))
  (<= lead-level u15)
)

(define-read-only (get-water-safety-status (ph-level uint) (bacteria-count uint) (lead-level uint))
  (if (and (is-ph-safe ph-level) (is-bacteria-safe bacteria-count) (is-lead-safe lead-level))
    "safe"
    "unsafe")
)

;; Initialize contract
(begin
  (map-set authorized-testers CONTRACT-OWNER true)
)
