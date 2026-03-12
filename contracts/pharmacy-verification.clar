;; PharmProof - On-Chain Pharmacy Verification System
;; Validates drug authenticity and manages pharmaceutical supply chain verification
;; Author: PharmProof Team

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-DRUG-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VERIFIED (err u102))
(define-constant ERR-INVALID-BATCH (err u103))
(define-constant ERR-EXPIRED-DRUG (err u104))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u105))
(define-constant ERR-INVALID-MANUFACTURER (err u106))
(define-constant ERR-VERIFICATION-FAILED (err u107))
(define-constant ERR-BATCH-ALREADY-EXISTS (err u108))
(define-constant ERR-INVALID-VERIFICATION-CODE (err u109))
(define-constant ERR-DRUG-ALREADY-EXISTS (err u110))
(define-constant ERR-MANUFACTURER-NOT-AUTHORIZED (err u111))
(define-constant ERR-VERIFICATION-EXPIRED (err u112))

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Data variables for system management
(define-data-var total-drugs-registered uint u0)
(define-data-var total-batches-verified uint u0)
(define-data-var total-verifications uint u0)
(define-data-var verification-fee uint u1000000) ;; 1 STX in microSTX
(define-data-var system-enabled bool true)

;; Drug information structure
(define-map drug-registry
    { drug-id: (string-ascii 32) }
    {
        name: (string-ascii 100),
        manufacturer: principal,
        active-ingredient: (string-ascii 100),
        dosage: (string-ascii 50),
        drug-type: (string-ascii 50),
        approval-date: uint,
        is-active: bool,
        registration-block: uint
    }
)

;; Drug batch information
(define-map drug-batches
    { batch-id: (string-ascii 32), drug-id: (string-ascii 32) }
    {
        manufacturer: principal,
        production-date: uint,
        expiry-date: uint,
        quantity: uint,
        verification-code: (string-ascii 64),
        is-verified: bool,
        verification-date: uint,
        verifier: (optional principal),
        batch-status: (string-ascii 20)
    }
)

;; Manufacturer authorization
(define-map authorized-manufacturers
    { manufacturer: principal }
    {
        company-name: (string-ascii 100),
        license-number: (string-ascii 50),
        authorization-date: uint,
        is-authorized: bool,
        authorized-by: principal
    }
)

;; Verification records
(define-map verification-records
    { verification-id: uint }
    {
        drug-id: (string-ascii 32),
        batch-id: (string-ascii 32),
        verifier: principal,
        verification-timestamp: uint,
        verification-result: bool,
        verification-notes: (string-ascii 200),
        verification-method: (string-ascii 50)
    }
)

;; Pharmacy registration
(define-map registered-pharmacies
    { pharmacy: principal }
    {
        pharmacy-name: (string-ascii 100),
        license-number: (string-ascii 50),
        registration-date: uint,
        is-active: bool,
        verification-count: uint
    }
)

;; Drug authenticity alerts
(define-map authenticity-alerts
    { alert-id: uint }
    {
        drug-id: (string-ascii 32),
        batch-id: (string-ascii 32),
        reporter: principal,
        alert-type: (string-ascii 50),
        description: (string-ascii 200),
        report-date: uint,
        is-resolved: bool
    }
)

;; Alert counter for unique IDs
(define-data-var alert-counter uint u0)
(define-data-var verification-counter uint u0)

;; Public function to register a new drug
(define-public (register-drug 
    (drug-id (string-ascii 32))
    (name (string-ascii 100))
    (active-ingredient (string-ascii 100))
    (dosage (string-ascii 50))
    (drug-type (string-ascii 50)))
    (let 
        (
            (manufacturer tx-sender)
        )
        ;; Check if manufacturer is authorized
        (asserts! (is-manufacturer-authorized manufacturer) ERR-MANUFACTURER-NOT-AUTHORIZED)
        ;; Check if drug already exists
        (asserts! (is-none (map-get? drug-registry { drug-id: drug-id })) ERR-DRUG-ALREADY-EXISTS)
        ;; Register the drug
        (map-set drug-registry
            { drug-id: drug-id }
            {
                name: name,
                manufacturer: manufacturer,
                active-ingredient: active-ingredient,
                dosage: dosage,
                drug-type: drug-type,
                approval-date: burn-block-height,
                is-active: true,
                registration-block: burn-block-height
            }
        )
        ;; Update counter
        (var-set total-drugs-registered (+ (var-get total-drugs-registered) u1))
        (ok drug-id)
    )
)

;; Public function to create a new drug batch
(define-public (create-batch 
    (batch-id (string-ascii 32))
    (drug-id (string-ascii 32))
    (production-date uint)
    (expiry-date uint)
    (quantity uint)
    (verification-code (string-ascii 64)))
    (let 
        (
            (manufacturer tx-sender)
        )
        ;; Check if manufacturer is authorized
        (asserts! (is-manufacturer-authorized manufacturer) ERR-MANUFACTURER-NOT-AUTHORIZED)
        ;; Check if drug exists
        (asserts! (is-some (map-get? drug-registry { drug-id: drug-id })) ERR-DRUG-NOT-FOUND)
        ;; Check if batch already exists
        (asserts! (is-none (map-get? drug-batches { batch-id: batch-id, drug-id: drug-id })) ERR-BATCH-ALREADY-EXISTS)
        ;; Check expiry date is after production date
        (asserts! (> expiry-date production-date) ERR-INVALID-BATCH)
        ;; Create the batch
        (map-set drug-batches
            { batch-id: batch-id, drug-id: drug-id }
            {
                manufacturer: manufacturer,
                production-date: production-date,
                expiry-date: expiry-date,
                quantity: quantity,
                verification-code: verification-code,
                is-verified: false,
                verification-date: u0,
                verifier: none,
                batch-status: "CREATED"
            }
        )
        (ok batch-id)
    )
)

;; Public function to verify a drug batch
(define-public (verify-batch 
    (batch-id (string-ascii 32))
    (drug-id (string-ascii 32))
    (verification-code (string-ascii 64))
    (verification-notes (string-ascii 200)))
    (let 
        (
            (verifier tx-sender)
            (batch-data (unwrap! (map-get? drug-batches { batch-id: batch-id, drug-id: drug-id }) ERR-INVALID-BATCH))
            (verification-id (+ (var-get verification-counter) u1))
        )
        ;; Check if pharmacy is registered
        (asserts! (is-pharmacy-registered verifier) ERR-INSUFFICIENT-PERMISSIONS)
        ;; Check if verification code matches
        (asserts! (is-eq (get verification-code batch-data) verification-code) ERR-INVALID-VERIFICATION-CODE)
        ;; Check if batch is not expired
        (asserts! (> (get expiry-date batch-data) burn-block-height) ERR-EXPIRED-DRUG)
        ;; Check if batch is not already verified
        (asserts! (not (get is-verified batch-data)) ERR-ALREADY-VERIFIED)
        ;; Update batch as verified
        (map-set drug-batches
            { batch-id: batch-id, drug-id: drug-id }
            (merge batch-data {
                is-verified: true,
                verification-date: burn-block-height,
                verifier: (some verifier),
                batch-status: "VERIFIED"
            })
        )
        ;; Create verification record
        (map-set verification-records
            { verification-id: verification-id }
            {
                drug-id: drug-id,
                batch-id: batch-id,
                verifier: verifier,
                verification-timestamp: burn-block-height,
                verification-result: true,
                verification-notes: verification-notes,
                verification-method: "MANUAL"
            }
        )
        ;; Update counters
        (var-set verification-counter verification-id)
        (var-set total-batches-verified (+ (var-get total-batches-verified) u1))
        (var-set total-verifications (+ (var-get total-verifications) u1))
        ;; Update pharmacy verification count
        (update-pharmacy-verification-count verifier)
        (ok verification-id)
    )
)

;; Public function to authorize a manufacturer
(define-public (authorize-manufacturer 
    (manufacturer principal)
    (company-name (string-ascii 100))
    (license-number (string-ascii 50)))
    (begin
        ;; Only contract owner can authorize manufacturers
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
        ;; Add manufacturer to authorized list
        (map-set authorized-manufacturers
            { manufacturer: manufacturer }
            {
                company-name: company-name,
                license-number: license-number,
                authorization-date: burn-block-height,
                is-authorized: true,
                authorized-by: tx-sender
            }
        )
        (ok manufacturer)
    )
)

;; Public function to register a pharmacy
(define-public (register-pharmacy 
    (pharmacy-name (string-ascii 100))
    (license-number (string-ascii 50)))
    (let 
        (
            (pharmacy tx-sender)
        )
        ;; Register the pharmacy
        (map-set registered-pharmacies
            { pharmacy: pharmacy }
            {
                pharmacy-name: pharmacy-name,
                license-number: license-number,
                registration-date: burn-block-height,
                is-active: true,
                verification-count: u0
            }
        )
        (ok pharmacy)
    )
)

;; Public function to report authenticity alert
(define-public (report-authenticity-alert 
    (drug-id (string-ascii 32))
    (batch-id (string-ascii 32))
    (alert-type (string-ascii 50))
    (description (string-ascii 200)))
    (let 
        (
            (alert-id (+ (var-get alert-counter) u1))
            (reporter tx-sender)
        )
        ;; Check if batch exists
        (asserts! (is-some (map-get? drug-batches { batch-id: batch-id, drug-id: drug-id })) ERR-INVALID-BATCH)
        ;; Create alert
        (map-set authenticity-alerts
            { alert-id: alert-id }
            {
                drug-id: drug-id,
                batch-id: batch-id,
                reporter: reporter,
                alert-type: alert-type,
                description: description,
                report-date: burn-block-height,
                is-resolved: false
            }
        )
        ;; Update alert counter
        (var-set alert-counter alert-id)
        (ok alert-id)
    )
)

;; Read-only function to get drug information
(define-read-only (get-drug-info (drug-id (string-ascii 32)))
    (map-get? drug-registry { drug-id: drug-id })
)

;; Read-only function to get batch information
(define-read-only (get-batch-info (batch-id (string-ascii 32)) (drug-id (string-ascii 32)))
    (map-get? drug-batches { batch-id: batch-id, drug-id: drug-id })
)

;; Read-only function to check if manufacturer is authorized
(define-read-only (is-manufacturer-authorized (manufacturer principal))
    (match (map-get? authorized-manufacturers { manufacturer: manufacturer })
        auth-data (get is-authorized auth-data)
        false
    )
)

;; Read-only function to check if pharmacy is registered
(define-read-only (is-pharmacy-registered (pharmacy principal))
    (match (map-get? registered-pharmacies { pharmacy: pharmacy })
        pharmacy-data (get is-active pharmacy-data)
        false
    )
)

;; Read-only function to get verification record
(define-read-only (get-verification-record (verification-id uint))
    (map-get? verification-records { verification-id: verification-id })
)

;; Read-only function to get system statistics
(define-read-only (get-system-stats)
    {
        total-drugs: (var-get total-drugs-registered),
        total-batches: (var-get total-batches-verified),
        total-verifications: (var-get total-verifications),
        verification-fee: (var-get verification-fee),
        system-enabled: (var-get system-enabled)
    }
)

;; Read-only function to get authenticity alert
(define-read-only (get-authenticity-alert (alert-id uint))
    (map-get? authenticity-alerts { alert-id: alert-id })
)

;; Read-only function to verify batch authenticity (public verification)
(define-read-only (verify-batch-authenticity 
    (batch-id (string-ascii 32))
    (drug-id (string-ascii 32))
    (verification-code (string-ascii 64)))
    (match (map-get? drug-batches { batch-id: batch-id, drug-id: drug-id })
        batch-data 
        (and 
            (is-eq (get verification-code batch-data) verification-code)
            (> (get expiry-date batch-data) burn-block-height)
            (get is-verified batch-data)
        )
        false
    )
)

;; Private function to update pharmacy verification count
(define-private (update-pharmacy-verification-count (pharmacy principal))
    (match (map-get? registered-pharmacies { pharmacy: pharmacy })
        pharmacy-data 
        (map-set registered-pharmacies
            { pharmacy: pharmacy }
            (merge pharmacy-data {
                verification-count: (+ (get verification-count pharmacy-data) u1)
            })
        )
        false
    )
)

;; Read-only function to get pharmacy info
(define-read-only (get-pharmacy-info (pharmacy principal))
    (map-get? registered-pharmacies { pharmacy: pharmacy })
)

;; Read-only function to get manufacturer info
(define-read-only (get-manufacturer-info (manufacturer principal))
    (map-get? authorized-manufacturers { manufacturer: manufacturer })
)
