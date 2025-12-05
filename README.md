# Vetty_Data_Role
# SQL Test – Vetty Data Internship

This repository contains my solutions to the SQL assignment provided by Vetty for the Data Intern role.
The questions were based on two datasets — transactions and items — as shown in the problem statement 

data_role

.

# Contents

solution.sql → Contains all SQL queries (Q1 to Q8)

Queries include clean formatting, comments, and clear logic behind each step.

# Problem Summary

Based on the given dataset snapshots, the task involved:

Monthly purchase counts (excluding refunds)

Finding stores with ≥5 orders in Oct 2020

Calculating shortest purchase → refund interval

First-order GTV per store

Most popular first-purchase item

Refund processability flag (≤ 72 hours)

Identifying second purchase per buyer (non-refunded)

Fetching the second transaction timestamp per buyer

# Approach

Used window functions (ROW_NUMBER) for ranking-based questions

Used date/time differences with EXTRACT(EPOCH) for interval calculations

Filtered refund / non-refund transactions based on question requirements

Ensured every query is modular, readable, and directly executable on the provided schema

# Execution

All queries were validated locally on a PostgreSQL-compatible environment, ensuring:

Correct grouping

Accurate filtering

Edge-case handling (refunds, timestamps, buyer-level ranking)
