-- ===== Assignment-2: EmployeeDB =====
-- Drop DB if exists and create fresh
-- Optional part
IF DB_ID('EmployeeDB') IS NOT NULL
BEGIN
    ALTER DATABASE EmployeeDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE EmployeeDB;
END
GO

-- necessary part
CREATE DATABASE EmployeeDB;
GO
USE EmployeeDB;
GO

-- Create Employees table
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Department NVARCHAR(50),
    Salary DECIMAL(10,2)
);
GO

-- Create SalaryChanges table
CREATE TABLE SalaryChanges (
    ChangeID INT PRIMARY KEY,
    EmployeeID INT,
    NewSalary DECIMAL(10,2),
    ChangeDate DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Sal_Employee FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
);
GO

-- Create SalaryChangeLog table
CREATE TABLE SalaryChangeLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT,
    NewSalary DECIMAL(10,2),
    ChangeDate DATETIME
);
GO

-- Trigger: EnforceSalaryIncrease (AFTER INSERT, UPDATE)
-- Purpose: Prevent salary decreases. If NewSalary < current Employees.Salary -> rollback.
CREATE TRIGGER EnforceSalaryIncrease
ON SalaryChanges
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Employees e ON e.EmployeeID = i.EmployeeID
        WHERE i.NewSalary < e.Salary
    )
    BEGIN
        RAISERROR('Salary decrease detected. Operation aborted. New salary cannot be less than current salary.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

-- Trigger: LogSalaryChange (AFTER INSERT)
-- Purpose: Log successful salary changes and update Employees.Salary
CREATE TRIGGER LogSalaryChange
ON SalaryChanges
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Insert into log
    INSERT INTO SalaryChangeLog (EmployeeID, NewSalary, ChangeDate)
    SELECT i.EmployeeID, i.NewSalary, i.ChangeDate
    FROM inserted i;

    -- Update Employees salary
    UPDATE e
    SET e.Salary = i.NewSalary
    FROM Employees e
    JOIN inserted i ON e.EmployeeID = i.EmployeeID;
END;
GO

-- ----- Tests for Assignment-2 -----
-- Insert sample employees
INSERT INTO Employees (EmployeeID, FirstName, LastName, Department, Salary)
VALUES (1, N'John', N'Doe', N'IT', 5000.00),
       (2, N'Jane', N'Smith', N'HR', 6000.00);
GO

-- Valid salary increase (should succeed)
PRINT '--- Valid salary increase insert ---';
INSERT INTO SalaryChanges (ChangeID, EmployeeID, NewSalary) VALUES (100, 1, 5500.00);
GO
SELECT * FROM SalaryChanges;
SELECT * FROM SalaryChangeLog;
SELECT EmployeeID, Salary FROM Employees;
GO

-- Invalid salary decrease (should be blocked and show error)
PRINT '--- Invalid salary decrease insert ---';
BEGIN TRY
    INSERT INTO SalaryChanges (ChangeID, EmployeeID, NewSalary) VALUES (101, 1, 500.00);
END TRY
BEGIN CATCH
    PRINT 'Error: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Invalid UPDATE that decreases salary in SalaryChanges (should be blocked)
PRINT '--- Invalid UPDATE decreasing salary in SalaryChanges ---';
BEGIN TRY
    UPDATE SalaryChanges SET NewSalary = 400.00 WHERE ChangeID = 100;
END TRY
BEGIN CATCH
    PRINT 'Error: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Final checks
SELECT * FROM SalaryChanges;
SELECT * FROM SalaryChangeLog;
SELECT EmployeeID, Salary FROM Employees;
GO
