;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; CAUTI PREVENTION ASSISTANT - FOLEY APPROPRIATENESS RULES
;;
;; Source: Meddings J, et al. The Ann Arbor Criteria for Appropriate Urinary
;; Catheter Use in Hospitalized Medical Patients. Ann Intern Med.
;; 2015;162(9 Suppl):S1-S34. Rule IDs (A1, U2, N5, ...) match the rows of
;; docs/foley_rules_plain_english.md.
;;
;; Two phases, no salience:
;;   Phase 1 (first env.run): finding rules (A, U, N) and the missing-data rule.
;;           They only assert facts, so their order does not matter.
;;   Phase 2 (Python asserts (phase conclude), then env.run again):
;;           conclusion rules set foley_status, then action rules fire.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; A. APPROPRIATE INDICATIONS (Ann Arbor Table 2, Table 5)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defrule a1-acute-retention-no-obstruction "Acute retention without obstruction"
    (retention (retention_is acute) (obstruction_is none))
    =>
    (assert (finding (rule_id_is A1) (verdict_is appropriate)
        (explanation_is "Acute urinary retention without bladder outlet obstruction (e.g., medication-related).")
        (alternative_is "ISC is also appropriate if the bladder can be emptied every 4-6 h. Use a bladder scanner first to avoid catheterizing an empty bladder.")
        (stop_when_is "the retention is treated and the patient voids on a trial without the catheter")))
)

(defrule a2-acute-retention-noninfectious-obstruction "Acute retention with noninfectious, nontraumatic obstruction"
    (retention (retention_is acute) (obstruction_is noninfectious))
    =>
    (assert (finding (rule_id_is A2) (verdict_is appropriate)
        (explanation_is "Acute urinary retention with obstruction from a noninfectious, nontraumatic cause (e.g., BPH exacerbation).")
        (alternative_is "ISC is also appropriate.")
        (stop_when_is "the obstruction is treated (or urology advises removal)")))
)

(defrule a3-chronic-retention-obstruction "Chronic retention with obstruction"
    (retention (retention_is chronic) (obstruction_is noninfectious))
    =>
    (assert (finding (rule_id_is A3) (verdict_is appropriate)
        (explanation_is "Chronic urinary retention with noninfectious bladder outlet obstruction.")
        (alternative_is "ISC is also appropriate.")
        (stop_when_is "ISC becomes feasible; otherwise reassess at each review, as this is a long-term need")))
)

;; A4 and A5 only apply to cooperative patients (see N14).
(defrule a4-incontinence-severe-wound "Incontinence with a severe wound that cannot be kept clear of urine"
    (incontinence (incontinent_is yes) (cooperative_is yes) (severe_wound_is yes))
    =>
    (assert (finding (rule_id_is A4) (verdict_is appropriate)
        (explanation_is "Incontinence with a stage III, IV, or unstageable pressure ulcer that cannot be kept clear of urine despite wound care.")
        (alternative_is "An external catheter is also appropriate.")
        (stop_when_is "the wound heals or can be kept clear of urine by other means")))
)

(defrule a5-incontinence-cannot-turn "Incontinence when nurses cannot turn the patient or give skin care"
    (incontinence (incontinent_is yes) (cooperative_is yes) (nurses_can_turn_is no))
    =>
    (assert (finding (rule_id_is A5) (verdict_is appropriate)
        (explanation_is "Incontinence, and nurses cannot turn the patient or provide skin care despite available resources (instability, strict immobility, or weight over 300 lb).")
        (alternative_is "An external catheter is also appropriate.")
        (stop_when_is "nurses can turn the patient and give skin care (instability or immobility order resolves)")))
)

(defrule a6-hourly-volume "Hourly urine volume needed to provide treatment"
    (volume_need (measurement_is hourly))
    =>
    (assert (finding (rule_id_is A6) (verdict_is appropriate)
        (explanation_is "Hourly urine volume measurement is required to provide treatment (e.g., vasopressor or fluid titration).")
        (alternative_is "None: a Foley is the only way to measure hourly output.")
        (stop_when_is "hourly titration of fluids, vasopressors, or other drips stops")))
)

(defrule a7-daily-volume-not-assessable "Daily volume needed and cannot be assessed otherwise"
    (volume_need (measurement_is daily) (assessable_otherwise_is no))
    =>
    (assert (finding (rule_id_is A7) (verdict_is appropriate)
        (explanation_is "Daily urine volume is required for treatment and cannot be assessed by weights, exam, urinal, bedpan, or commode.")
        (alternative_is "An external catheter is also appropriate.")
        (stop_when_is "daily volume can be assessed by weights or urine collection, or the treatment ends")))
)

(defrule a8-24h-sample-not-obtainable "24-hour sample that cannot be collected otherwise"
    (specimen_need (specimen_is twenty_four_hour) (obtainable_otherwise_is no))
    =>
    (assert (finding (rule_id_is A8) (verdict_is appropriate)
        (explanation_is "A single 24-hour urine sample is needed and cannot be collected by other means.")
        (alternative_is "An external catheter is also appropriate.")
        (stop_when_is "the 24-hour collection is complete")))
)

(defrule a9-acute-pain-with-movement "Acute severe pain with movement"
    (comfort (acute_pain_with_movement_is yes))
    =>
    (assert (finding (rule_id_is A9) (verdict_is appropriate)
        (explanation_is "Acute, severe pain with movement (e.g., unrepaired fracture) makes other urine strategies difficult.")
        (alternative_is "An external catheter is also appropriate.")
        (stop_when_is "the acute pain resolves (e.g., after fracture repair)")))
)

(defrule a10-dying-comfort "Catheter serves the comfort goals of a dying patient"
    (comfort (dying_comfort_goals_is yes))
    =>
    (assert (finding (rule_id_is A10) (verdict_is appropriate)
        (explanation_is "Dying patient, and catheter use addresses patient and family comfort goals.")
        (alternative_is "An external catheter is also appropriate.")
        (stop_when_is "it no longer serves the patient's or family's comfort goals")))
)

(defrule a11-gross-hematuria "Gross hematuria with blood clots"
    (urologic (gross_hematuria_clots_is yes))
    =>
    (assert (finding (rule_id_is A11) (verdict_is appropriate)
        (explanation_is "Management of gross hematuria with blood clots in the urine.")
        (alternative_is "None: clot management needs an indwelling catheter.")
        (stop_when_is "the clots clear, per urology")))
)

(defrule a12-nonindwelling-failed "Retention, and non-indwelling options failed"
    (or (retention (retention_is acute|chronic) (isc_feasible_is no))
        (and (retention (retention_is acute|chronic))
             (urologic (difficult_placement_documented_is yes))))
    =>
    (assert (finding (rule_id_is A12) (verdict_is appropriate)
        (explanation_is "Urinary retention, and ISC placement by an experienced clinician was difficult or ISC cannot adequately empty the bladder.")
        (alternative_is "None: non-indwelling options have already failed.")
        (stop_when_is "ISC or an external catheter can be placed or empties the bladder adequately")))
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; B. UNCERTAIN (panel disagreement or median score 4-6)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defrule u1-chronic-retention-no-obstruction "Chronic retention without obstruction when ISC is feasible"
    (retention (retention_is chronic) (obstruction_is none) (isc_feasible_is yes))
    =>
    (assert (finding (rule_id_is U1) (verdict_is uncertain)
        (explanation_is "Chronic urinary retention without obstruction (e.g., neurogenic bladder) when ISC is feasible.")
        (alternative_is "ISC is appropriate and preferred (HICPAC 2009).")))
)

;; U2 and U5 also assert (urology_hold). The paper says catheter placement and
;; removal in these patients should be decided with a urologist, so the hold
;; overrides every other finding (see conclude-defer-to-urology).
(defrule u2-infectious-traumatic-obstruction "Obstruction from prostatitis, urethral trauma, or a recent urologic procedure"
    (retention (retention_is acute|chronic) (obstruction_is infectious_or_traumatic))
    =>
    (assert (finding (rule_id_is U2) (verdict_is uncertain)
        (explanation_is "Urinary retention with obstruction from an infectious or traumatic cause (e.g., prostatitis, urethral trauma) or after a urologic procedure.")
        (alternative_is "Consult urology about catheter type and placement (Foley or suprapubic).")))
    (assert (urology_hold))
)

(defrule u3-isc-break-request "Long-term ISC patient requests a Foley break"
    (urologic (chronic_isc_break_request_is yes))
    =>
    (assert (finding (rule_id_is U3) (verdict_is uncertain)
        (explanation_is "Long-term ISC patient requests a Foley as a break while admitted.")
        (alternative_is "Continue ISC; a Foley may make it harder to return to home ISC.")))
)

(defrule u4-reported-isc-difficulty "Retention, and the patient reports past ISC difficulty"
    (retention (retention_is acute|chronic))
    (urologic (patient_reported_isc_difficulty_is yes))
    =>
    (assert (finding (rule_id_is U4) (verdict_is uncertain)
        (explanation_is "Patient reports past difficulty with ISC that no clinician has documented.")
        (alternative_is "Try ISC with an experienced clinician, lidocaine gel, and an appropriate catheter size.")))
)

(defrule u5-urology-involved "Recent urologic procedure, urethral trauma, prostatitis, or urology-placed catheter"
    (urologic (urology_involved_is yes))
    =>
    (assert (finding (rule_id_is U5) (verdict_is uncertain)
        (explanation_is "Recent urologic procedure, urethral trauma, prostatitis, or a catheter placed by urology and not yet cleared for removal.")
        (alternative_is "Placement and removal should be decided with urology.")))
    (assert (urology_hold))
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; C. INAPPROPRIATE USES (Table 2, Figure 4, discussion)
;; These explain why a reason does NOT justify a Foley and give the
;; alternative. They never block an appropriate finding.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defrule n1-incontinence-can-turn "Incontinence when nurses can turn and give skin care, no severe wound"
    (incontinence (incontinent_is yes) (nurses_can_turn_is yes) (severe_wound_is ~yes))
    =>
    (assert (finding (rule_id_is N1) (verdict_is inappropriate)
        (explanation_is "Incontinence when nurses can turn the patient and provide skin care.")
        (alternative_is "Barrier creams, absorbent pads or garments, prompted toileting. Consider an external catheter for moderate/severe IAD or on patient request.")))
)

(defrule n2-icu-location "ICU location alone"
    (stated_reason (reasons_are $? icu_location $?))
    =>
    (assert (finding (rule_id_is N2) (verdict_is inappropriate)
        (explanation_is "Urine monitoring only because the patient is in the ICU.")
        (alternative_is "ICU location alone is not an indication; a medical indication is required.")))
)

(defrule n3-fall-prevention "Foley to reduce fall risk"
    (stated_reason (reasons_are $? fall_prevention $?))
    =>
    (assert (finding (rule_id_is N3) (verdict_is inappropriate)
        (explanation_is "Foley placement to reduce fall risk by avoiding getting up to urinate.")
        (alternative_is "A Foley acts as a one-point restraint and increases fall risk; use scheduled toileting and a bedside commode.")))
)

(defrule n4-post-void-residual "Post-void residual check"
    (volume_need (measurement_is post_void_residual))
    =>
    (assert (finding (rule_id_is N4) (verdict_is inappropriate)
        (explanation_is "Post-void residual urine volume assessment.")
        (alternative_is "Use a bladder scanner, or ISC if no scanner is available.")))
)

(defrule n5-culture-or-random-sample "Sterile culture or nonsterile random sample"
    (specimen_need (specimen_is sterile_culture|nonsterile_random))
    =>
    (assert (finding (rule_id_is N5) (verdict_is inappropriate)
        (explanation_is "Foley requested to collect a urine culture or random urine sample.")
        (alternative_is "Collect by clean catch if possible; otherwise ISC (or an external catheter for nonsterile samples).")))
)

(defrule n6-24h-sample-obtainable "24-hour sample that can be collected otherwise"
    (specimen_need (specimen_is twenty_four_hour) (obtainable_otherwise_is yes))
    =>
    (assert (finding (rule_id_is N6) (verdict_is inappropriate)
        (explanation_is "24-hour urine sample that can be collected by other means.")
        (alternative_is "Collect with a urinal, commode, bedpan, or external catheter.")))
)

(defrule n7-daily-volume-assessable "Daily volume that can be assessed otherwise"
    (volume_need (measurement_is daily) (assessable_otherwise_is yes))
    =>
    (assert (finding (rule_id_is N7) (verdict_is inappropriate)
        (explanation_is "Daily urine volume that can be assessed without a catheter.")
        (alternative_is "Use daily weights, exam, and urinal, bedpan, or commode collection.")))
)

(defrule n8-patient-request "Patient or family request"
    (stated_reason (reasons_are $? patient_request $?))
    =>
    (assert (finding (rule_id_is N8) (verdict_is inappropriate)
        (explanation_is "Patient or family request in a non-dying patient with no difficulty managing urine.")
        (alternative_is "Urinal, bedpan, commode, or incontinence pads.")))
)

(defrule n9-transport "Convenience during transport"
    (stated_reason (reasons_are $? transport $?))
    =>
    (assert (finding (rule_id_is N9) (verdict_is inappropriate)
        (explanation_is "Convenience during transport off the unit (e.g., to imaging or procedures).")
        (alternative_is "Incontinence pads or a urinal during transport.")))
)

(defrule n10-bed-rest-only "Bed rest without strict immobility"
    (stated_reason (reasons_are $? bed_rest_only $?))
    =>
    (assert (finding (rule_id_is N10) (verdict_is inappropriate)
        (explanation_is "Bed rest ordered without a strict immobility requirement (e.g., cellulitis).")
        (alternative_is "Urinal, bedpan, or bedside commode.")))
)

(defrule n11-fecal-incontinence "Preventing UTI in a patient with fecal incontinence or diarrhea"
    (stated_reason (reasons_are $? fecal_incontinence_or_diarrhea $?))
    =>
    (assert (finding (rule_id_is N11) (verdict_is inappropriate)
        (explanation_is "Preventing UTI in a patient with fecal incontinence or diarrhea.")))
)

(defrule n12-uti-symptoms "Managing painful or frequent urination from a UTI"
    (stated_reason (reasons_are $? uti_symptoms $?))
    =>
    (assert (finding (rule_id_is N12) (verdict_is inappropriate)
        (explanation_is "Managing frequent or painful urination from a UTI.")))
)

(defrule n13-chronic-pain "Avoiding movement because of chronic pain"
    (stated_reason (reasons_are $? chronic_pain $?))
    =>
    (assert (finding (rule_id_is N13) (verdict_is inappropriate)
        (explanation_is "Avoiding movement to prevent exacerbation of chronic pain.")))
)

(defrule n14-uncooperative-incontinence "Managing incontinence in a combative or uncooperative patient"
    (incontinence (incontinent_is yes) (cooperative_is no))
    =>
    (assert (finding (rule_id_is N14) (verdict_is inappropriate)
        (explanation_is "Managing incontinence in a combative or uncooperative patient (unsafe placement and self-removal risk). Incontinence is not an indication for this patient (A4 and A5 do not apply); other indications are unaffected.")
        (alternative_is "Use noncatheter strategies (prompted toileting, garments, pads).")))
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; MISSING DATA
;; One rule: a core screening question is unknown, or a follow-up is unknown
;; that decides between an appropriate and an inappropriate finding.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defrule missing-core-data "A core screening question was not answered"
    (or (retention (retention_is unknown))
        (incontinence (incontinent_is unknown))
        (incontinence (incontinent_is yes) (nurses_can_turn_is unknown))
        (incontinence (incontinent_is yes) (severe_wound_is unknown))
        (retention (retention_is acute|chronic) (obstruction_is unknown))
        (retention (retention_is chronic) (obstruction_is none) (isc_feasible_is unknown))
        (volume_need (measurement_is unknown))
        (specimen_need (specimen_is unknown))
        (comfort (dying_comfort_goals_is unknown))
        (comfort (acute_pain_with_movement_is unknown)))
    =>
    (assert (missing_data))
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; CONCLUSION RULES (phase 2)
;; Exactly one can match; it modifies foley_status from unknown.
;; A urology hold overrides everything; otherwise the order is appropriate,
;; uncertain, indeterminate, inappropriate.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defrule conclude-defer-to-urology "Urologic involvement: urology decides"
    (phase conclude)
    (urology_hold)
    ?status <- (foley_status (verdict_is unknown))
    =>
    (modify ?status (verdict_is defer_to_urology))
)

(defrule conclude-appropriate "Any appropriate finding makes the Foley appropriate"
    (phase conclude)
    (not (urology_hold))
    (exists (finding (verdict_is appropriate)))
    ?status <- (foley_status (verdict_is unknown))
    =>
    (modify ?status (verdict_is appropriate))
)

(defrule conclude-uncertain "No appropriate finding, but an uncertain one"
    (phase conclude)
    (not (urology_hold))
    (not (finding (verdict_is appropriate)))
    (exists (finding (verdict_is uncertain)))
    ?status <- (foley_status (verdict_is unknown))
    =>
    (modify ?status (verdict_is uncertain))
)

(defrule conclude-indeterminate "No indication found, but core data is missing"
    (phase conclude)
    (not (urology_hold))
    (not (finding (verdict_is appropriate)))
    (not (finding (verdict_is uncertain)))
    (missing_data)
    ?status <- (foley_status (verdict_is unknown))
    =>
    (modify ?status (verdict_is indeterminate))
)

(defrule conclude-inappropriate "Complete data and no indication: closed-world default"
    (phase conclude)
    (not (urology_hold))
    (not (finding (verdict_is appropriate)))
    (not (finding (verdict_is uncertain)))
    (not (missing_data))
    ?status <- (foley_status (verdict_is unknown))
    =>
    (modify ?status (verdict_is inappropriate))
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; ACTION RULES (Figure 4: remove the Foley if no criterion applies)
;; They wait for the final verdict because they need a value other than unknown.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defrule action-continue "Appropriate and Foley in place"
    (foley_status (verdict_is appropriate))
    (foley (in_place_is yes))
    =>
    (assert (recommendation (action_is continue)
        (text_is "Continue the Foley while the indication persists. Reassess daily and remove it when the stop condition on the appropriate finding is met.")))
)

(defrule action-place "Appropriate and no Foley"
    (foley_status (verdict_is appropriate))
    (foley (in_place_is no))
    =>
    (assert (recommendation (action_is place)
        (text_is "Foley placement is appropriate. Document the indication and review daily for removal.")))
)

(defrule action-review-in-place "Uncertain and Foley in place"
    (foley_status (verdict_is uncertain))
    (foley (in_place_is yes))
    =>
    (assert (recommendation (action_is clinical_review)
        (text_is "Appropriateness is uncertain. Review whether the Foley is still needed and consider the alternatives.")))
)

(defrule action-review-no-foley "Uncertain and no Foley"
    (foley_status (verdict_is uncertain))
    (foley (in_place_is no))
    =>
    (assert (recommendation (action_is clinical_review)
        (text_is "Appropriateness is uncertain. Consider the alternatives before placing a Foley.")))
)

(defrule action-remove "Inappropriate and Foley in place"
    (foley_status (verdict_is inappropriate))
    (foley (in_place_is yes))
    =>
    (assert (recommendation (action_is remove)
        (text_is "No appropriate indication was found. REMOVE the Foley catheter.")))
)

(defrule action-do-not-place "Inappropriate and no Foley"
    (foley_status (verdict_is inappropriate))
    (foley (in_place_is no))
    =>
    (assert (recommendation (action_is do_not_place)
        (text_is "No appropriate indication was found. Do NOT place a Foley catheter.")))
)

(defrule action-consult-urology "Urology hold"
    (foley_status (verdict_is defer_to_urology))
    =>
    (assert (recommendation (action_is consult_urology)
        (text_is "Urologic involvement: do not place or remove a Foley without urology input. Consult urology.")))
)

(defrule action-gather-information "Indeterminate"
    (foley_status (verdict_is indeterminate))
    =>
    (assert (recommendation (action_is gather_more_information)
        (text_is "No indication was found, but core findings are missing. Record them and re-run the assessment.")))
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; SURVEILLANCE 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defrule cauti-window-note "Foley in place more than 2 days: NHSN CAUTI window"
    (foley (in_place_is yes) (dwell_days_is ?days&:(> ?days 2)))
    =>
    (assert (surveillance_note
        (text_is (str-cat "Foley in place " ?days " days (>2 consecutive days): patient is in the NHSN CAUTI surveillance window. Monitor for fever, suprapubic tenderness, or CVA pain."))))
)
