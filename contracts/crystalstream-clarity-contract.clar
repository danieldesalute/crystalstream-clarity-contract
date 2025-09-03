;; CrystalStream - Crystalline flow management and Advanced Digital Asset Orchestration Protocol
;; 
;; Implements decentralized framework for digital asset stewardship and collaborative curation
;; Enables registration of digital assets, rights management, and community-driven collections
;; Engineered with Clarity for maximum transparency and reliability

;; ------------------------------------------------------------
;; Global Registry Counters
;; ------------------------------------------------------------
(define-data-var master-archive-counter uint u0)      ;; Total registered digital assets counter
(define-data-var collective-network-counter uint u0)  ;; Total community collections counter

;; ------------------------------------------------------------
;; Protocol Error Definitions
;; ------------------------------------------------------------
(define-constant ERR-DURATION-BOUNDS (err u304))      ;; Invalid asset duration parameters
(define-constant ERR-ACCESS-DENIED (err u305))        ;; Unauthorized operation attempt
(define-constant ERR-PRIVILEGE-DENIED (err u306))     ;; Insufficient access privileges
(define-constant ERR-ADMIN-ONLY (err u307))           ;; Administrative privileges required
(define-constant ERR-FORBIDDEN-ACTION (err u308))     ;; Prohibited system operation
(define-constant ERR-MISSING-ASSET (err u301))        ;; Referenced asset does not exist
(define-constant ERR-DUPLICATE-ASSET (err u302))      ;; Asset already exists in system
(define-constant ERR-INVALID-IDENTIFIER (err u303))   ;; Invalid naming parameters
(define-constant VAULT-ADMINISTRATOR tx-sender)       ;; System administrator designation

;; ------------------------------------------------------------
;; Asset Management Data Structures
;; ------------------------------------------------------------

;; Primary digital asset registry
(define-map digital-asset-archive
    {asset-key: uint}  ;; Primary asset identifier
    {
        title-designation: (string-ascii 64),     ;; Asset title
        creator-identity: (string-ascii 32),      ;; Creator identification
        ownership-principal: principal,           ;; Current owner address
        duration-metrics: uint,                   ;; Asset duration in seconds
        genesis-block: uint,                      ;; Registration block height
        classification-tag: (string-ascii 32),   ;; Asset category
        metadata-descriptors: (list 8 (string-ascii 24))  ;; Asset metadata tags
    }
)

;; Access control matrix
(define-map privilege-management-matrix
    {asset-reference: uint, accessor-principal: principal}  ;; Asset and user mapping
    {permission-status: bool}  ;; Access permission state
)

;; Curatorial collection registry
(define-map curator-portfolio-registry
    {portfolio-owner: principal, portfolio-index: uint}  ;; Owner and collection mapping
    {
        portfolio-name: (string-ascii 64),      ;; Collection name
        portfolio-synopsis: (string-ascii 128), ;; Collection description
        establishment-block: uint,              ;; Creation timestamp
        last-update-block: uint,                ;; Last modification timestamp
        asset-quantity: uint,                   ;; Number of assets
        public-visibility: bool                 ;; Public access flag
    }
)

;; Portfolio asset relationships
(define-map portfolio-asset-linkage
    {portfolio-curator: principal, portfolio-index: uint, linked-asset: uint}  ;; Linkage mapping
    {
        linkage-timestamp: uint,    ;; When asset was linked
        ordering-position: uint     ;; Position within portfolio
    }
)

;; Community collective networks
(define-map community-collective-networks
    {network-identifier: uint}  ;; Network ID
    {
        network-designation: (string-ascii 64),    ;; Network name
        network-manifesto: (string-ascii 256),     ;; Network description
        network-architect: principal,              ;; Network creator
        thematic-classification: (string-ascii 32), ;; Network theme
        inception-timestamp: uint,                 ;; Creation block
        evolution-timestamp: uint,                 ;; Last update block
        affiliated-assets: uint,                   ;; Asset count
        collaborative-framework: bool              ;; Collaboration enabled
    }
)

;; Network membership tracking
(define-map network-affiliation-roster
    {network-ref: uint, affiliate-principal: principal}  ;; Network and member mapping
    {
        membership-active: bool,    ;; Active membership status
        enrollment-timestamp: uint, ;; Joining block height
        architect-privileges: bool  ;; Founder privileges
    }
)

;; Network asset integration mapping
(define-map network-asset-integration
    {network-ref: uint, integrated-asset: uint}  ;; Network and asset mapping
    {
        integrator-principal: principal, ;; Who added the asset
        integration-timestamp: uint      ;; When asset was integrated
    }
)

;; Curator collection tracking
(define-map curator-registry-trackers
    {curator-identity: principal}  ;; Curator principal
    {current-portfolio-index: uint}  ;; Latest portfolio number
)

;; Asset evaluation system
(define-map asset-evaluation-matrix
    {evaluated-asset: uint, evaluator-identity: principal}  ;; Asset and evaluator mapping
    {
        evaluation-score: uint,                        ;; Rating value
        evaluation-notes: (optional (string-ascii 256)), ;; Optional feedback
        assessment-timestamp: uint,                    ;; Last update block
        initial-assessment-timestamp: uint             ;; First evaluation block
    }
)

;; Evaluation analytics aggregation
(define-map evaluation-analytics-registry
    {analytics-asset: uint}  ;; Asset identifier
    {
        total-evaluations: uint,        ;; Count of evaluations
        latest-evaluation-timestamp: uint ;; Most recent evaluation block
    }
)

;; Permission history tracking
(define-map access-chronology-ledger
    {tracked-asset: uint, permission-grantor: principal, permission-recipient: principal}  ;; Permission tracking key
    {
        permission-granted-timestamp: uint,  ;; Grant block height
        permission-revoked-timestamp: uint,  ;; Revocation block height
        permission-currently-active: bool    ;; Current permission state
    }
)

;; ------------------------------------------------------------
;; Internal Validation Functions
;; ------------------------------------------------------------

;; Confirms asset existence in registry
(define-private (verify-asset-existence (target-asset uint))
    (is-some (map-get? digital-asset-archive {asset-key: target-asset}))
)

;; Validates ownership credentials
(define-private (confirm-ownership-rights (target-asset uint) (claimant principal))
    (match (map-get? digital-asset-archive {asset-key: target-asset})
        asset-record (is-eq (get ownership-principal asset-record) claimant)
        false
    )
)

;; Extracts asset duration information
(define-private (extract-asset-duration (target-asset uint))
    (default-to u0 
        (get duration-metrics 
            (map-get? digital-asset-archive {asset-key: target-asset})
        )
    )
)

;; Validates metadata descriptor format
(define-private (validate-descriptor-format (descriptor (string-ascii 24)))
    (and 
        (> (len descriptor) u0)
        (< (len descriptor) u25)
    )
)

;; Validates complete descriptor collection
(define-private (validate-descriptor-collection (descriptor-set (list 8 (string-ascii 24))))
    (and
        (> (len descriptor-set) u0)
        (<= (len descriptor-set) u8)
        (is-eq (len (filter validate-descriptor-format descriptor-set)) (len descriptor-set))
    )
)

;; Retrieves current portfolio index for curator
(define-private (fetch-current-portfolio-index (curator-identity principal))
    (get current-portfolio-index (default-to {current-portfolio-index: u0} 
        (map-get? curator-registry-trackers {curator-identity: curator-identity})))
)

;; Prepares asset data for batch processing
(define-private (format-asset-for-processing (target-asset uint))
    {processed-asset: target-asset}
)

;; Integrates asset into network during batch operations
(define-private (execute-network-asset-integration (asset-bundle {processed-asset: uint}))
    (let
        ((processed-asset (get processed-asset asset-bundle)))
        (and 
            (verify-asset-existence processed-asset)
            (map-insert network-asset-integration
                {network-ref: (var-get collective-network-counter), integrated-asset: processed-asset}
                {
                    integrator-principal: tx-sender,
                    integration-timestamp: block-height
                }
            )
        )
    )
)

;; ------------------------------------------------------------
;; Core Protocol Operations
;; ------------------------------------------------------------

;; Registers new digital asset in the vault
(define-public (initialize-digital-asset 
        (asset-title (string-ascii 64))
        (creator-name (string-ascii 32))
        (duration-seconds uint)
        (thematic-category (string-ascii 32))
        (metadata-tags (list 8 (string-ascii 24)))
    )
    (let
        ((fresh-asset-id (+ (var-get master-archive-counter) u1)))

        ;; Parameter validation checks
        (asserts! (and (> (len asset-title) u0) (< (len asset-title) u65)) ERR-INVALID-IDENTIFIER)
        (asserts! (and (> (len creator-name) u0) (< (len creator-name) u33)) ERR-INVALID-IDENTIFIER)
        (asserts! (and (> duration-seconds u0) (< duration-seconds u10000)) ERR-DURATION-BOUNDS)
        (asserts! (and (> (len thematic-category) u0) (< (len thematic-category) u33)) ERR-INVALID-IDENTIFIER)
        (asserts! (validate-descriptor-collection metadata-tags) ERR-INVALID-IDENTIFIER)

        ;; Create asset record in registry
        (map-insert digital-asset-archive
            {asset-key: fresh-asset-id}
            {
                title-designation: asset-title,
                creator-identity: creator-name,
                ownership-principal: tx-sender,
                duration-metrics: duration-seconds,
                genesis-block: block-height,
                classification-tag: thematic-category,
                metadata-descriptors: metadata-tags
            }
        )

        ;; Establish owner access privileges
        (map-insert privilege-management-matrix
            {asset-reference: fresh-asset-id, accessor-principal: tx-sender}
            {permission-status: true}
        )

        ;; Increment registry counter and return asset ID
        (var-set master-archive-counter fresh-asset-id)
        (ok fresh-asset-id)
    )
)

;; Removes asset from vault registry
(define-public (purge-digital-asset (target-asset uint))
    (let
        ((asset-record (unwrap! (map-get? digital-asset-archive {asset-key: target-asset}) ERR-MISSING-ASSET)))

        ;; Authorization validation
        (asserts! (verify-asset-existence target-asset) ERR-MISSING-ASSET)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERR-ACCESS-DENIED)

        ;; Execute asset removal
        (map-delete digital-asset-archive {asset-key: target-asset})
        (map-delete privilege-management-matrix {asset-reference: target-asset, accessor-principal: tx-sender})
        (ok true)
    )
)

;; Transfers asset ownership to new principal
(define-public (execute-ownership-transfer (target-asset uint) (successor-principal principal))
    (let
        ((asset-record (unwrap! (map-get? digital-asset-archive {asset-key: target-asset}) ERR-MISSING-ASSET)))

        ;; Authorization and existence validation
        (asserts! (verify-asset-existence target-asset) ERR-MISSING-ASSET)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERR-ACCESS-DENIED)

        ;; Execute ownership transfer
        (map-set digital-asset-archive
            {asset-key: target-asset}
            (merge asset-record {ownership-principal: successor-principal})
        )
        (ok true)
    )
)

;; Modifies existing asset metadata
(define-public (revise-asset-metadata 
        (target-asset uint) 
        (revised-title (string-ascii 64)) 
        (revised-duration uint) 
        (revised-category (string-ascii 32)) 
        (revised-descriptors (list 8 (string-ascii 24)))
    )
    (let
        ((asset-record (unwrap! (map-get? digital-asset-archive {asset-key: target-asset}) ERR-MISSING-ASSET)))

        ;; Authorization and parameter validation
        (asserts! (verify-asset-existence target-asset) ERR-MISSING-ASSET)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERR-ACCESS-DENIED)
        (asserts! (and (> (len revised-title) u0) (< (len revised-title) u65)) ERR-INVALID-IDENTIFIER)
        (asserts! (and (> revised-duration u0) (< revised-duration u10000)) ERR-DURATION-BOUNDS)
        (asserts! (and (> (len revised-category) u0) (< (len revised-category) u33)) ERR-INVALID-IDENTIFIER)
        (asserts! (validate-descriptor-collection revised-descriptors) ERR-INVALID-IDENTIFIER)

        ;; Apply metadata revisions
        (map-set digital-asset-archive
            {asset-key: target-asset}
            (merge asset-record {
                title-designation: revised-title,
                duration-metrics: revised-duration,
                classification-tag: revised-category,
                metadata-descriptors: revised-descriptors
            })
        )
        (ok true)
    )
)

;; Integrates asset into personal portfolio
(define-public (integrate-portfolio-asset 
        (target-portfolio uint)
        (selected-asset uint)
    )
    (let
        ((portfolio-record (unwrap! (map-get? curator-portfolio-registry {portfolio-owner: tx-sender, portfolio-index: target-portfolio}) ERR-MISSING-ASSET))
         (asset-record (unwrap! (map-get? digital-asset-archive {asset-key: selected-asset}) ERR-MISSING-ASSET))
         (accessor-permissions (default-to {permission-status: false} (map-get? privilege-management-matrix {asset-reference: selected-asset, accessor-principal: tx-sender}))))

        ;; Existence and permission validation
        (asserts! (verify-asset-existence selected-asset) ERR-MISSING-ASSET)
        (asserts! (or 
                    (is-eq (get ownership-principal asset-record) tx-sender)
                    (get permission-status accessor-permissions)
                  ) 
                ERR-PRIVILEGE-DENIED)

        ;; Prevent duplicate portfolio entries
        (asserts! (is-none (map-get? portfolio-asset-linkage {portfolio-curator: tx-sender, portfolio-index: target-portfolio, linked-asset: selected-asset})) 
                 ERR-DUPLICATE-ASSET)

        (ok true)
    )
)

;; Establishes access permissions for external users
(define-public (establish-access-authorization 
        (target-asset uint)
        (beneficiary-principal principal)
    )
    (let
        ((asset-record (unwrap! (map-get? digital-asset-archive {asset-key: target-asset}) ERR-MISSING-ASSET)))

        ;; Ownership and identity validation
        (asserts! (verify-asset-existence target-asset) ERR-MISSING-ASSET)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERR-ACCESS-DENIED)
        (asserts! (not (is-eq tx-sender beneficiary-principal)) ERR-INVALID-IDENTIFIER)

        ;; Prevent duplicate permission grants
        (asserts! (is-none (map-get? privilege-management-matrix {asset-reference: target-asset, accessor-principal: beneficiary-principal})) 
                 ERR-DUPLICATE-ASSET)

        ;; Create access authorization
        (map-insert privilege-management-matrix
            {asset-reference: target-asset, accessor-principal: beneficiary-principal}
            {permission-status: true}
        )

        ;; Document permission grant in chronology
        (map-insert access-chronology-ledger
            {tracked-asset: target-asset, permission-grantor: tx-sender, permission-recipient: beneficiary-principal}
            {
                permission-granted-timestamp: block-height,
                permission-revoked-timestamp: u0,
                permission-currently-active: true
            }
        )

        (ok true)
    )
)

;; Revokes previously granted access permissions
(define-public (terminate-access-authorization 
        (target-asset uint)
        (target-recipient principal)
    )
    (let
        ((asset-record (unwrap! (map-get? digital-asset-archive {asset-key: target-asset}) ERR-MISSING-ASSET))
         (permission-history (unwrap! (map-get? access-chronology-ledger {tracked-asset: target-asset, permission-grantor: tx-sender, permission-recipient: target-recipient}) ERR-MISSING-ASSET)))

        ;; Authorization and state validation
        (asserts! (verify-asset-existence target-asset) ERR-MISSING-ASSET)
        (asserts! (is-eq (get ownership-principal asset-record) tx-sender) ERR-ACCESS-DENIED)
        (asserts! (get permission-currently-active permission-history) ERR-PRIVILEGE-DENIED)

        (ok true)
    )
)

;; Records user evaluation for assets
(define-public (register-asset-evaluation 
        (evaluated-asset uint)
        (assessment-score uint)
        (evaluation-commentary (optional (string-ascii 256)))
    )
    (let
        ((asset-record (unwrap! (map-get? digital-asset-archive {asset-key: evaluated-asset}) ERR-MISSING-ASSET))
         (accessor-permissions (default-to {permission-status: false} (map-get? privilege-management-matrix {asset-reference: evaluated-asset, accessor-principal: tx-sender})))
         (previous-evaluation (map-get? asset-evaluation-matrix {evaluated-asset: evaluated-asset, evaluator-identity: tx-sender})))

        ;; Access and parameter validation
        (asserts! (verify-asset-existence evaluated-asset) ERR-MISSING-ASSET)
        (asserts! (or 
                    (is-eq (get ownership-principal asset-record) tx-sender)
                    (get permission-status accessor-permissions)
                  ) 
                ERR-PRIVILEGE-DENIED)
        (asserts! (and (>= assessment-score u1) (<= assessment-score u5)) ERR-INVALID-IDENTIFIER)

        ;; Commentary length validation when provided
        (if (is-some evaluation-commentary)
            (asserts! (and 
                        (> (len (default-to "" evaluation-commentary)) u0) 
                        (< (len (default-to "" evaluation-commentary)) u257)
                      ) 
                    ERR-INVALID-IDENTIFIER)
            true
        )

        ;; Process evaluation submission
        (if (is-some previous-evaluation)
            ;; Update existing evaluation record
            (map-set asset-evaluation-matrix
                {evaluated-asset: evaluated-asset, evaluator-identity: tx-sender}
                {
                    evaluation-score: assessment-score,
                    evaluation-notes: evaluation-commentary,
                    assessment-timestamp: block-height,
                    initial-assessment-timestamp: (get initial-assessment-timestamp (unwrap! previous-evaluation ERR-MISSING-ASSET))
                }
            )
            ;; Create new evaluation record
            (map-insert asset-evaluation-matrix
                {evaluated-asset: evaluated-asset, evaluator-identity: tx-sender}
                {
                    evaluation-score: assessment-score,
                    evaluation-notes: evaluation-commentary,
                    assessment-timestamp: block-height,
                    initial-assessment-timestamp: block-height
                }
            )
        )

        ;; Update evaluation analytics
        (match (map-get? evaluation-analytics-registry {analytics-asset: evaluated-asset})
            current-analytics (map-set evaluation-analytics-registry
                {analytics-asset: evaluated-asset}
                (merge current-analytics {
                    total-evaluations: (if (is-some previous-evaluation) 
                                      (get total-evaluations current-analytics) 
                                      (+ (get total-evaluations current-analytics) u1)),
                    latest-evaluation-timestamp: block-height
                })
            )
            (map-insert evaluation-analytics-registry
                {analytics-asset: evaluated-asset}
                {
                    total-evaluations: u1,
                    latest-evaluation-timestamp: block-height
                }
            )
        )

        (ok true)
    )
)

;; Creates specialized community collective network
(define-public (forge-community-collective
        (network-title (string-ascii 64))
        (network-description (string-ascii 256))
        (thematic-style (string-ascii 32))
        (founding-assets (list 20 uint))
        (collaboration-enabled bool)
    )
    (let
        ((fresh-network-id (+ (var-get collective-network-counter) u1))
         (validated-assets (filter verify-asset-existence founding-assets)))

        ;; Input parameter validation
        (asserts! (and (> (len network-title) u0) (< (len network-title) u65)) ERR-INVALID-IDENTIFIER)
        (asserts! (and (> (len network-description) u0) (< (len network-description) u257)) ERR-INVALID-IDENTIFIER)
        (asserts! (and (> (len thematic-style) u0) (< (len thematic-style) u33)) ERR-INVALID-IDENTIFIER)

        ;; Register network architect as founding member
        (map-insert network-affiliation-roster
            {network-ref: fresh-network-id, affiliate-principal: tx-sender}
            {
                membership-active: true,
                enrollment-timestamp: block-height,
                architect-privileges: true
            }
        )

        ;; Process validated assets for network integration
        (map execute-network-asset-integration (map format-asset-for-processing validated-assets))

        ;; Update collective network counter
        (var-set collective-network-counter fresh-network-id)

        (ok fresh-network-id)
    )
)

;; Retrieves complete asset information
(define-read-only (fetch-asset-details (asset-identifier uint))
    (map-get? digital-asset-archive {asset-key: asset-identifier})
)

;; Checks access permissions for specific user
(define-read-only (verify-access-credentials (asset-identifier uint) (user-principal principal))
    (default-to {permission-status: false} 
        (map-get? privilege-management-matrix {asset-reference: asset-identifier, accessor-principal: user-principal}))
)

;; Retrieves portfolio information
(define-read-only (fetch-portfolio-details (curator-principal principal) (portfolio-index uint))
    (map-get? curator-portfolio-registry {portfolio-owner: curator-principal, portfolio-index: portfolio-index})
)

;; Retrieves network information
(define-read-only (fetch-network-details (network-identifier uint))
    (map-get? community-collective-networks {network-identifier: network-identifier})
)

;; Returns current system statistics
(define-read-only (retrieve-system-metrics)
    {
        total-registered-assets: (var-get master-archive-counter),
        total-community-networks: (var-get collective-network-counter),
        system-administrator: VAULT-ADMINISTRATOR
    }
)

;; Retrieves asset evaluation data
(define-read-only (fetch-evaluation-data (asset-identifier uint) (evaluator-principal principal))
    (map-get? asset-evaluation-matrix {evaluated-asset: asset-identifier, evaluator-identity: evaluator-principal})
)

;; Returns aggregated evaluation statistics
(define-read-only (fetch-evaluation-analytics (asset-identifier uint))
    (map-get? evaluation-analytics-registry {analytics-asset: asset-identifier})
)

;; Checks network membership status
(define-read-only (verify-network-membership (network-identifier uint) (member-principal principal))
    (default-to {membership-active: false, enrollment-timestamp: u0, architect-privileges: false}
        (map-get? network-affiliation-roster {network-ref: network-identifier, affiliate-principal: member-principal}))
)

;; Retrieves permission chronology
(define-read-only (fetch-permission-chronology (asset-identifier uint) (grantor-principal principal) (recipient-principal principal))
    (map-get? access-chronology-ledger {tracked-asset: asset-identifier, permission-grantor: grantor-principal, permission-recipient: recipient-principal})
)

