-- ============================================================================
-- University Relational Database - Design & Query
-- ============================================================================
-- This database implements a normalized relational schema (up to 3NF) for a
-- university information system storing student, instructor, course, and
-- enrollment data.

-- ============================================================================
-- STEP 1 & 2: SCHEMA DESIGN AND TABLE CREATION
-- ============================================================================

-- Table 1: INSTRUCTORS
-- Primary entity storing instructor information
CREATE TABLE IF NOT EXISTS Instructors (
    instructor_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    CONSTRAINT chk_name_not_empty CHECK (LENGTH(name) > 0),
    CONSTRAINT chk_dept_not_empty CHECK (LENGTH(department) > 0)
);

-- Table 2: COURSES
-- Primary entity storing course information
-- Foreign key links to Instructors
CREATE TABLE IF NOT EXISTS Courses (
    course_id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(100) NOT NULL,
    credits INTEGER NOT NULL,
    instructor_id INTEGER NOT NULL,
    CONSTRAINT chk_credits_positive CHECK (credits > 0 AND credits <= 4),
    CONSTRAINT chk_title_not_empty CHECK (LENGTH(title) > 0),
    FOREIGN KEY (instructor_id) REFERENCES Instructors(instructor_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- Table 3: STUDENTS
-- Primary entity storing student information
CREATE TABLE IF NOT EXISTS Students (
    student_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    age INTEGER NOT NULL,
    CONSTRAINT chk_age_valid CHECK (age > 17 AND age < 100),
    CONSTRAINT chk_student_name_not_empty CHECK (LENGTH(name) > 0)
);

-- Table 4: ENROLLMENTS
-- Junction table (bridge table) implementing many-to-many relationship between Students and Courses
-- Normalized into separate table to satisfy 3NF and avoid redundancy
CREATE TABLE IF NOT EXISTS Enrollments (
    enrollment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    grade VARCHAR(2),
    enrollment_date DATE DEFAULT CURRENT_DATE,
    CONSTRAINT chk_grade_valid CHECK (grade IS NULL OR grade IN ('A', 'B', 'C', 'D', 'F')),
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    UNIQUE(student_id, course_id)
);

-- ============================================================================
-- NORMALIZATION NOTES:
-- ============================================================================
-- 1NF: All entities are atomic - each attribute contains only single values
-- 2NF: No partial dependencies - non-key attributes depend on entire primary key
-- 3NF: No transitive dependencies - non-key attributes depend only on primary key
--
-- Structure:
-- - Instructors: Contains only instructor-specific data
-- - Courses: Linked to one instructor (one-to-many relationship)
-- - Students: Contains only student-specific data
-- - Enrollments: Separate table for many-to-many relationship between Students and Courses
--   (avoids repeating student/course data and allows multiple enrollments per student)

-- ============================================================================
-- STEP 3: INSERT SAMPLE DATA
-- ============================================================================

-- Insert Instructors (3 instructors)
INSERT INTO Instructors (name, department, email) VALUES
('Dr. Emily Johnson', 'Computer Science', 'emily.johnson@university.edu'),
('Prof. Michael Chen', 'Mathematics', 'michael.chen@university.edu'),
('Dr. Sarah Williams', 'Computer Science', 'sarah.williams@university.edu');

-- Insert Courses (3 courses)
INSERT INTO Courses (title, credits, instructor_id) VALUES
('Database Systems', 3, 1),
('Linear Algebra', 4, 2),
('Web Development', 3, 3);

-- Insert Students (3 students)
INSERT INTO Students (name, email, age) VALUES
('Alice Martinez', 'alice.martinez@university.edu', 20),
('Bob Thompson', 'bob.thompson@university.edu', 22),
('Charlie Lee', 'charlie.lee@university.edu', 19);

-- Insert Enrollments (4 enrollment records covering different students and courses)
INSERT INTO Enrollments (student_id, course_id, grade) VALUES
(1, 1, 'A'),      -- Alice enrolled in Database Systems, grade A
(1, 3, 'B'),      -- Alice enrolled in Web Development, grade B
(2, 1, 'B'),      -- Bob enrolled in Database Systems, grade B
(3, 2, 'A');      -- Charlie enrolled in Linear Algebra, grade A

-- ============================================================================
-- STEP 4: QUERY EXECUTION
-- ============================================================================

-- QUERY 1: Retrieve all students enrolled in the course "Database Systems"
-- ============================================================================
SELECT DISTINCT s.student_id, s.name, s.email, s.age, e.grade
FROM Students s
INNER JOIN Enrollments e ON s.student_id = e.student_id
INNER JOIN Courses c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems'
ORDER BY s.name;

-- QUERY 2: List all courses along with the names of their instructors
-- ============================================================================
SELECT c.course_id, c.title, c.credits, i.name AS instructor_name, i.department
FROM Courses c
INNER JOIN Instructors i ON c.instructor_id = i.instructor_id
ORDER BY c.title;

-- QUERY 3: Find students who are not enrolled in any course
-- ============================================================================
SELECT s.student_id, s.name, s.email, s.age
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL
ORDER BY s.name;

-- QUERY 4: Update the email address of a student
-- ============================================================================
-- Example: Update Alice Martinez's email
UPDATE Students
SET email = 'alice.new.email@university.edu'
WHERE student_id = 1;

-- Verify the update
SELECT student_id, name, email FROM Students WHERE student_id = 1;

-- QUERY 5: Delete a course by its ID
-- ============================================================================
-- Example: Delete Linear Algebra (course_id = 2)
-- Note: Due to CASCADE constraint, related enrollment records will be deleted
DELETE FROM Courses
WHERE course_id = 2;

-- Verify the deletion
SELECT course_id, title FROM Courses ORDER BY course_id;

-- ============================================================================
-- ADDITIONAL USEFUL QUERIES
-- ============================================================================

-- View all students with their enrollments and grades
SELECT s.name, c.title, e.grade, e.enrollment_date
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
LEFT JOIN Courses c ON e.course_id = c.course_id
ORDER BY s.name, c.title;

-- Count courses per instructor
SELECT i.name, COUNT(c.course_id) as num_courses
FROM Instructors i
LEFT JOIN Courses c ON i.instructor_id = c.instructor_id
GROUP BY i.instructor_id, i.name
ORDER BY num_courses DESC;

-- Find average grade per student
SELECT s.name, AVG(
    CASE 
        WHEN e.grade = 'A' THEN 4.0
        WHEN e.grade = 'B' THEN 3.0
        WHEN e.grade = 'C' THEN 2.0
        WHEN e.grade = 'D' THEN 1.0
        WHEN e.grade = 'F' THEN 0.0
        ELSE 0.0
    END
) as avg_gpa
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.grade IS NOT NULL
GROUP BY s.student_id, s.name
ORDER BY avg_gpa DESC;
