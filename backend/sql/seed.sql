USE employee_mgmt;

SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM auth_tokens;
DELETE FROM employees;
DELETE FROM departments;
DELETE FROM users;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO departments (id, name, code) VALUES
    (1, 'Engineering', 'ENG'),
    (2, 'Product', 'PRD'),
    (3, 'Design', 'DSN'),
    (4, 'Sales', 'SLS'),
    (5, 'Human Resources', 'HRS'),
    (6, 'Finance', 'FIN');

-- Password for admin@zylu.local is Admin@123, for hr@zylu.local it is Hr@12345.
INSERT INTO users (id, name, email, password_hash, role) VALUES
    (1, 'Zylu Admin', 'admin@zylu.local', '$2y$12$YQCUgWOv5SvLn6sm8Q4BRO.E7WoG8LUGJDB.spJzpbTCFciGzz2WW', 'admin'),
    (2, 'Hema Raghavan', 'hr@zylu.local', '$2y$12$fzcPuSJtapGVpZuGtvuZxOQwia2Xy9ZQwm2VyRlsnHUyEuaPC7ehq', 'hr');

INSERT INTO employees
    (employee_code, first_name, last_name, email, phone, department_id, designation, joining_date, status, salary)
VALUES
    -- Active and strictly more than 5 years with the organization -> highlighted green.
    ('EMP001', 'Arjun', 'Mehta', 'arjun.mehta@zylu.local', '+91 98450 11001', 1,
     'Senior Engineering Manager', DATE_SUB(CURDATE(), INTERVAL 9 YEAR), 'active', 2850000),
    ('EMP002', 'Priya', 'Nair', 'priya.nair@zylu.local', '+91 98450 11002', 1,
     'Staff Software Engineer', DATE_SUB(CURDATE(), INTERVAL 87 MONTH), 'active', 2400000),
    ('EMP005', 'Rohan', 'Iyer', 'rohan.iyer@zylu.local', '+91 98450 11005', 2,
     'Director of Product', DATE_SUB(CURDATE(), INTERVAL 11 YEAR), 'active', 3100000),
    ('EMP007', 'Ananya', 'Rao', 'ananya.rao@zylu.local', '+91 98450 11007', 3,
     'Design Lead', DATE_SUB(CURDATE(), INTERVAL 74 MONTH), 'active', 1850000),
    ('EMP009', 'Vikram', 'Desai', 'vikram.desai@zylu.local', '+91 98450 11009', 4,
     'Regional Sales Head', DATE_SUB(CURDATE(), INTERVAL 102 MONTH), 'active', 2200000),
    ('EMP012', 'Kavya', 'Menon', 'kavya.menon@zylu.local', '+91 98450 11012', 5,
     'HR Manager', DATE_SUB(CURDATE(), INTERVAL 64 MONTH), 'active', 1200000),
    ('EMP014', 'Sameer', 'Khan', 'sameer.khan@zylu.local', '+91 98450 11014', 6,
     'Finance Controller', DATE_SUB(CURDATE(), INTERVAL 12 YEAR), 'active', 2600000),
    ('EMP016', 'Neha', 'Joshi', 'neha.joshi@zylu.local', '+91 98450 11016', 1,
     'Engineering Manager', DATE_SUB(CURDATE(), INTERVAL 61 MONTH), 'active', 2000000),

    -- Active with exactly 5 years -> NOT highlighted (rule is "more than 5 years").
    ('EMP003', 'Rahul', 'Verma', 'rahul.verma@zylu.local', '+91 98450 11003', 1,
     'Senior Backend Developer', DATE_SUB(CURDATE(), INTERVAL 60 MONTH), 'active', 1700000),

    -- Active with less than 5 years -> not highlighted.
    ('EMP004', 'Sneha', 'Kulkarni', 'sneha.kulkarni@zylu.local', '+91 98450 11004', 2,
     'Product Manager', DATE_SUB(CURDATE(), INTERVAL 41 MONTH), 'active', 1500000),
    ('EMP006', 'Aditya', 'Sharma', 'aditya.sharma@zylu.local', '+91 98450 11006', 3,
     'Senior Product Designer', DATE_SUB(CURDATE(), INTERVAL 58 MONTH), 'active', 1400000),
    ('EMP008', 'Meera', 'Pillai', 'meera.pillai@zylu.local', '+91 98450 11008', 4,
     'Account Executive', DATE_SUB(CURDATE(), INTERVAL 26 MONTH), 'active', 900000),
    ('EMP010', 'Karan', 'Gupta', 'karan.gupta@zylu.local', '+91 98450 11010', 1,
     'Frontend Developer', DATE_SUB(CURDATE(), INTERVAL 20 MONTH), 'active', 1100000),
    ('EMP011', 'Ishita', 'Bose', 'ishita.bose@zylu.local', '+91 98450 11011', 5,
     'Talent Partner', DATE_SUB(CURDATE(), INTERVAL 8 MONTH), 'active', 750000),
    ('EMP013', 'Dev', 'Patel', 'dev.patel@zylu.local', '+91 98450 11013', 6,
     'Financial Analyst', DATE_SUB(CURDATE(), INTERVAL 35 MONTH), 'active', 980000),
    ('EMP015', 'Tanya', 'Singh', 'tanya.singh@zylu.local', '+91 98450 11015', 2,
     'Associate Product Manager', DATE_SUB(CURDATE(), INTERVAL 15 MONTH), 'active', 950000),
    ('EMP017', 'Aakash', 'Reddy', 'aakash.reddy@zylu.local', '+91 98450 11017', 1,
     'DevOps Engineer', DATE_SUB(CURDATE(), INTERVAL 37 MONTH), 'active', 1300000),
    ('EMP018', 'Riya', 'Sen', 'riya.sen@zylu.local', '+91 98450 11018', 3,
     'UX Researcher', DATE_SUB(CURDATE(), INTERVAL 52 MONTH), 'active', 1150000),

    -- Inactive employees -> never highlighted, even with long tenure.
    ('EMP019', 'Manish', 'Agarwal', 'manish.agarwal@zylu.local', '+91 98450 11019', 4,
     'Enterprise Sales Lead', DATE_SUB(CURDATE(), INTERVAL 10 YEAR), 'inactive', 1900000),
    ('EMP020', 'Pooja', 'Bhatt', 'pooja.bhatt@zylu.local', '+91 98450 11020', 6,
     'Accounts Executive', DATE_SUB(CURDATE(), INTERVAL 48 MONTH), 'inactive', 700000),

    -- On leave employees -> not highlighted.
    ('EMP021', 'Nikhil', 'Jain', 'nikhil.jain@zylu.local', '+91 98450 11021', 1,
     'Data Engineer', DATE_SUB(CURDATE(), INTERVAL 7 YEAR), 'on_leave', 1600000),
    ('EMP022', 'Divya', 'Kapoor', 'divya.kapoor@zylu.local', '+91 98450 11022', 3,
     'Visual Designer', DATE_SUB(CURDATE(), INTERVAL 31 MONTH), 'on_leave', 850000),

    -- Recent joiners.
    ('EMP023', 'Farhan', 'Ali', 'farhan.ali@zylu.local', '+91 98450 11023', 2,
     'Product Analyst', DATE_SUB(CURDATE(), INTERVAL 2 MONTH), 'active', 700000),
    ('EMP024', 'Lakshmi', 'Iyer', 'lakshmi.iyer@zylu.local', '+91 98450 11024', 5,
     'Recruiter', DATE_SUB(CURDATE(), INTERVAL 6 MONTH), 'active', 650000);

-- Sample profile photos shipped in backend/public/uploads.
UPDATE employees SET photo_path = 'emp_emp001.png' WHERE employee_code = 'EMP001';
UPDATE employees SET photo_path = 'emp_emp002.png' WHERE employee_code = 'EMP002';
UPDATE employees SET photo_path = 'emp_emp005.png' WHERE employee_code = 'EMP005';
UPDATE employees SET photo_path = 'emp_emp007.png' WHERE employee_code = 'EMP007';
UPDATE employees SET photo_path = 'emp_emp009.png' WHERE employee_code = 'EMP009';
