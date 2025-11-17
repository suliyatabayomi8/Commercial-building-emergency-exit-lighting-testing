;; exit-lighting-tester
;; Emergency Exit Lighting Testing and Compliance Management System
;; Conduct monthly tests, document battery backup, verify illumination, coordinate repairs, and ensure emergency lighting reliability

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-invalid-data (err u105))
(define-constant err-test-overdue (err u106))

;; Status constants
(define-constant status-operational u1)
(define-constant status-deficient u2)
(define-constant status-under-repair u3)
(define-constant status-decommissioned u4)

(define-constant test-status-passed u1)
(define-constant test-status-failed u2)
(define-constant test-status-partial u3)

;; Data Variables
(define-data-var building-id uint u0)
(define-data-var fixture-id-nonce uint u0)
(define-data-var test-id-nonce uint u0)
(define-data-var authorized-tester-count uint u0)

;; Data Maps
(define-map buildings
    { building-id: uint }
    {
        name: (string-ascii 100),
        address: (string-ascii 200),
        owner: principal,
        total-fixtures: uint,
        last-inspection: uint,
        compliance-status: bool,
        created-at: uint
    }
)

(define-map fixtures
    { fixture-id: uint }
    {
        building-id: uint,
        location: (string-ascii 100),
        fixture-type: (string-ascii 50),
        installation-date: uint,
        battery-type: (string-ascii 50),
        status: uint,
        last-test-date: uint,
        next-test-due: uint,
        test-count: uint,
        failure-count: uint
    }
)

(define-map test-records
    { test-id: uint }
    {
        fixture-id: uint,
        building-id: uint,
        test-date: uint,
        tester: principal,
        test-status: uint,
        battery-runtime-minutes: uint,
        illumination-adequate: bool,
        observations: (string-ascii 500),
        deficiencies-found: (string-ascii 500),
        corrective-action: (string-ascii 500),
        retest-required: bool
    }
)

(define-map authorized-testers
    { tester: principal }
    {
        name: (string-ascii 100),
        certification: (string-ascii 100),
        authorized-date: uint,
        tests-conducted: uint,
        active: bool
    }
)

(define-map repair-records
    { repair-id: uint }
    {
        fixture-id: uint,
        reported-date: uint,
        issue-description: (string-ascii 500),
        repair-date: uint,
        technician: principal,
        parts-replaced: (string-ascii 300),
        repair-cost: uint,
        completed: bool
    }
)

(define-map building-compliance
    { building-id: uint, month: uint, year: uint }
    {
        total-fixtures: uint,
        fixtures-tested: uint,
        fixtures-passed: uint,
        fixtures-failed: uint,
        compliance-rate: uint,
        report-generated: uint
    }
)

(define-data-var repair-id-nonce uint u0)

;; Authorization Functions

(define-public (register-building (name (string-ascii 100)) (address (string-ascii 200)))
    (let
        (
            (new-building-id (+ (var-get building-id) u1))
        )
        (asserts! (> (len name) u0) err-invalid-data)
        (asserts! (> (len address) u0) err-invalid-data)
        (map-set buildings
            { building-id: new-building-id }
            {
                name: name,
                address: address,
                owner: tx-sender,
                total-fixtures: u0,
                last-inspection: u0,
                compliance-status: true,
                created-at: block-height
            }
        )
        (var-set building-id new-building-id)
        (ok new-building-id)
    )
)

(define-public (authorize-tester (tester principal) (name (string-ascii 100)) (certification (string-ascii 100)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> (len name) u0) err-invalid-data)
        (map-set authorized-testers
            { tester: tester }
            {
                name: name,
                certification: certification,
                authorized-date: block-height,
                tests-conducted: u0,
                active: true
            }
        )
        (var-set authorized-tester-count (+ (var-get authorized-tester-count) u1))
        (ok true)
    )
)

(define-public (add-fixture 
    (building-id-input uint)
    (location (string-ascii 100))
    (fixture-type (string-ascii 50))
    (battery-type (string-ascii 50))
)
    (let
        (
            (new-fixture-id (+ (var-get fixture-id-nonce) u1))
            (building-data (unwrap! (map-get? buildings { building-id: building-id-input }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner building-data)) err-unauthorized)
        (asserts! (> (len location) u0) err-invalid-data)
        (map-set fixtures
            { fixture-id: new-fixture-id }
            {
                building-id: building-id-input,
                location: location,
                fixture-type: fixture-type,
                installation-date: block-height,
                battery-type: battery-type,
                status: status-operational,
                last-test-date: u0,
                next-test-due: (+ block-height u4320),
                test-count: u0,
                failure-count: u0
            }
        )
        (map-set buildings
            { building-id: building-id-input }
            (merge building-data { total-fixtures: (+ (get total-fixtures building-data) u1) })
        )
        (var-set fixture-id-nonce new-fixture-id)
        (ok new-fixture-id)
    )
)

(define-public (conduct-test
    (fixture-id-input uint)
    (test-status-input uint)
    (battery-runtime uint)
    (illumination-ok bool)
    (observations (string-ascii 500))
    (deficiencies (string-ascii 500))
)
    (let
        (
            (new-test-id (+ (var-get test-id-nonce) u1))
            (fixture-data (unwrap! (map-get? fixtures { fixture-id: fixture-id-input }) err-not-found))
            (tester-data (unwrap! (map-get? authorized-testers { tester: tx-sender }) err-unauthorized))
            (building-id-val (get building-id fixture-data))
        )
        (asserts! (get active tester-data) err-unauthorized)
        (asserts! (or (is-eq test-status-input test-status-passed) 
                     (is-eq test-status-input test-status-failed)
                     (is-eq test-status-input test-status-partial)) err-invalid-status)
        
        ;; Record test
        (map-set test-records
            { test-id: new-test-id }
            {
                fixture-id: fixture-id-input,
                building-id: building-id-val,
                test-date: block-height,
                tester: tx-sender,
                test-status: test-status-input,
                battery-runtime-minutes: battery-runtime,
                illumination-adequate: illumination-ok,
                observations: observations,
                deficiencies-found: deficiencies,
                corrective-action: "",
                retest-required: (is-eq test-status-input test-status-failed)
            }
        )
        
        ;; Update fixture
        (map-set fixtures
            { fixture-id: fixture-id-input }
            (merge fixture-data {
                last-test-date: block-height,
                next-test-due: (+ block-height u4320),
                test-count: (+ (get test-count fixture-data) u1),
                failure-count: (if (is-eq test-status-input test-status-failed)
                                  (+ (get failure-count fixture-data) u1)
                                  (get failure-count fixture-data)),
                status: (if (is-eq test-status-input test-status-failed)
                           status-deficient
                           status-operational)
            })
        )
        
        ;; Update tester stats
        (map-set authorized-testers
            { tester: tx-sender }
            (merge tester-data { tests-conducted: (+ (get tests-conducted tester-data) u1) })
        )
        
        (var-set test-id-nonce new-test-id)
        (ok new-test-id)
    )
)

(define-public (report-repair
    (fixture-id-input uint)
    (issue (string-ascii 500))
)
    (let
        (
            (new-repair-id (+ (var-get repair-id-nonce) u1))
            (fixture-data (unwrap! (map-get? fixtures { fixture-id: fixture-id-input }) err-not-found))
        )
        (asserts! (> (len issue) u0) err-invalid-data)
        (map-set repair-records
            { repair-id: new-repair-id }
            {
                fixture-id: fixture-id-input,
                reported-date: block-height,
                issue-description: issue,
                repair-date: u0,
                technician: tx-sender,
                parts-replaced: "",
                repair-cost: u0,
                completed: false
            }
        )
        (map-set fixtures
            { fixture-id: fixture-id-input }
            (merge fixture-data { status: status-under-repair })
        )
        (var-set repair-id-nonce new-repair-id)
        (ok new-repair-id)
    )
)

(define-public (complete-repair
    (repair-id-input uint)
    (parts (string-ascii 300))
    (cost uint)
)
    (let
        (
            (repair-data (unwrap! (map-get? repair-records { repair-id: repair-id-input }) err-not-found))
            (fixture-data (unwrap! (map-get? fixtures { fixture-id: (get fixture-id repair-data) }) err-not-found))
        )
        (map-set repair-records
            { repair-id: repair-id-input }
            (merge repair-data {
                repair-date: block-height,
                parts-replaced: parts,
                repair-cost: cost,
                completed: true
            })
        )
        (map-set fixtures
            { fixture-id: (get fixture-id repair-data) }
            (merge fixture-data { status: status-operational })
        )
        (ok true)
    )
)

(define-public (generate-compliance-report
    (building-id-input uint)
    (month uint)
    (year uint)
    (tested uint)
    (passed uint)
    (failed uint)
)
    (let
        (
            (building-data (unwrap! (map-get? buildings { building-id: building-id-input }) err-not-found))
            (total (get total-fixtures building-data))
            (rate (if (> tested u0) (/ (* passed u100) tested) u0))
        )
        (asserts! (is-eq tx-sender (get owner building-data)) err-unauthorized)
        (map-set building-compliance
            { building-id: building-id-input, month: month, year: year }
            {
                total-fixtures: total,
                fixtures-tested: tested,
                fixtures-passed: passed,
                fixtures-failed: failed,
                compliance-rate: rate,
                report-generated: block-height
            }
        )
        (map-set buildings
            { building-id: building-id-input }
            (merge building-data {
                last-inspection: block-height,
                compliance-status: (>= rate u95)
            })
        )
        (ok true)
    )
)

;; Read-only functions

(define-read-only (get-building (building-id-input uint))
    (map-get? buildings { building-id: building-id-input })
)

(define-read-only (get-fixture (fixture-id-input uint))
    (map-get? fixtures { fixture-id: fixture-id-input })
)

(define-read-only (get-test-record (test-id-input uint))
    (map-get? test-records { test-id: test-id-input })
)

(define-read-only (get-authorized-tester (tester principal))
    (map-get? authorized-testers { tester: tester })
)

(define-read-only (get-repair-record (repair-id-input uint))
    (map-get? repair-records { repair-id: repair-id-input })
)

(define-read-only (get-compliance-report (building-id-input uint) (month uint) (year uint))
    (map-get? building-compliance { building-id: building-id-input, month: month, year: year })
)

(define-read-only (is-fixture-test-overdue (fixture-id-input uint))
    (match (map-get? fixtures { fixture-id: fixture-id-input })
        fixture-data (> block-height (get next-test-due fixture-data))
        false
    )
)

(define-read-only (get-fixture-status (fixture-id-input uint))
    (match (map-get? fixtures { fixture-id: fixture-id-input })
        fixture-data (ok (get status fixture-data))
        err-not-found
    )
)

(define-read-only (get-building-fixture-count (building-id-input uint))
    (match (map-get? buildings { building-id: building-id-input })
        building-data (ok (get total-fixtures building-data))
        err-not-found
    )
)

(define-read-only (get-tester-test-count (tester principal))
    (match (map-get? authorized-testers { tester: tester })
        tester-data (ok (get tests-conducted tester-data))
        err-not-found
    )
)

