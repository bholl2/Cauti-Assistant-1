;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; CAUTI PREVENTION ASSISTANT - QUESTIONS FOR A CLINICIAN
;; 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


(defrule ask-patient "First question: fires as soon as the program runs"
    =>
    (printout t "Patient ID: ")
    (bind ?id (readline))
    (printout t "Patient name: ")
    (bind ?name (readline))
    (assert (patient (patient_id_is ?id) (name_is ?name)))
)

(defrule ask-foley "Is a Foley already in place, and for how long?"
    (patient)
    =>
    (printout t "Is a Foley in place? [yes/no]: ")
    (bind ?in_place (read))
    (bind ?days 0)
    (if (eq ?in_place yes) then
        (printout t "  How many days has it been in place? ")
        (bind ?days (read)))
    (assert (foley (in_place_is ?in_place) (dwell_days_is ?days)))
)

(defrule ask-retention "Urinary retention; obstruction and ISC only if retained"
    (foley)
    =>
    (printout t "Urinary retention now? [acute/chronic/none/unknown]: ")
    (bind ?retention (read))
    (bind ?obstruction unknown)
    (bind ?isc unknown)
    (if (or (eq ?retention acute) (eq ?retention chronic)) then
        (printout t "  Bladder outlet obstruction? [none/noninfectious/infectious_or_traumatic/unknown]: ")
        (bind ?obstruction (read))
        (printout t "  Can intermittent catheterization (ISC) adequately empty the bladder? [yes/no/unknown]: ")
        (bind ?isc (read)))
    (assert (retention (retention_is ?retention) (obstruction_is ?obstruction)
                       (isc_feasible_is ?isc)))
)

(defrule ask-incontinence "Incontinence; cooperation, wound and turning only if incontinent"
    (retention)
    =>
    (printout t "Is the patient incontinent now? [yes/no/unknown]: ")
    (bind ?incontinent (read))
    (bind ?cooperative yes)
    (bind ?wound unknown)
    (bind ?turn unknown)
    (if (eq ?incontinent yes) then
        (printout t "  Is the patient cooperative (not combative or pulling at devices)? [yes/no]: ")
        (bind ?cooperative (read))
        (printout t "  Stage III/IV pressure ulcer that currently can't be kept clear of urine? [yes/no/unknown]: ")
        (bind ?wound (read))
        (printout t "  Can nurses turn the patient and give skin care, even with lift help? [yes/no/unknown]: ")
        (bind ?turn (read)))
    (assert (incontinence (incontinent_is ?incontinent) (cooperative_is ?cooperative)
                          (severe_wound_is ?wound) (nurses_can_turn_is ?turn)))
)

(defrule ask-volume-need "Urine volume measurement; follow-up only for daily volume"
    (incontinence)
    =>
    (printout t "Urine volume measurement needed now for treatment? [hourly/daily/post_void_residual/none/unknown]: ")
    (bind ?measurement (read))
    (bind ?otherwise unknown)
    (if (eq ?measurement daily) then
        (printout t "  Can it be assessed without a catheter (weights, urinal, commode)? [yes/no/unknown]: ")
        (bind ?otherwise (read)))
    (assert (volume_need (measurement_is ?measurement) (assessable_otherwise_is ?otherwise)))
)

(defrule ask-specimen-need "Urine specimen; follow-up only for a 24-hour sample"
    (volume_need)
    =>
    (printout t "Urine specimen needed now? [sterile_culture/nonsterile_random/twenty_four_hour/none/unknown]: ")
    (bind ?specimen (read))
    (bind ?otherwise unknown)
    (if (eq ?specimen twenty_four_hour) then
        (printout t "  Can it be collected without a catheter? [yes/no/unknown]: ")
        (bind ?otherwise (read)))
    (assert (specimen_need (specimen_is ?specimen) (obtainable_otherwise_is ?otherwise)))
)

(defrule ask-comfort "Comfort care and acute pain"
    (specimen_need)
    =>
    (printout t "Is the patient dying, with comfort-care goals a catheter would serve? [yes/no/unknown]: ")
    (bind ?dying (read))
    (printout t "Acute severe pain with movement now (e.g., unrepaired fracture)? [yes/no/unknown]: ")
    (bind ?pain (read))
    (assert (comfort (dying_comfort_goals_is ?dying) (acute_pain_with_movement_is ?pain)))
)

(defrule ask-urologic "Rare urologic flags"
    (comfort)
    =>
    (printout t "Gross hematuria with clots now? [yes/no]: ")
    (bind ?hematuria (read))
    (printout t "Documented difficult ISC or external catheter placement? [yes/no]: ")
    (bind ?difficult (read))
    (printout t "Patient reports past difficulty with ISC (not documented)? [yes/no]: ")
    (bind ?reported (read))
    (printout t "Long-term ISC patient asking for a Foley break? [yes/no]: ")
    (bind ?break (read))
    (printout t "Recent urologic procedure, urethral trauma, prostatitis, or a urology-placed catheter? [yes/no]: ")
    (bind ?urology (read))
    (assert (urologic (gross_hematuria_clots_is ?hematuria)
                      (difficult_placement_documented_is ?difficult)
                      (patient_reported_isc_difficulty_is ?reported)
                      (chronic_isc_break_request_is ?break)
                      (urology_involved_is ?urology)))
)

(defrule ask-stated-reason "Other reasons given for the Foley (last question)"
    (urologic)
    =>
    (printout t "Other reasons given for the Foley, separated by spaces (press Enter for none)" crlf)
    (printout t "  [fall_prevention icu_location patient_request transport bed_rest_only" crlf)
    (printout t "   fecal_incontinence_or_diarrhea uti_symptoms chronic_pain]: ")
    (bind ?reasons (explode$ (readline)))
    (assert (stated_reason (reasons_are ?reasons)))
    (assert (questions_done))
)
