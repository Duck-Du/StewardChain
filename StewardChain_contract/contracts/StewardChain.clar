;; title: StewardChain
;; version: 1.0.0
;; summary: Planetary stewardship voting contract for ecological practice adoption
;; description: A decentralized governance system for voting on regenerative initiatives,
;;              tracking ecological practice adoption, community benchmarking, and
;;              distributing reward tokens to active stewards.

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for rewards
(define-fungible-token steward-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-voted (err u102))
(define-constant err-proposal-expired (err u103))
(define-constant err-proposal-not-ended (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-already-exists (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-unauthorized (err u108))

;; Voting thresholds
(define-constant proposal-duration u1440) ;; ~10 days in blocks (assuming 10 min blocks)
(define-constant quorum-threshold u100) ;; Minimum 100 votes needed
(define-constant approval-threshold u60) ;; 60% approval needed

;; Reward amounts
(define-constant vote-reward u10)
(define-constant proposal-reward u50)
(define-constant practice-adoption-reward u100)

;; data vars
;;
(define-data-var proposal-count uint u0)
(define-data-var practice-count uint u0)
(define-data-var total-tokens-minted uint u0)

;; data maps
;;

;; Ecological practice registry
(define-map practices
    uint
    {
        name: (string-ascii 50),
        description: (string-utf8 500),
        creator: principal,
        impact-score: uint,
        adoption-count: uint,
        created-at: uint
    }
)

;; Stewardship proposals
(define-map proposals
    uint
    {
        title: (string-ascii 100),
        description: (string-utf8 1000),
        proposer: principal,
        practice-id: (optional uint),
        votes-for: uint,
        votes-against: uint,
        start-block: uint,
        end-block: uint,
        executed: bool,
        approved: bool
    }
)

;; Track who voted on which proposal
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool, block-height: uint }
)

;; Track practice adoption by stewards
(define-map practice-adoptions
    { practice-id: uint, adopter: principal }
    { adopted-at: uint, verified: bool }
)

;; Steward profiles and reputation
(define-map stewards
    principal
    {
        practices-adopted: uint,
        proposals-created: uint,
        votes-cast: uint,
        reputation-score: uint,
        joined-at: uint
    }
)

;; Community benchmarking data
(define-map community-metrics
    principal
    {
        total-impact: uint,
        verified-practices: uint,
        community-rank: uint
    }
)

;; public functions
;;

;; Initialize steward profile
(define-public (register-steward)
    (let
        (
            (caller tx-sender)
            (current-height stacks-block-height)
        )
        (asserts! (is-none (map-get? stewards caller)) err-already-exists)
        (map-set stewards caller {
            practices-adopted: u0,
            proposals-created: u0,
            votes-cast: u0,
            reputation-score: u0,
            joined-at: current-height
        })
        (ok true)
    )
)

;; Create a new ecological practice
(define-public (create-practice (name (string-ascii 50)) (description (string-utf8 500)) (impact-score uint))
    (let
        (
            (practice-id (+ (var-get practice-count) u1))
            (caller tx-sender)
            (current-height stacks-block-height)
        )
        (asserts! (> impact-score u0) err-invalid-amount)
        (map-set practices practice-id {
            name: name,
            description: description,
            creator: caller,
            impact-score: impact-score,
            adoption-count: u0,
            created-at: current-height
        })
        (var-set practice-count practice-id)

        ;; Update steward stats
        (match (map-get? stewards caller)
            steward (begin
                (map-set stewards caller
                    (merge steward { reputation-score: (+ (get reputation-score steward) u10) }))
                true)
            (try! (register-steward))
        )

        (ok practice-id)
    )
)

;; Adopt an ecological practice
(define-public (adopt-practice (practice-id uint))
    (let
        (
            (caller tx-sender)
            (practice (unwrap! (map-get? practices practice-id) err-not-found))
            (current-height stacks-block-height)
        )
        (asserts! (is-none (map-get? practice-adoptions { practice-id: practice-id, adopter: caller }))
            err-already-exists)

        ;; Record adoption
        (map-set practice-adoptions
            { practice-id: practice-id, adopter: caller }
            { adopted-at: current-height, verified: false }
        )

        ;; Update practice adoption count
        (map-set practices practice-id
            (merge practice { adoption-count: (+ (get adoption-count practice) u1) })
        )

        ;; Update steward profile
        (match (map-get? stewards caller)
            steward (begin
                (map-set stewards caller
                    (merge steward {
                        practices-adopted: (+ (get practices-adopted steward) u1),
                        reputation-score: (+ (get reputation-score steward) u5)
                    }))
                true)
            (try! (register-steward))
        )

        ;; Mint reward tokens
        (try! (ft-mint? steward-token practice-adoption-reward caller))
        (var-set total-tokens-minted (+ (var-get total-tokens-minted) practice-adoption-reward))

        (ok true)
    )
)

;; Create a proposal for regenerative initiatives
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 1000))
    (practice-id (optional uint)))
    (let
        (
            (proposal-id (+ (var-get proposal-count) u1))
            (caller tx-sender)
            (current-height stacks-block-height)
        )
        ;; Validate practice-id if provided
        (match practice-id
            pid (asserts! (is-some (map-get? practices pid)) err-not-found)
            true
        )

        (map-set proposals proposal-id {
            title: title,
            description: description,
            proposer: caller,
            practice-id: practice-id,
            votes-for: u0,
            votes-against: u0,
            start-block: current-height,
            end-block: (+ current-height proposal-duration),
            executed: false,
            approved: false
        })

        (var-set proposal-count proposal-id)

        ;; Update steward stats
        (match (map-get? stewards caller)
            steward (begin
                (map-set stewards caller
                    (merge steward {
                        proposals-created: (+ (get proposals-created steward) u1),
                        reputation-score: (+ (get reputation-score steward) u20)
                    }))
                true)
            (try! (register-steward))
        )

        ;; Mint reward tokens for creating proposal
        (try! (ft-mint? steward-token proposal-reward caller))
        (var-set total-tokens-minted (+ (var-get total-tokens-minted) proposal-reward))

        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (caller tx-sender)
            (current-height stacks-block-height)
        )
        ;; Check proposal is still active
        (asserts! (<= current-height (get end-block proposal)) err-proposal-expired)

        ;; Check hasn't already voted
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: caller }))
            err-already-voted)

        ;; Record vote
        (map-set votes
            { proposal-id: proposal-id, voter: caller }
            { vote: vote-for, block-height: current-height }
        )

        ;; Update proposal vote counts
        (map-set proposals proposal-id
            (merge proposal {
                votes-for: (if vote-for
                    (+ (get votes-for proposal) u1)
                    (get votes-for proposal)),
                votes-against: (if vote-for
                    (get votes-against proposal)
                    (+ (get votes-against proposal) u1))
            })
        )

        ;; Update steward stats
        (match (map-get? stewards caller)
            steward (begin
                (map-set stewards caller
                    (merge steward {
                        votes-cast: (+ (get votes-cast steward) u1),
                        reputation-score: (+ (get reputation-score steward) u1)
                    }))
                true)
            (try! (register-steward))
        )

        ;; Mint reward tokens for voting
        (try! (ft-mint? steward-token vote-reward caller))
        (var-set total-tokens-minted (+ (var-get total-tokens-minted) vote-reward))

        (ok true)
    )
)

;; Execute/finalize a proposal after voting period
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-not-found))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (approval-rate (if (> total-votes u0)
                (/ (* (get votes-for proposal) u100) total-votes)
                u0))
            (current-height stacks-block-height)
        )
        ;; Check proposal has ended
        (asserts! (> current-height (get end-block proposal)) err-proposal-not-ended)

        ;; Check not already executed
        (asserts! (not (get executed proposal)) err-already-exists)

        ;; Check quorum met
        (let ((approved (and
                (>= total-votes quorum-threshold)
                (>= approval-rate approval-threshold))))

            (map-set proposals proposal-id
                (merge proposal { executed: true, approved: approved })
            )

            ;; If approved and linked to practice, verify it
            (match (get practice-id proposal)
                pid (if approved
                        (ok true)
                        (ok false))
                (ok approved)
            )
        )
    )
)

;; Verify practice adoption (can be called by contract owner or community validators)
(define-public (verify-practice-adoption (practice-id uint) (adopter principal))
    (let
        (
            (adoption (unwrap! (map-get? practice-adoptions
                { practice-id: practice-id, adopter: adopter }) err-not-found))
            (practice (unwrap! (map-get? practices practice-id) err-not-found))
        )
        (asserts! (or (is-eq tx-sender contract-owner)
                     (is-eq tx-sender (get creator practice))) err-unauthorized)

        (map-set practice-adoptions
            { practice-id: practice-id, adopter: adopter }
            (merge adoption { verified: true })
        )

        ;; Update community metrics
        (match (map-get? community-metrics adopter)
            metrics (map-set community-metrics adopter
                (merge metrics {
                    total-impact: (+ (get total-impact metrics) (get impact-score practice)),
                    verified-practices: (+ (get verified-practices metrics) u1)
                }))
            (map-set community-metrics adopter {
                total-impact: (get impact-score practice),
                verified-practices: u1,
                community-rank: u0
            })
        )

        ;; Additional reward for verified adoption
        (try! (ft-mint? steward-token practice-adoption-reward adopter))
        (var-set total-tokens-minted (+ (var-get total-tokens-minted) practice-adoption-reward))

        (ok true)
    )
)

;; Transfer reward tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-unauthorized)
        (ft-transfer? steward-token amount sender recipient)
    )
)

;; read only functions
;;

;; Get practice details
(define-read-only (get-practice (practice-id uint))
    (map-get? practices practice-id)
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get steward profile
(define-read-only (get-steward (steward principal))
    (map-get? stewards steward)
)

;; Check if user voted on proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get practice adoption status
(define-read-only (get-practice-adoption (practice-id uint) (adopter principal))
    (map-get? practice-adoptions { practice-id: practice-id, adopter: adopter })
)

;; Get community metrics
(define-read-only (get-community-metrics (steward principal))
    (map-get? community-metrics steward)
)

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance steward-token account))
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (var-get total-tokens-minted))
)

;; Get proposal count
(define-read-only (get-proposal-count)
    (ok (var-get proposal-count))
)

;; Get practice count
(define-read-only (get-practice-count)
    (ok (var-get practice-count))
)

;; Check if proposal is active
(define-read-only (is-proposal-active (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (ok (and
            (<= stacks-block-height (get end-block proposal))
            (not (get executed proposal))))
        err-not-found
    )
)

;; Get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (let
            (
                (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
                (approval-rate (if (> total-votes u0)
                    (/ (* (get votes-for proposal) u100) total-votes)
                    u0))
            )
            (ok {
                total-votes: total-votes,
                votes-for: (get votes-for proposal),
                votes-against: (get votes-against proposal),
                approval-rate: approval-rate,
                executed: (get executed proposal),
                approved: (get approved proposal)
            }))
        err-not-found
    )
)

;; private functions
;;
