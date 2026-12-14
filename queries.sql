-- 1. Revenue by department
SELECT d.dept_name, COUNT(DISTINCT a.admission_id) AS admissions, ROUND(SUM(bi.amount),0) AS revenue
FROM admissions a
JOIN doctors doc ON doc.doctor_id = a.doctor_id
JOIN departments d ON d.dept_id = doc.dept_id
JOIN bill_items bi ON bi.admission_id = a.admission_id
GROUP BY d.dept_name
ORDER BY revenue DESC;

-- 2. Occupancy rate by month (beds occupied / beds available)
SELECT substr(a.admit_date,1,7) AS month,
       ROUND(SUM(a.days) * 100.0 / ((SELECT COUNT(*) FROM rooms) * 30), 1) AS occupancy_pct
FROM admissions a
GROUP BY month
ORDER BY month
LIMIT 6;

-- 3. Average length of stay by department
SELECT d.dept_name, ROUND(AVG(a.days),2) AS avg_days
FROM admissions a
JOIN doctors doc ON doc.doctor_id = a.doctor_id
JOIN departments d ON d.dept_id = doc.dept_id
GROUP BY d.dept_name
ORDER BY avg_days DESC;

-- 4. Top 5 doctors by billed revenue
SELECT doc.doctor_name, d.dept_name, ROUND(SUM(bi.amount),0) AS revenue
FROM admissions a
JOIN doctors doc ON doc.doctor_id = a.doctor_id
JOIN departments d ON d.dept_id = doc.dept_id
JOIN bill_items bi ON bi.admission_id = a.admission_id
GROUP BY doc.doctor_id
ORDER BY revenue DESC
LIMIT 5;

-- 5. Pending payments by patient (bill - paid)
SELECT p.patient_name, b.billed, COALESCE(py.paid, 0) AS paid,
       b.billed - COALESCE(py.paid, 0) AS pending
FROM admissions a
JOIN patients p ON p.patient_id = a.patient_id
JOIN (SELECT admission_id, SUM(amount) AS billed FROM bill_items GROUP BY admission_id) b
     ON b.admission_id = a.admission_id
LEFT JOIN (SELECT admission_id, SUM(amount) AS paid FROM payments GROUP BY admission_id) py
     ON py.admission_id = a.admission_id
ORDER BY pending DESC
LIMIT 10;

-- 6. Reconciliation: admissions with no bill line items (must be 0), and total billed vs total paid
SELECT
  (SELECT COUNT(*) FROM admissions a LEFT JOIN bill_items bi ON bi.admission_id = a.admission_id WHERE bi.item_id IS NULL) AS admissions_without_bill,
  (SELECT SUM(amount) FROM bill_items) AS total_billed,
  (SELECT SUM(amount) FROM payments)  AS total_paid,
  (SELECT SUM(amount) FROM bill_items) - (SELECT SUM(amount) FROM payments) AS outstanding;

-- 7. Payment mode split
SELECT mode, COUNT(*) AS payments, ROUND(SUM(amount),0) AS amount
FROM payments GROUP BY mode ORDER BY amount DESC;

-- 8. Monthly revenue trend
SELECT substr(a.discharge_date,1,7) AS month, ROUND(SUM(bi.amount),0) AS revenue
FROM admissions a JOIN bill_items bi ON bi.admission_id = a.admission_id
GROUP BY month ORDER BY month DESC LIMIT 6;

-- 9. Room type utilisation (one Room line item per admission, so no row multiplication)
SELECT r.room_type, COUNT(*) AS stays, ROUND(AVG(a.days),1) AS avg_days,
       ROUND(SUM(bi.amount),0) AS room_revenue
FROM admissions a
JOIN rooms r ON r.room_id = a.room_id
JOIN bill_items bi ON bi.admission_id = a.admission_id AND bi.item_type = 'Room'
GROUP BY r.room_type
ORDER BY room_revenue DESC;

-- 10. Room charge check: billed room amount must equal rate x nights
SELECT COUNT(*) AS room_charge_errors
FROM admissions a
JOIN rooms r ON r.room_id = a.room_id
JOIN bill_items bi ON bi.admission_id = a.admission_id AND bi.item_type='Room'
WHERE bi.amount != r.rate_per_night * a.days;
