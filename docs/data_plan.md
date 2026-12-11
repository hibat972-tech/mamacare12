# Data plan (draft)

| Stage | Source | Purpose | Condition |
|---|---|---|---|
| 1 | Synthetic data (`ml/generate_synthetic.py`) | Build and test the pipeline | Always labeled as simulated |
| 2 | Initial survey of new mothers | Understand needs, shape the catalog | Consent form + ethical approval |
| 3 | Pilot study inside the app | Real check-ins and feedback for evaluation | Consent form + ethical approval + specialist-reviewed catalog |

Target: `helpful = 1` if the mother rates a suggestion 4 or 5 out of 5.
Split: by mother (no mother in both train and test).
Metrics: Precision@3 and NDCG@3 versus the rule-based baseline.



# Data Collection and Management Plan

## 1. Data Requirements

## 2. Data Sources
### 2.1 Public Datasets
### 2.2 Synthetic Data
### 2.3 Mother Needs Survey
### 2.4 Expert Evaluation
### 2.5 User Feedback

## 3. Data Collection Procedure

## 4. Ethical Approval and Consent

## 5. Privacy and Data Protection

## 6. Data Cleaning

## 7. Feature Engineering

## 8. Target Variable

## 9. Training and Testing Split

## 10. Evaluation Metrics

## 11. Data Limitations