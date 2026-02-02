;; SkillProof - Blockchain Apprenticeship Program
;; A decentralized proof-of-skill training and verification system

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-program-full (err u105))
(define-constant err-already-enrolled (err u106))
(define-constant err-not-enrolled (err u107))
(define-constant err-milestone-incomplete (err u108))
(define-constant err-already-verified (err u109))
(define-constant err-insufficient-funds (err u110))
(define-constant err-program-inactive (err u111))
(define-constant err-milestone-not-submitted (err u112))

;; Data Variables
(define-data-var next-program-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var next-attestation-id uint u1)
(define-data-var platform-fee-percent uint u5) ;; 5% platform fee
(define-data-var total-mentors uint u0)
(define-data-var total-programs uint u0)
(define-data-var total-apprentices uint u0)
(define-data-var platform-wallet principal contract-owner)

;; Data Maps

;; Mentor registry
(define-map mentors
  principal
  {
    active: bool,
    specialization: (string-ascii 100),
    reputation-score: uint,
    programs-created: uint,
    successful-graduates: uint,
    joined-at: uint
  }
)

;; Apprenticeship programs
(define-map programs
  uint
  {
    mentor: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    duration-blocks: uint,
    max-apprentices: uint,
    current-apprentices: uint,
    reward-amount: uint,
    milestone-count: uint,
    active: bool,
    created-at: uint
  }
)

;; Milestones within programs
(define-map milestones
  { program-id: uint, milestone-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    required-proof: (string-ascii 200),
    reward-amount: uint,
    order: uint
  }
)

;; Apprentice enrollments
(define-map enrollments
  { apprentice: principal, program-id: uint }
  {
    enrolled: bool,
    enrolled-at: uint,
    completed-milestones: uint,
    total-rewards-earned: uint,
    graduation-status: bool,
    last-activity: uint
  }
)

;; Milestone submissions
(define-map milestone-submissions
  { apprentice: principal, program-id: uint, milestone-id: uint }
  {
    submitted: bool,
    proof-url: (string-ascii 200),
    submitted-at: uint,
    verified: bool,
    verified-at: uint,
    verifier: (optional principal),
    feedback: (string-ascii 300)
  }
)

;; Skill attestations (certificates)
(define-map attestations
  uint
  {
    apprentice: principal,
    program-id: uint,
    mentor: principal,
    skill-title: (string-ascii 100),
    issued-at: uint,
    verification-hash: (string-ascii 64)
  }
)

;; Track apprentice's attestations
(define-map apprentice-attestations
  principal
  (list 50 uint)
)

;; Reward balances
(define-map reward-balances
  principal
  uint
)

;; Private Functions

(define-private (increment-program-id)
  (let ((current-id (var-get next-program-id)))
    (var-set next-program-id (+ current-id u1))
    current-id
  )
)

(define-private (increment-milestone-id)
  (let ((current-id (var-get next-milestone-id)))
    (var-set next-milestone-id (+ current-id u1))
    current-id
  )
)

(define-private (increment-attestation-id)
  (let ((current-id (var-get next-attestation-id)))
    (var-set next-attestation-id (+ current-id u1))
    current-id
  )
)

(define-private (is-mentor (user principal))
  (match (map-get? mentors user)
    mentor (get active mentor)
    false
  )
)

(define-private (calculate-platform-fee (amount uint))
  (/ (* amount (var-get platform-fee-percent)) u100)
)

(define-private (add-to-balance (user principal) (amount uint))
  (let ((current-balance (default-to u0 (map-get? reward-balances user))))
    (map-set reward-balances user (+ current-balance amount))
  )
)

;; Public Functions

;; Register as a mentor
(define-public (register-mentor (specialization (string-ascii 100)))
  (let ((caller tx-sender))
    (asserts! (is-none (map-get? mentors caller)) err-already-exists)
    (asserts! (> (len specialization) u0) err-invalid-input)
    (map-set mentors caller {
      active: true,
      specialization: specialization,
      reputation-score: u100,
      programs-created: u0,
      successful-graduates: u0,
      joined-at: stacks-block-height
    })
    (var-set total-mentors (+ (var-get total-mentors) u1))
    (ok true)
  )
)

;; Create an apprenticeship program
(define-public (create-program 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (duration-blocks uint)
  (max-apprentices uint)
  (reward-amount uint)
)
  (let (
    (caller tx-sender)
    (program-id (increment-program-id))
  )
    (asserts! (is-mentor caller) err-unauthorized)
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> duration-blocks u0) err-invalid-input)
    (asserts! (> max-apprentices u0) err-invalid-input)
    
    (map-set programs program-id {
      mentor: caller,
      title: title,
      description: description,
      duration-blocks: duration-blocks,
      max-apprentices: max-apprentices,
      current-apprentices: u0,
      reward-amount: reward-amount,
      milestone-count: u0,
      active: true,
      created-at: stacks-block-height
    })
    
    ;; Update mentor stats
    (match (map-get? mentors caller)
      mentor (map-set mentors caller (merge mentor { programs-created: (+ (get programs-created mentor) u1) }))
      false
    )
    
    (var-set total-programs (+ (var-get total-programs) u1))
    (ok program-id)
  )
)

;; Add a milestone to a program
(define-public (add-milestone
  (program-id uint)
  (title (string-ascii 100))
  (description (string-ascii 300))
  (required-proof (string-ascii 200))
  (reward-amount uint)
)
  (let (
    (caller tx-sender)
    (program (unwrap! (map-get? programs program-id) err-not-found))
    (milestone-id (increment-milestone-id))
    (order (+ (get milestone-count program) u1))
  )
    (asserts! (is-eq caller (get mentor program)) err-unauthorized)
    (asserts! (get active program) err-program-inactive)
    (asserts! (> (len title) u0) err-invalid-input)
    
    (map-set milestones { program-id: program-id, milestone-id: milestone-id } {
      title: title,
      description: description,
      required-proof: required-proof,
      reward-amount: reward-amount,
      order: order
    })
    
    ;; Update program milestone count
    (map-set programs program-id (merge program { milestone-count: order }))
    
    (ok milestone-id)
  )
)

;; Enroll in an apprenticeship program
(define-public (enroll-apprentice (program-id uint))
  (let (
    (caller tx-sender)
    (program (unwrap! (map-get? programs program-id) err-not-found))
    (enrollment-key { apprentice: caller, program-id: program-id })
  )
    (asserts! (get active program) err-program-inactive)
    (asserts! (< (get current-apprentices program) (get max-apprentices program)) err-program-full)
    (asserts! (is-none (map-get? enrollments enrollment-key)) err-already-enrolled)
    
    (map-set enrollments enrollment-key {
      enrolled: true,
      enrolled-at: stacks-block-height,
      completed-milestones: u0,
      total-rewards-earned: u0,
      graduation-status: false,
      last-activity: stacks-block-height
    })
    
    ;; Update program stats
    (map-set programs program-id (merge program { 
      current-apprentices: (+ (get current-apprentices program) u1) 
    }))
    
    (var-set total-apprentices (+ (var-get total-apprentices) u1))
    (ok true)
  )
)

;; Submit proof for milestone completion
(define-public (submit-milestone
  (program-id uint)
  (milestone-id uint)
  (proof-url (string-ascii 200))
)
  (let (
    (caller tx-sender)
    (enrollment-key { apprentice: caller, program-id: program-id })
    (submission-key { apprentice: caller, program-id: program-id, milestone-id: milestone-id })
    (enrollment (unwrap! (map-get? enrollments enrollment-key) err-not-enrolled))
    (milestone (unwrap! (map-get? milestones { program-id: program-id, milestone-id: milestone-id }) err-not-found))
  )
    (asserts! (get enrolled enrollment) err-not-enrolled)
    (asserts! (> (len proof-url) u0) err-invalid-input)
    
    (map-set milestone-submissions submission-key {
      submitted: true,
      proof-url: proof-url,
      submitted-at: stacks-block-height,
      verified: false,
      verified-at: u0,
      verifier: none,
      feedback: ""
    })
    
    ;; Update last activity
    (map-set enrollments enrollment-key (merge enrollment { last-activity: stacks-block-height }))
    
    (ok true)
  )
)

;; Verify milestone submission (mentor only)
(define-public (verify-milestone
  (apprentice principal)
  (program-id uint)
  (milestone-id uint)
  (approved bool)
  (feedback (string-ascii 300))
)
  (let (
    (caller tx-sender)
    (program (unwrap! (map-get? programs program-id) err-not-found))
    (submission-key { apprentice: apprentice, program-id: program-id, milestone-id: milestone-id })
    (submission (unwrap! (map-get? milestone-submissions submission-key) err-milestone-not-submitted))
    (enrollment-key { apprentice: apprentice, program-id: program-id })
    (enrollment (unwrap! (map-get? enrollments enrollment-key) err-not-enrolled))
    (milestone (unwrap! (map-get? milestones { program-id: program-id, milestone-id: milestone-id }) err-not-found))
  )
    (asserts! (is-eq caller (get mentor program)) err-unauthorized)
    (asserts! (get submitted submission) err-milestone-not-submitted)
    (asserts! (not (get verified submission)) err-already-verified)
    
    (map-set milestone-submissions submission-key (merge submission {
      verified: approved,
      verified-at: stacks-block-height,
      verifier: (some caller),
      feedback: feedback
    }))
    
    ;; If approved, update enrollment and add rewards
    (if approved
      (begin
        (map-set enrollments enrollment-key (merge enrollment {
          completed-milestones: (+ (get completed-milestones enrollment) u1),
          total-rewards-earned: (+ (get total-rewards-earned enrollment) (get reward-amount milestone)),
          last-activity: stacks-block-height
        }))
        (add-to-balance apprentice (get reward-amount milestone))
        (ok true)
      )
      (ok false)
    )
  )
)

;; Issue skill attestation (certificate) upon program completion
(define-public (issue-attestation
  (apprentice principal)
  (program-id uint)
  (verification-hash (string-ascii 64))
)
  (let (
    (caller tx-sender)
    (program (unwrap! (map-get? programs program-id) err-not-found))
    (enrollment-key { apprentice: apprentice, program-id: program-id })
    (enrollment (unwrap! (map-get? enrollments enrollment-key) err-not-enrolled))
    (attestation-id (increment-attestation-id))
  )
    (asserts! (is-eq caller (get mentor program)) err-unauthorized)
    (asserts! (is-eq (get completed-milestones enrollment) (get milestone-count program)) err-milestone-incomplete)
    (asserts! (not (get graduation-status enrollment)) err-already-exists)
    
    ;; Create attestation
    (map-set attestations attestation-id {
      apprentice: apprentice,
      program-id: program-id,
      mentor: caller,
      skill-title: (get title program),
      issued-at: stacks-block-height,
      verification-hash: verification-hash
    })
    
    ;; Update apprentice attestations list
    (let ((current-attestations (default-to (list) (map-get? apprentice-attestations apprentice))))
      (map-set apprentice-attestations apprentice (unwrap-panic (as-max-len? (append current-attestations attestation-id) u50)))
    )
    
    ;; Mark as graduated
    (map-set enrollments enrollment-key (merge enrollment { 
      graduation-status: true,
      last-activity: stacks-block-height 
    }))
    
    ;; Update mentor stats and add mentor reward
    (match (map-get? mentors caller)
      mentor (begin
        (map-set mentors caller (merge mentor { 
          successful-graduates: (+ (get successful-graduates mentor) u1),
          reputation-score: (+ (get reputation-score mentor) u10)
        }))
        (add-to-balance caller (get reward-amount program))
      )
      false
    )
    
    (ok attestation-id)
  )
)

;; Claim accumulated rewards
(define-public (claim-rewards)
  (let (
    (caller tx-sender)
    (balance (default-to u0 (map-get? reward-balances caller)))
  )
    (asserts! (> balance u0) err-insufficient-funds)
    
    (let ((platform-fee (calculate-platform-fee balance))
          (user-amount (- balance platform-fee)))
      
      ;; Reset balance
      (map-set reward-balances caller u0)
      
      ;; Add platform fee to platform wallet balance
      (add-to-balance (var-get platform-wallet) platform-fee)
      
      (ok user-amount)
    )
  )
)

;; Deactivate a program (mentor only)
(define-public (deactivate-program (program-id uint))
  (let (
    (caller tx-sender)
    (program (unwrap! (map-get? programs program-id) err-not-found))
  )
    (asserts! (is-eq caller (get mentor program)) err-unauthorized)
    (map-set programs program-id (merge program { active: false }))
    (ok true)
  )
)

;; Update mentor status (admin only)
(define-public (update-mentor-status (mentor principal) (active bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? mentors mentor)
      mentor-data (ok (map-set mentors mentor (merge mentor-data { active: active })))
      err-not-found
    )
  )
)

;; Update platform fee (admin only)
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u20) err-invalid-input) ;; Max 20%
    (var-set platform-fee-percent new-fee)
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-mentor-info (mentor principal))
  (ok (map-get? mentors mentor))
)

(define-read-only (get-program-details (program-id uint))
  (ok (map-get? programs program-id))
)

(define-read-only (get-milestone-info (program-id uint) (milestone-id uint))
  (ok (map-get? milestones { program-id: program-id, milestone-id: milestone-id }))
)

(define-read-only (get-apprentice-progress (apprentice principal) (program-id uint))
  (ok (map-get? enrollments { apprentice: apprentice, program-id: program-id }))
)

(define-read-only (get-milestone-submission (apprentice principal) (program-id uint) (milestone-id uint))
  (ok (map-get? milestone-submissions { apprentice: apprentice, program-id: program-id, milestone-id: milestone-id }))
)

(define-read-only (get-attestation (attestation-id uint))
  (ok (map-get? attestations attestation-id))
)

(define-read-only (get-apprentice-attestations (apprentice principal))
  (ok (map-get? apprentice-attestations apprentice))
)

(define-read-only (get-reward-balance (user principal))
  (ok (default-to u0 (map-get? reward-balances user)))
)

(define-read-only (get-platform-stats)
  (ok {
    total-mentors: (var-get total-mentors),
    total-programs: (var-get total-programs),
    total-apprentices: (var-get total-apprentices),
    platform-fee-percent: (var-get platform-fee-percent)
  })
)

(define-read-only (verify-skill-attestation (attestation-id uint))
  (match (map-get? attestations attestation-id)
    attestation (ok {
      valid: true,
      apprentice: (get apprentice attestation),
      mentor: (get mentor attestation),
      skill: (get skill-title attestation),
      issued-at: (get issued-at attestation)
    })
    (ok { valid: false, apprentice: contract-owner, mentor: contract-owner, skill: "", issued-at: u0 })
  )
)

(define-read-only (is-enrolled (apprentice principal) (program-id uint))
  (match (map-get? enrollments { apprentice: apprentice, program-id: program-id })
    enrollment (ok (get enrolled enrollment))
    (ok false)
  )
)

(define-read-only (has-completed-program (apprentice principal) (program-id uint))
  (match (map-get? enrollments { apprentice: apprentice, program-id: program-id })
    enrollment (ok (get graduation-status enrollment))
    (ok false)
  )
)

;; title: skillproof
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

