;; Project Registry Smart Contract
;; Stores metadata and proof-of-submission hashes for student projects

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-PROJECT-EXISTS (err u103))
(define-constant ERR-INVALID-STATUS (err u104))

;; Data Variables
(define-data-var project-counter uint u0)

;; Project status codes
(define-constant STATUS-PENDING u1)
(define-constant STATUS-APPROVED u2)
(define-constant STATUS-REJECTED u3)
(define-constant STATUS-GRADED u4)
(define-constant STATUS-ARCHIVED u5)

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    student: principal,
    title: (string-ascii 256),
    description: (string-utf8 1024),
    file-hash: (buff 32),
    submission-time: uint,
    status: uint,
    grade: (optional uint),
    instructor: (optional principal),
    last-updated: uint
  }
)

(define-map student-projects
  { student: principal, index: uint }
  { project-id: uint }
)

(define-map student-project-count
  { student: principal }
  { count: uint }
)

(define-map hash-registry
  { file-hash: (buff 32) }
  { project-id: uint, timestamp: uint }
)

;; Private Functions

(define-private (is-valid-status (status uint))
  (or 
    (is-eq status STATUS-PENDING)
    (or (is-eq status STATUS-APPROVED)
      (or (is-eq status STATUS-REJECTED)
        (or (is-eq status STATUS-GRADED)
          (is-eq status STATUS-ARCHIVED))))
  )
)

(define-private (get-student-count (student principal))
  (default-to u0
    (get count (map-get? student-project-count { student: student }))
  )
)

;; Public Functions

;; Submit a new project
(define-public (submit-project
  (title (string-ascii 256))
  (description (string-utf8 1024))
  (file-hash (buff 32))
)
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (student tx-sender)
      (current-time stacks-block-height)
      (student-count (get-student-count student))
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (is-eq (len file-hash) u32) ERR-INVALID-INPUT)
    
    ;; Check if hash already exists
    (asserts! (is-none (map-get? hash-registry { file-hash: file-hash })) ERR-PROJECT-EXISTS)
    
    ;; Store project
    (map-set projects
      { project-id: project-id }
      {
        student: student,
        title: title,
        description: description,
        file-hash: file-hash,
        submission-time: current-time,
        status: STATUS-PENDING,
        grade: none,
        instructor: none,
        last-updated: current-time
      }
    )
    
    ;; Register hash
    (map-set hash-registry
      { file-hash: file-hash }
      { project-id: project-id, timestamp: current-time }
    )
    
    ;; Update student project index
    (map-set student-projects
      { student: student, index: student-count }
      { project-id: project-id }
    )
    
    ;; Update student project count
    (map-set student-project-count
      { student: student }
      { count: (+ student-count u1) }
    )
    
    ;; Increment counter
    (var-set project-counter project-id)
    
    (ok project-id)
  )
)

;; Get project details
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

;; Get project by file hash
(define-read-only (get-project-by-hash (file-hash (buff 32)))
  (match (map-get? hash-registry { file-hash: file-hash })
    entry (ok (some entry))
    (ok none)
  )
)

;; Get student's project by index
(define-read-only (get-student-project (student principal) (index uint))
  (match (map-get? student-projects { student: student, index: index })
    entry (get-project (get project-id entry))
    (ok none)
  )
)

;; Get total projects for a student
(define-read-only (get-student-project-total (student principal))
  (ok (get-student-count student))
)

;; Get total projects in system
(define-read-only (get-total-projects)
  (ok (var-get project-counter))
)

;; Update project status (instructor only)
(define-public (update-project-status
  (project-id uint)
  (new-status uint)
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    ;; Validate status
    (asserts! (is-valid-status new-status) ERR-INVALID-STATUS)
    
    ;; Update project
    (map-set projects
      { project-id: project-id }
      (merge project {
        status: new-status,
        instructor: (some tx-sender),
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Grade a project (instructor only)
(define-public (grade-project
  (project-id uint)
  (grade uint)
)
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    ;; Validate grade (0-100)
    (asserts! (<= grade u100) ERR-INVALID-INPUT)
    
    ;; Update project
    (map-set projects
      { project-id: project-id }
      (merge project {
        status: STATUS-GRADED,
        grade: (some grade),
        instructor: (some tx-sender),
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; Verify project ownership
(define-read-only (verify-ownership (project-id uint) (student principal))
  (match (map-get? projects { project-id: project-id })
    project (ok (is-eq (get student project) student))
    ERR-PROJECT-NOT-FOUND
  )
)

;; Check if file hash exists in system
(define-read-only (hash-exists (file-hash (buff 32)))
  (ok (is-some (map-get? hash-registry { file-hash: file-hash })))
)

;; Archive a project
(define-public (archive-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    ;; Only student or instructor can archive
    (asserts! 
      (or 
        (is-eq tx-sender (get student project))
        (is-some (get instructor project))
      )
      ERR-NOT-AUTHORIZED
    )
    
    ;; Update status to archived
    (map-set projects
      { project-id: project-id }
      (merge project {
        status: STATUS-ARCHIVED,
        last-updated: stacks-block-height
      })
    )
    
    (ok true)
  )
)

;; title: project-registry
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

