;; ChainInspect - Transaction Annotation Registry
;; Allows users to bookmark, tag, and annotate transactions on the Stacks blockchain.
;; Deployed and tested using Clarinet.

;; =============================
;; CONSTANTS
;; =============================

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-FOUND (err u100))
(define-constant ERR-ALREADY-EXISTS (err u101))
(define-constant ERR-NOT-AUTHORIZED (err u102))
(define-constant ERR-EMPTY-LABEL (err u103))
(define-constant ERR-TAG-LIMIT-REACHED (err u104))

(define-constant MAX-TAGS-PER-TX u5)

;; =============================
;; DATA MAPS & VARS
;; =============================

;; Stores annotations for a transaction, keyed by (user, tx-id)
(define-map tx-annotations
  { owner: principal, tx-id: (string-ascii 64) }
  {
    label: (string-utf8 100),
    note: (string-utf8 280),
    tag-count: uint,
    created-at: uint,
    updated-at: uint
  }
)

;; Stores individual tags per transaction slot
(define-map tx-tags
  { owner: principal, tx-id: (string-ascii 64), index: uint }
  { tag: (string-ascii 32) }
)

;; Tracks total annotations per user
(define-map user-annotation-count
  principal
  uint
)

;; Global annotation counter
(define-data-var total-annotations uint u0)

;; =============================
;; PRIVATE FUNCTIONS
;; =============================

(define-private (get-user-count (user principal))
  (default-to u0 (map-get? user-annotation-count user))
)

(define-private (increment-user-count (user principal))
  (map-set user-annotation-count user (+ (get-user-count user) u1))
)

(define-private (decrement-user-count (user principal))
  (let ((current (get-user-count user)))
    (if (> current u0)
      (map-set user-annotation-count user (- current u1))
      false
    )
  )
)

;; =============================
;; PUBLIC FUNCTIONS
;; =============================

;; Add a new annotation for a transaction
(define-public (annotate-tx
    (tx-id (string-ascii 64))
    (label (string-utf8 100))
    (note (string-utf8 280))
  )
  (let
    (
      (caller tx-sender)
      (key { owner: caller, tx-id: tx-id })
    )
    (asserts! (> (len label) u0) ERR-EMPTY-LABEL)
    (asserts! (is-none (map-get? tx-annotations key)) ERR-ALREADY-EXISTS)
    (map-set tx-annotations key
      {
        label: label,
        note: note,
        tag-count: u0,
        created-at: block-height,
        updated-at: block-height
      }
    )
    (increment-user-count caller)
    (var-set total-annotations (+ (var-get total-annotations) u1))
    (ok true)
  )
)

;; Update label and note on an existing annotation
(define-public (update-annotation
    (tx-id (string-ascii 64))
    (new-label (string-utf8 100))
    (new-note (string-utf8 280))
  )
  (let
    (
      (caller tx-sender)
      (key { owner: caller, tx-id: tx-id })
      (existing (unwrap! (map-get? tx-annotations key) ERR-NOT-FOUND))
    )
    (asserts! (> (len new-label) u0) ERR-EMPTY-LABEL)
    (map-set tx-annotations key
      (merge existing
        {
          label: new-label,
          note: new-note,
          updated-at: block-height
        }
      )
    )
    (ok true)
  )
)

;; Add a tag to an annotated transaction
(define-public (add-tag
    (tx-id (string-ascii 64))
    (tag (string-ascii 32))
  )
  (let
    (
      (caller tx-sender)
      (key { owner: caller, tx-id: tx-id })
      (existing (unwrap! (map-get? tx-annotations key) ERR-NOT-FOUND))
      (current-tag-count (get tag-count existing))
    )
    (asserts! (< current-tag-count MAX-TAGS-PER-TX) ERR-TAG-LIMIT-REACHED)
    (map-set tx-tags
      { owner: caller, tx-id: tx-id, index: current-tag-count }
      { tag: tag }
    )
    (map-set tx-annotations key
      (merge existing { tag-count: (+ current-tag-count u1), updated-at: block-height })
    )
    (ok current-tag-count)
  )
)

;; Delete an annotation and all its tags
(define-public (delete-annotation (tx-id (string-ascii 64)))
  (let
    (
      (caller tx-sender)
      (key { owner: caller, tx-id: tx-id })
      (existing (unwrap! (map-get? tx-annotations key) ERR-NOT-FOUND))
    )
    (map-delete tx-annotations key)
    (decrement-user-count caller)
    (ok true)
  )
)

;; =============================
;; READ-ONLY FUNCTIONS
;; =============================

;; Get annotation for a specific (user, tx-id) pair
(define-read-only (get-annotation (owner principal) (tx-id (string-ascii 64)))
  (map-get? tx-annotations { owner: owner, tx-id: tx-id })
)

;; Get a specific tag by index
(define-read-only (get-tag (owner principal) (tx-id (string-ascii 64)) (index uint))
  (map-get? tx-tags { owner: owner, tx-id: tx-id, index: index })
)

;; Get total annotations by a user
(define-read-only (get-user-annotation-count (user principal))
  (get-user-count user)
)

;; Get global annotation total
(define-read-only (get-total-annotations)
  (var-get total-annotations)
)

;; Check if a tx has been annotated by a given user
(define-read-only (is-annotated (owner principal) (tx-id (string-ascii 64)))
  (is-some (map-get? tx-annotations { owner: owner, tx-id: tx-id }))
)