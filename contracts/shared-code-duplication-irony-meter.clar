;; shared-code-duplication-irony-meter
;; Measures the ironic phenomenon where code duplication increases after splitting a monorepo
;; Tracks duplication metrics before and after repository splits

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-input (err u202))
(define-constant err-already-exists (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-invalid-calculation (err u205))

;; Data Variables
(define-data-var measurement-counter uint u0)
(define-data-var total-irony-score uint u0)
(define-data-var highest-irony-score uint u0)
(define-data-var total-repos-tracked uint u0)

;; Data Maps

;; Stores duplication measurements for specific code modules
(define-map duplication-records
  { record-id: uint }
  {
    module-name: (string-ascii 100),
    repository-name: (string-ascii 100),
    lines-before-split: uint,
    lines-after-split: uint,
    duplication-increase: uint,
    irony-score: uint,
    measurement-timestamp: uint,
    recorded-by: principal,
    split-reason: (string-ascii 200)
  }
)

;; Tracks repository split events
(define-map repository-splits
  { repo-id: (string-ascii 100) }
  {
    original-repo-name: (string-ascii 100),
    split-timestamp: uint,
    number-of-splits: uint,
    total-duplication-before: uint,
    total-duplication-after: uint,
    split-justification: (string-ascii 200)
  }
)

;; Tracks common duplicated utilities across repos
(define-map duplicated-utilities
  { utility-name: (string-ascii 100) }
  {
    occurrence-count: uint,
    total-duplicate-lines: uint,
    repos-affected: uint,
    first-detected: uint,
    last-updated: uint
  }
)

;; Tracks maintenance overhead metrics
(define-map maintenance-overhead
  { repo-id: (string-ascii 100), period: uint }
  {
    sync-operations: uint,
    merge-conflicts: uint,
    update-lag-time: uint,
    overhead-score: uint
  }
)

;; Repository duplication summary
(define-map repo-duplication-summary
  { repo-id: (string-ascii 100) }
  {
    total-measurements: uint,
    average-irony-score: uint,
    last-measurement: uint,
    is-split: bool
  }
)

;; Authorized reporters
(define-map authorized-reporters
  { reporter: principal }
  { authorized: bool }
)

;; Read-only Functions

;; Get total number of measurements
(define-read-only (get-measurement-count)
  (ok (var-get measurement-counter))
)

;; Get total irony score across all measurements
(define-read-only (get-total-irony-score)
  (ok (var-get total-irony-score))
)

;; Get highest irony score recorded
(define-read-only (get-highest-irony-score)
  (ok (var-get highest-irony-score))
)

;; Get average irony score
(define-read-only (get-average-irony-score)
  (let
    (
      (count (var-get measurement-counter))
      (total (var-get total-irony-score))
    )
    (if (> count u0)
      (ok (/ total count))
      (ok u0)
    )
  )
)

;; Get specific duplication record
(define-read-only (get-duplication-record (record-id uint))
  (ok (map-get? duplication-records { record-id: record-id }))
)

;; Get repository split information
(define-read-only (get-repo-split-info (repo-id (string-ascii 100)))
  (ok (map-get? repository-splits { repo-id: repo-id }))
)

;; Get duplicated utility information
(define-read-only (get-utility-info (utility-name (string-ascii 100)))
  (ok (map-get? duplicated-utilities { utility-name: utility-name }))
)

;; Get maintenance overhead for a repository
(define-read-only (get-maintenance-overhead (repo-id (string-ascii 100)) (period uint))
  (ok (map-get? maintenance-overhead { repo-id: repo-id, period: period }))
)

;; Get repository duplication summary
(define-read-only (get-repo-summary (repo-id (string-ascii 100)))
  (ok (map-get? repo-duplication-summary { repo-id: repo-id }))
)

;; Check if a reporter is authorized
(define-read-only (is-authorized-reporter (reporter principal))
  (default-to false (get authorized (map-get? authorized-reporters { reporter: reporter })))
)

;; Calculate irony score based on duplication increase
(define-read-only (calculate-irony-score (lines-before uint) (lines-after uint))
  (if (is-eq lines-before u0)
    (ok u0)
    (let
      (
        (increase (if (> lines-after lines-before)
                    (- lines-after lines-before)
                    u0))
        (percentage-increase (if (> lines-before u0)
                               (/ (* increase u100) lines-before)
                               u0))
        (base-irony (* percentage-increase u10))
        (absolute-bonus (if (> increase u1000) u500 u0))
      )
      (ok (+ base-irony absolute-bonus))
    )
  )
)

;; Calculate duplication ratio
(define-read-only (get-duplication-ratio (repo-id (string-ascii 100)))
  (match (map-get? repository-splits { repo-id: repo-id })
    split-info
      (let
        (
          (before (get total-duplication-before split-info))
          (after (get total-duplication-after split-info))
        )
        (if (> before u0)
          (ok (/ (* after u100) before))
          (ok u0)
        )
      )
    (ok u0)
  )
)

;; Private Functions

;; Update repository summary
(define-private (update-repo-summary (repo-id (string-ascii 100)) (irony-score uint) (is-split bool))
  (let
    (
      (current-summary (default-to
        { total-measurements: u0, average-irony-score: u0, last-measurement: u0, is-split: false }
        (map-get? repo-duplication-summary { repo-id: repo-id })
      ))
      (new-count (+ (get total-measurements current-summary) u1))
      (total-score (+ (* (get average-irony-score current-summary) (get total-measurements current-summary)) irony-score))
      (new-average (if (> new-count u0) (/ total-score new-count) u0))
    )
    (map-set repo-duplication-summary
      { repo-id: repo-id }
      {
        total-measurements: new-count,
        average-irony-score: new-average,
        last-measurement: stacks-block-height,
        is-split: is-split
      }
    )
    (ok true)
  )
)

;; Update duplicated utility tracking
(define-private (update-utility-tracking (utility-name (string-ascii 100)) (duplicate-lines uint))
  (let
    (
      (current-utility (default-to
        { occurrence-count: u0, total-duplicate-lines: u0, repos-affected: u0, first-detected: stacks-block-height, last-updated: stacks-block-height }
        (map-get? duplicated-utilities { utility-name: utility-name })
      ))
    )
    (map-set duplicated-utilities
      { utility-name: utility-name }
      {
        occurrence-count: (+ (get occurrence-count current-utility) u1),
        total-duplicate-lines: (+ (get total-duplicate-lines current-utility) duplicate-lines),
        repos-affected: (+ (get repos-affected current-utility) u1),
        first-detected: (get first-detected current-utility),
        last-updated: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Public Functions

;; Record a duplication measurement
(define-public (record-duplication
  (module-name (string-ascii 100))
  (repository-name (string-ascii 100))
  (lines-before uint)
  (lines-after uint)
  (split-reason (string-ascii 200))
  )
  (let
    (
      (record-id (+ (var-get measurement-counter) u1))
      (duplication-increase (if (> lines-after lines-before)
                             (- lines-after lines-before)
                             u0))
      (irony-score-result (unwrap! (calculate-irony-score lines-before lines-after) err-invalid-calculation))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-reporter tx-sender)) err-unauthorized)
    (asserts! (> (len module-name) u0) err-invalid-input)
    (asserts! (> (len repository-name) u0) err-invalid-input)
    
    (map-set duplication-records
      { record-id: record-id }
      {
        module-name: module-name,
        repository-name: repository-name,
        lines-before-split: lines-before,
        lines-after-split: lines-after,
        duplication-increase: duplication-increase,
        irony-score: irony-score-result,
        measurement-timestamp: stacks-block-height,
        recorded-by: tx-sender,
        split-reason: split-reason
      }
    )
    
    (unwrap! (update-repo-summary repository-name irony-score-result true) err-invalid-calculation)
    (unwrap! (update-utility-tracking module-name duplication-increase) err-invalid-calculation)
    
    (var-set measurement-counter record-id)
    (var-set total-irony-score (+ (var-get total-irony-score) irony-score-result))
    
    (if (> irony-score-result (var-get highest-irony-score))
      (var-set highest-irony-score irony-score-result)
      false
    )
    
    (ok record-id)
  )
)

;; Record a repository split event
(define-public (record-repo-split
  (repo-id (string-ascii 100))
  (original-name (string-ascii 100))
  (num-splits uint)
  (duplication-before uint)
  (duplication-after uint)
  (justification (string-ascii 200))
  )
  (begin
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-reporter tx-sender)) err-unauthorized)
    (asserts! (> (len repo-id) u0) err-invalid-input)
    (asserts! (> num-splits u0) err-invalid-input)
    
    (ok (map-set repository-splits
      { repo-id: repo-id }
      {
        original-repo-name: original-name,
        split-timestamp: stacks-block-height,
        number-of-splits: num-splits,
        total-duplication-before: duplication-before,
        total-duplication-after: duplication-after,
        split-justification: justification
      }
    ))
  )
)

;; Record maintenance overhead
(define-public (record-maintenance
  (repo-id (string-ascii 100))
  (period uint)
  (syncs uint)
  (conflicts uint)
  (lag-time uint)
  )
  (let
    (
      (overhead-score (+ (* syncs u5) (* conflicts u20) (/ lag-time u10)))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-reporter tx-sender)) err-unauthorized)
    
    (ok (map-set maintenance-overhead
      { repo-id: repo-id, period: period }
      {
        sync-operations: syncs,
        merge-conflicts: conflicts,
        update-lag-time: lag-time,
        overhead-score: overhead-score
      }
    ))
  )
)

;; Authorize a new reporter
(define-public (authorize-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-reporters { reporter: reporter } { authorized: true }))
  )
)

;; Revoke reporter authorization
(define-public (revoke-reporter (reporter principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-reporters { reporter: reporter } { authorized: false }))
  )
)

;; Batch update utility duplications
(define-public (batch-update-utilities
  (utility-name (string-ascii 100))
  (occurrences uint)
  (total-lines uint)
  )
  (begin
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-reporter tx-sender)) err-unauthorized)
    (asserts! (> occurrences u0) err-invalid-input)
    
    (var-set total-repos-tracked (+ (var-get total-repos-tracked) occurrences))
    
    (ok occurrences)
  )
)
