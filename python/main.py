from leukemia_ml.data import (
    load_complete_case_data,
    BASELINE_FEATURES,
    RESPONSE_FEATURES,
    COMBINED_FEATURES
)

from leukemia_ml.rf_pipeline import train_rf_cv

def main():
    
    data = load_complete_case_data()

    feature_sets = {
        "baseline" : BASELINE_FEATURES,
        "early_response" : RESPONSE_FEATURES,
        "combined" : COMBINED_FEATURES
    }

    results = {}

    for name, features in feature_sets.items():

        predictions = train_rf_cv(
            data,
            features
        )

        results[name] = predictions

        print(f"{name} : {len(predictions)} predictions generated!")



if __name__ == "__main__":
    results = main()