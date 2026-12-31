from sklearn.pipeline import Pipeline
from sklearn.ensemble import RandomForestClassifier


from .preprocessing import build_preprocessor


def build_rf_pipeline(features: list[str]) -> Pipeline:
    return (
        Pipeline([
            (
                "preprocessor",
                build_preprocessor(features=features)
            ),
            (
                "classifier",
                RandomForestClassifier(
                    n_estimators=500,
                    max_features=2,
                    min_samples_leaf=5,
                    random_state=5110,
                    n_jobs=1
                )
            )
        ])
    )