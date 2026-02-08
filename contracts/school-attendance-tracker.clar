;; School Attendance and Performance Tracker Smart Contract
;; Manages student enrollment, attendance records, and academic performance on-chain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-student-not-found (err u102))
(define-constant err-student-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-grade (err u105))
(define-constant err-invalid-date (err u106))
(define-constant err-not-enrolled (err u107))
(define-constant err-already-exists (err u108))
(define-constant err-invalid-score (err u109))
(define-constant err-no-records (err u110))

;; Attendance status codes
(define-constant status-present u1)
(define-constant status-absent u2)
(define-constant status-late u3)
(define-constant status-excused u4)

;; Data Variables
(define-data-var student-id-nonce uint u0)
(define-data-var attendance-id-nonce uint u0)
(define-data-var grade-id-nonce uint u0)
(define-data-var school-name (string-ascii 100) "")

;; Data Maps

;; Administrator registry
(define-map administrators
  principal
  {
    authorized: bool,
    registered-at: uint,
    school-id: (string-ascii 50)
  }
)

;; Teacher registry
(define-map teachers
  principal
  {
    authorized: bool,
    registered-at: uint,
    subject: (string-ascii 50),
    school-id: (string-ascii 50)
  }
)

;; Student profiles
(define-map students
  uint
  {
    student-address: principal,
    name: (string-ascii 100),
    enrollment-date: uint,
    academic-level: (string-ascii 20),
    is-active: bool,
    school-id: (string-ascii 50),
    date-of-birth: uint,
    contact-info: (string-ascii 100)
  }
)

;; Student lookup by address
(define-map student-lookup
  principal
  uint
)

;; Attendance records
(define-map attendance-records
  uint
  {
    student-id: uint,
    date: uint,
    status: uint,
    recorded-by: principal,
    notes: (string-ascii 200),
    timestamp: uint
  }
)

;; Attendance record index by student
(define-map student-attendance-index
  { student-id: uint, date: uint }
  uint
)

;; Grade records
(define-map grade-records
  uint
  {
    student-id: uint,
    subject: (string-ascii 50),
    assessment-type: (string-ascii 50),
    score: uint,
    max-score: uint,
    grade-letter: (string-ascii 2),
    date: uint,
    recorded-by: principal,
    academic-period: (string-ascii 20),
    comments: (string-ascii 200)
  }
)

;; Performance statistics per student
(define-map performance-stats
  uint
  {
    total-grades: uint,
    total-score: uint,
    total-max-score: uint,
    gpa: uint,
    last-updated: uint
  }
)

;; Attendance statistics per student
(define-map attendance-stats
  uint
  {
    total-days: uint,
    present-days: uint,
    absent-days: uint,
    late-days: uint,
    excused-days: uint,
    attendance-rate: uint,
    last-updated: uint
  }
)

;; Private Functions

(define-private (is-administrator (account principal))
  (default-to false (get authorized (map-get? administrators account)))
)

(define-private (is-teacher (account principal))
  (default-to false (get authorized (map-get? teachers account)))
)

(define-private (is-authorized (account principal))
  (or (is-eq account contract-owner)
      (is-administrator account)
      (is-teacher account))
)

(define-private (student-exists (student-id uint))
  (is-some (map-get? students student-id))
)

(define-private (calculate-percentage (numerator uint) (denominator uint))
  (if (is-eq denominator u0)
    u0
    (/ (* numerator u100) denominator)
  )
)

(define-private (update-attendance-statistics (student-id uint) (status uint))
  (let
    (
      (current-stats (default-to
        { total-days: u0, present-days: u0, absent-days: u0, late-days: u0, excused-days: u0, attendance-rate: u0, last-updated: u0 }
        (map-get? attendance-stats student-id)
      ))
      (new-total (+ (get total-days current-stats) u1))
      (new-present (if (is-eq status status-present) (+ (get present-days current-stats) u1) (get present-days current-stats)))
      (new-absent (if (is-eq status status-absent) (+ (get absent-days current-stats) u1) (get absent-days current-stats)))
      (new-late (if (is-eq status status-late) (+ (get late-days current-stats) u1) (get late-days current-stats)))
      (new-excused (if (is-eq status status-excused) (+ (get excused-days current-stats) u1) (get excused-days current-stats)))
    )
    (map-set attendance-stats student-id
      {
        total-days: new-total,
        present-days: new-present,
        absent-days: new-absent,
        late-days: new-late,
        excused-days: new-excused,
        attendance-rate: (calculate-percentage new-present new-total),
        last-updated: stacks-block-height
      }
    )
  )
)

(define-private (update-performance-statistics (student-id uint) (score uint) (max-score uint))
  (let
    (
      (current-stats (default-to
        { total-grades: u0, total-score: u0, total-max-score: u0, gpa: u0, last-updated: u0 }
        (map-get? performance-stats student-id)
      ))
      (new-total-grades (+ (get total-grades current-stats) u1))
      (new-total-score (+ (get total-score current-stats) score))
      (new-total-max (+ (get total-max-score current-stats) max-score))
    )
    (map-set performance-stats student-id
      {
        total-grades: new-total-grades,
        total-score: new-total-score,
        total-max-score: new-total-max,
        gpa: (calculate-percentage new-total-score new-total-max),
        last-updated: stacks-block-height
      }
    )
  )
)

;; Public Functions

;; Administrative Functions

(define-public (initialize-school (school-name-input (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set school-name school-name-input)
    (map-set administrators contract-owner
      {
        authorized: true,
        registered-at: stacks-block-height,
        school-id: "MAIN"
      }
    )
    (ok true)
  )
)

(define-public (register-administrator (admin principal) (school-id (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? administrators admin)) err-already-exists)
    (map-set administrators admin
      {
        authorized: true,
        registered-at: stacks-block-height,
        school-id: school-id
      }
    )
    (ok true)
  )
)

(define-public (register-teacher (teacher principal) (subject (string-ascii 50)) (school-id (string-ascii 50)))
  (begin
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-none (map-get? teachers teacher)) err-already-exists)
    (map-set teachers teacher
      {
        authorized: true,
        registered-at: stacks-block-height,
        subject: subject,
        school-id: school-id
      }
    )
    (ok true)
  )
)

(define-public (enroll-student 
  (student-address principal)
  (name (string-ascii 100))
  (academic-level (string-ascii 20))
  (school-id (string-ascii 50))
  (date-of-birth uint)
  (contact-info (string-ascii 100))
)
  (let
    (
      (new-student-id (+ (var-get student-id-nonce) u1))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-none (map-get? student-lookup student-address)) err-student-exists)
    (map-set students new-student-id
      {
        student-address: student-address,
        name: name,
        enrollment-date: stacks-block-height,
        academic-level: academic-level,
        is-active: true,
        school-id: school-id,
        date-of-birth: date-of-birth,
        contact-info: contact-info
      }
    )
    (map-set student-lookup student-address new-student-id)
    (var-set student-id-nonce new-student-id)
    (ok new-student-id)
  )
)

(define-public (update-student-status (student-id uint) (is-active bool))
  (let
    (
      (student-data (unwrap! (map-get? students student-id) err-student-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (map-set students student-id (merge student-data { is-active: is-active }))
    (ok true)
  )
)

;; Attendance Functions

(define-public (record-attendance
  (student-id uint)
  (date uint)
  (status uint)
  (notes (string-ascii 200))
)
  (let
    (
      (new-attendance-id (+ (var-get attendance-id-nonce) u1))
      (student-data (unwrap! (map-get? students student-id) err-student-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (get is-active student-data) err-not-enrolled)
    (asserts! (or (is-eq status status-present)
                  (is-eq status status-absent)
                  (is-eq status status-late)
                  (is-eq status status-excused))
              err-invalid-status)
    (map-set attendance-records new-attendance-id
      {
        student-id: student-id,
        date: date,
        status: status,
        recorded-by: tx-sender,
        notes: notes,
        timestamp: stacks-block-height
      }
    )
    (map-set student-attendance-index { student-id: student-id, date: date } new-attendance-id)
    (update-attendance-statistics student-id status)
    (var-set attendance-id-nonce new-attendance-id)
    (ok new-attendance-id)
  )
)

;; Performance Functions

(define-public (record-grade
  (student-id uint)
  (subject (string-ascii 50))
  (assessment-type (string-ascii 50))
  (score uint)
  (max-score uint)
  (grade-letter (string-ascii 2))
  (date uint)
  (academic-period (string-ascii 20))
  (comments (string-ascii 200))
)
  (let
    (
      (new-grade-id (+ (var-get grade-id-nonce) u1))
      (student-data (unwrap! (map-get? students student-id) err-student-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (get is-active student-data) err-not-enrolled)
    (asserts! (<= score max-score) err-invalid-score)
    (asserts! (> max-score u0) err-invalid-score)
    (map-set grade-records new-grade-id
      {
        student-id: student-id,
        subject: subject,
        assessment-type: assessment-type,
        score: score,
        max-score: max-score,
        grade-letter: grade-letter,
        date: date,
        recorded-by: tx-sender,
        academic-period: academic-period,
        comments: comments
      }
    )
    (update-performance-statistics student-id score max-score)
    (var-set grade-id-nonce new-grade-id)
    (ok new-grade-id)
  )
)

;; Read-only Functions

(define-read-only (get-student-profile (student-id uint))
  (ok (unwrap! (map-get? students student-id) err-student-not-found))
)

(define-read-only (get-student-id-by-address (student-address principal))
  (ok (unwrap! (map-get? student-lookup student-address) err-student-not-found))
)

(define-read-only (get-attendance-record (attendance-id uint))
  (ok (unwrap! (map-get? attendance-records attendance-id) err-no-records))
)

(define-read-only (get-attendance-by-date (student-id uint) (date uint))
  (let
    (
      (attendance-id (unwrap! (map-get? student-attendance-index { student-id: student-id, date: date }) err-no-records))
    )
    (ok (unwrap! (map-get? attendance-records attendance-id) err-no-records))
  )
)

(define-read-only (get-attendance-statistics (student-id uint))
  (ok (unwrap! (map-get? attendance-stats student-id) err-student-not-found))
)

(define-read-only (get-grade-record (grade-id uint))
  (ok (unwrap! (map-get? grade-records grade-id) err-no-records))
)

(define-read-only (get-performance-statistics (student-id uint))
  (ok (unwrap! (map-get? performance-stats student-id) err-student-not-found))
)

(define-read-only (is-admin (account principal))
  (ok (is-administrator account))
)

(define-read-only (is-teacher-account (account principal))
  (ok (is-teacher account))
)

(define-read-only (get-teacher-info (teacher principal))
  (ok (unwrap! (map-get? teachers teacher) err-unauthorized))
)

(define-read-only (get-admin-info (admin principal))
  (ok (unwrap! (map-get? administrators admin) err-unauthorized))
)

(define-read-only (get-student-attendance-rate (student-id uint))
  (let
    (
      (stats (unwrap! (map-get? attendance-stats student-id) err-student-not-found))
    )
    (ok (get attendance-rate stats))
  )
)

(define-read-only (get-student-gpa (student-id uint))
  (let
    (
      (stats (unwrap! (map-get? performance-stats student-id) err-student-not-found))
    )
    (ok (get gpa stats))
  )
)

(define-read-only (verify-student-enrollment (student-id uint))
  (let
    (
      (student-data (unwrap! (map-get? students student-id) err-student-not-found))
    )
    (ok (get is-active student-data))
  )
)

(define-read-only (get-school-name)
  (ok (var-get school-name))
)

(define-read-only (get-total-students)
  (ok (var-get student-id-nonce))
)

(define-read-only (get-total-attendance-records)
  (ok (var-get attendance-id-nonce))
)

(define-read-only (get-total-grade-records)
  (ok (var-get grade-id-nonce))
)

;; title: school-attendance-tracker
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

