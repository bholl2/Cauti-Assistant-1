;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; CAUTI PREVENTION ASSISTANT - FACT TEMPLATES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; PATIENT INPUT TEMPLATES
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(deftemplate patient
    (slot patient_id_is (type STRING))
    (slot name_is (type STRING)))

(deftemplate foley
    (slot in_place_is (type SYMBOL)
        (allowed-symbols yes no)
        (default no))
    (slot dwell_days_is (type INTEGER)  ; consecutive days in place, 0 if none
        (range 0 365)
        (default 0)))

(deftemplate retention
    (slot retention_is (type SYMBOL)
        (allowed-symbols acute chronic none unknown)
        (default unknown))
    (slot obstruction_is (type SYMBOL)      ; bladder outlet obstruction and its cause;
        (allowed-symbols none                 ; infectious_or_traumatic also covers a
                         noninfectious        ; recent urologic procedure
                         infectious_or_traumatic
                         unknown)
        (default unknown))
    (slot isc_feasible_is (type SYMBOL)  ; can ISC adequately empty the bladder?
        (allowed-symbols yes no unknown)
        (default unknown)))

(deftemplate incontinence
    (slot incontinent_is (type SYMBOL)
        (allowed-symbols yes no unknown)
        (default unknown))
    (slot severe_wound_is (type SYMBOL)     ; stage III/IV or unstageable pressure ulcer
        (allowed-symbols yes no unknown)    ; that cannot be kept clear of urine
        (default unknown))
    (slot nurses_can_turn_is (type SYMBOL)  ; even with lift teams / mechanical lifts
        (allowed-symbols yes no unknown)
        (default unknown))
    (slot cooperative_is (type SYMBOL)      ; assumed cooperative unless flagged;
        (allowed-symbols yes no)            ; only matters for incontinence (N14)
        (default yes)))

(deftemplate volume_need
    (slot measurement_is (type SYMBOL)
        (allowed-symbols hourly daily post_void_residual none unknown)
        (default unknown))
    (slot assessable_otherwise_is (type SYMBOL)  ; weights, exam, urinal, bedpan
        (allowed-symbols yes no unknown)
        (default unknown)))

(deftemplate specimen_need
    (slot specimen_is (type SYMBOL)
        (allowed-symbols sterile_culture nonsterile_random twenty_four_hour
                         none unknown)
        (default unknown))
    (slot obtainable_otherwise_is (type SYMBOL)
        (allowed-symbols yes no unknown)
        (default unknown)))

(deftemplate comfort
    (slot dying_comfort_goals_is (type SYMBOL)
        (allowed-symbols yes no unknown)
        (default unknown))
    (slot acute_pain_with_movement_is (type SYMBOL)
        (allowed-symbols yes no unknown)
        (default unknown)))

(deftemplate urologic
    ;; Rare flags: treated as absent unless documented.
    (slot gross_hematuria_clots_is (type SYMBOL)
        (allowed-symbols yes no)
        (default no))
    (slot difficult_placement_documented_is (type SYMBOL)
        (allowed-symbols yes no)
        (default no))
    (slot patient_reported_isc_difficulty_is (type SYMBOL)
        (allowed-symbols yes no)
        (default no))
    (slot chronic_isc_break_request_is (type SYMBOL)
        (allowed-symbols yes no)
        (default no))
    (slot urology_involved_is (type SYMBOL)  ; recent urologic procedure, urethral trauma,
        (allowed-symbols yes no)              ; prostatitis, or urology-placed catheter
        (default no)))

(deftemplate stated_reason
    ;; Reasons given for the Foley that are NOT indications on their own.
    (multislot reasons_are (type SYMBOL)
        (allowed-symbols fall_prevention icu_location patient_request
                         transport bed_rest_only fecal_incontinence_or_diarrhea
                         uti_symptoms chronic_pain)))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; INFERRED (CONCLUSION) TEMPLATES
;; Ordered control facts need no template: (missing_data), (urology_hold),
;; (phase conclude), and (questions_done) in --ask mode.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(deftemplate finding
    ;; One Ann Arbor scenario that matched this patient.
    (slot rule_id_is (type SYMBOL))
    (slot verdict_is (type SYMBOL)
        (allowed-symbols appropriate uncertain inappropriate))
    (slot explanation_is (type STRING))
    (slot alternative_is (type STRING)
        (default ""))
    (slot stop_when_is (type STRING)    ; appropriate findings only: when the
        (default "")))                  ; indication ends and the Foley can come out

(deftemplate foley_status
    ;; The single overall verdict, modified once by a conclusion rule.
    (slot verdict_is (type SYMBOL)
        (allowed-symbols unknown appropriate uncertain indeterminate inappropriate
                         defer_to_urology)
        (default unknown)))

(deftemplate recommendation
    (slot action_is (type SYMBOL)
        (allowed-symbols place continue remove do_not_place clinical_review
                         gather_more_information consult_urology))
    (slot text_is (type STRING)))

(deftemplate surveillance_note
    (slot text_is (type STRING)))


(deffacts starting_status
    (foley_status (verdict_is unknown)))
