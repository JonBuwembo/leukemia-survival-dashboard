from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import OneHotEncoder

NUMERIC_FEATURES = [
    "age",
    "wbc",
    "blasts_day8",
    "blasts_day29",
    "mrd_day29",
]

CATEGORICAL_FEATURES = [
    "sex",
    "race",
    "ethnicity",
    "cell_origin",
    "cns_status",
    "bcr_abl1"
]


def build_preprocessor(features: list[str]) -> ColumnTransformer:
    numeric = [feature for feature in features if feature in NUMERIC_FEATURES]
    categorical = [feature for feature in features if feature in CATEGORICAL_FEATURES]

    unknown = set(features) - set(CATEGORICAL_FEATURES + NUMERIC_FEATURES)

    if unknown:
        raise ValueError(f"Unknonw feature(s) detected: {sort(unknown)}")

    return ColumnTransformer(
        transformers=[
            ("numeric", "passthrough", numeric), 
            (
                "categorical",
                OneHotEncoder(handle_unknown="ignore"),
                categorical,
            ),
        ],
        remainder="drop",
    )