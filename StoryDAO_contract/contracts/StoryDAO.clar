;; title: StoryDAO
;; version: 1.0.0
;; summary: Interactive storytelling protocol with collaborative plot development
;; description: A decentralized platform for collaborative storytelling where users can create stories,
;;              contribute plot elements, vote on contributions, and shape narratives together.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-story-locked (err u104))
(define-constant err-invalid-contribution (err u105))
(define-constant err-insufficient-votes (err u106))

;; Minimum votes required to accept a contribution
(define-constant min-votes-to-accept u3)

;; data vars
(define-data-var story-id-nonce uint u0)
(define-data-var contribution-id-nonce uint u0)

;; data maps

;; Story structure
(define-map stories
  { story-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    genre: (string-ascii 50),
    is-active: bool,
    created-at: uint,
    total-contributions: uint
  }
)

;; Story content segments (plot elements)
(define-map story-contributions
  { contribution-id: uint }
  {
    story-id: uint,
    contributor: principal,
    content: (string-utf8 500),
    votes-for: uint,
    votes-against: uint,
    is-accepted: bool,
    created-at: uint,
    position: uint
  }
)

;; Track votes on contributions
(define-map contribution-votes
  { contribution-id: uint, voter: principal }
  { vote: bool }
)

;; Track user participation in stories
(define-map user-story-contributions
  { user: principal, story-id: uint }
  { contribution-count: uint }
)

;; Track story contributors
(define-map story-contributors
  { story-id: uint, contributor: principal }
  { is-contributor: bool }
)

;; public functions

;; Create a new story
(define-public (create-story (title (string-ascii 100)) (genre (string-ascii 50)))
  (let
    (
      (new-story-id (+ (var-get story-id-nonce) u1))
    )
    (map-set stories
      { story-id: new-story-id }
      {
        creator: tx-sender,
        title: title,
        genre: genre,
        is-active: true,
        created-at: stacks-block-height,
        total-contributions: u0
      }
    )
    (var-set story-id-nonce new-story-id)
    (ok new-story-id)
  )
)

;; Contribute a plot element to a story
(define-public (contribute-to-story (story-id uint) (content (string-utf8 500)))
  (let
    (
      (story (unwrap! (map-get? stories { story-id: story-id }) err-not-found))
      (new-contribution-id (+ (var-get contribution-id-nonce) u1))
      (current-contributions (get total-contributions story))
      (user-contributions (default-to { contribution-count: u0 }
        (map-get? user-story-contributions { user: tx-sender, story-id: story-id })))
    )
    ;; Verify story is active
    (asserts! (get is-active story) err-story-locked)

    ;; Create the contribution
    (map-set story-contributions
      { contribution-id: new-contribution-id }
      {
        story-id: story-id,
        contributor: tx-sender,
        content: content,
        votes-for: u0,
        votes-against: u0,
        is-accepted: false,
        created-at: stacks-block-height,
        position: current-contributions
      }
    )

    ;; Update story contribution count
    (map-set stories
      { story-id: story-id }
      (merge story { total-contributions: (+ current-contributions u1) })
    )

    ;; Update user contribution count
    (map-set user-story-contributions
      { user: tx-sender, story-id: story-id }
      { contribution-count: (+ (get contribution-count user-contributions) u1) }
    )

    ;; Mark user as contributor
    (map-set story-contributors
      { story-id: story-id, contributor: tx-sender }
      { is-contributor: true }
    )

    (var-set contribution-id-nonce new-contribution-id)
    (ok new-contribution-id)
  )
)

;; Vote on a contribution
(define-public (vote-on-contribution (contribution-id uint) (vote-for bool))
  (let
    (
      (contribution (unwrap! (map-get? story-contributions { contribution-id: contribution-id }) err-not-found))
      (existing-vote (map-get? contribution-votes { contribution-id: contribution-id, voter: tx-sender }))
    )
    ;; Check if user has already voted
    (asserts! (is-none existing-vote) err-already-voted)

    ;; Record the vote
    (map-set contribution-votes
      { contribution-id: contribution-id, voter: tx-sender }
      { vote: vote-for }
    )

    ;; Update vote counts
    (if vote-for
      (map-set story-contributions
        { contribution-id: contribution-id }
        (merge contribution { votes-for: (+ (get votes-for contribution) u1) })
      )
      (map-set story-contributions
        { contribution-id: contribution-id }
        (merge contribution { votes-against: (+ (get votes-against contribution) u1) })
      )
    )

    (ok true)
  )
)

;; Accept a contribution (can be called by story creator or automatically if enough votes)
(define-public (accept-contribution (contribution-id uint))
  (let
    (
      (contribution (unwrap! (map-get? story-contributions { contribution-id: contribution-id }) err-not-found))
      (story (unwrap! (map-get? stories { story-id: (get story-id contribution) }) err-not-found))
    )
    ;; Check authorization: either creator or enough votes
    (asserts!
      (or
        (is-eq tx-sender (get creator story))
        (>= (get votes-for contribution) min-votes-to-accept)
      )
      err-unauthorized
    )

    ;; Mark contribution as accepted
    (map-set story-contributions
      { contribution-id: contribution-id }
      (merge contribution { is-accepted: true })
    )

    (ok true)
  )
)

;; Lock/unlock a story (creator only)
(define-public (toggle-story-status (story-id uint))
  (let
    (
      (story (unwrap! (map-get? stories { story-id: story-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator story)) err-unauthorized)

    (map-set stories
      { story-id: story-id }
      (merge story { is-active: (not (get is-active story)) })
    )

    (ok true)
  )
)

;; read only functions

;; Get story details
(define-read-only (get-story (story-id uint))
  (ok (map-get? stories { story-id: story-id }))
)

;; Get contribution details
(define-read-only (get-contribution (contribution-id uint))
  (ok (map-get? story-contributions { contribution-id: contribution-id }))
)

;; Get user's vote on a contribution
(define-read-only (get-user-vote (contribution-id uint) (voter principal))
  (ok (map-get? contribution-votes { contribution-id: contribution-id, voter: voter }))
)

;; Get user's contribution count for a story
(define-read-only (get-user-contribution-count (user principal) (story-id uint))
  (ok (map-get? user-story-contributions { user: user, story-id: story-id }))
)

;; Check if user is a contributor to a story
(define-read-only (is-story-contributor (story-id uint) (user principal))
  (ok (default-to false
    (get is-contributor (map-get? story-contributors { story-id: story-id, contributor: user }))
  ))
)

;; Get current story ID nonce
(define-read-only (get-story-count)
  (ok (var-get story-id-nonce))
)

;; Get current contribution ID nonce
(define-read-only (get-contribution-count)
  (ok (var-get contribution-id-nonce))
)

;; Get vote threshold
(define-read-only (get-vote-threshold)
  (ok min-votes-to-accept)
)
