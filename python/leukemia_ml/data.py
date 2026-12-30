from pathlib import Path 
import pandas as pd 

# data.py -> leukemia_ml -> python -> root
PROJECT_ROOT = Path(__file__).resolve().parents[2]

PATIENT_PATH = PROJECT_ROOT / "data" / "clean" / "patients_clean.csv"
FOLDS_PATH = PROJECT_ROOT / "data" / "clean" / "cv_folds.csv"

BASELINE_FEATURES = ["age", "sex", "race", "ethnicity", "wbc", "cell_origin", "cns_status", "bcr_abl1"]
RESPONSE_FEATURES = ["blasts_day8", "blasts_day29", "mrd_day29"]
COMBINED_FEATURES = BASELINE_FEATURES + RESPONSE_FEATURES

def load_patient_data(
    patients_path: Path = PATIENT_PATH, 
    folds_path: Path = FOLDS_PATH
) -> pd.DataFrame:
    """Load cleaned patient data with the original R CV folds."""

    patients = pd.read_csv(patients_path)
    folds = pd.read_csv(folds_path)

    required_patient_cols = {
        "patient_id",
        "deceased",
        "complete_case"
    }

    required_fold_cols = {
        "patient_id",
        "fold"
    }

    missing = required_patient_cols - set(patients.columns)

    if missing:
        raise ValueError(f"Patient data missing columns: {sorted(missing)}")
    
    missing = required_fold_cols - set(folds.columns)

    if missing:
        raise ValueError(f"Fold data missing columns: {sorted(missing)}")

    if patients["patient_id"].isna().any():
        raise ValueError("Patient data contains missing patient IDs")
    
    if folds["patient_id"].isna().any():
        raise ValueError("Fold data contains missing patient IDs")
    
    if patients["patient_id"].duplicated().any():
        raise ValueError("Duplicate patient IDs in patient data.")
    
    if folds["patient_id"].duplicated().any():
        raise ValueError("Duplicated fold IDs in patient data.")

    data = patients.merge(
        folds,
        on="patient_id",
        how="left",
        validate="one_to_one",
        indicator=True,
    )

    # MORE tests needed
    if not data["_merge"].eq("both").all():
        raise ValueError("Some patients are missing CV fold assignments.")
    
    if len(folds) != len(patients):
        raise ValueError("Patient and fold files have different row counts")

    data = data.drop(columns = "_merge")

    if not data["fold"].isin([1, 2, 3, 4, 5]).all():
        raise ValueError("Fold assignments must be within 1 and 5")
    
    if not data["deceased"].isin([0, 1]).all():
        raise ValueError("deceased must contain only 0 and 1.")
    
    return data


def load_complete_case_data(
    patients_path: Path = PATIENT_PATH,
    folds_path: Path = FOLDS_PATH,
) -> pd.DataFrame:
    """ Return the original complete-case modeling cohort."""

    data = load_patient_data(patients_path, folds_path)

    # keep patients that are a complete case.

    missing_features = set(COMBINED_FEATURES) - set(data.columns)

    if missing_features:
        raise ValueError(f"Missing model features: {sorted(missing_features)}")
    
    complete_case = (
        data["complete_case"]
        .astype("string")
        .str.lower()
        .map(
                {
                    "true" : True, 
                    "false": False,
                    "1" : True,
                    "0" : False,
                }
            )
    )

    if complete_case.isna().any():
        raise ValueError("Unexpected values in complete_case.")
    
    actual_complete = data[COMBINED_FEATURES].notna().all(axis=1)

    if not actual_complete.equals(complete_case.astype(bool)):
        raise ValueError(
            "complete_case flags do not match feature completeness."
        )

    data = data.loc[complete_case.astype("boolean")].copy()

    if data[COMBINED_FEATURES].isna().any().any():
        raise ValueError("Complete-case cohort contains missing features.")
    
    return data.reset_index(drop=True)
    

if __name__ == "__main__":
    data = load_complete_case_data()

    print("Dataset shape:", data.shape)
    print("\nPatients per fold:")
    print(data["fold"].value_counts().sort_index())

    print("\nOutcome distribution:")
    print(data["deceased"].value_counts())

    print("\nOutcome proportions per fold:")
    print(
        pd.crosstab(
            data["fold"],
            data["deceased"],
            normalize="index"
        )
    )

