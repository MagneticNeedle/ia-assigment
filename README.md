# Marketing Campaign Effectiveness — Take-Home

End-to-end classification project on the UCI Portuguese Bank Marketing dataset. Predicts whether a customer will subscribe to a term deposit and translates the model into business decisions.

See `assignment.pdf` for the original brief.

## Dataset

Not committed. Download from the Kaggle competition page and extract into `marketing-data/`:

- https://www.kaggle.com/competitions/marketing-data/overview

Expected files: `marketing-data/train.csv`, `marketing-data/test.csv`, `marketing-data/sampleSubmission.csv`.

## Setup

Requires [`uv`](https://docs.astral.sh/uv/) and Python 3.11.

```sh
uv sync
uv run jupyter notebook notebook.ipynb
```

Or execute headlessly:

```sh
uv run jupyter nbconvert --execute --to notebook --inplace notebook.ipynb
```
