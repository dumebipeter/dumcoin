;; Dumcoin - a simple SIP-010-like fungible token
;; Note: This contract exposes SIP-010-compatible functions but does not explicitly impl-trait an external trait.

(define-fungible-token dumcoin)

(define-constant ERR-NOT-AUTHORIZED u100)
(define-constant ERR-NOT-SENDER u101)
(define-constant ERR-OWNER-SET u102)

(define-data-var total-supply uint u0)
(define-data-var owner (optional principal) none)

;; --- Initialization ---
;; One-time initializer to set the contract owner
(define-public (init (who principal))
  (begin
    (asserts! (is-none (var-get owner)) (err ERR-OWNER-SET))
    (asserts! (is-eq tx-sender who) (err ERR-NOT-AUTHORIZED))
    (var-set owner (some who))
    (ok true)
  )
)

;; --- Read-only getters ---
(define-read-only (get-name)
  (ok "Dumcoin"))

(define-read-only (get-symbol)
  (ok "DUM"))

(define-read-only (get-decimals)
  (ok u6))

(define-read-only (get-balance (who principal))
  (ok (ft-get-balance dumcoin who)))

(define-read-only (get-total-supply)
  (ok (some (var-get total-supply))))

(define-read-only (get-owner)
  (ok (var-get owner)))

;; --- Public entrypoints ---
;; Only the contract owner can mint new tokens
(define-public (mint (amount uint) (recipient principal) (memo (optional (buff 34))))
  (let ((own (var-get owner)))
    (if (and (is-some own) (is-eq tx-sender (default-to tx-sender own)))
        (begin
          (try! (ft-mint? dumcoin amount recipient))
          (var-set total-supply (+ (var-get total-supply) amount))
          (ok true)
        )
        (err ERR-NOT-AUTHORIZED)
    )
  )
)

;; Transfers must be initiated by the sender
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (if (is-eq tx-sender sender)
      (begin
        (try! (ft-transfer? dumcoin amount sender recipient))
        (ok true)
      )
      (err ERR-NOT-SENDER)
  )
)

;; Sender may burn their own tokens; owner can burn from others
(define-public (burn (amount uint) (sender principal) (memo (optional (buff 34))))
  (let ((own (var-get owner)))
    (if (is-eq tx-sender sender)
        (begin
          (try! (ft-burn? dumcoin amount sender))
          (var-set total-supply (- (var-get total-supply) amount))
          (ok true)
        )
        (if (and (is-some own) (is-eq tx-sender (default-to tx-sender own)))
            (begin
              (try! (ft-burn? dumcoin amount sender))
              (var-set total-supply (- (var-get total-supply) amount))
              (ok true)
            )
            (err ERR-NOT-AUTHORIZED)
        )
    )
  )
)
