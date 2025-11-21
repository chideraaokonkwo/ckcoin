;; ckcoin.clar
;; A simple fungible-token style contract for CKCoin

(define-constant TOKEN-NAME "CK Coin")
(define-constant TOKEN-SYMBOL "CKC")
(define-constant TOKEN-DECIMALS u6)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-ALREADY-INITIALIZED (err u102))
(define-constant ERR-NOT-INITIALIZED (err u103))

;; Owner is set once via `initialize`
(define-data-var contract-owner (optional principal) none)

;; Balances map
(define-map balances
  { owner: principal }
  { balance: uint })

;; Total supply of CKCoin
(define-data-var total-supply uint u0)

;; Read-only helpers
(define-read-only (get-owner)
  (ok (var-get contract-owner)))

(define-read-only (get-balance (account principal))
  (default-to u0
    (get balance (map-get? balances { owner: account }))))

(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

(define-read-only (get-name)
  (ok TOKEN-NAME))

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL))

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS))

;; Internal utility: ensure-only-owner
(define-private (ensure-owner (sender principal))
  (match (var-get contract-owner)
    owner (if (is-eq owner sender)
              (ok true)
              ERR-NOT-AUTHORIZED)
    ;; Not initialized yet
    ERR-NOT-INITIALIZED))

;; Initialize the contract owner once
(define-public (initialize (owner principal))
  (match (var-get contract-owner)
    current-owner ERR-ALREADY-INITIALIZED
    ;; none => set owner
    (begin
      (var-set contract-owner (some owner))
      (ok true))))

;; Mint new tokens to a recipient. Only owner can mint.
(define-public (mint (amount uint) (recipient principal))
  (begin
    (try! (ensure-owner tx-sender))
    (if (is-eq amount u0)
        (ok u0)
        (begin
          (let ((current (get-balance recipient)))
            (map-set balances { owner: recipient } { balance: (+ current amount) })
            (var-set total-supply (+ (var-get total-supply) amount))
            (ok amount))))))

;; Transfer tokens from sender to recipient. Caller must be `sender`.
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (if (not (is-eq tx-sender sender))
        ERR-NOT-AUTHORIZED
        (if (is-eq amount u0)
            (ok u0)
            (let ((sender-balance (get-balance sender)))
              (if (< sender-balance amount)
                  ERR-INSUFFICIENT-BALANCE
                  (let ((recipient-balance (get-balance recipient)))
                    (map-set balances { owner: sender } { balance: (- sender-balance amount) })
                    (map-set balances { owner: recipient } { balance: (+ recipient-balance amount) })
                    (ok amount))))))))
