# Dataset – Fraud Pattern Evolution Tracker

## Overview

This folder contains the cleaned transaction dataset used to analyse fraudulent transaction behaviour.

## File Included

- `Fraud_Transactions_Clean.csv`

## Dataset Source

IEEE-CIS Fraud Detection dataset.

The transaction and identity datasets were combined using Transaction ID.

## Important Columns

| Column         | Description                   |
| -------------- | ----------------------------- |
| TransactionID  | Unique transaction identifier |
| TransactionDT  | Transaction time information  |
| TransactionAmt | Transaction amount            |
| ProductCD      | Product category code         |
| isFraud        | Fraud indicator               |
| card1–card6    | Card-related attributes       |
| P_emaildomain  | Purchaser email domain        |
| R_emaildomain  | Recipient email domain        |
| DeviceType     | Device category               |
| DeviceInfo     | Device information            |
| id_30          | Operating system information  |
| id_31          | Browser information           |
| id_33          | Device screen information     |

## Data Preparation

- Combined transaction and identity datasets.
- Used a LEFT JOIN on TransactionID.
- Selected relevant columns.
- Handled missing values where appropriate.
- Prepared the cleaned dataset for Excel, SQL and Power BI.

## Target Column

`isFraud`

- 0 = Legitimate transaction.
- 1 = Fraudulent transaction.

## Purpose

To analyse transaction fraud patterns, identify trends and understand the characteristics associated with fraudulent transactions.
