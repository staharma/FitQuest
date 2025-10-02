;; FitQuest - Blockchain Fitness Tracker with Rewards
;; Track workouts, earn tokens, and compete in fitness challenges

(define-constant admin tx-sender)
(define-constant err-admin-only (err u200))
(define-constant err-not-exists (err u201))
(define-constant err-exists (err u202))
(define-constant err-invalid (err u203))

(define-constant quest-token "FitQuest Token")
(define-constant quest-symbol "FQT")
(define-constant max-tokens u50000000000)

(define-constant cardio-reward u3000000)
(define-constant strength-reward u4000000)
(define-constant flexibility-reward u2500000)
(define-constant endurance-reward u3500000)

(define-data-var token-supply uint u0)
(define-data-var workout-counter uint u1)
(define-data-var quest-counter uint u1)

(define-map balances principal uint)

(define-map athletes
  principal
  {
    name: (string-ascii 24),
    workouts-completed: uint,
    calories-burned: uint,
    fitness-rank: uint,
    active-streak: uint,
    registration-block: uint
  }
)

(define-map workout-logs
  uint
  {
    athlete: principal,
    workout-category: (string-ascii 12),
    details: (string-ascii 100),
    calories: uint,
    duration-minutes: uint,
    logged-at: uint,
    validated: bool
  }
)

(define-map fitness-quests
  uint
  {
    organizer: principal,
    quest-name: (string-ascii 48),
    goal-calories: uint,
    time-limit: uint,
    members: uint,
    prize-pool: uint,
    is-active: bool
  }
)

(define-map quest-members
  { quest-id: uint, member: principal }
  {
    calories-done: uint,
    finished: bool
  }
)

(define-read-only (token-name)
  (ok quest-token)
)

(define-read-only (token-symbol)
  (ok quest-symbol)
)

(define-read-only (check-balance (user principal))
  (ok (default-to u0 (map-get? balances user)))
)

(define-private (award-tokens (recipient principal) (amount uint))
  (let (
    (current (default-to u0 (map-get? balances recipient)))
    (new-balance (+ current amount))
    (new-supply (+ (var-get token-supply) amount))
  )
    (asserts! (<= new-supply max-tokens) err-invalid)
    (map-set balances recipient new-balance)
    (var-set token-supply new-supply)
    (ok amount)
  )
)

(define-public (record-workout (category (string-ascii 12)) (details (string-ascii 100)) (calories uint) (minutes uint))
  (let (
    (log-id (var-get workout-counter))
    (athlete-data (default-to 
      {name: "", workouts-completed: u0, calories-burned: u0, fitness-rank: u1, active-streak: u0, registration-block: block-height}
      (map-get? athletes tx-sender)))
  )
    (asserts! (> calories u0) err-invalid)
    (asserts! (> minutes u0) err-invalid)
    
    (map-set workout-logs log-id {
      athlete: tx-sender,
      workout-category: category,
      details: details,
      calories: calories,
      duration-minutes: minutes,
      logged-at: block-height,
      validated: false
    })
    
    (map-set athletes tx-sender
      (merge athlete-data {
        workouts-completed: (+ (get workouts-completed athlete-data) u1),
        calories-burned: (+ (get calories-burned athlete-data) calories)
      })
    )
    
    (let (
      (reward (if (is-eq category "cardio") cardio-reward
              (if (is-eq category "strength") strength-reward
              (if (is-eq category "flexibility") flexibility-reward
              endurance-reward))))
    )
      (try! (award-tokens tx-sender reward))
    )
    
    (var-set workout-counter (+ log-id u1))
    (ok log-id)
  )
)

(define-public (launch-quest (name (string-ascii 48)) (goal uint) (duration uint))
  (let (
    (quest-id (var-get quest-counter))
  )
    (asserts! (> goal u0) err-invalid)
    (asserts! (and (> duration u0) (<= duration u60)) err-invalid)
    
    (map-set fitness-quests quest-id {
      organizer: tx-sender,
      quest-name: name,
      goal-calories: goal,
      time-limit: duration,
      members: u0,
      prize-pool: u0,
      is-active: true
    })
    
    (var-set quest-counter (+ quest-id u1))
    (ok quest-id)
  )
)

(define-public (join-quest (quest-id uint))
  (let (
    (quest (unwrap! (map-get? fitness-quests quest-id) err-not-exists))
  )
    (asserts! (get is-active quest) err-invalid)
    (asserts! (is-none (map-get? quest-members {quest-id: quest-id, member: tx-sender})) err-exists)
    
    (map-set quest-members {quest-id: quest-id, member: tx-sender} {
      calories-done: u0,
      finished: false
    })
    
    (map-set fitness-quests quest-id
      (merge quest {members: (+ (get members quest) u1)})
    )
    (ok true)
  )
)

(define-public (set-athlete-name (new-name (string-ascii 24)))
  (let (
    (data (default-to 
      {name: "", workouts-completed: u0, calories-burned: u0, fitness-rank: u1, active-streak: u0, registration-block: block-height}
      (map-get? athletes tx-sender)))
  )
    (map-set athletes tx-sender (merge data {name: new-name}))
    (ok true)
  )
)

(define-read-only (get-athlete (user principal))
  (map-get? athletes user)
)

(define-read-only (get-workout (log-id uint))
  (map-get? workout-logs log-id)
)

(define-read-only (get-quest (quest-id uint))
  (map-get? fitness-quests quest-id)
)

(define-public (validate-workout (log-id uint))
  (let (
    (log (unwrap! (map-get? workout-logs log-id) err-not-exists))
  )
    (asserts! (is-eq tx-sender admin) err-admin-only)
    (map-set workout-logs log-id (merge log {validated: true}))
    (ok true)
  )
)