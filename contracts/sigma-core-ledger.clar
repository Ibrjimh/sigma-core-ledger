;; Sigma-Core-Ledger - Mathematical precision asset management
;; Users can register assets, establish ownership chains, and build collaborative networks
;; Built with Clarity for enhanced security and decentralized governance


;; ------------------------------------------------------------
;; Core System Error Definitions and Administrative Controls
;; ------------------------------------------------------------
(define-constant MESH-OVERLORD tx-sender)  
(define-constant FAILURE-ASSET-MISSING (err u301))
(define-constant FAILURE-DUPLICATE-DETECTED (err u302)) 
(define-constant FAILURE-INVALID-IDENTIFIER (err u303)) 
(define-constant FAILURE-SIZE-CONSTRAINT (err u304)) 
(define-constant FAILURE-AUTH-MISMATCH (err u305)) 
(define-constant FAILURE-RESTRICTED-ACCESS (err u306))
(define-constant FAILURE-ADMIN-REQUIRED (err u307))
(define-constant FAILURE-OPERATION-BLOCKED (err u308))  

;; Global state tracking variables
(define-data-var quantum-resource-index uint u0)  
(define-data-var mesh-collective-index uint u0)   

;; ------------------------------------------------------------
;; Primary Storage Schema Declarations
;; ------------------------------------------------------------

;; Central quantum resource registry
(define-map quantum-resource-vault
    {resource-uid: uint}  ;; Primary key for unique resource identification
    {
        display-label: (string-ascii 64),           ;; Human readable resource name
        originator-handle: (string-ascii 32),       ;; Identity of original creator
        sovereign-entity: principal,                ;; Current controlling authority
        temporal-span: uint,                        ;; Duration measurement in system units
        genesis-timestamp: uint,                    ;; Block number when resource was born
        taxonomy-class: (string-ascii 32),          ;; Classification category identifier
        descriptor-array: (list 8 (string-ascii 24))  ;; Searchable metadata tags
    }
)

;; Mesh collective coordination structure
(define-map mesh-collective-registry
    {collective-uid: uint}  ;; Unique collective identifier
    {
        designation: (string-ascii 64),            ;; Collective naming convention
        abstract: (string-ascii 256),              ;; Detailed collective description
        architect: principal,                      ;; Principal who established collective
        thematic-domain: (string-ascii 32),        ;; Domain classification type
        birth-block: uint,                         ;; Block height at collective creation
        modification-block: uint,                  ;; Most recent alteration timestamp
        resource-inventory: uint,                  ;; Count of contained resources
        community-enabled: bool                    ;; Flag for collaborative participation
    }
)

;; Resource access authorization mappings
(define-map quantum-access-matrix
    {resource-uid: uint, observer-entity: principal}  ;; Composite key for access control
    {access-authorized: bool}  ;; Boolean permission state
)

;; Collective membership tracking system
(define-map collective-membership-roster
    {collective-uid: uint, member-entity: principal}  ;; Collective and member composite key
    {
        membership-active: bool,       ;; Current participation status
        enrollment-block: uint,        ;; Block when membership began
        founder-designation: bool      ;; Flag indicating founding member status
    }
)

;; Resource-collective relationship mapping
(define-map collective-resource-bindings
    {collective-uid: uint, resource-uid: uint}  ;; Binding composite key
    {
        binding-agent: principal,     ;; Entity responsible for the binding
        attachment-block: uint        ;; Block height when binding occurred
    }
)

;; Authorization history tracking system
(define-map access-chronology-ledger
    {resource-uid: uint, grantor-entity: principal, beneficiary-entity: principal}  ;; Triple key system
    {
        authorization-block: uint,      ;; Block when access was granted
        termination-block: uint,        ;; Block when access was terminated (zero if active)
        current-validity: bool          ;; Present authorization state
    }
)

;; User evaluation and rating system
(define-map community-assessment-records
    {resource-uid: uint, evaluator-entity: principal}  ;; Resource and evaluator key pair
    {
        quality-score: uint,                         ;; Numerical rating from 1-5 scale
        commentary: (optional (string-ascii 256)),   ;; Optional descriptive feedback
        recent-modification-block: uint,             ;; Most recent update timestamp
        initial-assessment-block: uint               ;; Original evaluation timestamp
    }
)

;; Aggregated assessment metrics storage
(define-map assessment-analytics-vault
    {resource-uid: uint}  ;; Resource identifier key
    {
        total-evaluations: uint,        ;; Sum of all evaluations received
        most-recent-assessment: uint    ;; Block of latest evaluation activity
    }
)

;; Personal curation system counters
(define-map curator-workspace-counters
    {curator-entity: principal}  ;; Curator principal identifier
    {latest-workspace-uid: uint}  ;; Most recently created workspace identifier
)

;; Individual curation workspace definitions
(define-map personal-curation-workspaces
    {curator-entity: principal, workspace-uid: uint}  ;; Curator and workspace composite key
    {
        workspace-title: (string-ascii 64),           ;; Human readable workspace name
        workspace-synopsis: (string-ascii 128),       ;; Detailed workspace description
        creation-timestamp: uint,                     ;; Block when workspace was established
        recent-activity-block: uint,                  ;; Most recent modification timestamp
        contained-resources: uint,                    ;; Number of resources in workspace
        public-visibility: bool                       ;; Workspace accessibility setting
    }
)

;; Workspace content organization mappings
(define-map workspace-resource-inventory
    {workspace-curator: principal, workspace-uid: uint, resource-uid: uint}  ;; Triple key for organization
    {
        addition-timestamp: uint,  ;; Block when resource was added
        sequence-position: uint    ;; Ordering position within workspace
    }
)

;; ------------------------------------------------------------
;; Internal Validation and Utility Operations
;; ------------------------------------------------------------

;; Verifies quantum resource existence in vault
(define-private (quantum-resource-exists (resource-uid uint))
    (is-some (map-get? quantum-resource-vault {resource-uid: resource-uid}))
)

;; Confirms sovereign authority over quantum resource
(define-private (validate-resource-sovereignty (resource-uid uint) (claimant-entity principal))
    (match (map-get? quantum-resource-vault {resource-uid: resource-uid})
        resource-metadata (is-eq (get sovereign-entity resource-metadata) claimant-entity)
        false
    )
)

;; Extracts temporal span value from quantum resource
(define-private (extract-resource-duration (resource-uid uint))
    (default-to u0 
        (get temporal-span 
            (map-get? quantum-resource-vault {resource-uid: resource-uid})
        )
    )
)

;; Validates individual descriptor tag compliance
(define-private (validate-descriptor-tag (tag-element (string-ascii 24)))
    (and 
        (> (len tag-element) u0)
        (< (len tag-element) u25)
    )
)

;; Validates complete descriptor array compliance
(define-private (validate-descriptor-array (tag-collection (list 8 (string-ascii 24))))
    (and
        (> (len tag-collection) u0)
        (<= (len tag-collection) u8)
        (is-eq (len (filter validate-descriptor-tag tag-collection)) (len tag-collection))
    )
)

;; Retrieves most recent workspace identifier for curator
(define-private (fetch-latest-workspace-uid (curator-entity principal))
    (get latest-workspace-uid (default-to {latest-workspace-uid: u0} 
        (map-get? curator-workspace-counters {curator-entity: curator-entity})))
)

;; Transforms resource identifier for bulk processing operations
(define-private (transform-resource-uid (resource-uid uint))
    {resource-uid: resource-uid}
)

;; Processes individual resource for collective integration
(define-private (integrate-resource-to-collective (resource-data {resource-uid: uint}))
    (let
        ((resource-uid (get resource-uid resource-data)))
        (and 
            (quantum-resource-exists resource-uid)
            (map-insert collective-resource-bindings
                {collective-uid: (var-get mesh-collective-index), resource-uid: resource-uid}
                {
                    binding-agent: tx-sender,
                    attachment-block: block-height
                }
            )
        )
    )
)

;; ------------------------------------------------------------
;; Primary Public Interface Operations
;; ------------------------------------------------------------

;; Establishes new quantum resource in vault system
(define-public (establish-quantum-resource 
        (display-label (string-ascii 64))
        (originator-handle (string-ascii 32))
        (temporal-span uint)
        (taxonomy-class (string-ascii 32))
        (descriptor-tags (list 8 (string-ascii 24)))
    )
    (let
        ((fresh-resource-uid (+ (var-get quantum-resource-index) u1)))

        ;; Comprehensive input validation protocol
        (asserts! (and (> (len display-label) u0) (< (len display-label) u65)) FAILURE-INVALID-IDENTIFIER)
        (asserts! (and (> (len originator-handle) u0) (< (len originator-handle) u33)) FAILURE-INVALID-IDENTIFIER)
        (asserts! (and (> temporal-span u0) (< temporal-span u10000)) FAILURE-SIZE-CONSTRAINT)
        (asserts! (and (> (len taxonomy-class) u0) (< (len taxonomy-class) u33)) FAILURE-INVALID-IDENTIFIER)
        (asserts! (validate-descriptor-array descriptor-tags) FAILURE-INVALID-IDENTIFIER)

        ;; Insert resource into quantum vault
        (map-insert quantum-resource-vault
            {resource-uid: fresh-resource-uid}
            {
                display-label: display-label,
                originator-handle: originator-handle,
                sovereign-entity: tx-sender,
                temporal-span: temporal-span,
                genesis-timestamp: block-height,
                taxonomy-class: taxonomy-class,
                descriptor-array: descriptor-tags
            }
        )

        ;; Configure initial access authorization
        (map-insert quantum-access-matrix
            {resource-uid: fresh-resource-uid, observer-entity: tx-sender}
            {access-authorized: true}
        )

        ;; Update system index and return identifier
        (var-set quantum-resource-index fresh-resource-uid)
        (ok fresh-resource-uid)
    )
)

;; Permanently removes quantum resource from vault
(define-public (dissolve-quantum-resource (resource-uid uint))
    (let
        ((resource-metadata (unwrap! (map-get? quantum-resource-vault {resource-uid: resource-uid}) FAILURE-ASSET-MISSING)))

        ;; Authorization and existence validation
        (asserts! (quantum-resource-exists resource-uid) FAILURE-ASSET-MISSING)
        (asserts! (is-eq (get sovereign-entity resource-metadata) tx-sender) FAILURE-AUTH-MISMATCH)

        ;; Execute complete resource removal
        (map-delete quantum-resource-vault {resource-uid: resource-uid})
        (map-delete quantum-access-matrix {resource-uid: resource-uid, observer-entity: tx-sender})
        (ok true)
    )
)

;; Transfers sovereign control to new entity
(define-public (transfer-resource-sovereignty (resource-uid uint) (successor-entity principal))
    (let
        ((resource-metadata (unwrap! (map-get? quantum-resource-vault {resource-uid: resource-uid}) FAILURE-ASSET-MISSING)))

        ;; Comprehensive validation protocol
        (asserts! (quantum-resource-exists resource-uid) FAILURE-ASSET-MISSING)
        (asserts! (is-eq (get sovereign-entity resource-metadata) tx-sender) FAILURE-AUTH-MISMATCH)

        ;; Execute sovereignty transfer
        (map-set quantum-resource-vault
            {resource-uid: resource-uid}
            (merge resource-metadata {sovereign-entity: successor-entity})
        )
        (ok true)
    )
)

;; Modifies quantum resource metadata parameters
(define-public (modify-resource-metadata 
        (resource-uid uint) 
        (revised-label (string-ascii 64)) 
        (revised-duration uint) 
        (revised-classification (string-ascii 32)) 
        (revised-descriptors (list 8 (string-ascii 24)))
    )
    (let
        ((resource-metadata (unwrap! (map-get? quantum-resource-vault {resource-uid: resource-uid}) FAILURE-ASSET-MISSING)))

        ;; Validation and authorization checks
        (asserts! (quantum-resource-exists resource-uid) FAILURE-ASSET-MISSING)
        (asserts! (is-eq (get sovereign-entity resource-metadata) tx-sender) FAILURE-AUTH-MISMATCH)
        (asserts! (and (> (len revised-label) u0) (< (len revised-label) u65)) FAILURE-INVALID-IDENTIFIER)
        (asserts! (and (> revised-duration u0) (< revised-duration u10000)) FAILURE-SIZE-CONSTRAINT)
        (asserts! (and (> (len revised-classification) u0) (< (len revised-classification) u33)) FAILURE-INVALID-IDENTIFIER)
        (asserts! (validate-descriptor-array revised-descriptors) FAILURE-INVALID-IDENTIFIER)

        ;; Apply metadata modifications
        (map-set quantum-resource-vault
            {resource-uid: resource-uid}
            (merge resource-metadata {
                display-label: revised-label,
                temporal-span: revised-duration,
                taxonomy-class: revised-classification,
                descriptor-array: revised-descriptors
            })
        )
        (ok true)
    )
)

;; Integrates resource into personal curation workspace
(define-public (integrate-workspace-resource 
        (workspace-uid uint)
        (resource-uid uint)
    )
    (let
        ((workspace-metadata (unwrap! (map-get? personal-curation-workspaces {curator-entity: tx-sender, workspace-uid: workspace-uid}) FAILURE-ASSET-MISSING))
         (resource-metadata (unwrap! (map-get? quantum-resource-vault {resource-uid: resource-uid}) FAILURE-ASSET-MISSING))
         (observer-privileges (default-to {access-authorized: false} (map-get? quantum-access-matrix {resource-uid: resource-uid, observer-entity: tx-sender}))))

        ;; Comprehensive validation protocol
        (asserts! (quantum-resource-exists resource-uid) FAILURE-ASSET-MISSING)
        (asserts! (or 
                    (is-eq (get sovereign-entity resource-metadata) tx-sender)
                    (get access-authorized observer-privileges)
                  ) 
                FAILURE-RESTRICTED-ACCESS)

        ;; Prevent duplicate workspace entries
        (asserts! (is-none (map-get? workspace-resource-inventory {workspace-curator: tx-sender, workspace-uid: workspace-uid, resource-uid: resource-uid})) 
                 FAILURE-DUPLICATE-DETECTED)

        (ok true)
    )
)

;; Establishes access authorization for external entity
(define-public (establish-resource-access 
        (resource-uid uint)
        (beneficiary-entity principal)
    )
    (let
        ((resource-metadata (unwrap! (map-get? quantum-resource-vault {resource-uid: resource-uid}) FAILURE-ASSET-MISSING)))

        ;; Authorization validation protocol
        (asserts! (quantum-resource-exists resource-uid) FAILURE-ASSET-MISSING)
        (asserts! (is-eq (get sovereign-entity resource-metadata) tx-sender) FAILURE-AUTH-MISMATCH)
        (asserts! (not (is-eq tx-sender beneficiary-entity)) FAILURE-INVALID-IDENTIFIER)

        ;; Verify no existing authorization exists
        (asserts! (is-none (map-get? quantum-access-matrix {resource-uid: resource-uid, observer-entity: beneficiary-entity})) 
                 FAILURE-DUPLICATE-DETECTED)

        ;; Create access authorization
        (map-insert quantum-access-matrix
            {resource-uid: resource-uid, observer-entity: beneficiary-entity}
            {access-authorized: true}
        )

        ;; Document authorization chronology
        (map-insert access-chronology-ledger
            {resource-uid: resource-uid, grantor-entity: tx-sender, beneficiary-entity: beneficiary-entity}
            {
                authorization-block: block-height,
                termination-block: u0,
                current-validity: true
            }
        )

        (ok true)
    )
)

;; Terminates previously established access authorization
(define-public (terminate-resource-access 
        (resource-uid uint)
        (target-entity principal)
    )
    (let
        ((resource-metadata (unwrap! (map-get? quantum-resource-vault {resource-uid: resource-uid}) FAILURE-ASSET-MISSING))
         (chronology-record (unwrap! (map-get? access-chronology-ledger {resource-uid: resource-uid, grantor-entity: tx-sender, beneficiary-entity: target-entity}) FAILURE-ASSET-MISSING)))

        ;; Validation and authorization protocol
        (asserts! (quantum-resource-exists resource-uid) FAILURE-ASSET-MISSING)
        (asserts! (is-eq (get sovereign-entity resource-metadata) tx-sender) FAILURE-AUTH-MISMATCH)
        (asserts! (get current-validity chronology-record) FAILURE-RESTRICTED-ACCESS)

        (ok true)
    )
)

;; Records community assessment for quantum resource
(define-public (record-community-assessment 
        (resource-uid uint)
        (quality-rating uint)
        (evaluation-notes (optional (string-ascii 256)))
    )
    (let
        ((resource-metadata (unwrap! (map-get? quantum-resource-vault {resource-uid: resource-uid}) FAILURE-ASSET-MISSING))
         (observer-privileges (default-to {access-authorized: false} (map-get? quantum-access-matrix {resource-uid: resource-uid, observer-entity: tx-sender})))
         (prior-assessment (map-get? community-assessment-records {resource-uid: resource-uid, evaluator-entity: tx-sender})))

        ;; Comprehensive validation protocol
        (asserts! (quantum-resource-exists resource-uid) FAILURE-ASSET-MISSING)
        (asserts! (or 
                    (is-eq (get sovereign-entity resource-metadata) tx-sender)
                    (get access-authorized observer-privileges)
                  ) 
                FAILURE-RESTRICTED-ACCESS)
        (asserts! (and (>= quality-rating u1) (<= quality-rating u5)) FAILURE-INVALID-IDENTIFIER)

        ;; Validate evaluation notes constraints if provided
        (if (is-some evaluation-notes)
            (asserts! (and 
                        (> (len (default-to "" evaluation-notes)) u0) 
                        (< (len (default-to "" evaluation-notes)) u257)
                      ) 
                    FAILURE-INVALID-IDENTIFIER)
            true
        )

        ;; Process assessment storage or update
        (if (is-some prior-assessment)
            ;; Update existing assessment record
            (map-set community-assessment-records
                {resource-uid: resource-uid, evaluator-entity: tx-sender}
                {
                    quality-score: quality-rating,
                    commentary: evaluation-notes,
                    recent-modification-block: block-height,
                    initial-assessment-block: (get initial-assessment-block (unwrap! prior-assessment FAILURE-ASSET-MISSING))
                }
            )
            ;; Create new assessment record
            (map-insert community-assessment-records
                {resource-uid: resource-uid, evaluator-entity: tx-sender}
                {
                    quality-score: quality-rating,
                    commentary: evaluation-notes,
                    recent-modification-block: block-height,
                    initial-assessment-block: block-height
                }
            )
        )

        ;; Update aggregated assessment analytics
        (match (map-get? assessment-analytics-vault {resource-uid: resource-uid})
            existing-analytics (map-set assessment-analytics-vault
                {resource-uid: resource-uid}
                (merge existing-analytics {
                    total-evaluations: (if (is-some prior-assessment) 
                                          (get total-evaluations existing-analytics) 
                                          (+ (get total-evaluations existing-analytics) u1)),
                    most-recent-assessment: block-height
                })
            )
            (map-insert assessment-analytics-vault
                {resource-uid: resource-uid}
                {
                    total-evaluations: u1,
                    most-recent-assessment: block-height
                }
            )
        )

        (ok true)
    )
)

;; Constructs thematic mesh collective with integrated resources
(define-public (construct-thematic-collective
        (collective-designation (string-ascii 64))
        (collective-abstract (string-ascii 256))
        (domain-classification (string-ascii 32))
        (foundation-resources (list 20 uint))
        (community-participation bool)
    )
    (let
        ((fresh-collective-uid (+ (var-get mesh-collective-index) u1))
         (verified-resources (filter quantum-resource-exists foundation-resources)))

        ;; Input validation protocol
        (asserts! (and (> (len collective-designation) u0) (< (len collective-designation) u65)) FAILURE-INVALID-IDENTIFIER)
        (asserts! (and (> (len collective-abstract) u0) (< (len collective-abstract) u257)) FAILURE-INVALID-IDENTIFIER)
        (asserts! (and (> (len domain-classification) u0) (< (len domain-classification) u33)) FAILURE-INVALID-IDENTIFIER)

        ;; Establish architect membership record
        (map-insert collective-membership-roster
            {collective-uid: fresh-collective-uid, member-entity: tx-sender}
            {
                membership-active: true,
                enrollment-block: block-height,
                founder-designation: true
            }
        )

        ;; Process verified resource integration
        (map integrate-resource-to-collective (map transform-resource-uid verified-resources))

        ;; Update collective index counter
        (var-set mesh-collective-index fresh-collective-uid)

        (ok fresh-collective-uid)
    )
)

