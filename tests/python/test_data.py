from pathlib import Path 
import sys

import pandas as pd 
import pytest

# Allow imports within python/
PROJECT_ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(PROJECT_ROOT / "python"))

from leukemia_ml.data import (
    COMBINED_FEATURES,
    load_patient_data,
    load_complete_case_data,
)

@pytest.fixture
def sample_csvs(tmp_path):
    """ create small synthetic patient and fold csv files."""

    patients = pd.DataFrame({
        "patient_id": ["P001", "P002", "P003", "P004", "P005"],
        "deceased" : [0, 1, 0, 1, 0],
        "complete_case": [True, True, False, True, True]
    })

    for feature in COMBINED_FEATURES:
        patients[feature] = 1.0
    
    folds = pd.DataFrame({
        "patient_id" : ["P001", "P002", "P003", "P004", "P005"],
        "fold" : [1, 2, 3, 4, 5]
    })


    # P003 is incomplete because MRD Day 29 is missing
    patients.loc[2, "mrd_day29"] = float("nan")

    patients_path = tmp_path / "patients.csv"
    folds_path = tmp_path / "folds.csv"

    patients.to_csv(patients_path, index=False)
    folds.to_csv(folds_path, index=False)

    return patients, folds, patients_path, folds_path 


def test_valid_data_loads(sample_csvs):
    patients, folds, patients_path, folds_path = sample_csvs

    result = load_patient_data(patients_path, folds_path)

    assert len(result) == 5
    assert set(result["fold"]) == {1, 2, 3, 4, 5}

def test_duplicate_patient_ids_rejected(sample_csvs):
    patients, folds, patients_path, folds_path = sample_csvs

    patients.loc[1, "patient_id"] = "P003"
    patients.to_csv(patients_path, index=False)

    with pytest.raises(ValueError, match="Duplicate patient IDs in patient data."):
        load_patient_data(patients_path, folds_path)

def test_invalid_fold_number(sample_csvs):
    patients, folds, patients_path, folds_path = sample_csvs

    folds.loc[3, "fold"] = 6
    folds.to_csv(folds_path, index=False)

    with pytest.raises(ValueError, match="Fold assignments must be within 1 and 5"):
        load_patient_data(patients_path, folds_path)

def test_missing_fold_assignments(sample_csvs):
    patients, folds, patients_path, folds_path = sample_csvs

    folds.loc[4, "patient_id"] = "P999"
    folds.to_csv(folds_path, index=False)

    with pytest.raises(ValueError, match="Some patients are missing CV fold assignments."):
        load_patient_data(patients_path, folds_path)

def test_complete_case_filter(sample_csvs):
    patients, folds, patients_path, folds_path = sample_csvs

    result = load_complete_case_data(patients_path, folds_path)

    assert len(result) == 4
    assert "P003" not in result["patient_id"].tolist()

    assert set(result["patient_id"]) == {
        "P001", "P002", "P004", "P005"
    }

def test_complete_case(sample_csvs):
    patients, folds, patients_path, folds_path = sample_csvs

    patients["complete_case"] = patients["complete_case"].astype("boolean")
    patients.loc[0, "complete_case"] = pd.NA
    patients.to_csv(patients_path, index=False)

    with pytest.raises(ValueError, match="Unexpected values in complete_case."):
        load_complete_case_data(patients_path, folds_path)

def test_incorrect_complete_case_assignment(sample_csvs):
    patients, folds, patients_path, folds_path = sample_csvs

    # P001 is marked complete but actually has a missing feature
    patients.loc[0, "mrd_day29"] = float("nan")

    # P003 is marked incomplete AND has a missing feature
    patients.loc[2, "mrd_day29"] = float("nan")

    patients.to_csv(patients_path, index=False)

    with pytest.raises(ValueError, match="complete_case flags do not match feature completeness."):
        load_complete_case_data(patients_path, folds_path)

def test_missing_model_feature_rejected(sample_csvs):
    patients, folds, patients_path, folds_path = sample_csvs

    patients = patients.drop(columns=["mrd_day29"])
    patients.to_csv(patients_path, index=False)

    with pytest.raises(ValueError, match="Missing model features"):
        load_complete_case_data(patients_path, folds_path)