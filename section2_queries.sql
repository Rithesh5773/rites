-- Q2.1
SELECT a.city, COUNT(*) AS application_count
FROM applications ap
JOIN applicants a ON ap.applicant_id = a.applicant_id
GROUP BY a.city
ORDER BY application_count DESC;

-- Result (Q2.1):
     city  application_count
Bengaluru                 76
Hyderabad                 69
Ahmedabad                 65
     Pune                 63
   Mumbai                 59
    Delhi                 57
  Chennai                 56
  Kolkata                 55

-- Q2.2
SELECT ap.status,
       ROUND(AVG(a.cibil_score), 1) AS avg_cibil
FROM applications ap
JOIN applicants a ON ap.applicant_id = a.applicant_id
WHERE ap.status IN ('Approved', 'Rejected')
GROUP BY ap.status
ORDER BY ap.status;

-- Result (Q2.2):
  status  avg_cibil
Approved      710.7
Rejected      660.4

-- Q2.3
WITH rej AS (
  SELECT rejection_reason, COUNT(*) AS cnt
  FROM applications
  WHERE status = 'Rejected'
  GROUP BY rejection_reason
),
tot AS (SELECT SUM(cnt) AS total FROM rej)
SELECT r.rejection_reason,
       r.cnt,
       ROUND(100.0 * r.cnt / t.total, 1) AS pct_of_rejections
FROM rej r CROSS JOIN tot t
ORDER BY r.cnt DESC
LIMIT 3;

-- Result (Q2.3):
    rejection_reason  cnt  pct_of_rejections
 Insufficient Income   51               28.5
           Low CIBIL   49               27.4
Incomplete Documents   44               24.6

-- Q2.4
SELECT applicant_id,
       COUNT(*) AS num_applications,
       MAX(CASE WHEN status = 'Approved' THEN 1 ELSE 0 END) AS any_approved
FROM applications
GROUP BY applicant_id
HAVING COUNT(*) > 1
ORDER BY num_applications DESC;

-- Result (Q2.4):
Empty DataFrame
Columns: [applicant_id, num_applications, any_approved]
Index: []

