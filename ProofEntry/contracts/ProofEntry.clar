;; ProofEntry Smart Contract
;; A contract for recording and verifying proof entries on Stacks blockchain

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ENTRY-NOT-FOUND (err u101))
(define-constant ERR-ENTRY-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-DATA (err u103))
(define-constant ERR-CONTRACT-PAUSED (err u104))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Contract state
(define-data-var contract-paused bool false)
(define-data-var entry-counter uint u0)

;; Data structures
(define-map entries
    { entry-id: uint }
    {
        creator: principal,
        proof-hash: (buff 32),
        metadata: (string-utf8 256),
        timestamp: uint,
        verified: bool,
        verifier: (optional principal)
    }
)

(define-map user-entries
    { user: principal }
    { entry-count: uint, entry-ids: (list 100 uint) }
)

(define-map proof-hashes
    { hash: (buff 32) }
    { entry-id: uint, exists: bool }
)

;; Read-only functions
(define-read-only (get-entry (entry-id uint))
    (map-get? entries { entry-id: entry-id })
)

(define-read-only (get-user-entries (user principal))
    (map-get? user-entries { user: user })
)

(define-read-only (proof-exists (proof-hash (buff 32)))
    (is-some (map-get? proof-hashes { hash: proof-hash }))
)

(define-read-only (get-entry-by-hash (proof-hash (buff 32)))
    (match (map-get? proof-hashes { hash: proof-hash })
        entry-data (get-entry (get entry-id entry-data))
        none
    )
)

(define-read-only (get-total-entries)
    (var-get entry-counter)
)

(define-read-only (is-contract-paused)
    (var-get contract-paused)
)

(define-read-only (get-contract-owner)
    CONTRACT-OWNER
)

;; Private functions
(define-private (is-contract-owner)
    (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (add-entry-to-user (user principal) (entry-id uint))
    (let (
        (current-data (default-to 
            { entry-count: u0, entry-ids: (list) } 
            (map-get? user-entries { user: user })
        ))
        (new-count (+ (get entry-count current-data) u1))
        (current-list (get entry-ids current-data))
    )
    (begin
        (map-set user-entries 
            { user: user }
            { 
                entry-count: new-count,
                entry-ids: (unwrap-panic (as-max-len? (append current-list entry-id) u100))
            }
        )
        true
    ))
)

;; Public functions
(define-public (create-proof-entry (proof-hash (buff 32)) (metadata (string-utf8 256)))
    (let (
        (new-entry-id (+ (var-get entry-counter) u1))
        (current-block-height burn-block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (> (len proof-hash) u0) ERR-INVALID-DATA)
    (asserts! (not (proof-exists proof-hash)) ERR-ENTRY-ALREADY-EXISTS)
    
    ;; Create the entry
    (map-set entries
        { entry-id: new-entry-id }
        {
            creator: tx-sender,
            proof-hash: proof-hash,
            metadata: metadata,
            timestamp: current-block-height,
            verified: false,
            verifier: none
        }
    )
    
    ;; Map proof hash to entry ID
    (map-set proof-hashes
        { hash: proof-hash }
        { entry-id: new-entry-id, exists: true }
    )
    
    ;; Add entry to user's list
    (add-entry-to-user tx-sender new-entry-id)
    
    ;; Update counter
    (var-set entry-counter new-entry-id)
    
    (ok new-entry-id)
    )
)

(define-public (verify-entry (entry-id uint))
    (let (
        (entry-data (unwrap! (get-entry entry-id) ERR-ENTRY-NOT-FOUND))
    )
    (asserts! (not (var-get contract-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (not (get verified entry-data)) ERR-ENTRY-ALREADY-EXISTS)
    
    ;; Update entry with verification
    (map-set entries
        { entry-id: entry-id }
        (merge entry-data { 
            verified: true, 
            verifier: (some tx-sender) 
        })
    )
    
    (ok true)
    )
)

(define-public (update-entry-metadata (entry-id uint) (new-metadata (string-utf8 256)))
    (let (
        (entry-data (unwrap! (get-entry entry-id) ERR-ENTRY-NOT-FOUND))
    )
    (asserts! (not (var-get contract-paused)) ERR-CONTRACT-PAUSED)
    (asserts! (is-eq tx-sender (get creator entry-data)) ERR-NOT-AUTHORIZED)
    
    ;; Update metadata
    (map-set entries
        { entry-id: entry-id }
        (merge entry-data { metadata: new-metadata })
    )
    
    (ok true)
    )
)

;; Admin functions
(define-public (pause-contract)
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (var-set contract-paused true)
        (ok true)
    )
)

(define-public (unpause-contract)
    (begin
        (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
        (var-set contract-paused false)
        (ok true)
    )
)

(define-public (admin-verify-entry (entry-id uint))
    (let (
        (entry-data (unwrap! (get-entry entry-id) ERR-ENTRY-NOT-FOUND))
    )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (not (get verified entry-data)) ERR-ENTRY-ALREADY-EXISTS)
    
    ;; Admin verification
    (map-set entries
        { entry-id: entry-id }
        (merge entry-data { 
            verified: true, 
            verifier: (some CONTRACT-OWNER) 
        })
    )
    
    (ok true)
    )
)