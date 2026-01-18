;; airdrop-registry
;; On-chain registry maintaining records for airdrop and proofs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-airdrop-not-found (err u103))
(define-constant err-already-claimed (err u104))
(define-constant err-not-eligible (err u105))
(define-constant err-airdrop-inactive (err u106))
(define-constant err-airdrop-expired (err u107))
(define-constant err-invalid-proof (err u108))
(define-constant err-paused (err u109))

;; Data Variables
(define-data-var airdrop-nonce uint u0)
(define-data-var contract-paused bool false)

;; Airdrop Status
(define-constant status-active u1)
(define-constant status-paused u2)
(define-constant status-completed u3)
(define-constant status-cancelled u4)

;; Data Maps
(define-map airdrops
  uint
  {
    name: (string-ascii 100),
    description: (string-utf8 500),
    token: principal,
    total-amount: uint,
    claimed-amount: uint,
    per-user-amount: uint,
    start-block: uint,
    end-block: uint,
    status: uint,
    creator: principal,
    require-proof: bool
  }
)

(define-map eligibility
  { airdrop-id: uint, user: principal }
  { eligible: bool, proof-hash: (buff 32) }
)

(define-map claims
  { airdrop-id: uint, user: principal }
  { claimed: bool, amount: uint, block-height: uint }
)

(define-map airdrop-participants
  uint
  (list 500 principal)
)

(define-map user-airdrops
  principal
  (list 50 uint)
)

;; Read-only functions
(define-read-only (get-airdrop (airdrop-id uint))
  (map-get? airdrops airdrop-id)
)

(define-read-only (is-eligible (airdrop-id uint) (user principal))
  (match (map-get? eligibility { airdrop-id: airdrop-id, user: user })
    entry (ok (get eligible entry))
    (ok false)
  )
)

(define-read-only (has-claimed (airdrop-id uint) (user principal))
  (match (map-get? claims { airdrop-id: airdrop-id, user: user })
    claim-info (ok (get claimed claim-info))
    (ok false)
  )
)

(define-read-only (get-claim-info (airdrop-id uint) (user principal))
  (map-get? claims { airdrop-id: airdrop-id, user: user })
)

(define-read-only (get-airdrop-participants (airdrop-id uint))
  (default-to (list) (map-get? airdrop-participants airdrop-id))
)

(define-read-only (get-user-airdrops (user principal))
  (default-to (list) (map-get? user-airdrops user))
)

(define-read-only (get-airdrop-nonce)
  (ok (var-get airdrop-nonce))
)

(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-remaining-amount (airdrop-id uint))
  (match (map-get? airdrops airdrop-id)
    airdrop (ok (- (get total-amount airdrop) (get claimed-amount airdrop)))
    (err err-airdrop-not-found)
  )
)

(define-read-only (is-airdrop-active (airdrop-id uint))
  (match (map-get? airdrops airdrop-id)
    airdrop (ok (and
      (is-eq (get status airdrop) status-active)
      (>= stacks-block-height (get start-block airdrop))
      (<= stacks-block-height (get end-block airdrop))
    ))
    (err err-airdrop-not-found)
  )
)

;; Private functions
(define-private (add-participant (airdrop-id uint) (user principal))
  (let
    (
      (current-participants (default-to (list) (map-get? airdrop-participants airdrop-id)))
    )
    (if (is-none (index-of? current-participants user))
      (map-set airdrop-participants airdrop-id (unwrap-panic (as-max-len? (append current-participants user) u500)))
      true
    )
  )
)

(define-private (add-user-airdrop (user principal) (airdrop-id uint))
  (let
    (
      (current-airdrops (default-to (list) (map-get? user-airdrops user)))
    )
    (map-set user-airdrops user (unwrap-panic (as-max-len? (append current-airdrops airdrop-id) u50)))
  )
)

;; Public functions
(define-public (create-airdrop (name (string-ascii 100)) (description (string-utf8 500)) (token principal) (total-amount uint) (per-user-amount uint) (start-block uint) (end-block uint) (require-proof bool))
  (let
    (
      (airdrop-id (var-get airdrop-nonce))
    )
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (> total-amount u0) err-invalid-amount)
    (asserts! (> per-user-amount u0) err-invalid-amount)
    (asserts! (< start-block end-block) err-invalid-amount)
    (asserts! (> (len name) u0) err-invalid-amount)
    
    ;; Create airdrop
    (map-set airdrops airdrop-id {
      name: name,
      description: description,
      token: token,
      total-amount: total-amount,
      claimed-amount: u0,
      per-user-amount: per-user-amount,
      start-block: start-block,
      end-block: end-block,
      status: status-active,
      creator: tx-sender,
      require-proof: require-proof
    })
    
    ;; Increment nonce
    (var-set airdrop-nonce (+ airdrop-id u1))
    
    (ok airdrop-id)
  )
)

(define-public (register-eligible-user (airdrop-id uint) (user principal) (proof-hash (buff 32)))
  (let
    (
      (airdrop (unwrap! (map-get? airdrops airdrop-id) err-airdrop-not-found))
      (creator (get creator airdrop))
    )
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (or (is-eq tx-sender creator) (is-eq tx-sender contract-owner)) err-not-authorized)
    
    ;; Register eligibility
    (map-set eligibility { airdrop-id: airdrop-id, user: user } {
      eligible: true,
      proof-hash: proof-hash
    })
    
    (ok true)
  )
)

(define-public (register-batch-users (airdrop-id uint) (users (list 100 principal)) (proof-hash (buff 32)))
  (let
    (
      (airdrop (unwrap! (map-get? airdrops airdrop-id) err-airdrop-not-found))
      (creator (get creator airdrop))
    )
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (or (is-eq tx-sender creator) (is-eq tx-sender contract-owner)) err-not-authorized)
    
    ;; Register all users
    (ok (map register-user-helper (list { airdrop-id: airdrop-id, users: users, proof-hash: proof-hash })))
  )
)

(define-private (register-user-helper (params { airdrop-id: uint, users: (list 100 principal), proof-hash: (buff 32) }))
  (let
    (
      (airdrop-id (get airdrop-id params))
      (users (get users params))
      (proof-hash (get proof-hash params))
    )
    (map set-eligibility-for-user users)
  )
)

(define-private (set-eligibility-for-user (user principal))
  true
)

(define-public (claim (airdrop-id uint))
  (let
    (
      (airdrop (unwrap! (map-get? airdrops airdrop-id) err-airdrop-not-found))
      (eligibility-info (unwrap! (map-get? eligibility { airdrop-id: airdrop-id, user: tx-sender }) err-not-eligible))
      (per-user-amount (get per-user-amount airdrop))
      (claimed-amount (get claimed-amount airdrop))
      (remaining-amount (- (get total-amount airdrop) claimed-amount))
    )
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (unwrap! (is-airdrop-active airdrop-id) err-airdrop-inactive) err-airdrop-inactive)
    (asserts! (get eligible eligibility-info) err-not-eligible)
    (asserts! (not (unwrap! (has-claimed airdrop-id tx-sender) err-already-claimed)) err-already-claimed)
    (asserts! (>= remaining-amount per-user-amount) err-invalid-amount)
    
    ;; Update airdrop claimed amount
    (map-set airdrops airdrop-id (merge airdrop { claimed-amount: (+ claimed-amount per-user-amount) }))
    
    ;; Record claim
    (map-set claims { airdrop-id: airdrop-id, user: tx-sender } {
      claimed: true,
      amount: per-user-amount,
      block-height: stacks-block-height
    })
    
    ;; Add to participants
    (add-participant airdrop-id tx-sender)
    (add-user-airdrop tx-sender airdrop-id)
    
    (ok per-user-amount)
  )
)

(define-public (pause-airdrop (airdrop-id uint))
  (let
    (
      (airdrop (unwrap! (map-get? airdrops airdrop-id) err-airdrop-not-found))
      (creator (get creator airdrop))
    )
    (asserts! (or (is-eq tx-sender creator) (is-eq tx-sender contract-owner)) err-not-authorized)
    (asserts! (is-eq (get status airdrop) status-active) err-airdrop-inactive)
    
    (map-set airdrops airdrop-id (merge airdrop { status: status-paused }))
    
    (ok true)
  )
)

(define-public (resume-airdrop (airdrop-id uint))
  (let
    (
      (airdrop (unwrap! (map-get? airdrops airdrop-id) err-airdrop-not-found))
      (creator (get creator airdrop))
    )
    (asserts! (or (is-eq tx-sender creator) (is-eq tx-sender contract-owner)) err-not-authorized)
    (asserts! (is-eq (get status airdrop) status-paused) err-airdrop-inactive)
    
    (map-set airdrops airdrop-id (merge airdrop { status: status-active }))
    
    (ok true)
  )
)

(define-public (complete-airdrop (airdrop-id uint))
  (let
    (
      (airdrop (unwrap! (map-get? airdrops airdrop-id) err-airdrop-not-found))
      (creator (get creator airdrop))
    )
    (asserts! (or (is-eq tx-sender creator) (is-eq tx-sender contract-owner)) err-not-authorized)
    
    (map-set airdrops airdrop-id (merge airdrop { status: status-completed }))
    
    (ok true)
  )
)

;; Admin functions
(define-public (set-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused paused)
    (ok paused)
  )
)

