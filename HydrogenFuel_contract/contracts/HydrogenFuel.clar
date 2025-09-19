
;; title: HydrogenFuel
;; version: 1.0.0
;; summary: Synthetic assets smart contract tracking hydrogen economy and fuel cell technology
;; description: A comprehensive DeFi protocol for hydrogen economy synthetic assets with price feeds, staking rewards, and technology milestone tracking

;; traits
;;

;; token definitions
(define-fungible-token h2-token)

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-ASSET-NOT-FOUND (err u104))
(define-constant ERR-ASSET-ALREADY-EXISTS (err u105))
(define-constant ERR-INVALID-PRICE (err u106))
(define-constant ERR-MILESTONE-NOT-FOUND (err u107))
(define-constant ERR-MILESTONE-ALREADY-COMPLETED (err u108))

;; data vars
(define-data-var total-supply uint u0)
(define-data-var contract-paused bool false)
(define-data-var reward-rate uint u100) ;; 1% per period
(define-data-var next-asset-id uint u1)
(define-data-var next-milestone-id uint u1)

;; data maps
(define-map synthetic-assets
  { asset-id: uint }
  {
    name: (string-ascii 64),
    symbol: (string-ascii 16),
    total-supply: uint,
    price-usd: uint, ;; price in micro-USD (6 decimal places)
    last-updated: uint,
    is-active: bool,
    category: (string-ascii 32) ;; "fuel-cell", "hydrogen-production", "storage", etc.
  }
)

(define-map user-balances
  { user: principal, asset-id: uint }
  { balance: uint }
)

(define-map staking-positions
  { user: principal }
  {
    staked-amount: uint,
    last-claim-height: uint,
    total-rewards: uint
  }
)

(define-map price-oracles
  { oracle: principal }
  { is-authorized: bool }
)

(define-map technology-milestones
  { milestone-id: uint }
  {
    title: (string-ascii 128),
    description: (string-ascii 256),
    target-date: uint,
    completion-date: (optional uint),
    reward-pool: uint,
    is-completed: bool,
    category: (string-ascii 32)
  }
)

(define-map milestone-contributors
  { milestone-id: uint, contributor: principal }
  { contribution-amount: uint, reward-claimed: bool }
)

;; public functions

;; Initialize contract with initial H2 token supply
(define-public (initialize-contract (initial-supply uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (> initial-supply u0) ERR-INVALID-AMOUNT)
    (try! (ft-mint? h2-token initial-supply CONTRACT-OWNER))
    (var-set total-supply initial-supply)
    (ok true)
  )
)

;; Create a new synthetic asset
(define-public (create-synthetic-asset
  (name (string-ascii 64))
  (symbol (string-ascii 16))
  (initial-supply uint)
  (initial-price uint)
  (category (string-ascii 32)))
  (let ((asset-id (var-get next-asset-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (> initial-supply u0) ERR-INVALID-AMOUNT)
    (asserts! (> initial-price u0) ERR-INVALID-PRICE)
    (asserts! (is-none (map-get? synthetic-assets {asset-id: asset-id})) ERR-ASSET-ALREADY-EXISTS)

    (map-set synthetic-assets
      {asset-id: asset-id}
      {
        name: name,
        symbol: symbol,
        total-supply: initial-supply,
        price-usd: initial-price,
        last-updated: block-height,
        is-active: true,
        category: category
      }
    )

    (var-set next-asset-id (+ asset-id u1))
    (ok asset-id)
  )
)

;; Update asset price (only authorized oracles)
(define-public (update-asset-price (asset-id uint) (new-price uint))
  (let ((oracle-authorized (default-to false (get is-authorized (map-get? price-oracles {oracle: tx-sender})))))
    (asserts! oracle-authorized ERR-NOT-AUTHORIZED)
    (asserts! (> new-price u0) ERR-INVALID-PRICE)

    (match (map-get? synthetic-assets {asset-id: asset-id})
      asset-data (begin
        (map-set synthetic-assets
          {asset-id: asset-id}
          (merge asset-data {
            price-usd: new-price,
            last-updated: block-height
          })
        )
        (ok true)
      )
      ERR-ASSET-NOT-FOUND
    )
  )
)

;; Mint synthetic asset tokens
(define-public (mint-synthetic-asset (asset-id uint) (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    (match (map-get? synthetic-assets {asset-id: asset-id})
      asset-data (begin
        (let ((current-balance (default-to u0 (get balance (map-get? user-balances {user: recipient, asset-id: asset-id})))))
          (map-set user-balances
            {user: recipient, asset-id: asset-id}
            {balance: (+ current-balance amount)}
          )

          (map-set synthetic-assets
            {asset-id: asset-id}
            (merge asset-data {total-supply: (+ (get total-supply asset-data) amount)})
          )
          (ok true)
        )
      )
      ERR-ASSET-NOT-FOUND
    )
  )
)

;; Stake H2 tokens for rewards
(define-public (stake-tokens (amount uint))
  (let ((current-position (map-get? staking-positions {user: tx-sender})))
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (try! (ft-transfer? h2-token amount tx-sender (as-contract tx-sender)))

    (match current-position
      position (map-set staking-positions
        {user: tx-sender}
        {
          staked-amount: (+ (get staked-amount position) amount),
          last-claim-height: block-height,
          total-rewards: (get total-rewards position)
        }
      )
      (map-set staking-positions
        {user: tx-sender}
        {
          staked-amount: amount,
          last-claim-height: block-height,
          total-rewards: u0
        }
      )
    )
    (ok true)
  )
)

;; Claim staking rewards
(define-public (claim-rewards)
  (match (map-get? staking-positions {user: tx-sender})
    position (let (
      (blocks-staked (- block-height (get last-claim-height position)))
      (reward-amount (/ (* (get staked-amount position) (var-get reward-rate) blocks-staked) u10000))
    )
      (asserts! (> reward-amount u0) ERR-INSUFFICIENT-BALANCE)
      (try! (as-contract (ft-transfer? h2-token reward-amount tx-sender tx-sender)))

      (map-set staking-positions
        {user: tx-sender}
        (merge position {
          last-claim-height: block-height,
          total-rewards: (+ (get total-rewards position) reward-amount)
        })
      )
      (ok reward-amount)
    )
    ERR-NOT-AUTHORIZED
  )
)

;; Create technology milestone
(define-public (create-milestone
  (title (string-ascii 128))
  (description (string-ascii 256))
  (target-date uint)
  (reward-pool uint)
  (category (string-ascii 32)))
  (let ((milestone-id (var-get next-milestone-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (asserts! (> reward-pool u0) ERR-INVALID-AMOUNT)

    (map-set technology-milestones
      {milestone-id: milestone-id}
      {
        title: title,
        description: description,
        target-date: target-date,
        completion-date: none,
        reward-pool: reward-pool,
        is-completed: false,
        category: category
      }
    )

    (var-set next-milestone-id (+ milestone-id u1))
    (ok milestone-id)
  )
)

;; Complete milestone and distribute rewards
(define-public (complete-milestone (milestone-id uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)

    (match (map-get? technology-milestones {milestone-id: milestone-id})
      milestone (begin
        (asserts! (not (get is-completed milestone)) ERR-MILESTONE-ALREADY-COMPLETED)

        (map-set technology-milestones
          {milestone-id: milestone-id}
          (merge milestone {
            completion-date: (some block-height),
            is-completed: true
          })
        )
        (ok true)
      )
      ERR-MILESTONE-NOT-FOUND
    )
  )
)

;; Add price oracle
(define-public (add-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set price-oracles {oracle: oracle} {is-authorized: true})
    (ok true)
  )
)

;; Remove price oracle
(define-public (remove-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set price-oracles {oracle: oracle} {is-authorized: false})
    (ok true)
  )
)

;; Emergency pause/unpause
(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; read only functions

;; Get synthetic asset details
(define-read-only (get-asset-details (asset-id uint))
  (map-get? synthetic-assets {asset-id: asset-id})
)

;; Get user balance for specific asset
(define-read-only (get-user-asset-balance (user principal) (asset-id uint))
  (default-to u0 (get balance (map-get? user-balances {user: user, asset-id: asset-id})))
)

;; Get staking position
(define-read-only (get-staking-position (user principal))
  (map-get? staking-positions {user: user})
)

;; Calculate pending rewards
(define-read-only (get-pending-rewards (user principal))
  (match (map-get? staking-positions {user: user})
    position (let (
      (blocks-staked (- block-height (get last-claim-height position)))
      (reward-amount (/ (* (get staked-amount position) (var-get reward-rate) blocks-staked) u10000))
    )
      (ok reward-amount)
    )
    (ok u0)
  )
)

;; Get milestone details
(define-read-only (get-milestone-details (milestone-id uint))
  (map-get? technology-milestones {milestone-id: milestone-id})
)

;; Get total H2 token supply
(define-read-only (get-total-supply)
  (var-get total-supply)
)

;; Check if oracle is authorized
(define-read-only (is-oracle-authorized (oracle principal))
  (default-to false (get is-authorized (map-get? price-oracles {oracle: oracle})))
)

;; Get contract status
(define-read-only (get-contract-status)
  {
    paused: (var-get contract-paused),
    total-supply: (var-get total-supply),
    reward-rate: (var-get reward-rate),
    next-asset-id: (var-get next-asset-id),
    next-milestone-id: (var-get next-milestone-id)
  }
)

;; private functions

;; Transfer synthetic asset between users
(define-private (transfer-asset (asset-id uint) (amount uint) (from principal) (to principal))
  (let (
    (from-balance (default-to u0 (get balance (map-get? user-balances {user: from, asset-id: asset-id}))))
    (to-balance (default-to u0 (get balance (map-get? user-balances {user: to, asset-id: asset-id}))))
  )
    (asserts! (>= from-balance amount) ERR-INSUFFICIENT-BALANCE)

    (map-set user-balances
      {user: from, asset-id: asset-id}
      {balance: (- from-balance amount)}
    )

    (map-set user-balances
      {user: to, asset-id: asset-id}
      {balance: (+ to-balance amount)}
    )

    (ok true)
  )
)
