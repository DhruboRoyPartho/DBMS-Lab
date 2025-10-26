--SELECT * FROM SYSOBJECTS

--SELECT name, xtype FROM SYSOBJECTS WHERE XTYPE = 'U';

--USE pubs;

SELECT name FROM sys.tables

--SELECT * FROM titles;
--SELECT * FROM titles WHERE ytd_sales > 8000;

CREATE DATABASE dhrubo;

USE dhrubo;

-- Customer Table
CREATE TABLE Customer (
	CustomerID INT PRIMARY KEY,
	CustomerName VARCHAR(50)
);

SELECT * FROM Customer;

-- Orders Table
CREATE TABLE Orders (
	OrderID INT PRIMARY KEY,
	CustomerID INT,
	OrderDate DATE,
	Amount DECIMAL(10, 2),
	FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

SELECT * FROM Orders;
DROP TABLE orders;

-- Data Input into customer table
INSERT INTO Customer (CustomerID, CustomerName)
--VALUES (1, 'Alice');
--VALUES (2, 'Bob');
VALUES (3, 'Charlie');

-- Data insert into Orders table
INSERT INTO Orders (OrderID, CustomerID, OrderDate, Amount)
----VALUES (101, 1, '2025-08-25', 25000);
----VALUES (102, 1, '2025-08-27', 40000);
----VALUES (103, 2, '2025-08-28', 50000);
VALUES 
	(101, 1, '2025-08-25', 25000),
	(102, 1, '2025-08-27', 40000),
	(103, 2, '2025-08-28', 50000),
	(104, 3, '2025-08-29', 30000);

SELECT 
    Orders.OrderID,
    Customer.CustomerID,
    Customer.CustomerName,
    Orders.OrderDate,
    Orders.Amount
FROM Orders
INNER JOIN Customer ON Orders.CustomerID = Customer.CustomerID;


SELECT 
    Orders.OrderID,
    Customer.CustomerName,
    Orders.OrderDate,
    Orders.Amount
FROM Orders
INNER JOIN Customer ON Orders.CustomerID = Customer.CustomerID
WHERE Customer.CustomerName = 'Alice';