;; Public Safety Technology Consulting Platform
;; Manages needs assessment, technology selection, implementation planning, and training

(define-map technology-assessments
  { assessment-id: uint }
  {
    department: principal,
    consultant: principal,
    needs-score: uint,
    readiness-level: uint,
    timestamp: uint,
    status: (string-ascii 20)
  }
)

(define-map technology-selections
  { assessment-id: uint, tech-id: uint }
  {
    name: (string-utf8 200),
    category: (string-ascii 50),
    cost-estimate: uint,
    compatibility-score: uint,
    selected: bool
  }
)

(define-map implementation-plans
  { assessment-id: uint }
  {
    timeline: uint,
    phases: uint,
    current-phase: uint,
    budget-allocated: uint,
    completion-percentage: uint
  }
)

(define-map training-programs
  { assessment-id: uint, program-id: uint }
  {
    title: (string-utf8 200),
    participants: uint,
    duration: uint,
    completed: bool
  }
)

(define-data-var assessment-counter uint u0)

(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-score (err u102))

(define-public (create-assessment (needs-score uint) (readiness-level uint))
  (let
    (
      (new-assessment-id (+ (var-get assessment-counter) u1))
    )
    (asserts! (and (<= needs-score u100) (<= readiness-level u100)) err-invalid-score)
    (map-set technology-assessments
      { assessment-id: new-assessment-id }
      {
        department: tx-sender,
        consultant: tx-sender,
        needs-score: needs-score,
        readiness-level: readiness-level,
        timestamp: stacks-block-height,
        status: "in-progress"
      }
    )
    (var-set assessment-counter new-assessment-id)
    (ok new-assessment-id)
  )
)

(define-public (add-technology-option (assessment-id uint) (tech-id uint) (name (string-utf8 200)) (category (string-ascii 50)) (cost-estimate uint) (compatibility-score uint))
  (let
    (
      (assessment (unwrap! (map-get? technology-assessments { assessment-id: assessment-id }) err-not-found))
    )
    (asserts! (is-eq (get consultant assessment) tx-sender) err-unauthorized)
    (asserts! (<= compatibility-score u100) err-invalid-score)
    (map-set technology-selections
      { assessment-id: assessment-id, tech-id: tech-id }
      {
        name: name,
        category: category,
        cost-estimate: cost-estimate,
        compatibility-score: compatibility-score,
        selected: false
      }
    )
    (ok true)
  )
)

(define-public (select-technology (assessment-id uint) (tech-id uint))
  (let
    (
      (assessment (unwrap! (map-get? technology-assessments { assessment-id: assessment-id }) err-not-found))
      (technology (unwrap! (map-get? technology-selections { assessment-id: assessment-id, tech-id: tech-id }) err-not-found))
    )
    (asserts! (is-eq (get department assessment) tx-sender) err-unauthorized)
    (map-set technology-selections
      { assessment-id: assessment-id, tech-id: tech-id }
      (merge technology { selected: true })
    )
    (ok true)
  )
)

(define-public (create-implementation-plan (assessment-id uint) (timeline uint) (phases uint) (budget-allocated uint))
  (let
    (
      (assessment (unwrap! (map-get? technology-assessments { assessment-id: assessment-id }) err-not-found))
    )
    (asserts! (is-eq (get consultant assessment) tx-sender) err-unauthorized)
    (map-set implementation-plans
      { assessment-id: assessment-id }
      {
        timeline: timeline,
        phases: phases,
        current-phase: u1,
        budget-allocated: budget-allocated,
        completion-percentage: u0
      }
    )
    (ok true)
  )
)

(define-public (update-implementation-progress (assessment-id uint) (current-phase uint) (completion-percentage uint))
  (let
    (
      (assessment (unwrap! (map-get? technology-assessments { assessment-id: assessment-id }) err-not-found))
      (plan (unwrap! (map-get? implementation-plans { assessment-id: assessment-id }) err-not-found))
    )
    (asserts! (is-eq (get consultant assessment) tx-sender) err-unauthorized)
    (asserts! (<= completion-percentage u100) err-invalid-score)
    (map-set implementation-plans
      { assessment-id: assessment-id }
      (merge plan { current-phase: current-phase, completion-percentage: completion-percentage })
    )
    (ok true)
  )
)

(define-public (add-training-program (assessment-id uint) (program-id uint) (title (string-utf8 200)) (participants uint) (duration uint))
  (let
    (
      (assessment (unwrap! (map-get? technology-assessments { assessment-id: assessment-id }) err-not-found))
    )
    (asserts! (is-eq (get consultant assessment) tx-sender) err-unauthorized)
    (map-set training-programs
      { assessment-id: assessment-id, program-id: program-id }
      {
        title: title,
        participants: participants,
        duration: duration,
        completed: false
      }
    )
    (ok true)
  )
)

(define-public (complete-training (assessment-id uint) (program-id uint))
  (let
    (
      (assessment (unwrap! (map-get? technology-assessments { assessment-id: assessment-id }) err-not-found))
      (training (unwrap! (map-get? training-programs { assessment-id: assessment-id, program-id: program-id }) err-not-found))
    )
    (asserts! (is-eq (get department assessment) tx-sender) err-unauthorized)
    (map-set training-programs
      { assessment-id: assessment-id, program-id: program-id }
      (merge training { completed: true })
    )
    (ok true)
  )
)

(define-read-only (get-assessment (assessment-id uint))
  (map-get? technology-assessments { assessment-id: assessment-id })
)

(define-read-only (get-technology (assessment-id uint) (tech-id uint))
  (map-get? technology-selections { assessment-id: assessment-id, tech-id: tech-id })
)

(define-read-only (get-implementation-plan (assessment-id uint))
  (map-get? implementation-plans { assessment-id: assessment-id })
)

(define-read-only (get-training-program (assessment-id uint) (program-id uint))
  (map-get? training-programs { assessment-id: assessment-id, program-id: program-id })
)

(define-read-only (get-assessment-count)
  (ok (var-get assessment-counter))
)


;; title: safety-tech-system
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

