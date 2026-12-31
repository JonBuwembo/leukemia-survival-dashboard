from leukemia_ml.data import load_complete_case_data, BASELINE_FEATURES
from leukemia_ml.train import build_rf_pipeline
import pandas as pd


data = load_complete_case_data()

def train_rf_cv(data, features):
    predictions = []

    for fold in range(1, 6):

        train = data[data["fold"] != fold] # 2, 3, 4,5
        valid = data[data["fold"] == fold]

        pipeline = build_rf_pipeline(features)

        pipeline.fit(
            train[features],
            train["deceased"],
        )

        death_index = list(
            pipeline.named_steps["classifier"].classes_
        ).index(1)

        death_probabilities = pipeline.predict_proba(
            valid[features]
        )[:, death_index]

        fold_predictions = pd.DataFrame(
            {
                "probability" : death_probabilities,
                "patient_id" : valid["patient_id"].to_numpy(),
                "fold" : valid["fold"].to_numpy(),
                "actual" : valid["deceased"].to_numpy()
            }
        )

        predictions.append(fold_predictions)

    oof_predictions = pd.concat(predictions, ignore_index=True)

    # Tests
    assert len(oof_predictions) == len(data)
    assert oof_predictions["patient_id"].is_unique
    assert oof_predictions["probability"].between(0, 1).all()
    assert not oof_predictions["probability"].isna().any()

    return oof_predictions


