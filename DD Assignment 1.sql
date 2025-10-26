-- ===== Assignment-1: UniversityDB =====
-- Drop DB if exists and create fresh
IF DB_ID('UniversityDB') IS NOT NULL
BEGIN
    ALTER DATABASE UniversityDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE UniversityDB;
END
GO

CREATE DATABASE UniversityDB;
GO
USE UniversityDB;
GO

-- Create Students table
CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50)
);
GO

-- Create Enrollments table
CREATE TABLE Enrollments (
    EnrollmentID INT PRIMARY KEY,
    StudentID INT,
    CourseName VARCHAR(100),
    EnrollmentDate DATE,
    CONSTRAINT FK_Enroll_Student FOREIGN KEY (StudentID) REFERENCES Students(StudentID)
);
GO

-- Create EnrollmentLog table
CREATE TABLE EnrollmentLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    EnrollmentID INT NULL,
    LogMessage VARCHAR(255),
    LogDate DATETIME DEFAULT GETDATE()
);
GO

-- Trigger: EnrollmentCheckTrigger (INSTEAD OF INSERT)
-- Purpose: Validate new enrollments; insert valid rows; log invalid attempts and raise error.
CREATE TRIGGER EnrollmentCheckTrigger
ON Enrollments
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH Candidates AS (
        SELECT i.*
        FROM inserted i
    ),
    Valid AS (
        SELECT c.*
        FROM Candidates c
        WHERE EXISTS (SELECT 1 FROM Students s WHERE s.StudentID = c.StudentID)
          AND c.EnrollmentDate <= CAST(GETDATE() AS DATE)
          AND (c.CourseName LIKE 'CS%' OR c.CourseName LIKE 'IT%')
    ),
    Invalid AS (
        SELECT c.*,
               CASE 
                 WHEN NOT EXISTS (SELECT 1 FROM Students s WHERE s.StudentID = c.StudentID) THEN 'Student does not exist'
                 WHEN c.EnrollmentDate > CAST(GETDATE() AS DATE) THEN 'Enrollment date is in the future'
                 WHEN NOT (c.CourseName LIKE 'CS%' OR c.CourseName LIKE 'IT%') THEN 'Course name must start with CS or IT'
                 ELSE 'Unknown reason'
               END AS Reason
        FROM Candidates c
        WHERE NOT EXISTS (SELECT 1 FROM Valid v WHERE v.EnrollmentID = c.EnrollmentID)
    )

    -- Insert valid rows
    INSERT INTO Enrollments (EnrollmentID, StudentID, CourseName, EnrollmentDate)
    SELECT EnrollmentID, StudentID, CourseName, EnrollmentDate
    FROM Valid;

    -- Log invalid attempts
    INSERT INTO EnrollmentLog (EnrollmentID, LogMessage)
    SELECT EnrollmentID, 'INVALID: ' + Reason
    FROM Invalid;

    -- If any invalid, raise error to indicate failure (details in EnrollmentLog)
    IF EXISTS (SELECT 1 FROM Invalid)
    BEGIN
        RAISERROR('One or more enrollments failed validation. See EnrollmentLog for details.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

-- Trigger: EnrollmentLogTrigger (AFTER INSERT)
-- Purpose: Log successful enrollments
CREATE TRIGGER EnrollmentLogTrigger
ON Enrollments
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO EnrollmentLog (EnrollmentID, LogMessage)
    SELECT i.EnrollmentID, 'SUCCESS: Enrollment inserted for StudentID=' + CONVERT(VARCHAR(20), i.StudentID)
    FROM inserted i;
END;
GO

-- ----- Tests for Assignment-1 -----
-- Insert a sample student
INSERT INTO Students (StudentID, FirstName, LastName) VALUES (1, 'Alice', 'Roy');
GO

-- Valid enrollment (should succeed)
PRINT '--- Valid enrollment insert ---';
INSERT INTO Enrollments (EnrollmentID, StudentID, CourseName, EnrollmentDate)
VALUES (1001, 1, 'CS101 Introduction', CAST(GETDATE() AS DATE));
GO
SELECT * FROM Enrollments;
SELECT * FROM EnrollmentLog;
GO

-- Invalid enrollment: non-existing student (should be logged as INVALID)
PRINT '--- Invalid enrollment (student missing) ---';
BEGIN TRY
    INSERT INTO Enrollments (EnrollmentID, StudentID, CourseName, EnrollmentDate)
    VALUES (1002, 999, 'CS201 Data', CAST(GETDATE() AS DATE));
END TRY
BEGIN CATCH
    PRINT 'Error: ' + ERROR_MESSAGE();
END CATCH;
GO
SELECT TOP 5 * FROM EnrollmentLog ORDER BY LogID DESC;
GO

-- Invalid enrollment: future date
PRINT '--- Invalid enrollment (future date) ---';
BEGIN TRY
    INSERT INTO Enrollments (EnrollmentID, StudentID, CourseName, EnrollmentDate)
    VALUES (1003, 1, 'IT102 Networking', DATEADD(DAY, 5, CAST(GETDATE() AS DATE)));
END TRY
BEGIN CATCH
    PRINT 'Error: ' + ERROR_MESSAGE();
END CATCH;
GO
SELECT TOP 5 * FROM EnrollmentLog ORDER BY LogID DESC;
GO
