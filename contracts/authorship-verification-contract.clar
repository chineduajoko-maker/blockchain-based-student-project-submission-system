;; Authorship Verification Contract
;; Verify project ownership and prevent duplicate or copied work

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-VERIFICATION-NOT-FOUND (err u201))
(define-constant ERR-INVALID-INPUT (err u202))
(define-constant ERR-ALREADY-VERIFIED (err u203))
(define-constant ERR-DUPLICATE-DETECTED (err u204))
(define-constant ERR-HASH-NOT-FOUND (err u205))

;; Data Variables
(define-data-var verification-counter uint u0)
(define-data-var total-plagiarism-cases uint u0)

;; Verification status
(define-constant VERIFICATION-PENDING u1)
(define-constant VERIFICATION-PASSED u2)
(define-constant VERIFICATION-FAILED u3)
(define-constant VERIFICATION-FLAGGED u4)

;; Data Maps
(define-map verifications
  { verification-id: uint }
  {
    project-hash: (buff 32),
    owner: principal,
    verification-time: uint,
    status: uint,
    verified-by: (optional principal),
    similarity-score: uint,
    notes: (string-utf8 512)
  }
)

(define-map hash-ownership
  { file-hash: (buff 32) }
  {
    original-owner: principal,
    first-submission: uint,
    verification-id: uint,
    claim-count: uint
  }
)

(define-map ownership-claims
  { file-hash: (buff 32), claimant: principal }
  {
    claim-time: uint,
    verification-id: uint,
    is-valid: bool
  }
)

(define-map plagiarism-reports
  { report-id: uint }
  {
    original-hash: (buff 32),
    duplicate-hash: (buff 32),
    original-owner: principal,
    suspected-copier: principal,
    report-time: uint,
    reporter: principal,
    similarity-percentage: uint,
    status: (string-ascii 32)
  }
)

(define-map user-verification-count
  { user: principal }
  { count: uint }
)

(define-map flagged-users
  { user: principal }
  { flag-count: uint, last-flagged: uint }
)

;; Private Functions

(define-private (is-valid-verification-status (status uint))
  (or 
    (is-eq status VERIFICATION-PENDING)
    (or (is-eq status VERIFICATION-PASSED)
      (or (is-eq status VERIFICATION-FAILED)
        (is-eq status VERIFICATION-FLAGGED)))
  )
)

(define-private (get-user-verification-count (user principal))
  (default-to u0
    (get count (map-get? user-verification-count { user: user }))
  )
)

(define-private (increment-flag-count (user principal))
  (let
    (
      (current-flags (default-to { flag-count: u0, last-flagged: u0 }
        (map-get? flagged-users { user: user })))
    )
    (map-set flagged-users
      { user: user }
      {
        flag-count: (+ (get flag-count current-flags) u1),
        last-flagged: stacks-block-height
      }
    )
  )
)

;; Public Functions

;; Register ownership of a project hash
(define-public (register-ownership (file-hash (buff 32)))
  (let
    (
      (verification-id (+ (var-get verification-counter) u1))
      (owner tx-sender)
      (current-time stacks-block-height)
    )
    ;; Validate input
    (asserts! (is-eq (len file-hash) u32) ERR-INVALID-INPUT)
    
    ;; Check if hash is already registered
    (match (map-get? hash-ownership { file-hash: file-hash })
      existing-owner
      ;; Hash exists - create a claim
      (begin
        (map-set ownership-claims
          { file-hash: file-hash, claimant: owner }
          {
            claim-time: current-time,
            verification-id: verification-id,
            is-valid: false
          }
        )
        (map-set hash-ownership
          { file-hash: file-hash }
          (merge existing-owner {
            claim-count: (+ (get claim-count existing-owner) u1)
          })
        )
        ERR-DUPLICATE-DETECTED
      )
      ;; First registration
      (begin
        (map-set hash-ownership
          { file-hash: file-hash }
          {
            original-owner: owner,
            first-submission: current-time,
            verification-id: verification-id,
            claim-count: u1
          }
        )
        
        (map-set ownership-claims
          { file-hash: file-hash, claimant: owner }
          {
            claim-time: current-time,
            verification-id: verification-id,
            is-valid: true
          }
        )
        
        (map-set verifications
          { verification-id: verification-id }
          {
            project-hash: file-hash,
            owner: owner,
            verification-time: current-time,
            status: VERIFICATION-PASSED,
            verified-by: none,
            similarity-score: u0,
            notes: u"Original submission"
          }
        )
        
        (map-set user-verification-count
          { user: owner }
          { count: (+ (get-user-verification-count owner) u1) }
        )
        
        (var-set verification-counter verification-id)
        (ok verification-id)
      )
    )
  )
)

;; Verify ownership of a hash
(define-read-only (verify-ownership (file-hash (buff 32)) (claimed-owner principal))
  (match (map-get? hash-ownership { file-hash: file-hash })
    ownership
    (ok (is-eq (get original-owner ownership) claimed-owner))
    (ok false)
  )
)

;; Get ownership information for a hash
(define-read-only (get-ownership-info (file-hash (buff 32)))
  (ok (map-get? hash-ownership { file-hash: file-hash }))
)

;; Check for duplicate submissions
(define-read-only (check-duplicate (file-hash (buff 32)))
  (match (map-get? hash-ownership { file-hash: file-hash })
    ownership (ok (some ownership))
    (ok none)
  )
)

;; Get verification details
(define-read-only (get-verification (verification-id uint))
  (ok (map-get? verifications { verification-id: verification-id }))
)

;; Report plagiarism
(define-public (report-plagiarism
  (original-hash (buff 32))
  (duplicate-hash (buff 32))
  (suspected-copier principal)
  (similarity-percentage uint)
)
  (let
    (
      (report-id (var-get total-plagiarism-cases))
      (original-ownership (unwrap! (map-get? hash-ownership { file-hash: original-hash }) ERR-HASH-NOT-FOUND))
    )
    ;; Validate similarity percentage (0-100)
    (asserts! (<= similarity-percentage u100) ERR-INVALID-INPUT)
    
    ;; Create plagiarism report
    (map-set plagiarism-reports
      { report-id: (+ report-id u1) }
      {
        original-hash: original-hash,
        duplicate-hash: duplicate-hash,
        original-owner: (get original-owner original-ownership),
        suspected-copier: suspected-copier,
        report-time: stacks-block-height,
        reporter: tx-sender,
        similarity-percentage: similarity-percentage,
        status: "pending"
      }
    )
    
    ;; Increment plagiarism counter
    (var-set total-plagiarism-cases (+ report-id u1))
    
    ;; Flag user if high similarity
    (if (>= similarity-percentage u80)
      (increment-flag-count suspected-copier)
      true
    )
    
    (ok (+ report-id u1))
  )
)

;; Get plagiarism report
(define-read-only (get-plagiarism-report (report-id uint))
  (ok (map-get? plagiarism-reports { report-id: report-id }))
)

;; Get total plagiarism cases
(define-read-only (get-total-plagiarism-cases)
  (ok (var-get total-plagiarism-cases))
)

;; Get user's flagged status
(define-read-only (get-user-flags (user principal))
  (ok (map-get? flagged-users { user: user }))
)

;; Issue authenticity certificate
(define-read-only (issue-certificate (file-hash (buff 32)))
  (match (map-get? hash-ownership { file-hash: file-hash })
    ownership
    (ok {
      hash: file-hash,
      owner: (get original-owner ownership),
      timestamp: (get first-submission ownership),
      verification-id: (get verification-id ownership),
      is-authentic: true
    })
    ERR-HASH-NOT-FOUND
  )
)

;; Get claim information
(define-read-only (get-claim-info (file-hash (buff 32)) (claimant principal))
  (ok (map-get? ownership-claims { file-hash: file-hash, claimant: claimant }))
)

;; Get user verification statistics
(define-read-only (get-user-stats (user principal))
  (ok {
    verification-count: (get-user-verification-count user),
    flags: (map-get? flagged-users { user: user })
  })
)

;; Validate submission authenticity
(define-read-only (validate-submission (file-hash (buff 32)) (submitter principal))
  (match (map-get? hash-ownership { file-hash: file-hash })
    ownership
    (let
      (
        (is-original (is-eq (get original-owner ownership) submitter))
        (claim-count (get claim-count ownership))
      )
      (ok {
        is-original: is-original,
        has-duplicates: (> claim-count u1),
        first-submission: (get first-submission ownership),
        original-owner: (get original-owner ownership)
      })
    )
    (ok {
      is-original: true,
      has-duplicates: false,
      first-submission: stacks-block-height,
      original-owner: submitter
    })
  )
)

;; title: authorship-verification-contract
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

