# SQL Command Reference - Individual Examples

This file contains individual SQL commands organized by operation type for easy copy-paste execution.

## TABLE CREATION COMMANDS

### Create Instructors Table
```sql
CREATE TABLE IF NOT EXISTS Instructors (
    instructor_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    CONSTRAINT chk_name_not_empty CHECK (LENGTH(name) > 0),
    CONSTRAINT chk_dept_not_empty CHECK (LENGTH(department) > 0)
);
```

### Create Courses Table
```sql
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
```

### Create Students Table
```sql
CREATE TABLE IF NOT EXISTS Students (
    student_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    age INTEGER NOT NULL,
    CONSTRAINT chk_age_valid CHECK (age > 17 AND age < 100),
    CONSTRAINT chk_student_name_not_empty CHECK (LENGTH(name) > 0)
);
```

### Create Enrollments Table
```sql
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
```

---

## DATA INSERTION COMMANDS

### Insert Instructors
```sql
-- Insert all 3 instructors
INSERT INTO Instructors (name, department, email) VALUES
('Dr. Emily Johnson', 'Computer Science', 'emily.johnson@university.edu'),
('Prof. Michael Chen', 'Mathematics', 'michael.chen@university.edu'),
('Dr. Sarah Williams', 'Computer Science', 'sarah.williams@university.edu');

-- Or insert one at a time:
INSERT INTO Instructors (name, department, email) 
VALUES ('Dr. Emily Johnson', 'Computer Science', 'emily.johnson@university.edu');
```

### Insert Courses
```sql
-- Insert all 3 courses
INSERT INTO Courses (title, credits, instructor_id) VALUES
('Database Systems', 3, 1),
('Linear Algebra', 4, 2),
('Web Development', 3, 3);

-- Or insert individually:
INSERT INTO Courses (title, credits, instructor_id) 
VALUES ('Database Systems', 3, 1);
```

### Insert Students
```sql
-- Insert all 3 students
INSERT INTO Students (name, email, age) VALUES
('Alice Martinez', 'alice.martinez@university.edu', 20),
('Bob Thompson', 'bob.thompson@university.edu', 22),
('Charlie Lee', 'charlie.lee@university.edu', 19);

-- Or insert individually:
INSERT INTO Students (name, email, age) 
VALUES ('Alice Martinez', 'alice.martinez@university.edu', 20);
```

### Insert Enrollments
```sql
-- Insert all 4 enrollments
INSERT INTO Enrollments (student_id, course_id, grade) VALUES
(1, 1, 'A'),
(1, 3, 'B'),
(2, 1, 'B'),
(3, 2, 'A');

-- Or insert individually:
INSERT INTO Enrollments (student_id, course_id, grade) 
VALUES (1, 1, 'A');
```

---

## QUERY 1: Students in "Database Systems"

```sql
-- Basic query
SELECT DISTINCT s.student_id, s.name, s.email, s.age, e.grade
FROM Students s
INNER JOIN Enrollments e ON s.student_id = e.student_id
INNER JOIN Courses c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems'
ORDER BY s.name;

-- Expected Result:
-- student_id | name | email | age | grade
-- 1 | Alice Martinez | alice.martinez@university.edu | 20 | A
-- 2 | Bob Thompson | bob.thompson@university.edu | 22 | B
```

### Variations:

**Simpler version with course ID:**
```sql
SELECT s.name, s.email, e.grade
FROM Students s
INNER JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.course_id = 1;  -- Assuming Database Systems has ID 1
```

**With enrollment date:**
```sql
SELECT s.name, e.grade, e.enrollment_date
FROM Students s
INNER JOIN Enrollments e ON s.student_id = e.student_id
INNER JOIN Courses c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems' AND e.grade IS NOT NULL;
```

---

## QUERY 2: Courses with Instructor Names

```sql
-- Main query
SELECT c.course_id, c.title, c.credits, i.name AS instructor_name, i.department
FROM Courses c
INNER JOIN Instructors i ON c.instructor_id = i.instructor_id
ORDER BY c.title;

-- Expected Result:
-- course_id | title | credits | instructor_name | department
-- 1 | Database Systems | 3 | Dr. Emily Johnson | Computer Science
-- 3 | Web Development | 3 | Dr. Sarah Williams | Computer Science
```

### Variations:

**List instructor with course count:**
```sql
SELECT i.name, COUNT(c.course_id) as course_count
FROM Instructors i
LEFT JOIN Courses c ON i.instructor_id = c.instructor_id
GROUP BY i.instructor_id, i.name
ORDER BY course_count DESC;
```

**Find instructor for specific course:**
```sql
SELECT i.name, i.department
FROM Instructors i
INNER JOIN Courses c ON i.instructor_id = c.instructor_id
WHERE c.title = 'Database Systems';
```

---

## QUERY 3: Students Not Enrolled in Any Course

```sql
-- Main query
SELECT s.student_id, s.name, s.email, s.age
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL
ORDER BY s.name;

-- Expected Result (empty if all students have enrollments)
-- student_id | name | email | age
```

### Variations:

**Using NOT EXISTS (alternative approach):**
```sql
SELECT s.student_id, s.name
FROM Students s
WHERE NOT EXISTS (
    SELECT 1 FROM Enrollments e WHERE e.student_id = s.student_id
);
```

**Count students not enrolled:**
```sql
SELECT COUNT(*) as unregistered_students
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL;
```

---

## QUERY 4: Update Student Email

```sql
-- Update Alice's email (student_id = 1)
UPDATE Students
SET email = 'alice.new.email@university.edu'
WHERE student_id = 1;

-- Update multiple students (set by condition)
UPDATE Students
SET email = 'newemail@domain.edu'
WHERE age > 21;
```

### Verification:
```sql
-- Verify the update
SELECT student_id, name, email FROM Students WHERE student_id = 1;

-- Show all updated emails
SELECT name, email FROM Students ORDER BY name;
```

### Before & After Verification:
```sql
-- Before: Check what will be updated
SELECT * FROM Students WHERE student_id = 1;

-- Execute update
UPDATE Students SET email = 'alice.new.email@university.edu' WHERE student_id = 1;

-- After: Verify update
SELECT * FROM Students WHERE student_id = 1;
```

---

## QUERY 5: Delete Course by ID

```sql
-- Delete Linear Algebra (course_id = 2)
DELETE FROM Courses
WHERE course_id = 2;

-- Delete by course name
DELETE FROM Courses
WHERE title = 'Linear Algebra';

-- Delete multiple courses
DELETE FROM Courses
WHERE credits = 4;
```

### Verification:
```sql
-- Show remaining courses
SELECT course_id, title FROM Courses ORDER BY course_id;

-- Count remaining courses
SELECT COUNT(*) as total_courses FROM Courses;

-- Show enrollments (deleted course enrollments should be removed due to CASCADE)
SELECT * FROM Enrollments WHERE course_id = 2;  -- Should be empty
```

### Safe Deletion (Check first):
```sql
-- BEFORE deletion - see what will be deleted
SELECT * FROM Courses WHERE course_id = 2;

-- Check related enrollments
SELECT e.*, c.title FROM Enrollments e 
JOIN Courses c ON e.course_id = c.course_id 
WHERE c.course_id = 2;

-- THEN delete
DELETE FROM Courses WHERE course_id = 2;

-- VERIFY deletion
SELECT * FROM Courses WHERE course_id = 2;  -- Should return no rows
```

---

## BONUS: UTILITY QUERIES

### View All Data (Summary)

**All Instructors:**
```sql
SELECT * FROM Instructors ORDER BY name;
```

**All Courses:**
```sql
SELECT * FROM Courses ORDER BY title;
```

**All Students:**
```sql
SELECT * FROM Students ORDER BY name;
```

**All Enrollments:**
```sql
SELECT * FROM Enrollments ORDER BY student_id, course_id;
```

---

### Detailed Views

**Students with their courses:**
```sql
SELECT s.name, c.title, e.grade, e.enrollment_date
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
LEFT JOIN Courses c ON e.course_id = c.course_id
ORDER BY s.name, c.title;
```

**Courses with enrollments:**
```sql
SELECT c.title, i.name, COUNT(e.enrollment_id) as total_enrolled
FROM Courses c
INNER JOIN Instructors i ON c.instructor_id = i.instructor_id
LEFT JOIN Enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.title, i.name
ORDER BY total_enrolled DESC;
```

**Enrollment summary:**
```sql
SELECT 
    s.name as student_name,
    c.title as course_title,
    e.grade,
    e.enrollment_date
FROM Enrollments e
INNER JOIN Students s ON e.student_id = s.student_id
INNER JOIN Courses c ON e.course_id = c.course_id
ORDER BY s.name, c.title;
```

---

### Aggregate Queries

**Student grade averages (GPA):**
```sql
SELECT 
    s.name,
    AVG(CASE 
        WHEN e.grade = 'A' THEN 4.0
        WHEN e.grade = 'B' THEN 3.0
        WHEN e.grade = 'C' THEN 2.0
        WHEN e.grade = 'D' THEN 1.0
        WHEN e.grade = 'F' THEN 0.0
        ELSE 0.0
    END) as avg_gpa,
    COUNT(e.enrollment_id) as courses_taken
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.grade IS NOT NULL
GROUP BY s.student_id, s.name
ORDER BY avg_gpa DESC;
```

**Courses per instructor:**
```sql
SELECT i.name, COUNT(c.course_id) as num_courses, i.department
FROM Instructors i
LEFT JOIN Courses c ON i.instructor_id = c.instructor_id
GROUP BY i.instructor_id, i.name, i.department
ORDER BY num_courses DESC;
```

**Students per course:**
```sql
SELECT c.title, COUNT(e.student_id) as num_students, i.name as instructor
FROM Courses c
LEFT JOIN Enrollments e ON c.course_id = e.course_id
INNER JOIN Instructors i ON c.instructor_id = i.instructor_id
GROUP BY c.course_id, c.title, i.name
ORDER BY num_students DESC;
```

---

## TROUBLESHOOTING COMMANDS

### Check table existence:
```sql
-- List all tables (SQLite)
.tables

-- Show table schema (SQLite)
.schema Instructors
.schema Courses
.schema Students
.schema Enrollments
```

### Check row counts:
```sql
SELECT 'Instructors' as table_name, COUNT(*) as row_count FROM Instructors
UNION ALL
SELECT 'Courses', COUNT(*) FROM Courses
UNION ALL
SELECT 'Students', COUNT(*) FROM Students
UNION ALL
SELECT 'Enrollments', COUNT(*) FROM Enrollments;
```

### Enable foreign key constraints (SQLite):
```sql
PRAGMA foreign_keys = ON;
```

### Show all constraints on a table:
```sql
PRAGMA foreign_key_list(Courses);
PRAGMA foreign_key_list(Enrollments);
```

