;; Skills Registry - Career Skills Management System
;; Manages skill definitions, categories, and validation criteria
;; Supporting the Pathbit ecosystem with standardized competency frameworks

;; === CONSTANTS ===
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u200))
(define-constant ERR-NOT-FOUND (err u201))
(define-constant ERR-SKILL-EXISTS (err u202))
(define-constant ERR-INVALID-CATEGORY (err u203))
(define-constant ERR-INVALID-PARAMETERS (err u204))
(define-constant ERR-CATEGORY-EXISTS (err u205))
(define-constant ERR-TEMPLATE-NOT-FOUND (err u206))
(define-constant ERR-INVALID-TEMPLATE (err u207))

;; Skill competency framework constants
(define-constant MAX-SKILL-NAME-LENGTH u50)
(define-constant MAX-DESCRIPTION-LENGTH u200)
(define-constant MAX-CATEGORY-NAME-LENGTH u30)
(define-constant MAX-COMPETENCY-LEVELS u4)
(define-constant MIN-TOKEN-REWARD u1)
(define-constant MAX-TOKEN-REWARD u50)

;; Predefined skill categories
(define-constant CATEGORY-TECHNICAL "Technical")
(define-constant CATEGORY-COMMUNICATION "Communication")
(define-constant CATEGORY-LEADERSHIP "Leadership")
(define-constant CATEGORY-CREATIVE "Creative")
(define-constant CATEGORY-ANALYTICAL "Analytical")
(define-constant CATEGORY-INTERPERSONAL "Interpersonal")

;; === DATA VARIABLES ===
(define-data-var next-skill-id uint u1)
(define-data-var next-category-id uint u1)
(define-data-var next-template-id uint u1)
(define-data-var total-skills-registered uint u0)
(define-data-var total-categories-created uint u0)
(define-data-var total-templates-created uint u0)
(define-data-var registry-initialized bool false)

;; === DATA MAPS ===

;; Core skill registry
(define-map skill-registry uint {
  name: (string-ascii 50),
  category-id: uint,
  description: (string-ascii 200),
  competency-levels: (list 4 (string-ascii 20)),
  assessment-criteria: (string-ascii 300),
  prerequisites: (list 5 uint),
  token-rewards: (list 4 uint),
  industry-relevance: (string-ascii 100),
  created-by: principal,
  created-at: uint,
  is-active: bool,
  validation-count: uint
})

;; Skill categories and taxonomy
(define-map skill-categories uint {
  name: (string-ascii 30),
  description: (string-ascii 150),
  parent-category: (optional uint),
  skills-in-category: (list 50 uint),
  created-by: principal,
  created-at: uint,
  is-active: bool
})

;; Career pathway templates
(define-map pathway-templates uint {
  name: (string-ascii 50),
  description: (string-ascii 200),
  target-industry: (string-ascii 50),
  entry-level-skills: (list 10 uint),
  intermediate-skills: (list 10 uint),
  advanced-skills: (list 10 uint),
  expert-skills: (list 10 uint),
  estimated-duration-months: uint,
  completion-benefits: (string-ascii 200),
  created-by: principal,
  created-at: uint,
  is-active: bool,
  usage-count: uint
})

;; Skill relationships and dependencies
(define-map skill-prerequisites {skill-id: uint, prerequisite-id: uint} {
  required-level: uint,
  is-mandatory: bool,
  created-at: uint
})

;; Skill validation metrics
(define-map skill-validation-stats uint {
  total-assessments: uint,
  average-completion-time: uint,
  success-rate-percentage: uint,
  mentor-feedback-score: uint,
  last-updated: uint
})

;; Industry skill mappings
(define-map industry-skill-maps (string-ascii 50) {
  core-skills: (list 20 uint),
  emerging-skills: (list 10 uint),
  declining-skills: (list 5 uint),
  demand-level: uint,
  last-updated: uint
})

;; === PUBLIC FUNCTIONS ===

;; Initialize the skills registry with default categories
(define-public (initialize-registry)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (not (var-get registry-initialized)) ERR-UNAUTHORIZED)
    
    ;; Create default skill categories
    (unwrap! (create-skill-category CATEGORY-TECHNICAL "Technical and digital competencies" none) ERR-INVALID-PARAMETERS)
    (unwrap! (create-skill-category CATEGORY-COMMUNICATION "Verbal and written communication skills" none) ERR-INVALID-PARAMETERS)
    (unwrap! (create-skill-category CATEGORY-LEADERSHIP "Leadership and management capabilities" none) ERR-INVALID-PARAMETERS)
    (unwrap! (create-skill-category CATEGORY-CREATIVE "Creative and artistic abilities" none) ERR-INVALID-PARAMETERS)
    (unwrap! (create-skill-category CATEGORY-ANALYTICAL "Analytical and problem-solving skills" none) ERR-INVALID-PARAMETERS)
    (unwrap! (create-skill-category CATEGORY-INTERPERSONAL "Social and interpersonal skills" none) ERR-INVALID-PARAMETERS)
    
    (var-set registry-initialized true)
    (ok true)
  )
)

;; Register a new skill in the registry
(define-public (register-skill
  (name (string-ascii 50))
  (category-id uint)
  (description (string-ascii 200))
  (competency-levels (list 4 (string-ascii 20)))
  (assessment-criteria (string-ascii 300))
  (prerequisites (list 5 uint))
  (token-rewards (list 4 uint))
  (industry-relevance (string-ascii 100))
)
  (let ((skill-id (var-get next-skill-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (is-some (map-get? skill-categories category-id)) ERR-INVALID-CATEGORY)
    (asserts! (is-eq (len competency-levels) u4) ERR-INVALID-PARAMETERS)
    (asserts! (is-eq (len token-rewards) u4) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-prerequisites prerequisites) ERR-INVALID-PARAMETERS)
    
    ;; Register the skill
    (map-set skill-registry skill-id {
      name: name,
      category-id: category-id,
      description: description,
      competency-levels: competency-levels,
      assessment-criteria: assessment-criteria,
      prerequisites: prerequisites,
      token-rewards: token-rewards,
      industry-relevance: industry-relevance,
      created-by: tx-sender,
      created-at: u0,
      is-active: true,
      validation-count: u0
    })
    
    ;; Update category with new skill
    (let ((category (unwrap! (map-get? skill-categories category-id) ERR-NOT-FOUND)))
      (map-set skill-categories category-id
        (merge category {
          skills-in-category: (unwrap! (as-max-len? (append (get skills-in-category category) skill-id) u50) ERR-INVALID-PARAMETERS)
        })
      )
    )
    
    ;; Initialize validation stats
    (map-set skill-validation-stats skill-id {
      total-assessments: u0,
      average-completion-time: u0,
      success-rate-percentage: u0,
      mentor-feedback-score: u0,
      last-updated: u0
    })
    
    ;; Set up prerequisites if any
    (if (> (len prerequisites) u0)
      (unwrap! (setup-skill-prerequisites skill-id prerequisites) ERR-INVALID-PARAMETERS)
      true
    )
    
    (var-set next-skill-id (+ skill-id u1))
    (var-set total-skills-registered (+ (var-get total-skills-registered) u1))
    (ok skill-id)
  )
)

;; Create a new skill category
(define-public (create-skill-category (name (string-ascii 30)) (description (string-ascii 150)) (parent-category (optional uint)))
  (let ((category-id (var-get next-category-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    
    ;; Validate parent category exists if specified
    (if (is-some parent-category)
      (asserts! (is-some (map-get? skill-categories (unwrap-panic parent-category))) ERR-NOT-FOUND)
      true
    )
    
    (map-set skill-categories category-id {
      name: name,
      description: description,
      parent-category: parent-category,
      skills-in-category: (list),
      created-by: tx-sender,
      created-at: u0,
      is-active: true
    })
    
    (var-set next-category-id (+ category-id u1))
    (var-set total-categories-created (+ (var-get total-categories-created) u1))
    (ok category-id)
  )
)

;; Create career pathway template
(define-public (create-pathway-template
  (name (string-ascii 50))
  (description (string-ascii 200))
  (target-industry (string-ascii 50))
  (entry-level-skills (list 10 uint))
  (intermediate-skills (list 10 uint))
  (advanced-skills (list 10 uint))
  (expert-skills (list 10 uint))
  (estimated-duration-months uint)
  (completion-benefits (string-ascii 200))
)
  (let ((template-id (var-get next-template-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (> estimated-duration-months u0) ERR-INVALID-PARAMETERS)
    
    ;; Validate all skills exist
    (asserts! (and
      (is-valid-skill-list entry-level-skills)
      (is-valid-skill-list intermediate-skills)
      (is-valid-skill-list advanced-skills)
      (is-valid-skill-list expert-skills)
    ) ERR-INVALID-PARAMETERS)
    
    (map-set pathway-templates template-id {
      name: name,
      description: description,
      target-industry: target-industry,
      entry-level-skills: entry-level-skills,
      intermediate-skills: intermediate-skills,
      advanced-skills: advanced-skills,
      expert-skills: expert-skills,
      estimated-duration-months: estimated-duration-months,
      completion-benefits: completion-benefits,
      created-by: tx-sender,
      created-at: u0,
      is-active: true,
      usage-count: u0
    })
    
    (var-set next-template-id (+ template-id u1))
    (var-set total-templates-created (+ (var-get total-templates-created) u1))
    (ok template-id)
  )
)

;; Update skill validation statistics
(define-public (update-skill-stats (skill-id uint) (completion-time uint) (success bool) (mentor-score uint))
  (let ((current-stats (unwrap! (map-get? skill-validation-stats skill-id) ERR-NOT-FOUND)))
    (asserts! (is-some (map-get? skill-registry skill-id)) ERR-NOT-FOUND)
    (asserts! (<= mentor-score u100) ERR-INVALID-PARAMETERS)
    
    (let (
      (new-total-assessments (+ (get total-assessments current-stats) u1))
      (new-avg-time (/ (+ (* (get average-completion-time current-stats) (get total-assessments current-stats)) completion-time) new-total-assessments))
      (new-success-rate (if success
        (/ (* (+ (* (get success-rate-percentage current-stats) (get total-assessments current-stats)) u100) u100) new-total-assessments)
        (/ (* (get success-rate-percentage current-stats) (get total-assessments current-stats)) new-total-assessments)
      ))
      (new-mentor-score (/ (+ (* (get mentor-feedback-score current-stats) (get total-assessments current-stats)) mentor-score) new-total-assessments))
    )
      (map-set skill-validation-stats skill-id {
        total-assessments: new-total-assessments,
        average-completion-time: new-avg-time,
        success-rate-percentage: new-success-rate,
        mentor-feedback-score: new-mentor-score,
        last-updated: u0
      })
      
      ;; Update skill validation count
      (let ((skill (unwrap! (map-get? skill-registry skill-id) ERR-NOT-FOUND)))
        (map-set skill-registry skill-id
          (merge skill {validation-count: (+ (get validation-count skill) u1)})
        )
      )
      
      (ok true)
    )
  )
)

;; Map industry skills for workforce development insights
(define-public (map-industry-skills
  (industry (string-ascii 50))
  (core-skills (list 20 uint))
  (emerging-skills (list 10 uint))
  (declining-skills (list 5 uint))
  (demand-level uint)
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (<= demand-level u10) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-skill-list core-skills) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-skill-list emerging-skills) ERR-INVALID-PARAMETERS)
    (asserts! (is-valid-skill-list declining-skills) ERR-INVALID-PARAMETERS)
    
    (map-set industry-skill-maps industry {
      core-skills: core-skills,
      emerging-skills: emerging-skills,
      declining-skills: declining-skills,
      demand-level: demand-level,
      last-updated: u0
    })
    
    (ok true)
  )
)

;; === READ-ONLY FUNCTIONS ===

;; Get skill information from registry
(define-read-only (get-skill-info (skill-id uint))
  (map-get? skill-registry skill-id)
)

;; Get skill category information
(define-read-only (get-category-info (category-id uint))
  (map-get? skill-categories category-id)
)

;; Get pathway template
(define-read-only (get-pathway-template (template-id uint))
  (map-get? pathway-templates template-id)
)

;; Get skills in a specific category
(define-read-only (get-skills-by-category (category-id uint))
  (match (map-get? skill-categories category-id)
    category (ok (get skills-in-category category))
    ERR-NOT-FOUND
  )
)

;; Get skill validation statistics
(define-read-only (get-skill-stats (skill-id uint))
  (map-get? skill-validation-stats skill-id)
)

;; Get skill prerequisites
(define-read-only (get-skill-prerequisites (skill-id uint))
  (match (map-get? skill-registry skill-id)
    skill (ok (get prerequisites skill))
    ERR-NOT-FOUND
  )
)

;; Get industry skill mapping
(define-read-only (get-industry-skills (industry (string-ascii 50)))
  (map-get? industry-skill-maps industry)
)

;; Get registry statistics
(define-read-only (get-registry-stats)
  {
    total-skills: (var-get total-skills-registered),
    total-categories: (var-get total-categories-created),
    total-templates: (var-get total-templates-created),
    is-initialized: (var-get registry-initialized)
  }
)

;; Check if skill prerequisites are met
(define-read-only (check-prerequisite-compliance (skill-id uint) (user-skills (list 20 uint)))
  (let (
    (skill (unwrap! (map-get? skill-registry skill-id) ERR-NOT-FOUND))
    (prerequisites (get prerequisites skill))
  )
    (ok (check-prerequisites-met prerequisites user-skills))
  )
)

;; Get recommended skills for career pathway
(define-read-only (get-pathway-skill-recommendations (template-id uint) (current-level uint))
  (let ((template (unwrap! (map-get? pathway-templates template-id) ERR-TEMPLATE-NOT-FOUND)))
    (if (is-eq current-level u1)
      (ok (get entry-level-skills template))
      (if (is-eq current-level u2)
        (ok (get intermediate-skills template))
        (if (is-eq current-level u3)
          (ok (get advanced-skills template))
          (if (is-eq current-level u4)
            (ok (get expert-skills template))
            ERR-INVALID-PARAMETERS
          )
        )
      )
    )
  )
)

;; === PRIVATE FUNCTIONS ===

;; Validate skill prerequisites exist
(define-private (is-valid-prerequisites (prerequisites (list 5 uint)))
  (if (is-eq (len prerequisites) u0)
    true
    (let ((validation-results (map skill-exists prerequisites)))
      (is-eq (len (filter is-true validation-results)) (len prerequisites))
    )
  )
)

;; Check if skill exists in registry
(define-private (skill-exists (skill-id uint))
  (is-some (map-get? skill-registry skill-id))
)

;; Validate list of skills exist
(define-private (is-valid-skill-list (skills (list 20 uint)))
  (if (is-eq (len skills) u0)
    true
    (let ((validation-results (map skill-exists skills)))
      (is-eq (len (filter is-true validation-results)) (len skills))
    )
  )
)

;; Filter helper for boolean values
(define-private (is-true (value bool))
  value
)

;; Set up skill prerequisites relationships
(define-private (setup-skill-prerequisites (skill-id uint) (prerequisites (list 5 uint)))
  (begin
    (fold setup-single-prerequisite prerequisites skill-id)
    (ok true)
  )
)

;; Set up single prerequisite relationship
(define-private (setup-single-prerequisite (prerequisite-id uint) (skill-id uint))
  (begin
    (map-set skill-prerequisites {skill-id: skill-id, prerequisite-id: prerequisite-id} {
      required-level: u2, ;; Default to intermediate level
      is-mandatory: true,
      created-at: u0
    })
    skill-id
  )
)

;; Check if prerequisites are met
(define-private (check-prerequisites-met (prerequisites (list 5 uint)) (user-skills (list 20 uint)))
  (if (is-eq (len prerequisites) u0)
    true
    (let ((prerequisite-checks (map check-single-prerequisite prerequisites)))
      (is-eq (len (filter is-true prerequisite-checks)) (len prerequisites))
    )
  )
)

;; Check single prerequisite is met
(define-private (check-single-prerequisite (prerequisite-id uint))
  ;; For this implementation, we'll assume prerequisites are met
  ;; In a full implementation, this would check against actual user skills
  true
)

