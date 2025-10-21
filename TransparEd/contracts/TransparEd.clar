;; TransparEd - Educational Transparency Platform
;; A decentralized platform for managing and verifying educational credentials

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-institution-exists (err u102))
(define-constant err-institution-not-found (err u103))
(define-constant err-student-not-found (err u104))
(define-constant err-credential-exists (err u105))
(define-constant err-credential-not-found (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-already-verified (err u108))
(define-constant err-not-institution (err u109))

;; Data Variables
(define-data-var institution-count uint u0)
(define-data-var credential-count uint u0)
(define-data-var student-count uint u0)

;; Data Maps
(define-map institutions
  principal
  {
    name: (string-ascii 100),
    registration-number: (string-ascii 50),
    verified: bool,
    registered-at: uint
  }
)

(define-map students
  principal
  {
    full-name: (string-ascii 100),
    student-id: (string-ascii 50),
    institution: principal,
    enrolled-at: uint
  }
)

(define-map credentials
  uint
  {
    student: principal,
    institution: principal,
    credential-type: (string-ascii 50),
    degree-name: (string-ascii 100),
    major: (string-ascii 100),
    issue-date: uint,
    completion-date: uint,
    grade: (string-ascii 10),
    verified: bool,
    ipfs-hash: (string-ascii 100)
  }
)

(define-map student-credentials
  principal
  (list 100 uint)
)

(define-map institution-credentials
  principal
  (list 1000 uint)
)

;; Private Functions
(define-private (is-institution (address principal))
  (is-some (map-get? institutions address))
)

(define-private (is-verified-institution (address principal))
  (match (map-get? institutions address)
    institution (get verified institution)
    false
  )
)

;; Public Functions

;; Register an institution
(define-public (register-institution (name (string-ascii 100)) (reg-number (string-ascii 50)))
  (let
    (
      (institution-exists (is-some (map-get? institutions tx-sender)))
    )
    (asserts! (not institution-exists) err-institution-exists)
    (map-set institutions tx-sender
      {
        name: name,
        registration-number: reg-number,
        verified: false,
        registered-at: stacks-block-height
      }
    )
    (var-set institution-count (+ (var-get institution-count) u1))
    (ok true)
  )
)

;; Verify an institution (only contract owner)
(define-public (verify-institution (institution principal))
  (let
    (
      (institution-data (map-get? institutions institution))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some institution-data) err-institution-not-found)
    (map-set institutions institution
      (merge (unwrap-panic institution-data) {verified: true})
    )
    (ok true)
  )
)

;; Register a student
(define-public (register-student 
  (student principal)
  (full-name (string-ascii 100))
  (student-id (string-ascii 50))
)
  (let
    (
      (is-verified (is-verified-institution tx-sender))
    )
    (asserts! is-verified err-not-institution)
    (map-set students student
      {
        full-name: full-name,
        student-id: student-id,
        institution: tx-sender,
        enrolled-at: stacks-block-height
      }
    )
    (var-set student-count (+ (var-get student-count) u1))
    (ok true)
  )
)

;; Issue a credential
(define-public (issue-credential
  (student principal)
  (credential-type (string-ascii 50))
  (degree-name (string-ascii 100))
  (major (string-ascii 100))
  (completion-date uint)
  (grade (string-ascii 10))
  (ipfs-hash (string-ascii 100))
)
  (let
    (
      (is-verified (is-verified-institution tx-sender))
      (student-data (map-get? students student))
      (new-credential-id (+ (var-get credential-count) u1))
      (current-student-creds (default-to (list) (map-get? student-credentials student)))
      (current-inst-creds (default-to (list) (map-get? institution-credentials tx-sender)))
    )
    (asserts! is-verified err-not-institution)
    (asserts! (is-some student-data) err-student-not-found)
    (map-set credentials new-credential-id
      {
        student: student,
        institution: tx-sender,
        credential-type: credential-type,
        degree-name: degree-name,
        major: major,
        issue-date: stacks-block-height,
        completion-date: completion-date,
        grade: grade,
        verified: true,
        ipfs-hash: ipfs-hash
      }
    )
    (map-set student-credentials student
      (unwrap-panic (as-max-len? (append current-student-creds new-credential-id) u100))
    )
    (map-set institution-credentials tx-sender
      (unwrap-panic (as-max-len? (append current-inst-creds new-credential-id) u1000))
    )
    (var-set credential-count new-credential-id)
    (ok new-credential-id)
  )
)

;; Read-only Functions

;; Get institution details
(define-read-only (get-institution (institution principal))
  (ok (map-get? institutions institution))
)

;; Get student details
(define-read-only (get-student (student principal))
  (ok (map-get? students student))
)

;; Get credential details
(define-read-only (get-credential (credential-id uint))
  (ok (map-get? credentials credential-id))
)

;; Get all credentials for a student
(define-read-only (get-student-credentials (student principal))
  (ok (map-get? student-credentials student))
)

;; Get all credentials issued by an institution
(define-read-only (get-institution-credentials (institution principal))
  (ok (map-get? institution-credentials institution))
)

;; Get total counts
(define-read-only (get-institution-count)
  (ok (var-get institution-count))
)

(define-read-only (get-credential-count)
  (ok (var-get credential-count))
)

(define-read-only (get-student-count)
  (ok (var-get student-count))
)

;; Verify if an address is a verified institution
(define-read-only (check-institution-verified (institution principal))
  (ok (is-verified-institution institution))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)