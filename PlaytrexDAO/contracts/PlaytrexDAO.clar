;; Playtrex DAO
;; A decentralized autonomous organization for gaming communities
;; Members manage pooled gaming tokens through collective governance decisions

;; Token definitions  
(define-fungible-token playtrex-token)

;; Constants
(define-constant err-not-member (err u201))
(define-constant err-proposal-not-found (err u202))
(define-constant err-voting-period-ended (err u203))
(define-constant err-insufficient-treasury (err u204))
(define-constant err-already-voted (err u205))
(define-constant err-voting-not-finished (err u206))
(define-constant err-already-executed (err u207))
(define-constant err-proposal-failed (err u208))

;; Data variables
(define-data-var proposal-counter uint u0)

;; Data maps
(define-map dao-members principal bool)
(define-map dao-proposals
  uint
  {
    proposer: principal,
    reward-amount: uint,
    beneficiary: principal,
    support-votes: uint,
    oppose-votes: uint,
    deadline-block: uint,
    executed: bool
  }
)
(define-map member-votes { proposal-id: uint, member: principal } bool)

;; Public functions

;; Join the Playtrex DAO as a member
(define-public (join-dao)
  (begin
    (map-set dao-members tx-sender true)
    (ok true)
  )
)

;; Contribute tokens to the DAO treasury
(define-public (contribute-treasury (amount uint))
  (begin
    (asserts! (is-dao-member tx-sender) err-not-member)
    (ft-mint? playtrex-token amount tx-sender)
  )
)

;; Propose a new funding proposal
(define-public (create-proposal (reward-amount uint) (beneficiary principal))
  (let ((proposal-id (+ (var-get proposal-counter) u1)))
    (asserts! (is-dao-member tx-sender) err-not-member)
    (map-set dao-proposals proposal-id {
      proposer: tx-sender,
      reward-amount: reward-amount,
      beneficiary: beneficiary,
      support-votes: u0,
      oppose-votes: u0,
      deadline-block: (+ stacks-block-height u144), ;; ~24 hours voting period
      executed: false
    })
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Cast a vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (support bool))
  (let ((proposal (unwrap! (map-get? dao-proposals proposal-id) err-proposal-not-found)))
    (asserts! (is-dao-member tx-sender) err-not-member)
    (asserts! (< stacks-block-height (get deadline-block proposal)) err-voting-period-ended)
    (asserts! (is-none (map-get? member-votes { proposal-id: proposal-id, member: tx-sender })) err-already-voted)
    
    (map-set member-votes { proposal-id: proposal-id, member: tx-sender } true)
    
    (if support
      (map-set dao-proposals proposal-id (merge proposal { support-votes: (+ (get support-votes proposal) u1) }))
      (map-set dao-proposals proposal-id (merge proposal { oppose-votes: (+ (get oppose-votes proposal) u1) }))
    )
    (ok true)
  )
)

;; Execute a successful proposal
(define-public (execute-proposal (proposal-id uint))
  (let ((proposal (unwrap! (map-get? dao-proposals proposal-id) err-proposal-not-found)))
    (asserts! (>= stacks-block-height (get deadline-block proposal)) err-voting-not-finished)
    (asserts! (not (get executed proposal)) err-already-executed)
    (asserts! (> (get support-votes proposal) (get oppose-votes proposal)) err-proposal-failed)
    (asserts! (>= (ft-get-balance playtrex-token (as-contract tx-sender)) (get reward-amount proposal)) err-insufficient-treasury)
    
    (try! (as-contract (ft-transfer? playtrex-token (get reward-amount proposal) tx-sender (get beneficiary proposal))))
    (map-set dao-proposals proposal-id (merge proposal { executed: true }))
    (ok true)
  )
)

;; Read-only functions

;; Check if an address is a DAO member
(define-read-only (is-dao-member (member principal))
  (default-to false (map-get? dao-members member))
)

;; Get the current DAO treasury balance
(define-read-only (get-treasury-balance)
  (ft-get-balance playtrex-token (as-contract tx-sender))
)

;; Get proposal details by ID
(define-read-only (get-proposal-details (proposal-id uint))
  (map-get? dao-proposals proposal-id)
)

;; Get the current proposal counter
(define-read-only (get-proposal-count)
  (var-get proposal-counter)
)