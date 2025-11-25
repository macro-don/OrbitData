;; title: OrbitData
;; version: 1.0.0
;; summary: IP registry for tokenizing satellite imagery and geospatial data
;; description: This contract allows users to register, tokenize, and manage intellectual property
;;              rights for satellite imagery and geospatial data assets.

;; traits
;;

;; token definitions
;; Non-fungible token for geospatial data IP
(define-non-fungible-token geospatial-ip uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-parameters (err u105))
(define-constant err-transfer-failed (err u106))
(define-constant err-already-licensed (err u107))
(define-constant err-license-not-found (err u108))

;; data vars
;;
(define-data-var token-id-nonce uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% in basis points (250/10000)

;; data maps
;;
;; Store metadata for each registered geospatial data asset
(define-map geospatial-assets
    uint
    {
        creator: principal,
        data-type: (string-ascii 50), ;; e.g., "satellite-image", "lidar", "radar", "multispectral"
        capture-date: uint, ;; Unix timestamp
        location-hash: (string-ascii 64), ;; Hash of coordinates/area
        resolution: (string-ascii 20), ;; e.g., "30m", "1m", "sub-meter"
        metadata-uri: (string-ascii 256), ;; IPFS or other storage URI
        registered-at: uint,
        price: uint ;; Price in microSTX for licensing
    }
)

;; Track ownership history
(define-map ownership-history
    { token-id: uint, index: uint }
    {
        owner: principal,
        transferred-at: uint
    }
)

;; Track license agreements
(define-map licenses
    { token-id: uint, licensee: principal }
    {
        granted-at: uint,
        expires-at: uint,
        license-type: (string-ascii 20), ;; e.g., "commercial", "research", "personal"
        active: bool
    }
)

;; Track transfer history count per token
(define-map transfer-count uint uint)

;; Verified data providers (for quality assurance)
(define-map verified-providers principal bool)

;; public functions
;;

;; Register new geospatial data asset as NFT
(define-public (register-asset
    (data-type (string-ascii 50))
    (capture-date uint)
    (location-hash (string-ascii 64))
    (resolution (string-ascii 20))
    (metadata-uri (string-ascii 256))
    (price uint))
    (let
        (
            (new-token-id (+ (var-get token-id-nonce) u1))
        )
        ;; Validate inputs
        (asserts! (> (len data-type) u0) err-invalid-parameters)
        (asserts! (> (len location-hash) u0) err-invalid-parameters)
        (asserts! (> (len metadata-uri) u0) err-invalid-parameters)

        ;; Mint NFT to creator
        (try! (nft-mint? geospatial-ip new-token-id tx-sender))

        ;; Store asset metadata
        (map-set geospatial-assets new-token-id {
            creator: tx-sender,
            data-type: data-type,
            capture-date: capture-date,
            location-hash: location-hash,
            resolution: resolution,
            metadata-uri: metadata-uri,
            registered-at: stacks-block-height,
            price: price
        })

        ;; Initialize ownership history
        (map-set ownership-history
            { token-id: new-token-id, index: u0 }
            { owner: tx-sender, transferred-at: stacks-block-height }
        )

        ;; Initialize transfer count
        (map-set transfer-count new-token-id u0)

        ;; Increment token ID nonce
        (var-set token-id-nonce new-token-id)

        (ok new-token-id)
    )
)

;; Transfer asset ownership
(define-public (transfer-asset (token-id uint) (recipient principal))
    (let
        (
            (current-owner (unwrap! (nft-get-owner? geospatial-ip token-id) err-token-not-found))
            (current-count (default-to u0 (map-get? transfer-count token-id)))
        )
        ;; Verify sender is current owner
        (asserts! (is-eq tx-sender current-owner) err-not-token-owner)

        ;; Transfer NFT
        (try! (nft-transfer? geospatial-ip token-id tx-sender recipient))

        ;; Update ownership history
        (map-set ownership-history
            { token-id: token-id, index: (+ current-count u1) }
            { owner: recipient, transferred-at: stacks-block-height }
        )

        ;; Update transfer count
        (map-set transfer-count token-id (+ current-count u1))

        (ok true)
    )
)

;; Grant license to use geospatial data
(define-public (grant-license
    (token-id uint)
    (licensee principal)
    (duration-blocks uint)
    (license-type (string-ascii 20)))
    (let
        (
            (asset (unwrap! (map-get? geospatial-assets token-id) err-token-not-found))
            (current-owner (unwrap! (nft-get-owner? geospatial-ip token-id) err-token-not-found))
            (license-price (get price asset))
            (platform-fee (/ (* license-price (var-get platform-fee-percentage)) u10000))
        )
        ;; Verify sender is current owner
        (asserts! (is-eq tx-sender current-owner) err-not-token-owner)

        ;; Check if license doesn't already exist
        (asserts! (is-none (map-get? licenses { token-id: token-id, licensee: licensee }))
            err-already-licensed)

        ;; Transfer payment from licensee to owner
        (try! (stx-transfer? (- license-price platform-fee) licensee current-owner))

        ;; Transfer platform fee to contract owner
        (try! (stx-transfer? platform-fee licensee contract-owner))

        ;; Create license
        (map-set licenses
            { token-id: token-id, licensee: licensee }
            {
                granted-at: stacks-block-height,
                expires-at: (+ stacks-block-height duration-blocks),
                license-type: license-type,
                active: true
            }
        )

        (ok true)
    )
)

;; Revoke license (only by asset owner)
(define-public (revoke-license (token-id uint) (licensee principal))
    (let
        (
            (current-owner (unwrap! (nft-get-owner? geospatial-ip token-id) err-token-not-found))
            (license (unwrap! (map-get? licenses { token-id: token-id, licensee: licensee })
                err-license-not-found))
        )
        ;; Verify sender is current owner
        (asserts! (is-eq tx-sender current-owner) err-not-token-owner)

        ;; Deactivate license
        (map-set licenses
            { token-id: token-id, licensee: licensee }
            (merge license { active: false })
        )

        (ok true)
    )
)

;; Update asset price
(define-public (update-price (token-id uint) (new-price uint))
    (let
        (
            (asset (unwrap! (map-get? geospatial-assets token-id) err-token-not-found))
            (current-owner (unwrap! (nft-get-owner? geospatial-ip token-id) err-token-not-found))
        )
        ;; Verify sender is current owner
        (asserts! (is-eq tx-sender current-owner) err-not-token-owner)

        ;; Update price
        (map-set geospatial-assets token-id
            (merge asset { price: new-price })
        )

        (ok true)
    )
)

;; Verify data provider (only contract owner)
(define-public (verify-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set verified-providers provider true))
    )
)

;; Unverify data provider (only contract owner)
(define-public (unverify-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set verified-providers provider false))
    )
)

;; Update platform fee (only contract owner)
(define-public (update-platform-fee (new-fee-percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee-percentage u1000) err-invalid-parameters) ;; Max 10%
        (ok (var-set platform-fee-percentage new-fee-percentage))
    )
)

;; read only functions
;;

;; Get asset details
(define-read-only (get-asset (token-id uint))
    (ok (map-get? geospatial-assets token-id))
)

;; Get asset owner
(define-read-only (get-asset-owner (token-id uint))
    (ok (nft-get-owner? geospatial-ip token-id))
)

;; Get license details
(define-read-only (get-license (token-id uint) (licensee principal))
    (ok (map-get? licenses { token-id: token-id, licensee: licensee }))
)

;; Check if license is valid
(define-read-only (is-license-valid (token-id uint) (licensee principal))
    (match (map-get? licenses { token-id: token-id, licensee: licensee })
        license (ok (and
            (get active license)
            (< stacks-block-height (get expires-at license))
        ))
        (ok false)
    )
)

;; Get ownership history entry
(define-read-only (get-ownership-history (token-id uint) (index uint))
    (ok (map-get? ownership-history { token-id: token-id, index: index }))
)

;; Get transfer count for token
(define-read-only (get-transfer-count (token-id uint))
    (ok (default-to u0 (map-get? transfer-count token-id)))
)

;; Check if provider is verified
(define-read-only (is-verified-provider (provider principal))
    (ok (default-to false (map-get? verified-providers provider)))
)

;; Get current token ID nonce
(define-read-only (get-last-token-id)
    (ok (var-get token-id-nonce))
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
    (ok (var-get platform-fee-percentage))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
