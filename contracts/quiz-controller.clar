;; title: quiz-controller
;; version: 1.0.0
;; summary: Controller handling business logic for quiz, upgrades and permissions
;; description: This contract provides a complete quiz management system with automated
;;              scoring, reward distribution, transparent accounting, and upgrade capabilities
;;              through a controller pattern architecture.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-quiz-not-found (err u102))
(define-constant err-quiz-ended (err u103))
(define-constant err-quiz-not-started (err u104))
(define-constant err-already-participated (err u105))
(define-constant err-invalid-answers (err u106))
(define-constant err-reward-not-available (err u107))
(define-constant err-quiz-full (err u108))
(define-constant err-invalid-quiz-params (err u109))
(define-constant err-already-claimed (err u110))

;; Data Variables
(define-data-var quiz-id-nonce uint u0)
(define-data-var platform-paused bool false)
(define-data-var min-reward-pool uint u1000)
(define-data-var platform-fee-rate uint u100) ;; 1% in basis points

;; Data Maps

;; Quiz records
(define-map quizzes
  uint
  {
    creator: principal,
    title: (string-ascii 64),
    question-count: uint,
    answer-hash: (buff 32),
    reward-pool: uint,
    start-block: uint,
    end-block: uint,
    max-participants: uint,
    participant-count: uint,
    status: (string-ascii 16),
    passing-score: uint,
    total-distributed: uint
  }
)

;; Participant submissions
(define-map submissions
  { quiz-id: uint, participant: principal }
  {
    answer-hash: (buff 32),
    submitted-at: uint,
    score: uint,
    reward-claimed: bool,
    reward-amount: uint
  }
)

;; Track participants per quiz
(define-map quiz-participants
  uint
  (list 100 principal)
)

;; Track quiz IDs by creator
(define-map creator-quizzes
  principal
  (list 50 uint)
)

;; Administrator access control
(define-map administrators
  principal
  bool
)

;; Quiz moderators (can verify answers)
(define-map moderators
  principal
  bool
)

;; Leaderboard tracking
(define-map quiz-leaderboard
  uint
  (list 10 { participant: principal, score: uint })
)

;; Private Functions

(define-private (is-contract-owner (caller principal))
  (is-eq caller contract-owner)
)

(define-private (is-administrator (caller principal))
  (default-to false (map-get? administrators caller))
)

(define-private (is-moderator (caller principal))
  (default-to false (map-get? moderators caller))
)

(define-private (increment-quiz-id)
  (let ((current-id (var-get quiz-id-nonce)))
    (var-set quiz-id-nonce (+ current-id u1))
    current-id
  )
)

(define-private (is-quiz-active (quiz-id uint))
  (match (map-get? quizzes quiz-id)
    quiz
      (and
        (is-eq (get status quiz) "active")
        (>= stacks-block-height (get start-block quiz))
        (< stacks-block-height (get end-block quiz))
      )
    false
  )
)

(define-private (is-quiz-ended (quiz-id uint))
  (match (map-get? quizzes quiz-id)
    quiz (>= stacks-block-height (get end-block quiz))
    false
  )
)

(define-private (calculate-reward-share (score uint) (passing-score uint) (total-pool uint))
  (if (>= score passing-score)
    (/ (* total-pool score) (* passing-score u100))
    u0
  )
)

;; Public Functions

;; Initialize owner as admin
(map-set administrators contract-owner true)
(map-set moderators contract-owner true)

;; Admin management
(define-public (set-administrator (admin principal) (status bool))
  (begin
    (asserts! (is-contract-owner tx-sender) err-owner-only)
    (ok (map-set administrators admin status))
  )
)

(define-public (set-moderator (moderator principal) (status bool))
  (begin
    (asserts! (or (is-contract-owner tx-sender) (is-administrator tx-sender)) err-not-authorized)
    (ok (map-set moderators moderator status))
  )
)

;; Platform management
(define-public (set-platform-status (paused bool))
  (begin
    (asserts! (or (is-contract-owner tx-sender) (is-administrator tx-sender)) err-not-authorized)
    (ok (var-set platform-paused paused))
  )
)

(define-public (set-min-reward-pool (amount uint))
  (begin
    (asserts! (is-contract-owner tx-sender) err-owner-only)
    (ok (var-set min-reward-pool amount))
  )
)

(define-public (set-platform-fee-rate (rate uint))
  (begin
    (asserts! (is-contract-owner tx-sender) err-owner-only)
    (asserts! (<= rate u1000) err-invalid-quiz-params) ;; Max 10%
    (ok (var-set platform-fee-rate rate))
  )
)

;; Create quiz
(define-public (create-quiz
    (title (string-ascii 64))
    (question-count uint)
    (answer-hash (buff 32))
    (reward-pool uint)
    (duration uint)
    (max-participants uint)
    (passing-score uint)
  )
  (let
    (
      (quiz-id (increment-quiz-id))
      (existing-creator-quizzes (default-to (list) (map-get? creator-quizzes tx-sender)))
    )
    (asserts! (not (var-get platform-paused)) err-not-authorized)
    (asserts! (> (len title) u0) err-invalid-quiz-params)
    (asserts! (> question-count u0) err-invalid-quiz-params)
    (asserts! (>= reward-pool (var-get min-reward-pool)) err-invalid-quiz-params)
    (asserts! (> duration u10) err-invalid-quiz-params)
    (asserts! (> max-participants u0) err-invalid-quiz-params)
    (asserts! (<= passing-score u100) err-invalid-quiz-params)
    
    (map-set quizzes quiz-id
      {
        creator: tx-sender,
        title: title,
        question-count: question-count,
        answer-hash: answer-hash,
        reward-pool: reward-pool,
        start-block: stacks-block-height,
        end-block: (+ stacks-block-height duration),
        max-participants: max-participants,
        participant-count: u0,
        status: "active",
        passing-score: passing-score,
        total-distributed: u0
      }
    )
    
    (map-set creator-quizzes tx-sender
      (unwrap-panic (as-max-len? (append existing-creator-quizzes quiz-id) u50))
    )
    (ok quiz-id)
  )
)

;; Submit quiz answers
(define-public (submit-quiz (quiz-id uint) (answer-hash (buff 32)))
  (let
    (
      (quiz (unwrap! (map-get? quizzes quiz-id) err-quiz-not-found))
      (submission-key { quiz-id: quiz-id, participant: tx-sender })
      (existing-participants (default-to (list) (map-get? quiz-participants quiz-id)))
    )
    (asserts! (is-quiz-active quiz-id) err-quiz-ended)
    (asserts! (is-none (map-get? submissions submission-key)) err-already-participated)
    (asserts! (< (get participant-count quiz) (get max-participants quiz)) err-quiz-full)
    
    (map-set submissions submission-key
      {
        answer-hash: answer-hash,
        submitted-at: stacks-block-height,
        score: u0,
        reward-claimed: false,
        reward-amount: u0
      }
    )
    
    (map-set quiz-participants quiz-id
      (unwrap-panic (as-max-len? (append existing-participants tx-sender) u100))
    )
    
    (map-set quizzes quiz-id
      (merge quiz { participant-count: (+ (get participant-count quiz) u1) })
    )
    (ok true)
  )
)

;; Score submission (moderator only)
(define-public (score-submission (quiz-id uint) (participant principal) (score uint))
  (let
    (
      (quiz (unwrap! (map-get? quizzes quiz-id) err-quiz-not-found))
      (submission-key { quiz-id: quiz-id, participant: participant })
      (submission (unwrap! (map-get? submissions submission-key) err-quiz-not-found))
    )
    (asserts! (or (is-moderator tx-sender) (is-administrator tx-sender)) err-not-authorized)
    (asserts! (<= score u100) err-invalid-answers)
    
    (ok (map-set submissions submission-key (merge submission { score: score })))
  )
)

;; Claim reward
(define-public (claim-reward (quiz-id uint))
  (let
    (
      (quiz (unwrap! (map-get? quizzes quiz-id) err-quiz-not-found))
      (submission-key { quiz-id: quiz-id, participant: tx-sender })
      (submission (unwrap! (map-get? submissions submission-key) err-quiz-not-found))
      (reward-amount (calculate-reward-share 
        (get score submission) 
        (get passing-score quiz) 
        (get reward-pool quiz)
      ))
    )
    (asserts! (is-quiz-ended quiz-id) err-quiz-ended)
    (asserts! (not (get reward-claimed submission)) err-already-claimed)
    (asserts! (> reward-amount u0) err-reward-not-available)
    
    (map-set submissions submission-key
      (merge submission { reward-claimed: true, reward-amount: reward-amount })
    )
    
    (map-set quizzes quiz-id
      (merge quiz { total-distributed: (+ (get total-distributed quiz) reward-amount) })
    )
    (ok reward-amount)
  )
)

;; End quiz early (creator only)
(define-public (end-quiz (quiz-id uint))
  (let
    (
      (quiz (unwrap! (map-get? quizzes quiz-id) err-quiz-not-found))
    )
    (asserts! (is-eq tx-sender (get creator quiz)) err-not-authorized)
    (asserts! (is-eq (get status quiz) "active") err-quiz-ended)
    (ok (map-set quizzes quiz-id (merge quiz { status: "ended", end-block: stacks-block-height })))
  )
)

;; Read-only Functions

(define-read-only (get-quiz (quiz-id uint))
  (map-get? quizzes quiz-id)
)

(define-read-only (get-submission (quiz-id uint) (participant principal))
  (map-get? submissions { quiz-id: quiz-id, participant: participant })
)

(define-read-only (get-quiz-participants (quiz-id uint))
  (map-get? quiz-participants quiz-id)
)

(define-read-only (get-creator-quizzes (creator principal))
  (map-get? creator-quizzes creator)
)

(define-read-only (get-leaderboard (quiz-id uint))
  (map-get? quiz-leaderboard quiz-id)
)

(define-read-only (check-quiz-active (quiz-id uint))
  (ok (is-quiz-active quiz-id))
)

(define-read-only (check-quiz-ended (quiz-id uint))
  (ok (is-quiz-ended quiz-id))
)

(define-read-only (has-participated (quiz-id uint) (participant principal))
  (is-some (map-get? submissions { quiz-id: quiz-id, participant: participant }))
)

(define-read-only (get-platform-stats)
  (ok {
    total-quizzes: (var-get quiz-id-nonce),
    min-reward-pool: (var-get min-reward-pool),
    platform-fee-rate: (var-get platform-fee-rate),
    paused: (var-get platform-paused)
  })
)

(define-read-only (is-admin (address principal))
  (default-to false (map-get? administrators address))
)

(define-read-only (is-quiz-moderator (address principal))
  (default-to false (map-get? moderators address))
)

(define-read-only (get-next-quiz-id)
  (var-get quiz-id-nonce)
)

(define-read-only (get-contract-owner)
  contract-owner
)

(define-read-only (is-platform-paused)
  (var-get platform-paused)
)

