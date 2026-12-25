
-- LAB SQL : 6760506012 Nurfatin borsu (PostgreSQL)
DROP VIEW IF EXISTS v_transcript;
DROP TABLE IF EXISTS enrollments, students, courses, departments, test_students;

-- 1) Tables and constraints
CREATE TABLE departments (
  dept_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  dept_name VARCHAR(60) NOT NULL UNIQUE
);
CREATE TABLE students (
  student_id CHAR(10) PRIMARY KEY CHECK (student_id ~ '^[0-9]{10}$'),
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  dept_id INT REFERENCES departments(dept_id) ON DELETE SET NULL
);
CREATE TABLE courses (
  course_code VARCHAR(10) PRIMARY KEY,
  course_name VARCHAR(100) NOT NULL,
  credit INT NOT NULL CHECK (credit BETWEEN 1 AND 6)
);
CREATE TABLE enrollments (
  student_id CHAR(10) NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
  course_code VARCHAR(10) NOT NULL REFERENCES courses(course_code) ON DELETE RESTRICT,
  term VARCHAR(6) NOT NULL,
  score NUMERIC(5,2) CHECK (score BETWEEN 0 AND 100),
  PRIMARY KEY (student_id, course_code, term)
);

-- 2) Data
INSERT INTO departments (dept_name) VALUES
('Computer Engineering'),('Electrical Engineering'),('Civil Engineering'),
('Mechanical Engineering'),('Industrial Engineering'),('Information Technology'),
('Computer Science'),('Mathematics'),('Physics'),('English');
INSERT INTO students VALUES
('6760506012','Nurfatin borsu','6760506012@example.com',1),
('9000000001','Anan Demo','anan@example.com',1),
('9000000002','Busaba Demo','busaba@example.com',1),
('9000000003','Chai Demo','chai@example.com',2),
('9000000004','Dara Demo','dara@example.com',2),
('9000000005','Ekkachai Demo','ekkachai@example.com',3),
('9000000006','Fah Demo','fah@example.com',4),
('9000000007','Ganya Demo','ganya@example.com',6),
('9000000008','Hana Demo','hana@example.com',7),
('9000000009','Itsara Demo','itsara@example.com',1),
('9000000010','Jira Demo','jira@example.com',5);
INSERT INTO courses VALUES
('CPE101','Programming',3),('CPE102','Data Structures',3),
('CPE201','Database Systems',3),('CPE301','Computer Networks',3),
('CPE302','Operating Systems',3),('MTH101','Calculus',3),
('PHY101','Physics',4),('ENG101','English',3),
('EE101','Circuits',3),('GEN101','Life Skills',2);
INSERT INTO enrollments VALUES
('6760506012','CPE101','1/2569',78),('6760506012','CPE102','1/2569',82),
('6760506012','MTH101','1/2569',70),('6760506012','CPE201','2/2569',85),
('9000000001','CPE101','1/2569',65),('9000000001','CPE201','2/2569',72),
('9000000002','CPE101','1/2569',90),('9000000002','CPE201','2/2569',88),
('9000000003','CPE102','1/2569',55),('9000000003','MTH101','1/2569',48),
('9000000004','CPE201','2/2569',67),('9000000005','CPE101','1/2569',74),
('9000000006','PHY101','1/2569',81),('9000000007','ENG101','1/2569',92),
('9000000008','CPE301','2/2569',77),('9000000009','MTH101','1/2569',60);

-- 3) Constraint tests (each must fail)
INSERT INTO enrollments VALUES ('9999999999','CPE101','1/2569',50);
INSERT INTO students VALUES ('9000000099','Copy Email','6760506012@example.com',1);
INSERT INTO courses VALUES ('XXX101','Bad Credit',10);
INSERT INTO courses VALUES ('XXX102',NULL,3);

-- 4) CRUD
UPDATE enrollments SET score=score+5 WHERE student_id='9000000003' AND course_code='MTH101' RETURNING *;
DELETE FROM students WHERE student_id='9000000001' RETURNING *;
SELECT student_id, full_name FROM students WHERE dept_id=1 ORDER BY student_id;

-- 5) Transaction
BEGIN;
UPDATE enrollments SET score=0 WHERE student_id='6760506012' AND course_code='CPE201';
SELECT * FROM enrollments WHERE student_id='6760506012';
ROLLBACK;
BEGIN;
UPDATE enrollments SET score=90 WHERE student_id='6760506012' AND course_code='CPE201';
COMMIT;

-- 6) JOIN, GROUP BY, CTE, VIEW
SELECT s.student_id, s.full_name, c.course_name, e.score
FROM students s
INNER JOIN enrollments e ON e.student_id=s.student_id
INNER JOIN courses c ON c.course_code=e.course_code
ORDER BY s.student_id, c.course_code;
SELECT s.student_id, s.full_name, c.course_name
FROM students s
LEFT JOIN enrollments e ON e.student_id=s.student_id
LEFT JOIN courses c ON c.course_code=e.course_code
WHERE e.student_id IS NULL;
SELECT c.course_code, c.course_name, COUNT(*) AS total, ROUND(AVG(e.score),2) AS avg_score
FROM courses c JOIN enrollments e ON e.course_code=c.course_code
GROUP BY c.course_code, c.course_name HAVING COUNT(*)>=2 ORDER BY total DESC;
WITH a AS (SELECT student_id, AVG(score) AS avg_score FROM enrollments GROUP BY student_id)
SELECT s.full_name, ROUND(a.avg_score,2) AS avg_score FROM a JOIN students s ON s.student_id=a.student_id
WHERE a.avg_score > (SELECT AVG(avg_score) FROM a) ORDER BY a.avg_score DESC;
CREATE VIEW v_transcript AS
SELECT s.student_id, s.full_name, c.course_code, c.course_name, c.credit, e.term, e.score
FROM students s JOIN enrollments e ON e.student_id=s.student_id
JOIN courses c ON c.course_code=e.course_code;
SELECT * FROM v_transcript WHERE student_id='6760506012';
-- 7) Index
CREATE TABLE test_students (id INT PRIMARY KEY, student_code VARCHAR(10) NOT NULL, full_name VARCHAR(50) NOT NULL, score INT NOT NULL);
INSERT INTO test_students SELECT g, 'S'||lpad(g::text,6,'0'), 'Student '||g, (random()*100)::int FROM generate_series(1,1000) AS g;
ANALYZE test_students;
EXPLAIN ANALYZE SELECT * FROM test_students WHERE student_code='S000500';
CREATE INDEX idx_test_code ON test_students (student_code);
ANALYZE test_students;
EXPLAIN ANALYZE SELECT * FROM test_students WHERE student_code='S000500';

-- 8) Index not used
EXPLAIN ANALYZE SELECT * FROM test_students WHERE student_code LIKE '%500';
EXPLAIN ANALYZE SELECT * FROM test_students WHERE upper(student_code)='S000500';
