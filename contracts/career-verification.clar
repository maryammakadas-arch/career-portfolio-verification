;; Career Portfolio Verification System
;; A decentralized platform for verifying professional achievements and work history

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-portfolio-exists (err u101))
(define-constant err-portfolio-not-found (err u102))
(define-constant err-achievement-not-found (err u103))
(define-constant err-already-verified (err u104))
(define-constant err-not-verifier (err u105))
(define-constant err-invalid-verifier (err u106))
(define-constant err-self-verification (err u107))
(define-constant err-invalid-status (err u108))
(define-constant err-invalid-dates (err u109))
(define-constant err-verifier-exists (err u110))

;; Data Variables
(define-data-var achievement-counter uint u0)
(define-data-var total-portfolios uint u0)
(define-data-var total-verifications uint u0)

;; Data Maps

;; Portfolio storage
(define-map portfolios
  principal
  {
    full-name: (string-ascii 100),
    professional-title: (string-ascii 100),
    bio: (string-utf8 500),
    location: (string-ascii 100),
    created-at: uint,
    updated-at: uint,
    achievement-count: uint,
    verified-count: uint,
    active: bool
  }
)

;; Achievement storage
(define-map achievements
  uint
  {
    owner: principal,
    title: (string-ascii 150),
    description: (string-utf8 500),
    company: (string-ascii 100),
    role: (string-ascii 100),
    start-date: uint,
    end-date: uint,
    achievement-type: (string-ascii 50),
    created-at: uint,
    verification-status: (string-ascii 20),
    verifier: (optional principal),
    verified-at: (optional uint)
  }
)

;; Verification records
(define-map verifications
  {achievement-id: uint, verifier: principal}
  {
    verified: bool,
    verification-date: uint,
    comments: (string-utf8 300),
    confidence-level: uint
  }
)

;; Authorized verifiers
(define-map verifiers
  principal
  {
    organization-name: (string-ascii 100),
    registered-at: uint,
    verification-count: uint,
    active: bool,
    reputation-score: uint
  }
)

;; Portfolio achievements index
(define-map portfolio-achievements
  {owner: principal, achievement-id: uint}
  bool
)

;; Read-only functions

;; Get portfolio details
(define-read-only (get-portfolio (user principal))
  (ok (map-get? portfolios user))
)

;; Get achievement details
(define-read-only (get-achievement (achievement-id uint))
  (ok (map-get? achievements achievement-id))
)

;; Get verification details
(define-read-only (get-verification (achievement-id uint) (verifier principal))
  (ok (map-get? verifications {achievement-id: achievement-id, verifier: verifier}))
)

;; Get verifier details
(define-read-only (get-verifier (verifier principal))
  (ok (map-get? verifiers verifier))
)

;; Check if portfolio exists
(define-read-only (portfolio-exists (user principal))
  (ok (is-some (map-get? portfolios user)))
)

;; Check if achievement belongs to portfolio
(define-read-only (is-portfolio-achievement (owner principal) (achievement-id uint))
  (ok (default-to false (map-get? portfolio-achievements {owner: owner, achievement-id: achievement-id})))
)

;; Get current achievement counter
(define-read-only (get-achievement-counter)
  (ok (var-get achievement-counter))
)

;; Get total portfolios
(define-read-only (get-total-portfolios)
  (ok (var-get total-portfolios))
)

;; Get total verifications
(define-read-only (get-total-verifications)
  (ok (var-get total-verifications))
)

;; Check if user is registered verifier
(define-read-only (is-verifier (user principal))
  (match (map-get? verifiers user)
    verifier-data (ok (get active verifier-data))
    (ok false)
  )
)

;; Public functions

;; Create a new portfolio
(define-public (create-portfolio 
  (full-name (string-ascii 100))
  (professional-title (string-ascii 100))
  (bio (string-utf8 500))
  (location (string-ascii 100))
)
  (let
    (
      (sender tx-sender)
    )
    (asserts! (is-none (map-get? portfolios sender)) err-portfolio-exists)
    (map-set portfolios sender {
      full-name: full-name,
      professional-title: professional-title,
      bio: bio,
      location: location,
      created-at: stacks-block-height,
      updated-at: stacks-block-height,
      achievement-count: u0,
      verified-count: u0,
      active: true
    })
    (var-set total-portfolios (+ (var-get total-portfolios) u1))
    (ok true)
  )
)

;; Update portfolio information
(define-public (update-portfolio
  (full-name (string-ascii 100))
  (professional-title (string-ascii 100))
  (bio (string-utf8 500))
  (location (string-ascii 100))
)
  (let
    (
      (sender tx-sender)
      (portfolio-data (unwrap! (map-get? portfolios sender) err-portfolio-not-found))
    )
    (map-set portfolios sender (merge portfolio-data {
      full-name: full-name,
      professional-title: professional-title,
      bio: bio,
      location: location,
      updated-at: stacks-block-height
    }))
    (ok true)
  )
)

;; Add a new achievement
(define-public (add-achievement
  (title (string-ascii 150))
  (description (string-utf8 500))
  (company (string-ascii 100))
  (role (string-ascii 100))
  (start-date uint)
  (end-date uint)
  (achievement-type (string-ascii 50))
)
  (let
    (
      (sender tx-sender)
      (portfolio-data (unwrap! (map-get? portfolios sender) err-portfolio-not-found))
      (new-achievement-id (+ (var-get achievement-counter) u1))
    )
    (asserts! (<= start-date end-date) err-invalid-dates)
    (map-set achievements new-achievement-id {
      owner: sender,
      title: title,
      description: description,
      company: company,
      role: role,
      start-date: start-date,
      end-date: end-date,
      achievement-type: achievement-type,
      created-at: stacks-block-height,
      verification-status: "pending",
      verifier: none,
      verified-at: none
    })
    (map-set portfolio-achievements {owner: sender, achievement-id: new-achievement-id} true)
    (map-set portfolios sender (merge portfolio-data {
      achievement-count: (+ (get achievement-count portfolio-data) u1),
      updated-at: stacks-block-height
    }))
    (var-set achievement-counter new-achievement-id)
    (ok new-achievement-id)
  )
)

;; Register as a verifier
(define-public (register-verifier (organization-name (string-ascii 100)))
  (let
    (
      (sender tx-sender)
    )
    (asserts! (is-none (map-get? verifiers sender)) err-verifier-exists)
    (map-set verifiers sender {
      organization-name: organization-name,
      registered-at: stacks-block-height,
      verification-count: u0,
      active: true,
      reputation-score: u100
    })
    (ok true)
  )
)

;; Verify an achievement
(define-public (verify-achievement
  (achievement-id uint)
  (verified bool)
  (comments (string-utf8 300))
  (confidence-level uint)
)
  (let
    (
      (sender tx-sender)
      (achievement-data (unwrap! (map-get? achievements achievement-id) err-achievement-not-found))
      (verifier-data (unwrap! (map-get? verifiers sender) err-not-verifier))
      (achievement-owner (get owner achievement-data))
      (portfolio-data (unwrap! (map-get? portfolios achievement-owner) err-portfolio-not-found))
    )
    (asserts! (get active verifier-data) err-not-verifier)
    (asserts! (not (is-eq sender achievement-owner)) err-self-verification)
    (asserts! (<= confidence-level u100) err-invalid-status)
    (map-set verifications {achievement-id: achievement-id, verifier: sender} {
      verified: verified,
      verification-date: stacks-block-height,
      comments: comments,
      confidence-level: confidence-level
    })
    (if verified
      (begin
        (map-set achievements achievement-id (merge achievement-data {
          verification-status: "verified",
          verifier: (some sender),
          verified-at: (some stacks-block-height)
        }))
        (map-set portfolios achievement-owner (merge portfolio-data {
          verified-count: (+ (get verified-count portfolio-data) u1),
          updated-at: stacks-block-height
        }))
      )
      (map-set achievements achievement-id (merge achievement-data {
        verification-status: "rejected",
        verifier: (some sender),
        verified-at: (some stacks-block-height)
      }))
    )
    (map-set verifiers sender (merge verifier-data {
      verification-count: (+ (get verification-count verifier-data) u1),
      reputation-score: (if verified 
        (+ (get reputation-score verifier-data) u1)
        (get reputation-score verifier-data)
      )
    }))
    (var-set total-verifications (+ (var-get total-verifications) u1))
    (ok true)
  )
)

;; Update achievement details
(define-public (update-achievement
  (achievement-id uint)
  (title (string-ascii 150))
  (description (string-utf8 500))
  (company (string-ascii 100))
  (role (string-ascii 100))
  (start-date uint)
  (end-date uint)
)
  (let
    (
      (sender tx-sender)
      (achievement-data (unwrap! (map-get? achievements achievement-id) err-achievement-not-found))
    )
    (asserts! (is-eq sender (get owner achievement-data)) err-not-authorized)
    (asserts! (<= start-date end-date) err-invalid-dates)
    (map-set achievements achievement-id (merge achievement-data {
      title: title,
      description: description,
      company: company,
      role: role,
      start-date: start-date,
      end-date: end-date,
      verification-status: "pending",
      verifier: none,
      verified-at: none
    }))
    (ok true)
  )
)

;; Deactivate portfolio
(define-public (deactivate-portfolio)
  (let
    (
      (sender tx-sender)
      (portfolio-data (unwrap! (map-get? portfolios sender) err-portfolio-not-found))
    )
    (map-set portfolios sender (merge portfolio-data {
      active: false,
      updated-at: stacks-block-height
    }))
    (ok true)
  )
)

;; Reactivate portfolio
(define-public (reactivate-portfolio)
  (let
    (
      (sender tx-sender)
      (portfolio-data (unwrap! (map-get? portfolios sender) err-portfolio-not-found))
    )
    (map-set portfolios sender (merge portfolio-data {
      active: true,
      updated-at: stacks-block-height
    }))
    (ok true)
  )
)

;; Deactivate verifier status
(define-public (deactivate-verifier)
  (let
    (
      (sender tx-sender)
      (verifier-data (unwrap! (map-get? verifiers sender) err-not-verifier))
    )
    (map-set verifiers sender (merge verifier-data {
      active: false
    }))
    (ok true)
  )
)

;; Update verifier information
(define-public (update-verifier (organization-name (string-ascii 100)))
  (let
    (
      (sender tx-sender)
      (verifier-data (unwrap! (map-get? verifiers sender) err-not-verifier))
    )
    (map-set verifiers sender (merge verifier-data {
      organization-name: organization-name
    }))
    (ok true)
  )
)

;; title: career-verification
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

