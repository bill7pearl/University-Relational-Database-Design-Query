
# University Relational Database - Design & Query

## Overview
This document describes the design, normalization, and implementation of a university information system database that stores student, instructor, course, and enrollment data.

---

## STEP 1: Schema Design

### Database Entities

#### 1. **Instructors**
- **Purpose**: Store information about instructors teaching courses
- **Attributes**:
  - `instructor_id` (Primary Key): Unique identifier
  - `name` (NOT NULL): Instructor's full name
  - `department` (NOT NULL): Department name
  - `email` (UNIQUE, NOT NULL): Email address

**Constraint Rationale**:
- `UNIQUE` on email prevents duplicate instructor emails
- `NOT NULL` ensures all instructors have required information
- `CHECK` constraints validate non-empty strings

---

#### 2. **Courses**
- **Purpose**: Store course information and link to instructors
- **Attributes**:
  - `course_id` (Primary Key): Unique identifier
  - `title` (NOT NULL): Course name
  - `credits` (NOT NULL, CHECK 0 < credits ≤ 4): Credit hours
  - `instructor_id` (Foreign Key): Links to Instructors table

**Relationships**: *One-to-Many* with Instructors (one instructor can teach multiple courses)

**Constraint Rationale**:
- `CHECK` on credits ensures valid credit hours (1-4)
- `FOREIGN KEY` with `ON DELETE RESTRICT` prevents deletion of instructors still teaching courses
- `ON UPDATE CASCADE` updates references if instructor_id changes

---

#### 3. **Students**
- **Purpose**: Store student information
- **Attributes**:
  - `student_id` (Primary Key): Unique identifier
  - `name` (NOT NULL): Student's full name
  - `email` (UNIQUE, NOT NULL): Email address
  - `age` (NOT NULL, CHECK 17 < age < 100): Student age

**Constraint Rationale**:
- `UNIQUE` on email prevents duplicate student emails
- `CHECK` on age ensures valid university-age students (over 17, reasonable upper limit)
- `NOT NULL` ensures all required student data is present

---

#### 4. **Enrollments** (Junction Table)
- **Purpose**: Implement many-to-many relationship between Students and Courses
- **Attributes**:
  - `enrollment_id` (Primary Key): Unique identifier
  - `student_id` (Foreign Key): Links to Students
  - `course_id` (Foreign Key): Links to Courses
  - `grade` (CHECK): Letter grade (A, B, C, D, F, or NULL)
  - `enrollment_date` (DEFAULT): Date of enrollment

**Relationships**:
- *Many-to-Many* between Students and Courses (normalized)
- Multiple students can enroll in same course
- Each student can enroll in multiple courses

**Constraint Rationale**:
- `UNIQUE(student_id, course_id)` prevents duplicate enrollments
- `CHECK` on grade validates only valid letter grades
- `ON DELETE CASCADE` removes enrollments when student or course deleted
- `ON UPDATE CASCADE` updates references if keys change

---

## STEP 2: Normalization Analysis (Up to 3NF)

### First Normal Form (1NF)
✅ **Achieved**: All attributes contain atomic values
- Each attribute stores single, indivisible values
- No repeating groups or arrays
- Example: `grade` is a single value, not a list of grades

### Second Normal Form (2NF)
✅ **Achieved**: No partial dependencies
- All non-prime attributes depend on *entire* primary key
- `Enrollments` table: grade depends on (student_id, course_id) pair
- No non-key attribute depends on only part of composite key

**Example of 2NF violation avoided**:
```
❌ BAD: Student_Courses (student_id, name, course_id, title, grade)
    Why: 'name' depends only on student_id, 'title' depends only on course_id
✅ GOOD: Separate Students, Courses, and Enrollments tables
```

### Third Normal Form (3NF)
✅ **Achieved**: No transitive dependencies
- Non-key attributes depend *only* on primary key, not on other non-key attributes
- No indirect dependencies through other columns

**Example of 3NF violation avoided**:
```
❌ BAD: Students (student_id, name, major_id, major_name, major_location)
    Why: major_name and major_location transitively depend on student_id through major_id
✅ GOOD: Separate Students and Majors tables with foreign key
```

**Our Schema is 3NF**:
- Instructors: All attributes depend directly on instructor_id
- Courses: All attributes depend directly on course_id (except FK to Instructors)
- Students: All attributes depend directly on student_id
- Enrollments: Attributes depend on the (student_id, course_id) combination

---

## STEP 3: Sample Data

### Instructors (3 records)
| ID | Name | Department | Email |
|----|------|------------|-------|
| 1 | Dr. Emily Johnson | Computer Science | emily.johnson@university.edu |
| 2 | Prof. Michael Chen | Mathematics | michael.chen@university.edu |
| 3 | Dr. Sarah Williams | Computer Science | sarah.williams@university.edu |

### Courses (3 records)
| ID | Title | Credits | Instructor |
|----|-------|---------|------------|
| 1 | Database Systems | 3 | Dr. Emily Johnson |
| 2 | Linear Algebra | 4 | Prof. Michael Chen |
| 3 | Web Development | 3 | Dr. Sarah Williams |

### Students (3 records)
| ID | Name | Email | Age |
|----|------|-------|-----|
| 1 | Alice Martinez | alice.martinez@university.edu | 20 |
| 2 | Bob Thompson | bob.thompson@university.edu | 22 |
| 3 | Charlie Lee | charlie.lee@university.edu | 19 |

### Enrollments (4 records)
| ID | Student | Course | Grade | Date |
|----|---------|--------|-------|------|
| 1 | Alice Martinez | Database Systems | A | 2025-01-15 |
| 2 | Alice Martinez | Web Development | B | 2025-01-15 |
| 3 | Bob Thompson | Database Systems | B | 2025-01-16 |
| 4 | Charlie Lee | Linear Algebra | A | 2025-01-16 |

---

## STEP 4: Query Execution

### Query 1: Students in "Database Systems"
```sql
SELECT DISTINCT s.student_id, s.name, s.email, s.age, e.grade
FROM Students s
INNER JOIN Enrollments e ON s.student_id = e.student_id
INNER JOIN Courses c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems'
ORDER BY s.name;
```

**Result**: Returns Alice Martinez (grade A) and Bob Thompson (grade B)

**Explanation**: Uses INNER JOINs to find students whose enrollments match the course title. DISTINCT ensures each student appears once.

---

### Query 2: Courses with Instructor Names
```sql
SELECT c.course_id, c.title, c.credits, i.name AS instructor_name, i.department
FROM Courses c
INNER JOIN Instructors i ON c.instructor_id = i.instructor_id
ORDER BY c.title;
```

**Result**: Lists all courses with instructor details

**Explanation**: INNER JOIN combines course and instructor information using the foreign key relationship.

---

### Query 3: Students Not Enrolled in Any Course
```sql
SELECT s.student_id, s.name, s.email, s.age
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL
ORDER BY s.name;
```

**Result**: Students with no enrollments (empty if all students have enrollments)

**Explanation**: LEFT JOIN returns all students; WHERE clause filters to those without matching enrollment records (NULL enrollment_id).

---

### Query 4: Update Student Email
```sql
UPDATE Students
SET email = 'alice.new.email@university.edu'
WHERE student_id = 1;
```

**Effect**: Changes Alice Martinez's email address

**Verification**:
```sql
SELECT student_id, name, email FROM Students WHERE student_id = 1;
```

---

### Query 5: Delete Course by ID
```sql
DELETE FROM Courses
WHERE course_id = 2;
```

**Effect**: Deletes Linear Algebra course. Related enrollment records are cascade-deleted.

**Verification**:
```sql
SELECT course_id, title FROM Courses ORDER BY course_id;
```

---

## Key Design Decisions

| Decision | Rationale |
|----------|-----------|
| Separate `Enrollments` table | Implements many-to-many relationship; avoids data redundancy; allows tracking of individual enrollment status |
| `UNIQUE` on student/instructor emails | Ensures system can uniquely identify users; prevents confusion |
| `CHECK` constraints on age and credits | Validates business logic at database level; prevents invalid data entry |
| `CASCADE` delete on Enrollments | When student/course deleted, related enrollments also deleted (maintains referential integrity) |
| `RESTRICT` delete on instructor courses | Prevents deletion of instructor with active courses (must reassign first) |
| `DEFAULT` enrollment_date | Automatically records enrollment date for audit trail |

---

## How to Use This Database

### Using SQLite
```bash
sqlite3 university.db < university_database.sql
```

### Using MySQL
```bash
mysql -u username -p database_name < university_database.sql
```

### Using PostgreSQL
May require minor syntax adjustments (e.g., SERIAL instead of AUTOINCREMENT)

---

## Additional Queries Provided

1. **View all student enrollments**: Shows all students with courses and grades
2. **Courses per instructor**: Counts courses taught by each instructor
3. **Average GPA per student**: Calculates GPA from grades (4.0 scale)

These demonstrate common reporting scenarios and aggregation patterns.

---

## Extensions for Future Development

1. **Add Departments table**: Normalize departments from Instructors
2. **Add Prerequisites**: Track course prerequisites
3. **Add Time Schedules**: Track course meeting times and locations
4. **Add Grades History**: Archive completed courses separately
5. **Add Attendance**: Track student attendance records
6. **Add Degree Programs**: Group courses into degree requirements

