;; Morphological Specimen Ledger Protocol
;; Decentralized system for managing botanical collections with cryptographic verification
;; Enables secure tracking of biological specimens across distributed research networks
;; Implements comprehensive access controls and collaborative research frameworks

;; ===============================
;; ERROR CODE DEFINITIONS
;; ===============================

;; System access violations and operational failures
(define-constant ERR_UNAUTHORIZED_ACCESS (err u700))
(define-constant ERR_INVALID_SPECIMEN_DATA (err u701))
(define-constant ERR_DUPLICATE_REGISTRATION (err u702))
(define-constant ERR_INVALID_NOMENCLATURE_FORMAT (err u703))
(define-constant ERR_MORPHOMETRIC_OUT_OF_BOUNDS (err u704))
(define-constant ERR_ACCESS_DENIED (err u705))

;; ===============================
;; SYSTEM CONFIGURATION
;; ===============================

;; Protocol administrator with supreme governance authority
(define-constant SYSTEM_ADMINISTRATOR tx-sender)

;; Global specimen tracking counter for unique identification
(define-data-var global-specimen-counter uint u0)

;; ===============================
;; PRIMARY STORAGE STRUCTURES
;; ===============================

;; Comprehensive specimen metadata repository
;; Contains all essential biological and taxonomic information
(define-map specimen-database
  { specimen-id: uint }
  {
    scientific-designation: (string-ascii 80),
    collection-curator: principal,
    measurement-data: uint,
    registration-block: uint,
    research-notes: (string-ascii 256),
    genetic-identifiers: (list 8 (string-ascii 40))
  }
)

;; Research collaboration access control matrix
;; Manages permissions for inter-institutional specimen sharing
(define-map research-permissions
  { specimen-id: uint, researcher: principal }
  { access-granted: bool }
)

;; ===============================
;; INTERNAL VALIDATION MECHANISMS
;; ===============================

;; Verifies specimen record existence in primary database
;; Returns boolean indicating presence of specified specimen
(define-private (specimen-record-exists (specimen-id uint))
  (is-some (map-get? specimen-database { specimen-id: specimen-id }))
)

;; Validates genetic marker data according to molecular standards
;; Ensures conformity with international genetic nomenclature protocols
(define-private (validate-genetic-markers (marker-list (list 8 (string-ascii 40))))
  (and
    (> (len marker-list) u0)
    (<= (len marker-list) u8)
    (is-eq (len (filter validate-individual-marker marker-list)) (len marker-list))
  )
)

;; Confirms curatorial authority over specified specimen record
;; Authenticates user identity against registered collection curator
(define-private (confirm-curatorial-authority (specimen-id uint) (curator principal))
  (match (map-get? specimen-database { specimen-id: specimen-id })
    specimen-record (is-eq (get collection-curator specimen-record) curator)
    false
  )
)

;; Extracts morphometric measurement from specimen database
;; Provides safe access to quantitative biological data
(define-private (retrieve-measurement-value (specimen-id uint))
  (default-to u0 
    (get measurement-data 
      (map-get? specimen-database { specimen-id: specimen-id })
    )
  )
)

;; Validates individual genetic marker format and content
;; Ensures compliance with molecular biology data standards
(define-private (validate-individual-marker (marker (string-ascii 40)))
  (and 
    (> (len marker) u0)
    (< (len marker) u41)
  )
)

;; ===============================
;; PUBLIC QUERY INTERFACES
;; ===============================

;; Generates comprehensive specimen information display
;; Provides formatted output for research visualization systems
(define-public (display-specimen-details (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-database { specimen-id: specimen-id }) ERR_INVALID_SPECIMEN_DATA))
    )
    ;; Assemble complete specimen information package
    (ok {
      display-type: "Complete Specimen Record",
      scientific-designation: (get scientific-designation specimen-record),
      collection-curator: (get collection-curator specimen-record),
      research-notes: (get research-notes specimen-record),
      genetic-identifiers: (get genetic-identifiers specimen-record)
    })
  )
)

;; Efficient specimen data retrieval for basic operations
;; Optimized for high-frequency access patterns
(define-public (fetch-basic-specimen-info (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-database { specimen-id: specimen-id }) ERR_INVALID_SPECIMEN_DATA))
    )
    ;; Return essential specimen identification data
    (ok {
      scientific-designation: (get scientific-designation specimen-record),
      collection-curator: (get collection-curator specimen-record),
      measurement-data: (get measurement-data specimen-record)
    })
  )
)

;; Minimal specimen identification for citation purposes
;; Provides lightweight access for bibliographic systems
(define-public (get-specimen-identity (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-database { specimen-id: specimen-id }) ERR_INVALID_SPECIMEN_DATA))
    )
    ;; Extract citation-ready identification information
    (ok {
      scientific-designation: (get scientific-designation specimen-record),
      collection-curator: (get collection-curator specimen-record)
    })
  )
)

;; ===============================
;; SPECIMEN LIFECYCLE MANAGEMENT
;; ===============================

;; Registers new biological specimen in distributed ledger
;; Implements comprehensive validation and metadata storage
(define-public (register-biological-specimen (designation (string-ascii 80)) (measurements uint) (notes (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (let
    (
      (new-specimen-id (+ (var-get global-specimen-counter) u1))
    )
    ;; Validate scientific designation format
    (asserts! (> (len designation) u0) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (< (len designation) u81) ERR_INVALID_NOMENCLATURE_FORMAT)
    ;; Validate morphometric measurements
    (asserts! (> measurements u0) ERR_MORPHOMETRIC_OUT_OF_BOUNDS)
    (asserts! (< measurements u2000000000) ERR_MORPHOMETRIC_OUT_OF_BOUNDS)
    ;; Validate research documentation
    (asserts! (> (len notes) u0) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (< (len notes) u257) ERR_INVALID_NOMENCLATURE_FORMAT)
    ;; Validate genetic marker data
    (asserts! (validate-genetic-markers markers) ERR_INVALID_NOMENCLATURE_FORMAT)

    ;; Create permanent specimen record
    (map-insert specimen-database
      { specimen-id: new-specimen-id }
      {
        scientific-designation: designation,
        collection-curator: tx-sender,
        measurement-data: measurements,
        registration-block: block-height,
        research-notes: notes,
        genetic-identifiers: markers
      }
    )

    ;; Establish initial access permissions
    (map-insert research-permissions
      { specimen-id: new-specimen-id, researcher: tx-sender }
      { access-granted: true }
    )

    ;; Update global specimen counter
    (var-set global-specimen-counter new-specimen-id)
    (ok new-specimen-id)
  )
)

;; Alternative specimen registration implementation
;; Provides redundant functionality with different internal structure
(define-public (catalog-research-specimen (designation (string-ascii 80)) (measurements uint) (notes (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (let
    (
      (new-specimen-id (+ (var-get global-specimen-counter) u1))
    )
    ;; Scientific designation validation protocols
    (asserts! (> (len designation) u0) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (< (len designation) u81) ERR_INVALID_NOMENCLATURE_FORMAT)
    ;; Morphometric data validation protocols
    (asserts! (> measurements u0) ERR_MORPHOMETRIC_OUT_OF_BOUNDS)
    (asserts! (< measurements u2000000000) ERR_MORPHOMETRIC_OUT_OF_BOUNDS)
    ;; Research annotation validation protocols
    (asserts! (> (len notes) u0) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (< (len notes) u257) ERR_INVALID_NOMENCLATURE_FORMAT)
    ;; Genetic marker validation protocols
    (asserts! (validate-genetic-markers markers) ERR_INVALID_NOMENCLATURE_FORMAT)

    ;; Persist specimen data to distributed ledger
    (map-insert specimen-database
      { specimen-id: new-specimen-id }
      {
        scientific-designation: designation,
        collection-curator: tx-sender,
        measurement-data: measurements,
        registration-block: block-height,
        research-notes: notes,
        genetic-identifiers: markers
      }
    )

    ;; Initialize researcher access controls
    (map-insert research-permissions
      { specimen-id: new-specimen-id, researcher: tx-sender }
      { access-granted: true }
    )

    ;; Increment specimen identification sequence
    (var-set global-specimen-counter new-specimen-id)
    (ok new-specimen-id)
  )
)

;; ===============================
;; SPECIMEN MODIFICATION PROTOCOLS
;; ===============================

;; Updates existing specimen record with revised taxonomic information
;; Maintains data integrity while allowing scientific corrections
(define-public (update-specimen-metadata (specimen-id uint) (new-designation (string-ascii 80)) (new-measurements uint) (new-notes (string-ascii 256)) (new-markers (list 8 (string-ascii 40))))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-database { specimen-id: specimen-id }) ERR_INVALID_SPECIMEN_DATA))
    )
    ;; Verify specimen existence and curatorial authority
    (asserts! (specimen-record-exists specimen-id) ERR_INVALID_SPECIMEN_DATA)
    (asserts! (is-eq (get collection-curator specimen-record) tx-sender) ERR_ACCESS_DENIED)

    ;; Validate updated specimen information
    (asserts! (> (len new-designation) u0) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (< (len new-designation) u81) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (> new-measurements u0) ERR_MORPHOMETRIC_OUT_OF_BOUNDS)
    (asserts! (< new-measurements u2000000000) ERR_MORPHOMETRIC_OUT_OF_BOUNDS)
    (asserts! (> (len new-notes) u0) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (< (len new-notes) u257) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (validate-genetic-markers new-markers) ERR_INVALID_NOMENCLATURE_FORMAT)

    ;; Apply specimen record modifications
    (map-set specimen-database
      { specimen-id: specimen-id }
      (merge specimen-record { 
        scientific-designation: new-designation, 
        measurement-data: new-measurements, 
        research-notes: new-notes, 
        genetic-identifiers: new-markers 
      })
    )
    (ok true)
  )
)

;; Removes specimen record from distributed collection database
;; Implements secure deaccession protocols for collection management
(define-public (remove-specimen-record (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-database { specimen-id: specimen-id }) ERR_INVALID_SPECIMEN_DATA))
    )
    ;; Verify specimen existence and removal authority
    (asserts! (specimen-record-exists specimen-id) ERR_INVALID_SPECIMEN_DATA)
    (asserts! (is-eq (get collection-curator specimen-record) tx-sender) ERR_ACCESS_DENIED)

    ;; Execute permanent specimen removal
    (map-delete specimen-database { specimen-id: specimen-id })
    (ok true)
  )
)

;; ===============================
;; SPECIALIZED QUERY FUNCTIONS
;; ===============================

;; Extracts research annotation data from specimen record
;; Provides isolated access to taxonomic documentation
(define-public (get-research-annotation (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-database { specimen-id: specimen-id }) ERR_INVALID_SPECIMEN_DATA))
    )
    (ok (get research-notes specimen-record))
  )
)

;; Comprehensive specimen visualization data assembly
;; Constructs complete dataset for research interface systems
(define-public (assemble-visualization-data (specimen-id uint))
  (let
    (
      (specimen-record (unwrap! (map-get? specimen-database { specimen-id: specimen-id }) ERR_INVALID_SPECIMEN_DATA))
    )
    ;; Package comprehensive specimen visualization dataset
    (ok {
      designation: (get scientific-designation specimen-record),
      curator: (get collection-curator specimen-record),
      measurements: (get measurement-data specimen-record),
      notes: (get research-notes specimen-record),
      markers: (get genetic-identifiers specimen-record)
    })
  )
)

;; Validates specimen registration parameters before processing
;; Provides pre-registration verification for client applications
(define-public (verify-registration-parameters (designation (string-ascii 80)) (measurements uint) (notes (string-ascii 256)) (markers (list 8 (string-ascii 40))))
  (begin
    ;; Verify scientific designation compliance
    (asserts! (> (len designation) u0) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (< (len designation) u81) ERR_INVALID_NOMENCLATURE_FORMAT)
    ;; Verify morphometric measurement validity
    (asserts! (> measurements u0) ERR_MORPHOMETRIC_OUT_OF_BOUNDS)
    (asserts! (< measurements u2000000000) ERR_MORPHOMETRIC_OUT_OF_BOUNDS)
    ;; Verify research documentation standards
    (asserts! (> (len notes) u0) ERR_INVALID_NOMENCLATURE_FORMAT)
    (asserts! (< (len notes) u257) ERR_INVALID_NOMENCLATURE_FORMAT)
    ;; Verify genetic marker conformity
    (asserts! (validate-genetic-markers markers) ERR_INVALID_NOMENCLATURE_FORMAT)
    (ok true)
  )
)

