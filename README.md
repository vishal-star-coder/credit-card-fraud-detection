# Credit Card Fraud Detection

This project analyses credit card transactions to find patterns in fraud and builds a machine learning model to predict fraud transactions.

![Dashboard](dashboard/fraud_dashboard.png)

## Objective
- Find when, where and in which categories fraud happens
- Calculate how much money is lost to fraud
- Build a model to predict whether a transaction is fraud or not

## Dataset
- Source: [Credit Card Transactions Fraud Detection Dataset (Kaggle)](https://www.kaggle.com/datasets/kartik2112/fraud-detection)
- 1,852,394 transactions from Jan 2019 to Dec 2020 (simulated data)
- Two files: fraudTrain.csv (1,296,675 rows) and fraudTest.csv (555,719 rows)
- The full files are too large for GitHub, so only a sample of 5,000 rows is included in the `data` folder

## Tools Used
- **SQL Server** – data analysis using SQL queries
- **Python** – Pandas, NumPy, Matplotlib, Seaborn
- **Scikit-learn** – Logistic Regression and Random Forest

## Project Structure
```
credit-card-fraud-detection/
├── data/
│   └── sample_transactions.csv
├── sql/
│   └── fraud_analysis.sql
├── notebooks/
│   └── fraud_detection.ipynb
├── images/
├── dashboard/
│   ├── fraud_dashboard.png
│   └── fraud_dashboard.pdf
├── requirements.txt
└── README.md
```

## Key Findings

| Metric | Value |
|---|---|
| Total transactions | 1,852,394 |
| Fraud transactions | 9,651 (0.52%) |
| Total amount | $129.8 million |
| Fraud amount | $5.12 million (3.95%) |
| Average fraud amount | $531 |
| Average genuine amount | $68 |

1. **Night time fraud:** About 85% of fraud happens between 10 PM and 3 AM.
2. **Category:** shopping_net, misc_net, shopping_pos and grocery_pos make up about 93% of the fraud amount.
3. **Amount:** Transactions above $500 have a very high fraud rate (about 21-22%).
4. **Age:** Customers aged 55 and above have the highest fraud percentage.
5. **Trend:** Monthly fraud amount goes up and down with no clear trend.

![Fraud by hour](images/fraud_by_hour.png)

![Fraud by category](images/fraud_by_category.png)

![Fraud by amount](images/fraud_by_amount.png)

## Machine Learning Model

The model was trained on fraudTrain.csv and tested on fraudTest.csv.

**Features used:** amount, category, gender, hour, age, city population

| Model | Accuracy | Precision | Recall | F1 Score |
|---|---|---|---|---|
| Logistic Regression | 99.6% | 0% | 0% | 0.00 |
| Random Forest | 99.9% | 93.7% | 78.1% | 0.85 |

- Logistic Regression has high accuracy but did not catch any fraud, because 99.5% of the data is genuine. This shows that accuracy alone is not a good measure for fraud detection.
- Random Forest caught 1,676 out of 2,145 fraud transactions in the test data, with only 113 false alarms.
- It caught **91% of the fraud amount** in the test data.

![Confusion matrix](images/confusion_matrix.png)

## Suggestions
- Add extra verification (like OTP) for high-value transactions at night.
- Monitor the high-risk categories more closely.
- Send fraud alerts and awareness messages to senior customers.
- Use the Random Forest model to flag suspicious transactions for review.

## Author
**Vishal Singh**
