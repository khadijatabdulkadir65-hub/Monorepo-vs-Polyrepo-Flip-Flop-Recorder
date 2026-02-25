;; workspace-tool-churn-velocity
;; Tracks the speed and frequency of cycling through different monorepo/polyrepo management tools
;; Records tool migrations, rationales, and team metrics over time

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var migration-counter uint u0)
(define-data-var total-velocity-score uint u0)
(define-data-var last-update-stacks-block uint u0)

;; Data Maps
;; Stores individual tool migration records
(define-map tool-migrations
  { migration-id: uint }
  {
    tool-name: (string-ascii 50),
    previous-tool: (string-ascii 50),
    migration-timestamp: uint,
    team-size: uint,
    rationale: (string-ascii 200),
    velocity-score: uint,
    recorded-by: principal
  }
)

;; Tracks current tool usage for teams
(define-map team-current-tool
  { team-id: (string-ascii 50) }
  {
    current-tool: (string-ascii 50),
    adoption-stacks-block: uint,
    migration-count: uint,
    last-migration-id: uint
  }
)

;; Stores aggregated tool statistics
(define-map tool-statistics
  { tool-name: (string-ascii 50) }
  {
    adoption-count: uint,
    abandonment-count: uint,
    average-duration: uint,
    popularity-score: uint
  }
)

;; Tracks team migration history
(define-map team-migration-history
  { team-id: (string-ascii 50), index: uint }
  {
    migration-id: uint,
    stacks-block-height: uint
  }
)

;; Authorized recorders - who can submit migration data
(define-map authorized-recorders
  { recorder: principal }
  { authorized: bool }
)

;; Read-only Functions

;; Get total number of migrations recorded
(define-read-only (get-migration-count)
  (ok (var-get migration-counter))
)

;; Get overall velocity score across all migrations
(define-read-only (get-total-velocity-score)
  (ok (var-get total-velocity-score))
)

;; Get average velocity score
(define-read-only (get-average-velocity)
  (let
    (
      (count (var-get migration-counter))
      (total (var-get total-velocity-score))
    )
    (if (> count u0)
      (ok (/ total count))
      (ok u0)
    )
  )
)

;; Get specific migration details
(define-read-only (get-migration-details (migration-id uint))
  (ok (map-get? tool-migrations { migration-id: migration-id }))
)

;; Get current tool for a team
(define-read-only (get-team-current-tool (team-id (string-ascii 50)))
  (ok (map-get? team-current-tool { team-id: team-id }))
)

;; Get tool statistics
(define-read-only (get-tool-stats (tool-name (string-ascii 50)))
  (ok (map-get? tool-statistics { tool-name: tool-name }))
)

;; Check if a recorder is authorized
(define-read-only (is-authorized-recorder (recorder principal))
  (default-to false (get authorized (map-get? authorized-recorders { recorder: recorder })))
)

;; Get team migration history entry
(define-read-only (get-team-history (team-id (string-ascii 50)) (index uint))
  (ok (map-get? team-migration-history { team-id: team-id, index: index }))
)

;; Calculate velocity score based on time between migrations
(define-read-only (calculate-velocity-score (time-since-last uint) (team-size uint))
  (let
    (
      (base-score (if (> time-since-last u0)
                    (/ u10000 time-since-last)
                    u100))
      (team-multiplier (+ u1 (/ team-size u5)))
    )
    (ok (* base-score team-multiplier))
  )
)

;; Private Functions

;; Update tool statistics when a migration occurs
(define-private (update-tool-stats (tool-name (string-ascii 50)) (is-adoption bool))
  (let
    (
      (current-stats (default-to 
        { adoption-count: u0, abandonment-count: u0, average-duration: u0, popularity-score: u0 }
        (map-get? tool-statistics { tool-name: tool-name })
      ))
      (new-adoptions (if is-adoption (+ (get adoption-count current-stats) u1) (get adoption-count current-stats)))
      (new-abandonments (if is-adoption (get abandonment-count current-stats) (+ (get abandonment-count current-stats) u1)))
      (new-popularity (if is-adoption (+ (get popularity-score current-stats) u10) (get popularity-score current-stats)))
    )
    (map-set tool-statistics
      { tool-name: tool-name }
      {
        adoption-count: new-adoptions,
        abandonment-count: new-abandonments,
        average-duration: (get average-duration current-stats),
        popularity-score: new-popularity
      }
    )
    (ok true)
  )
)

;; Public Functions

;; Record a new tool migration
(define-public (record-migration 
  (team-id (string-ascii 50))
  (new-tool (string-ascii 50))
  (rationale (string-ascii 200))
  (team-size uint)
  (time-since-last uint)
  )
  (let
    (
      (migration-id (+ (var-get migration-counter) u1))
      (current-tool-info (map-get? team-current-tool { team-id: team-id }))
      (previous-tool (match current-tool-info
                       tool-info (get current-tool tool-info)
                       "none"))
      (velocity-score-result (unwrap! (calculate-velocity-score time-since-last team-size) err-invalid-input))
      (current-migration-count (match current-tool-info
                                 tool-info (get migration-count tool-info)
                                 u0))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-recorder tx-sender)) err-unauthorized)
    (asserts! (> (len new-tool) u0) err-invalid-input)
    (asserts! (> team-size u0) err-invalid-input)
    
    (map-set tool-migrations
      { migration-id: migration-id }
      {
        tool-name: new-tool,
        previous-tool: previous-tool,
        migration-timestamp: stacks-block-height,
        team-size: team-size,
        rationale: rationale,
        velocity-score: velocity-score-result,
        recorded-by: tx-sender
      }
    )
    
    (map-set team-current-tool
      { team-id: team-id }
      {
        current-tool: new-tool,
        adoption-stacks-block: stacks-block-height,
        migration-count: (+ current-migration-count u1),
        last-migration-id: migration-id
      }
    )
    
    (map-set team-migration-history
      { team-id: team-id, index: current-migration-count }
      {
        migration-id: migration-id,
        stacks-block-height: stacks-block-height
      }
    )
    
    (unwrap! (update-tool-stats new-tool true) err-invalid-input)
    (if (not (is-eq previous-tool "none"))
      (unwrap! (update-tool-stats previous-tool false) err-invalid-input)
      true
    )
    
    (var-set migration-counter migration-id)
    (var-set total-velocity-score (+ (var-get total-velocity-score) velocity-score-result))
    (var-set last-update-stacks-block stacks-block-height)
    
    (ok migration-id)
  )
)

;; Authorize a new recorder
(define-public (authorize-recorder (recorder principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-recorders { recorder: recorder } { authorized: true }))
  )
)

;; Revoke recorder authorization
(define-public (revoke-recorder (recorder principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-recorders { recorder: recorder } { authorized: false }))
  )
)

;; Batch record multiple migrations (for historical data import)
(define-public (batch-record-migrations 
  (team-id (string-ascii 50))
  (tool-name (string-ascii 50))
  (team-size uint)
  (count uint)
  )
  (begin
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized-recorder tx-sender)) err-unauthorized)
    (asserts! (<= count u10) err-invalid-input)
    
    (var-set migration-counter (+ (var-get migration-counter) count))
    (var-set total-velocity-score (+ (var-get total-velocity-score) (* count u50)))
    
    (ok count)
  )
)
