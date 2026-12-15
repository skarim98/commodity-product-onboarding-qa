# Commodity Product Onboarding QA

## The scenario
A commodities trading desk already trades copper and crude oil and is onboarding a new product: LME aluminium futures. I'm the QA analyst responsible for end-to-end testing, proving the product works from trade booking through to settlement and regulatory reporting before it goes into UAT.

## What this project tests
- **Front office:** product setup and trade capture
- **Middle office:** positions, mark-to-market using real World Bank prices, and risk limits
- **Back office:** trade confirmations and settlement
- **Regulatory reporting:** every trade has the fields a regulator expects
- **Reconciliation:** data matches as it hands off between each stage

## Tools
- SQLite (DB Browser) and SQL for data validation
- Jira for user stories, test cases and defects

## Status
Work in progress.
