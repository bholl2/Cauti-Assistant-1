"""CAUTI Prevention Assistant: runs the Foley rules on patient files and prints the facts.

Usage:
    python cauti_assistant.py                    # every patient in patients/
    python cauti_assistant.py patients/P01.clp   # one patient
    python cauti_assistant.py --ask              # answer questions about a new patient
"""
import sys
from pathlib import Path

import clips

FOLDER = Path(__file__).parent
RULE_FILES = [FOLDER / "clips" / "cauti_templates.clp",
              FOLDER / "clips" / "foley_appropriateness.clp"]
QUESTION_FILE = FOLDER / "clips" / "foley_questions.clp"   # used in place of a patient file

# Facts are printed in this order: the patient's inputs, then the reasoning, then the result.
PRINT_ORDER = ["patient", "foley", "retention", "incontinence", "volume_need", "specimen_need",
               "comfort", "urologic", "stated_reason",
               "finding", "missing_data", "urology_hold",
               "foley_status", "recommendation", "surveillance_note"]


def run_patient(patient_file):
    """Load the rules and one patient, run both phases, and return the environment."""
    env = clips.Environment()
    for rule_file in RULE_FILES:
        env.load(str(rule_file))
    env.load(str(patient_file))              # the patient's deffacts (or the question rules)
    env.eval("(set-dynamic-constraint-checking TRUE)")   # a misspelled typed answer halts the run
    env.reset()                              # asserts the patient facts and (foley_status (verdict_is unknown))
    env.run()                                # phase 1: questions (--ask only) and findings

    if patient_file == QUESTION_FILE and not facts_of(env, "questions_done"):
        sys.exit("\nStopped: an answer was not one of the allowed values. Please run again.")

    env.assert_string("(phase conclude)")
    env.run()                                # phase 2: verdict and action
    return env


def facts_of(env, template_name):
    """All facts in the fact base with this template (or relation) name."""
    return [fact for fact in env.facts() if fact.template.name == template_name]


if __name__ == "__main__":
    if sys.argv[1:] == ["--ask"]:
        patient_files = [QUESTION_FILE]
    else:
        patient_files = sys.argv[1:] or sorted((FOLDER / "patients").glob("*.clp"))
    for patient_file in patient_files:
        env = run_patient(patient_file)
        print(f"\n===== {facts_of(env, 'patient')[0]['patient_id_is']} =====")
        for template_name in PRINT_ORDER:
            for fact in facts_of(env, template_name):
                print(fact)
