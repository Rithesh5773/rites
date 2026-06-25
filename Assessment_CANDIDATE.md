# Finance Buddha — BI Analyst Take-Home Assessment

> **Role:** Business Intelligence Analyst
> **Round:** 2 of 3 — Take-Home Assignment
> **Time allowed:** 90 minutes
> **Total marks:** 100 points

---

## Before You Begin

**What to submit:**
Return a **single file** with all answers labelled clearly by question number (e.g. Q1.0, Q2.3). Accepted formats:

| Format | Best for |
|---|---|
| `.ipynb` (Jupyter Notebook) | Python + written answers in markdown cells |
| `.py` (Python script) | Python sections with comments |
| `.sql` (SQL script) | SQL section with comments |
| `.xlsx` (Excel workbook) | Excel section |

For **Section 4 (written answers)**, include them in the same file as markdown cells, comments, or a separate `.md` / `.docx`.

**How you will be assessed:**
A well-reasoned wrong answer scores higher than an unexplained right one. Show your working at every step.

**On metrics:** Do not assume standard formulas. **Define every metric you compute.** Justify your choice of formula — particularly your choice of denominator. Different definitions are sometimes equally defensible; what matters is that you state yours and are consistent.

---

## The Dataset

One year of loan application data (2025) for a fictional fintech platform. Provided as five CSV files and as one Excel workbook (`FinanceBuddha_Data.xlsx`, one sheet per table).

### Tables

| Table | Key Columns |
|---|---|
| `applicants` | `applicant_id`, `name`, `age`, `city`, `state`, `product`, `source`, `application_date`, `cibil_score`, `monthly_income`, `profile_completeness_score`, `employer_category` |
| `applications` | `application_id`, `applicant_id`, `product`, `source`, `loan_amount_requested`, `application_date`, `docs_submitted`, `credit_checked`, `status`, `approved_amount`, `rejection_reason`, `tat_days`, `bank_assigned`, `application_hour`, `time_on_website_minutes`, `loan_tenure_requested` |
| `marketing_spend` | `month`, `source`, `spend` |
| `disbursals` | `application_id`, `disbursed_amount`, `disbursal_date`, `bank_assigned` |
| `bureau` | `applicant_id`, `bureau_score`, `total_active_loans`, `total_outstanding_debt`, `credit_utilization_pct`, `inquiries_last_6m`, `inquiries_last_12m`, `max_dpd_ever`, `ever_delinquent`, `credit_age_months`, `total_accounts`, `ntc_flag`, `bureau_pull_date` |

**Status values in `applications`:** `Incomplete` | `Pending` | `Approved` | `Rejected`

**Note on `bureau`:** `ntc_flag = 1` means the applicant is New to Credit — no prior bureau history. `bureau_score` will be null for these applicants. `cibil_score` in the `applicants` table is **self-reported** at the time of application; `bureau_score` is the score independently pulled from the credit bureau.

---

## Section 1 — Python / pandas
### 48 points

Load the four CSV files using pandas.

---

#### Q1.0 — Data Quality Audit &nbsp; *(6 pts)* 🟢

**Before doing any analysis, audit the dataset.** Report findings for all five tables:

1. Are there duplicate rows in any table?
2. Are there null or missing values in key columns — specifically: `status`, `source`, `tat_days`, `docs_submitted`, `credit_checked` in `applications`; and `bureau_score` in `bureau`?
3. Are there any values in a column that are logically inconsistent given values in other columns of the same row? Give at least one example if you find any.
4. Are there referential integrity issues between tables — rows in one table that have no matching record in another table that should be joined? Check both directions for `disbursals ↔ applications` and `bureau ↔ applicants`.
5. How many applicants in the `bureau` table have `ntc_flag = 1`? Do any `bureau` rows lack a matching `applicant_id` in `applicants`?
6. Check whether all columns in each table appear to contain meaningful signal or if any may be redundant or unreliable. Flag your suspicions with a brief reason.

State each finding clearly. If the data were clean on a dimension, say so — don't just list problems.

---

#### Q1.1 — Load and count &nbsp; *(4 pts)* 🟢

Load all four tables. Print the number of rows in each.

---

#### Q1.2 — Application summary &nbsp; *(5 pts)* 🟢

From the `applications` table, compute and print:

- Total number of applications
- Count by status (Approved / Rejected / Incomplete / Pending)
- Overall approval rate — **define your formula and state your chosen denominator**

---

#### Q1.3 — Application funnel &nbsp; *(8 pts)* 🟡

Build the **application funnel** showing count at each stage:

```
Applied → Docs Submitted → Credit Checked → Approved → Disbursed
```

For each stage transition, compute the **drop-off percentage**. Note: the Disbursed count should come from the `disbursals` table — do not assume it equals the Approved count.

---

#### Q1.4 — Product breakdown &nbsp; *(7 pts)* 🟡

For each **loan product**, compute:

- Approval rate (using the same formula you defined in Q1.2)
- Average TAT in days — **state any cleaning or filtering you applied to `tat_days` before averaging, and why**

Present as a table sorted by approval rate ascending. State:
- Which product has the **worst approval rate**?
- Which product has the **longest average TAT**?

---

#### Q1.5 — Acquisition channel efficiency &nbsp; *(8 pts)* 🔴

For each acquisition **source** in `applications`, compute cost efficiency using the `marketing_spend` table.

- Not all sources in `applications` will have a matching entry in `marketing_spend`. State explicitly which sources have no spend data, how you handled them in your analysis, and why.
- Sort results by cost efficiency (best to worst among paid channels).
- Plot a **bar chart** of cost per acquisition by paid source only.
- State which paid channel has the **best** and **worst** cost efficiency.

---

#### Q1.6 — Find the Bug &nbsp; *(5 pts)* 🔴

A junior analyst wrote the following code to summarise the dataset:

```python
# Junior analyst's code
approval_rate = len(df[df['status'] == 'Approved']) / len(df) * 100
avg_tat = df[df['status'] == 'Approved']['tat_days'].mean()
print(f"Approval rate: {approval_rate:.1f}%")
print(f"Average TAT: {avg_tat:.1f} days")
```

This code contains **at least two errors**. For each:
1. Identify the error
2. Explain why it produces a wrong or misleading result
3. Write the corrected line

---

#### Q1.7 — Bureau Enrichment &nbsp; *(8 pts)* 🔴

Load `bureau.csv` and merge it with `applicants` and `applications`.

**1.** How many applicants have `ntc_flag = 1` (New to Credit — no bureau history)? What is their approval rate compared to applicants who do have bureau history? Use a consistent approval rate formula and state it.

**2.** The `applicants` table has a `cibil_score` column (self-reported at the time of application). The `bureau` table has a `bureau_score` (pulled independently from the credit bureau). Compare these two values for non-NTC applicants. How many applicants have a self-reported CIBIL score that is **more than 50 points higher** than their bureau score? What might explain this discrepancy — and what is the approval rate for this group compared to the rest?

**3.** Among **rejected** applicants, what is the average `inquiries_last_6m`? How does this compare to approved applicants? In one sentence, explain what a high `inquiries_last_6m` count typically signals about a borrower's credit behaviour.

Show your working for all three sub-questions.

---

## Section 2 — SQL
### 17 points

Load the CSV files into any SQL environment (SQLite is fine).

---

#### Q2.1 — Applications by city &nbsp; *(4 pts)* 🟢

How many applications came from each **city**? Sort descending.

*(Hint: join `applications` with `applicants` on `applicant_id`)*

---

#### Q2.2 — CIBIL score by outcome &nbsp; *(4 pts)* 🟢

What is the **average CIBIL score** of approved vs rejected applicants? Show both in one query result.

---

#### Q2.3 — Rejection reasons &nbsp; *(5 pts)* 🟡

List the **top 3 rejection reasons** by count. For each, show what **% of total rejections** it represents.

---

#### Q2.4 — Repeat applicants &nbsp; *(4 pts)* 🔴

Find all applicants who applied **more than once**. Show:

- Their `applicant_id`
- Number of applications submitted
- Whether any application was approved (1/0 flag)

Order by number of applications descending.

---

## Section 3 — Excel
### 15 points

Use `FinanceBuddha_Data.xlsx`.

---

#### Q3.1 — Approved flag + pivot &nbsp; *(6 pts)* 🟡

On the `applications` sheet:

1. Add a column `approved_flag` — formula-based (IF or IFS), not hardcoded — set to `1` if Approved, `0` otherwise.
2. Create a **pivot table** showing approval count by product.

---

#### Q3.2 — Data cleaning &nbsp; *(9 pts)* 🔴

The `messy_applications_raw` sheet has three problems:

| # | Problem | Example |
|---|---|---|
| 1 | `source` inconsistent formatting | "google ads" / "GOOGLE ADS" / "Google_Ads" |
| 2 | `status` mixed casing | "approved" / "APPROVED" / "Approved" |
| 3 | Duplicate rows | — |

Fix all three. Describe the **exact steps or formulas** used — a repeatable method scores higher than manual editing.

---

## Section 4 — Analysis and Judgment
### 20 points — written answers, no code needed

**Important:** All Section 4 answers must reference **specific numbers from your own analysis** in Sections 1 and 2. Answers that are generic — not grounded in your actual computed figures — will score in the weak band regardless of business reasoning quality.

---

#### Q4.1 &nbsp; *(5 pts)* 🟡

Your Q1.5 results include a source that has no marketing spend entry — and therefore no calculable CPA. The CMO wants to cut the single worst-performing **paid** channel to free up budget.

- Write a **3-bullet briefing note** to the CMO making the case for the cut, using your specific numbers.
- Add **one sentence** with the strongest counterargument.
- State your final recommendation.

---

#### Q4.2 &nbsp; *(5 pts)* 🔴

Using your **Q1.4 numbers**, a colleague proposes: *"The fix for TAT is simple — hire more underwriters."*

Using specific figures from your analysis, explain why this recommendation may address the symptom but not the root cause. What would you investigate first before recommending headcount?

---

#### Q4.3 &nbsp; *(5 pts)* 🔴

Your CEO sees your approval rate result and says *"great, over half are getting approved."* Your Risk Officer sees the same number and says *"this is dangerously high."*

Using data from your analysis, construct the **strongest argument for each perspective**. Which view do you agree with — and what single metric would you pull next to settle the debate?

---

#### Q4.4 &nbsp; *(5 pts)* 🔴

Write a **5-line executive summary** (plain English, no jargon, no code) covering:
- Your top 3 findings
- One immediate recommended action

Your audience is the Head of Operations, who has never seen this dataset. Every line must reference a number from your analysis.

---

## Scoring Summary

| Section | Tool | Points |
|---|---|---|
| Section 1 — Python / pandas (incl. bureau) | Python | 48 |
| Section 2 — SQL | SQL | 17 |
| Section 3 — Excel | Excel | 15 |
| Section 4 — Judgment | Written | 20 |
| **Total** | | **100** |

---

*Good luck. The Finance Buddha Talent Team looks forward to reviewing your work.*
