# Quick Start Guide - Running the Database

## Option 1: Using SQLite (Recommended - No Installation Needed on Windows)

### Step 1: Open Command Prompt or PowerShell
```powershell
cd "c:\Users\lenovo\Desktop\gmc\University Relational Database – Design & Query"
```

### Step 2: Create and Run the Database
If you have SQLite installed:
```powershell
sqlite3 university.db < university_database.sql
```

If you don't have SQLite, download from: https://www.sqlite.org/download.html

### Step 3: Verify the Database
```powershell
sqlite3 university.db
```

You'll see the SQLite prompt: `sqlite>`

### Step 4: Run Individual Queries
Inside SQLite, execute any query from the SQL file:

```sql
-- View all instructors
SELECT * FROM Instructors;

-- View all students
SELECT * FROM Students;

-- Query 1: Students in Database Systems
SELECT DISTINCT s.student_id, s.name, s.email, s.age, e.grade
FROM Students s
INNER JOIN Enrollments e ON s.student_id = e.student_id
INNER JOIN Courses c ON e.course_id = c.course_id
WHERE c.title = 'Database Systems'
ORDER BY s.name;
```

Type `.exit` or `.quit` to exit SQLite.

---

## Option 2: Using DB Browser for SQLite (Visual Tool)

### Step 1: Download DB Browser for SQLite
https://sqlitebrowser.org/

### Step 2: Open the Application
1. Launch DB Browser
2. Click "Open Database"
3. Navigate to: `university.db` (created from the SQL file)
4. Click "Execute SQL" tab
5. Paste queries from `university_database.sql`
6. Click "Execute"

---

## Option 3: Using VS Code SQLite Extension

### Step 1: Install Extension
In VS Code Extensions, search for "sqlite" and install "SQLite" by alexcvzz

### Step 2: Create Database
1. Create a file: `university.db`
2. Right-click → "Open with SQLite"
3. Run the SQL commands from the file

---

## Sample Query Execution Results

### After Running the SQL File, You'll See:

#### Query 1: Students in Database Systems
```
student_id | name | email | age | grade
-----------|------|-------|-----|-------
1          | Alice Martinez | alice.martinez@university.edu | 20 | A
2          | Bob Thompson | bob.thompson@university.edu | 22 | B
```

#### Query 2: Courses with Instructors
```
course_id | title | credits | instructor_name | department
-----------|-------|---------|-----------------|------------
1 | Database Systems | 3 | Dr. Emily Johnson | Computer Science
3 | Web Development | 3 | Dr. Sarah Williams | Computer Science
```

Note: Linear Algebra (course 2) is deleted by Query 5, so it won't appear.

#### Query 3: Students Not Enrolled
```
(Empty result set - all students are enrolled)
```

---

## Verification Checklist

After running the SQL file, verify each step:

✅ **Step 1 - Schema Designed**: All 4 tables created with proper relationships
✅ **Step 2 - Tables Created**: Foreign keys and constraints applied
✅ **Step 3 - Sample Data Inserted**: 3 instructors, 3 courses, 3 students, 4 enrollments
✅ **Step 4 - Queries Executed**: All 5 required queries produce results

---

## Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| SQLite not recognized | Download from https://www.sqlite.org/download.html and add to PATH |
| File not found | Make sure you're in the correct directory where `university_database.sql` is located |
| "Foreign key constraint failed" | Ensure SQLite PRAGMA is enabled: `PRAGMA foreign_keys = ON;` |
| Query errors | Copy-paste query exactly as shown in `university_database.sql` |

---

## Modifying the Database

To make changes:

1. **Reset database**: Delete `university.db` file and recreate
2. **Add new student**: 
   ```sql
   INSERT INTO Students (name, email, age) VALUES ('Name', 'email@uni.edu', age);
   ```
3. **Enroll student in course**:
   ```sql
   INSERT INTO Enrollments (student_id, course_id, grade) VALUES (student_id, course_id, 'A');
   ```

---

## File Structure

```
University Relational Database – Design & Query/
├── university_database.sql          ← Main SQL file (run this)
├── DESIGN_DOCUMENTATION.md          ← Full design explanation
├── QUICK_START.md                   ← This file
└── university.db                    ← Database file (created after running SQL)
```

