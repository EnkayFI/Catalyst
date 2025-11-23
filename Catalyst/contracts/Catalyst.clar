;; Catalyst - Bitcoin-Secured Ecosystem for Transparent Community Funding and Decisions
;; A smart contract for decentralized project funding with proposal management and collective allocation

;; Constants
(define-constant CATALYST-ADMIN tx-sender)
(define-constant FUNDING-CYCLE u1008) ;; ~7 days in blocks
(define-constant MIN-FUNDER-CONTRIBUTION u1000000) ;; Minimum tokens to submit funding proposal
(define-constant ERR-UNAUTHORIZED-ACTION (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-FUNDING-PERIOD-CLOSED (err u102))
(define-constant ERR-FUNDER-ALREADY-ALLOCATED (err u103))
(define-constant ERR-INSUFFICIENT-FUNDER-BALANCE (err u104))
(define-constant ERR-INVALID-PROPOSAL-CATEGORY (err u105))

;; Data Maps
(define-map funding-proposals
  { proposal-ref: uint }
  {
    submitter: principal,
    proposal-name: (string-ascii 256),
    proposal-details: (string-ascii 1024),
    positive-allocation: uint,
    negative-allocation: uint,
    submitted-block: uint,
    allocation-deadline: uint,
    proposal-status: (string-ascii 16),
    proposal-category: (string-ascii 32),
    extended-metadata: (optional (buff 256))
  }
)

(define-map funder-allocations
  { proposal-ref: uint, funder: principal }
  { allocation-direction: (string-ascii 8), allocation-amount: uint }
)

(define-map funder-contributions
  { funder: principal }
  { contribution-balance: uint, contribution-recorded: uint }
)

(define-map funding-pool
  { pool-id: principal }
  { pool-amount: uint }
)

;; Data Variables
(define-data-var proposal-index uint u0)
(define-data-var total-funder-contributions uint u0)

;; Get next proposal reference
(define-private (get-next-proposal-ref)
  (let ((idx (var-get proposal-index)))
    (var-set proposal-index (+ idx u1))
    idx
  )
)

;; Submit a new funding proposal
(define-public (submit-funding-proposal (name (string-ascii 256)) (details (string-ascii 1024)) (category (string-ascii 32)))
  (let (
    (submitter-contribution (default-to u0 (get contribution-balance (map-get? funder-contributions { funder: tx-sender }))))
    (pref (get-next-proposal-ref))
    (deadline (+ burn-block-height FUNDING-CYCLE))
  )
    (asserts! (>= submitter-contribution MIN-FUNDER-CONTRIBUTION) ERR-INSUFFICIENT-FUNDER-BALANCE)
    (asserts! (or (is-eq category "startup-fund") (is-eq category "infrastructure-fund") (is-eq category "research-fund")) ERR-INVALID-PROPOSAL-CATEGORY)
    (map-insert funding-proposals
      { proposal-ref: pref }
      {
        submitter: tx-sender,
        proposal-name: name,
        proposal-details: details,
        positive-allocation: u0,
        negative-allocation: u0,
        submitted-block: burn-block-height,
        allocation-deadline: deadline,
        proposal-status: "active",
        proposal-category: category,
        extended-metadata: none
      }
    )
    (ok pref)
  )
)

;; Contribute to the funding ecosystem
(define-public (contribute-to-funding (amount uint))
  (let ((current-balance (default-to u0 (get contribution-balance (map-get? funder-contributions { funder: tx-sender })))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set funder-contributions
      { funder: tx-sender }
      { contribution-balance: (+ current-balance amount), contribution-recorded: burn-block-height }
    )
    (var-set total-funder-contributions (+ (var-get total-funder-contributions) amount))
    (ok true)
  )
)

;; Allocate funding to a proposal
(define-public (allocate-funding (proposal-ref uint) (direction (string-ascii 8)))
  (let (
    (proposal (unwrap! (map-get? funding-proposals { proposal-ref: proposal-ref }) ERR-PROPOSAL-NOT-FOUND))
    (funder-balance (default-to u0 (get contribution-balance (map-get? funder-contributions { funder: tx-sender }))))
    (prior-allocation (map-get? funder-allocations { proposal-ref: proposal-ref, funder: tx-sender }))
  )
    (asserts! (is-eq (get proposal-status proposal) "active") ERR-FUNDING-PERIOD-CLOSED)
    (asserts! (< burn-block-height (get allocation-deadline proposal)) ERR-FUNDING-PERIOD-CLOSED)
    (asserts! (is-none prior-allocation) ERR-FUNDER-ALREADY-ALLOCATED)
    (asserts! (> funder-balance u0) ERR-INSUFFICIENT-FUNDER-BALANCE)
    (asserts! (or (is-eq direction "favor") (is-eq direction "oppose")) ERR-PROPOSAL-NOT-FOUND)
    
    (if (is-eq direction "favor")
      (map-set funding-proposals
        { proposal-ref: proposal-ref }
        (merge proposal { positive-allocation: (+ (get positive-allocation proposal) funder-balance) })
      )
      (map-set funding-proposals
        { proposal-ref: proposal-ref }
        (merge proposal { negative-allocation: (+ (get negative-allocation proposal) funder-balance) })
      )
    )
    
    (map-insert funder-allocations
      { proposal-ref: proposal-ref, funder: tx-sender }
      { allocation-direction: direction, allocation-amount: funder-balance }
    )
    (ok true)
  )
)

;; Finalize funding proposal allocation
(define-public (finalize-funding-proposal (proposal-ref uint))
  (let ((proposal (unwrap! (map-get? funding-proposals { proposal-ref: proposal-ref }) ERR-PROPOSAL-NOT-FOUND)))
    (asserts! (>= burn-block-height (get allocation-deadline proposal)) ERR-FUNDING-PERIOD-CLOSED)
    (asserts! (is-eq (get proposal-status proposal) "active") ERR-PROPOSAL-NOT-FOUND)
    
    (if (> (get positive-allocation proposal) (get negative-allocation proposal))
      (map-set funding-proposals
        { proposal-ref: proposal-ref }
        (merge proposal { proposal-status: "funded" })
      )
      (map-set funding-proposals
        { proposal-ref: proposal-ref }
        (merge proposal { proposal-status: "unfunded" })
      )
    )
    (ok true)
  )
)

;; Withdraw contribution from funding ecosystem
(define-public (withdraw-contribution (amount uint))
  (let ((contribution-record (unwrap! (map-get? funder-contributions { funder: tx-sender }) ERR-INSUFFICIENT-FUNDER-BALANCE)))
    (asserts! (>= (get contribution-balance contribution-record) amount) ERR-INSUFFICIENT-FUNDER-BALANCE)
    (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
    (map-set funder-contributions
      { funder: tx-sender }
      { contribution-balance: (- (get contribution-balance contribution-record) amount), contribution-recorded: (get contribution-recorded contribution-record) }
    )
    (var-set total-funder-contributions (- (var-get total-funder-contributions) amount))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (inspect-funding-proposal (proposal-ref uint))
  (map-get? funding-proposals { proposal-ref: proposal-ref })
)

(define-read-only (inspect-funder-allocation (proposal-ref uint) (funder principal))
  (map-get? funder-allocations { proposal-ref: proposal-ref, funder: funder })
)

(define-read-only (inspect-funder-contribution (funder principal))
  (map-get? funder-contributions { funder: funder })
)

(define-read-only (inspect-total-contributions)
  (var-get total-funder-contributions)
)

(define-read-only (inspect-proposal-count)
  (var-get proposal-index)
)