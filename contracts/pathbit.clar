;; Pathbit - Career Pathway Tokens Smart Contract
;; A comprehensive system for tracking youth skill development through tokenized achievements
;; Built on Stacks blockchain with Clarity

;; === TOKEN DEFINITIONS ===
(define-fungible-token pathbit-token)

;; === CONSTANTS ===
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-SKILL (err u102))
(define-constant ERR-INVALID-LEVEL (err u103))
(define-constant ERR-PATHWAY-NOT-FOUND (err u104))
(define-constant ERR-SKILL-ALREADY-EXISTS (err u105))
(define-constant ERR-INSUFFICIENT-PRIVILEGES (err u106))
(define-constant ERR-INVALID-PATHWAY (err u107))
(define-constant ERR-PREREQUISITE-NOT-MET (err u108))
(define-constant ERR-ALREADY-ENROLLED (err u109))

;; Skill competency levels
(define-constant SKILL-LEVEL-BEGINNER u1)
(define-constant SKILL-LEVEL-INTERMEDIATE u2)
(define-constant SKILL-LEVEL-ADVANCED u3)
(define-constant SKILL-LEVEL-EXPERT u4)

;; Token rewards for different achievements
(define-constant TOKENS-PER-SKILL-LEVEL u10)
(define-constant TOKENS-PER-PATHWAY-COMPLETION u100)
(define-constant TOKENS-MENTOR-VALIDATION u5)

;; === DATA VARIABLES ===
(define-data-var next-skill-id uint u1)
(define-data-var next-pathway-id uint u1)
(define-data-var next-achievement-id uint u1)
(define-data-var total-users uint u0)
(define-data-var total-skills-registered uint u0)
(define-data-var total-pathways-created uint u0)

;; === DATA MAPS ===

;; User profile management
(define-map user-profiles principal {
  total-tokens: uint,
  skills-count: uint,
  pathways-enrolled: uint,
  achievements-earned: uint,
  created-at: uint,
  last-updated: uint
})

;; Skill definitions and metadata
(define-map skills uint {
  name: (string-ascii 50),
  category: (string-ascii 30),
  description: (string-ascii 200),
  max-level: uint,
  token-reward-per-level: uint,
  created-by: principal,
  is-active: bool
})

;; User skill achievements
(define-map user-skills {user: principal, skill-id: uint} {
  current-level: uint,
  validated-by: principal,
  achieved-at: uint,
  tokens-earned: uint
})

;; Career pathway definitions
(define-map pathways uint {
  name: (string-ascii 50),
  description: (string-ascii 200),
  required-skills: (list 10 uint),
  min-skill-levels: (list 10 uint),
  total-levels: uint,
  completion-reward: uint,
  created-by: principal,
  is-active: bool
})

;; User pathway enrollment and progress
(define-map user-pathways {user: principal, pathway-id: uint} {
  current-level: uint,
  enrolled-at: uint,
  completed-skills: (list 10 uint),
  is-completed: bool,
  completion-date: (optional uint)
})

;; Mentor authorization system
(define-map mentors principal {
  authorized-by: principal,
  skills-can-validate: (list 20 uint),
  total-validations: uint,
  authorized-at: uint,
  is-active: bool
})

;; Achievement tracking system
(define-map achievements uint {
  user: principal,
  achievement-type: (string-ascii 20),
  skill-id: (optional uint),
  pathway-id: (optional uint),
  tokens-awarded: uint,
  validated-by: principal,
  timestamp: uint
})

;; === PUBLIC FUNCTIONS ===

;; Initialize user profile
(define-public (initialize-profile)
  (let ((profile (map-get? user-profiles tx-sender)))
    (if (is-some profile)
      (ok false) ;; Profile already exists
      (begin
        (map-set user-profiles tx-sender {
          total-tokens: u0,
          skills-count: u0,
          pathways-enrolled: u0,
          achievements-earned: u0,
          created-at: u0,
          last-updated: u0
        })
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
      )
    )
  )
)

;; Register a new skill (admin function)
(define-public (register-skill (name (string-ascii 50)) (category (string-ascii 30)) (description (string-ascii 200)) (max-level uint) (token-reward uint))
  (let ((skill-id (var-get next-skill-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (and (> max-level u0) (<= max-level u4)) ERR-INVALID-LEVEL)
    
    (map-set skills skill-id {
      name: name,
      category: category,
      description: description,
      max-level: max-level,
      token-reward-per-level: token-reward,
      created-by: tx-sender,
      is-active: true
    })
    
    (var-set next-skill-id (+ skill-id u1))
    (var-set total-skills-registered (+ (var-get total-skills-registered) u1))
    (ok skill-id)
  )
)

;; Record skill achievement with mentor validation
(define-public (record-skill-achievement (user principal) (skill-id uint) (level uint))
  (let (
    (skill (unwrap! (map-get? skills skill-id) ERR-NOT-FOUND))
    (mentor (unwrap! (map-get? mentors tx-sender) ERR-UNAUTHORIZED))
    (existing-skill (map-get? user-skills {user: user, skill-id: skill-id}))
    (achievement-id (var-get next-achievement-id))
  )
    ;; Validate mentor can validate this skill
    (asserts! (get is-active mentor) ERR-UNAUTHORIZED)
    (asserts! (get is-active skill) ERR-INVALID-SKILL)
    (asserts! (and (> level u0) (<= level (get max-level skill))) ERR-INVALID-LEVEL)
    
    ;; Check if this is an upgrade or new skill
    (let (
      (tokens-to-award (* level (get token-reward-per-level skill)))
      (previous-level (match existing-skill some-skill (get current-level some-skill) u0))
    )
      ;; Only allow level increases
      (asserts! (> level previous-level) ERR-INVALID-LEVEL)
      
      ;; Record the skill achievement
      (map-set user-skills {user: user, skill-id: skill-id} {
        current-level: level,
        validated-by: tx-sender,
        achieved-at: u0,
        tokens-earned: tokens-to-award
      })
      
      ;; Create achievement record
      (map-set achievements achievement-id {
        user: user,
        achievement-type: "skill-level",
        skill-id: (some skill-id),
        pathway-id: none,
        tokens-awarded: tokens-to-award,
        validated-by: tx-sender,
        timestamp: u0
      })
      
      ;; Mint tokens to user
      (try! (ft-mint? pathbit-token tokens-to-award user))
      
      ;; Update user profile
      (let ((current-profile (unwrap! (map-get? user-profiles user) ERR-NOT-FOUND)))
        (map-set user-profiles user {
          total-tokens: (+ (get total-tokens current-profile) tokens-to-award),
          skills-count: (if (is-none existing-skill) (+ (get skills-count current-profile) u1) (get skills-count current-profile)),
          pathways-enrolled: (get pathways-enrolled current-profile),
          achievements-earned: (+ (get achievements-earned current-profile) u1),
          created-at: (get created-at current-profile),
          last-updated: u0
        })
      )
      
      ;; Update mentor stats
      (map-set mentors tx-sender (merge mentor {total-validations: (+ (get total-validations mentor) u1)}))
      
      (var-set next-achievement-id (+ achievement-id u1))
      (ok {achievement-id: achievement-id, tokens-awarded: tokens-to-award})
    )
  )
)

;; Create new career pathway (admin function)
(define-public (create-pathway (name (string-ascii 50)) (description (string-ascii 200)) (required-skills (list 10 uint)) (min-levels (list 10 uint)) (completion-reward uint))
  (let ((pathway-id (var-get next-pathway-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (is-eq (len required-skills) (len min-levels)) ERR-INVALID-PATHWAY)
    
    ;; Validate all required skills exist
    (asserts! (is-valid-skill-list required-skills) ERR-INVALID-SKILL)
    
    (map-set pathways pathway-id {
      name: name,
      description: description,
      required-skills: required-skills,
      min-skill-levels: min-levels,
      total-levels: (len required-skills),
      completion-reward: completion-reward,
      created-by: tx-sender,
      is-active: true
    })
    
    (var-set next-pathway-id (+ pathway-id u1))
    (var-set total-pathways-created (+ (var-get total-pathways-created) u1))
    (ok pathway-id)
  )
)

;; Enroll user in career pathway
(define-public (enroll-in-pathway (pathway-id uint))
  (let (
    (pathway (unwrap! (map-get? pathways pathway-id) ERR-PATHWAY-NOT-FOUND))
    (existing-enrollment (map-get? user-pathways {user: tx-sender, pathway-id: pathway-id}))
    (user-profile (unwrap! (map-get? user-profiles tx-sender) ERR-NOT-FOUND))
  )
    (asserts! (get is-active pathway) ERR-INVALID-PATHWAY)
    (asserts! (is-none existing-enrollment) ERR-ALREADY-ENROLLED)
    
    ;; Initialize pathway enrollment
    (map-set user-pathways {user: tx-sender, pathway-id: pathway-id} {
      current-level: u0,
      enrolled-at: u0,
      completed-skills: (list),
      is-completed: false,
      completion-date: none
    })
    
    ;; Update user profile
    (map-set user-profiles tx-sender (merge user-profile {
      pathways-enrolled: (+ (get pathways-enrolled user-profile) u1),
      last-updated: u0
    }))
    
    (ok true)
  )
)

;; Authorize mentor to validate skills
(define-public (authorize-mentor (mentor principal) (authorized-skills (list 20 uint)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (is-valid-skill-list authorized-skills) ERR-INVALID-SKILL)
    
    (map-set mentors mentor {
      authorized-by: tx-sender,
      skills-can-validate: authorized-skills,
      total-validations: u0,
      authorized-at: u0,
      is-active: true
    })
    
    (ok true)
  )
)

;; === READ-ONLY FUNCTIONS ===

;; Get user profile information
(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles user)
)

;; Get user's token balance
(define-read-only (get-token-balance (user principal))
  (ft-get-balance pathbit-token user)
)

;; Get skill information
(define-read-only (get-skill-info (skill-id uint))
  (map-get? skills skill-id)
)

;; Get user's skill level
(define-read-only (get-user-skill (user principal) (skill-id uint))
  (map-get? user-skills {user: user, skill-id: skill-id})
)

;; Get pathway information
(define-read-only (get-pathway-info (pathway-id uint))
  (map-get? pathways pathway-id)
)

;; Get user's pathway progress
(define-read-only (get-pathway-progress (user principal) (pathway-id uint))
  (map-get? user-pathways {user: user, pathway-id: pathway-id})
)

;; Check if user meets pathway requirements
(define-read-only (check-pathway-requirements (user principal) (pathway-id uint))
  (let (
    (pathway (unwrap! (map-get? pathways pathway-id) ERR-PATHWAY-NOT-FOUND))
    (required-skills (get required-skills pathway))
    (min-levels (get min-skill-levels pathway))
  )
    (ok (check-skills-requirements user required-skills min-levels))
  )
)

;; Get mentor information
(define-read-only (get-mentor-info (mentor principal))
  (map-get? mentors mentor)
)

;; Get achievement details
(define-read-only (get-achievement (achievement-id uint))
  (map-get? achievements achievement-id)
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  {
    total-users: (var-get total-users),
    total-skills: (var-get total-skills-registered),
    total-pathways: (var-get total-pathways-created),
    total-achievements: (var-get next-achievement-id)
  }
)

;; === PRIVATE FUNCTIONS ===

;; Validate that all skills in list exist
(define-private (is-valid-skill-list (skill-list (list 20 uint)))
  (let ((validation-results (map check-skill-exists skill-list)))
    (is-eq (len (filter is-true validation-results)) (len validation-results))
  )
)

;; Check if skill exists
(define-private (check-skill-exists (skill-id uint))
  (is-some (map-get? skills skill-id))
)

;; Filter helper for boolean values
(define-private (is-true (value bool))
  value
)

;; Check if user meets skill requirements for pathway
(define-private (check-skills-requirements (user principal) (required-skills (list 10 uint)) (min-levels (list 10 uint)))
  (let (
    (skill-checks (map check-user-skill-level (zip required-skills min-levels) (list user user user user user user user user user user)))
  )
    (is-eq (len (filter is-true skill-checks)) (len required-skills))
  )
)

;; Check if user has required skill level
(define-private (check-user-skill-level (skill-requirement {skill: uint, level: uint}) (user principal))
  (let (
    (user-skill (map-get? user-skills {user: user, skill-id: (get skill skill-requirement)}))
  )
    (match user-skill
      some-skill (>= (get current-level some-skill) (get level skill-requirement))
      false
    )
  )
)

;; Helper function to zip two lists into tuples
(define-private (zip (list1 (list 10 uint)) (list2 (list 10 uint)))
  (let (
    (len1 (len list1))
    (len2 (len list2))
  )
    (if (is-eq len1 len2)
      (map create-tuple list1 list2)
      (list)
    )
  )
)

;; Create tuple from two values
(define-private (create-tuple (skill uint) (level uint))
  {skill: skill, level: level}
)

