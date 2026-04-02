# Database Schema Reference

## Entity-Relationship Diagram (Text Format)

```
┌─────────────────────────┐
│     INSTRUCTORS         │
├─────────────────────────┤
│ PK instructor_id        │
│ name                    │
│ department              │
│ email (UNIQUE)          │
└────────────┬────────────┘
             │
             │ 1:N
             │
             ▼
┌─────────────────────────────────┐
│        COURSES                  │
├─────────────────────────────────┤
│ PK course_id                    │
│ title                           │
│ credits (CHECK: 1-4)            │
│ FK instructor_id ─────────────┐ │
└─────┬───────────────────────────┘
      │
      │ M:N
      │ (through ENROLLMENTS)
      │
      ▼
┌─────────────────────────────────┐
│      ENROLLMENTS                │
├─────────────────────────────────┤
│ PK enrollment_id                │
│ FK student_id  ──────┐          │
│ FK course_id   ──────┼─────────►│
│ grade                │          │
│ enrollment_date      │          │
└─────────────────────┘
      │
      │ M:N
      │
      ▼
┌─────────────────────────────────┐
│       STUDENTS                  │
├─────────────────────────────────┤
│ PK student_id                   │
│ name                            │
│ email (UNIQUE)                  │
│ age (CHECK: 17 < age < 100)     │
└─────────────────────────────────┘
```

---

## Table Definitions

### 1. INSTRUCTORS Table
```sql
CREATE TABLE Instructors (
    instructor_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);
```

**Constraints**:
- Primary Key: `instructor_id` (auto-generated)
- Unique: `email` (no duplicate emails)
- Not Null: `name`, `department`, `email`

**Data Type Choices**:
- `INTEGER PRIMARY KEY AUTOINCREMENT`: Automatically generates sequential IDs
- `VARCHAR(100)`: Accommodates typical name lengths
- `VARCHAR(50)`: Department names are shorter

---

### 2. COURSES Table
```sql
CREATE TABLE Courses (
    course_id INTEGER PRIMARY KEY AUTOINCREMENT,
    title VARCHAR(100) NOT NULL,
    credits INTEGER NOT NULL,
    instructor_id INTEGER NOT NULL,
    FOREIGN KEY (instructor_id) REFERENCES Instructors(instructor_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);
```

**Constraints**:
- Primary Key: `course_id`
- Foreign Key: `instructor_id` → Instructors(instructor_id)
  - ON DELETE RESTRICT: Cannot delete instructor with active courses
  - ON UPDATE CASCADE: If instructor_id changes, update references
- Check: `credits > 0 AND credits <= 4`

**Relationships**:
- **One Instructor : Many Courses** (1:N)
- One instructor can teach multiple courses
- Each course has exactly one instructor

---

### 3. STUDENTS Table
```sql
CREATE TABLE Students (
    student_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    age INTEGER NOT NULL
);
```

**Constraints**:
- Primary Key: `student_id`
- Unique: `email` (each student has unique email)
- Not Null: `name`, `email`, `age`
- Check: `age > 17 AND age < 100`

**Data Type Choices**:
- Age stored as `INTEGER` for simple range checking and calculations

---

### 4. ENROLLMENTS Table (Junction/Bridge Table)
```sql
CREATE TABLE Enrollments (
    enrollment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    grade VARCHAR(2),
    enrollment_date DATE DEFAULT CURRENT_DATE,
    UNIQUE(student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
```

**Constraints**:
- Primary Key: `enrollment_id`
- Foreign Keys:
  - `student_id` → Students(student_id) with CASCADE
  - `course_id` → Courses(course_id) with CASCADE
- Unique: `(student_id, course_id)` prevents duplicate enrollments
- Check: `grade IN ('A', 'B', 'C', 'D', 'F') OR grade IS NULL`
- Default: `enrollment_date` defaults to CURRENT_DATE

**Relationships**:
- **Many Students : Many Courses** (M:N)
- Implemented through this junction table
- CASCADE delete: If student or course deleted, related enrollments deleted

---

## Key Constraints Summary

| Entity | Constraint | Type | Purpose |
|--------|-----------|------|---------|
| Instructors | email | UNIQUE | Prevent duplicate instructor emails |
| Courses | credits | CHECK (0 < x ≤ 4) | Enforce valid credit hours |
| Courses | instructor_id | FK + RESTRICT | Link to instructor; prevent orphaned courses |
| Students | email | UNIQUE | Prevent duplicate student emails |
| Students | age | CHECK (17 < x < 100) | Ensure age is in valid range |
| Enrollments | student_id | FK + CASCADE | Link to student; delete if student deleted |
| Enrollments | course_id | FK + CASCADE | Link to course; delete if course deleted |
| Enrollments | (student_id, course_id) | UNIQUE | Prevent duplicate enrollment |
| Enrollments | grade | CHECK | Ensure valid grade letter |

---

## Data Flow Example

### Scenario: Enrolling a student in a course

1. **Check Student Exists**: Query `Students` table for student_id = 1
2. **Check Course Exists**: Query `Courses` table for course_id = 1
3. **Check Instructor Exists**: Course references instructor through FK
4. **Insert Enrollment**: 
   ```sql
   INSERT INTO Enrollments (student_id, course_id, grade) 
   VALUES (1, 1, NULL);
   ```
5. **Database Validates**:
   - Foreign key constraints checked
   - Unique constraint checked (same student-course combo not allowed)
   - Grade NULL is allowed initially

---

## Cardinality Relationships

| From | To | Type | Meaning |
|------|----|----|---------|
| Instructors | Courses | 1:N | One instructor teaches many courses |
| Students | Enrollments | 1:N | One student has many enrollments |
| Courses | Enrollments | 1:N | One course has many enrollments |
| Students | Courses | M:N | Many students take many courses (through Enrollments) |

---

## Normalization Proof

### First Normal Form (1NF) ✅
- All fields contain atomic (single) values
- No arrays, lists, or repeated groups
- Example: `grade` is single value 'A', not array ['A', 'B']

### Second Normal Form (2NF) ✅
- All non-prime attributes depend on entire primary key
- Single-key tables (Instructors, Students, Courses): Trivially satisfy 2NF
- Composite-key table (Enrollments): `grade` depends on (student_id, course_id) pair, not partial keys

### Third Normal Form (3NF) ✅
- No transitive dependencies
- Example avoided: NOT including `instructor_name` in Courses table
  - Would create dependency: course → instructor_id → instructor_name (transitive)
  - Instead: Courses → instructor_id → Instructors → instructor_name (acceptable)

---

## SQL Operations Summary

| Operation | SQL Example | Purpose |
|-----------|-------------|---------|
| Create | `CREATE TABLE Students (...)` | Define table structure |
| Insert | `INSERT INTO Students VALUES (...)` | Add records |
| Select | `SELECT * FROM Students` | Query data |
| Update | `UPDATE Students SET email = '...' WHERE id = 1` | Modify existing records |
| Delete | `DELETE FROM Courses WHERE id = 2` | Remove records |
| Join | `SELECT * FROM A JOIN B ON A.id = B.id` | Combine data from tables |

---

## Common Query Patterns

### Pattern 1: Finding entities by related entity
```sql
SELECT s.* FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems';
```

### Pattern 2: Finding unrelated entities (anti-join)
```sql
SELECT s.* FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL;
```

### Pattern 3: Aggregating related data
```sql
SELECT s.name, COUNT(e.course_id) as num_courses
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
GROUP BY s.student_id;
```

