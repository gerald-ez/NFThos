;; Event Ticketing Smart Contract in Clarity

;; Define constants
(define-constant contract-owner tx-sender)
(define-constant ticket-price u100) ;; Price per ticket in microSTX
(define-constant maximum-tickets u1000) ;; Maximum number of tickets available

;; Data structures
(define-data-var total-tickets-issued uint u0)
(define-data-var tickets-sold-count uint u0)
(define-map tickets-owned-registry principal uint) ;; Maps principal to number of tickets owned

;; Define NFT trait for tickets
(define-non-fungible-token ticket-nft-token uint)

;; Errors
(define-constant error-not-owner (err u100))
(define-constant error-sold-out (err u101))
(define-constant error-insufficient-funds (err u102))
(define-constant error-invalid-ticket (err u103))
(define-constant error-transfer-failed (err u104))
(define-constant error-mint-failed (err u105))

;; Helper function to check if the caller is the contract owner
(define-private (is-owner)
    (is-eq tx-sender contract-owner)
)

;; Issue new tickets (only contract owner can do this)
(define-public (issue-tickets (amount uint))
    (begin
        (asserts! (is-owner) error-not-owner)
        (asserts! (<= (+ (var-get total-tickets-issued) amount) maximum-tickets) error-sold-out)
        (var-set total-tickets-issued (+ (var-get total-tickets-issued) amount))
        (ok true)
    )
)

;; Buy tickets
(define-public (buy-ticket)
    (let 
        ((current-tickets-sold (var-get tickets-sold-count)))
        ;; Check if tickets are available
        (asserts! (< current-tickets-sold (var-get total-tickets-issued)) error-sold-out)
        ;; Check if the sender has enough funds
        (asserts! (>= (stx-get-balance tx-sender) ticket-price) error-insufficient-funds)
        ;; Transfer STX from buyer to contract owner
        (match (stx-transfer? ticket-price tx-sender contract-owner)
            success
                (match (nft-mint? ticket-nft-token current-tickets-sold tx-sender)
                    mint-success
                        (begin
                            ;; Update tickets sold
                            (var-set tickets-sold-count (+ current-tickets-sold u1))
                            ;; Update tickets owned by the buyer
                            (map-set tickets-owned-registry
                                tx-sender 
                                (+ (default-to u0 (map-get? tickets-owned-registry tx-sender)) u1)
                            )
                            (ok true)
                        )
                    mint-error error-mint-failed
                )
            error error-transfer-failed
        )
    )
)

;; Transfer ticket ownership
(define-public (transfer-ticket (to principal) (ticket-id uint))
    (let 
        ((current-owner tx-sender))
        ;; Check if the sender owns the ticket
        (asserts! (is-eq (nft-get-owner? ticket-nft-token ticket-id) (some current-owner)) error-invalid-ticket)
        ;; Transfer the ticket
        (match (nft-transfer? ticket-nft-token ticket-id current-owner to)
            success
                (begin
                    ;; Update tickets owned by sender and receiver
                    (map-set tickets-owned-registry
                        current-owner 
                        (- (default-to u0 (map-get? tickets-owned-registry current-owner)) u1)
                    )
                    (map-set tickets-owned-registry
                        to 
                        (+ (default-to u0 (map-get? tickets-owned-registry to)) u1)
                    )
                    (ok true)
                )
            error error-transfer-failed
        )
    )
)

;; Get total tickets available
(define-read-only (get-total-tickets)
    (ok (var-get total-tickets-issued))
)

;; Get tickets sold
(define-read-only (get-tickets-sold)
    (ok (var-get tickets-sold-count))
)

;; Get tickets owned by a specific principal
(define-read-only (get-tickets-owned (owner principal))
    (ok (default-to u0 (map-get? tickets-owned-registry owner)))
)

;; Get ticket owner
(define-read-only (get-ticket-owner (ticket-id uint))
    (ok (nft-get-owner? ticket-nft-token ticket-id))
)