"""Check that each patient in patients/ gets the expected verdict, action, and rules."""

from pathlib import Path

import pytest

from cauti_assistant import run_patient

FOLDER = Path(__file__).resolve().parents[1]

EXPECTED = {
    # patient: (verdict, action, exactly the rules that fire)
    "P01": ("appropriate", "place", {"A1", "A4", "A5", "A6", "A9", "N2", "N3"}),
    "P02": ("appropriate", "continue", {"A2", "A7", "A8", "A11", "A12", "N8", "N9"}),
    "P03": ("appropriate", "place", {"A3", "A10", "N14"}),
    "P04": ("uncertain", "clinical_review", {"U3", "N10"}),
    "P05": ("uncertain", "clinical_review", {"U1", "U4", "N11"}),
    "P06": ("inappropriate", "remove", {"N1", "N5", "N7", "N12"}),
    "P07": ("inappropriate", "do_not_place", {"N4", "N6", "N13"}),
    "P08": ("indeterminate", "gather_more_information", set()),
    "P09": ("defer_to_urology", "consult_urology", {"A6", "U2", "U5"}),
}


def facts_of(env, template_name):
    return [fact for fact in env.facts() if fact.template.name == template_name]


def summarize(env):
    """The (verdict, action, rules fired) for a finished run, in the same shape as EXPECTED."""
    verdict = str(facts_of(env, "foley_status")[0]["verdict_is"])
    action = str(facts_of(env, "recommendation")[0]["action_is"])
    rules = {str(f["rule_id_is"]) for f in facts_of(env, "finding")}
    return (verdict, action, rules)


@pytest.mark.parametrize("patient_id", sorted(EXPECTED))
def test_patient(patient_id):
    env = run_patient(FOLDER / "patients" / f"{patient_id}.clp")
    assert summarize(env) == EXPECTED[patient_id]
