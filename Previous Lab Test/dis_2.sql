SELECT * FROM titles;      --→ title_id, pub_id, royalty
SELECT * FROM AUTHORS;     --→ au_id,au name,
SELECT * FROM titleauthor; --→ title_id, au_id
select * from publishers;  --→ pub_name, pub_id

select au_lname,title_id from authors a join titleauthor ta on a.au_id=ta.au_id;

--task1 i
SELECT au_fname +' ' + au_lname as author_name ,title FROM authors a join titleauthor ta
on a.au_id=ta.au_id join titles t on ta.title_id =t.title_id;

--task1 ii
SELECT au_fname +' ' + au_lname as author_name ,title,pub_name FROM authors a join titleauthor ta
on a.au_id=ta.au_id join titles t on ta.title_id =t.title_id join publishers p on t.pub_id= p.pub_id;

--2
--task2:
select au_fname + ' ' + au_lname as author_name, a.city as au_city,
pub_name,p.city as pub_city from authors a,publishers p where a.city=p.city;

--3
select avg(royalty) from titles;
select * from titles where royalty = ( select avg(royalty) from titles);

--task3 : using only in
select au_fname + ' ' + au_lname as author_name from authors a 
where a.au_id IN (select ta.au_id from titleauthor ta WHERE ta.title_id 
IN (SELECT t.title_id  FROM titles t where t.royalty = (select max(royalty) from titles )));

-- tables
USE master;
CREATE TABLE CustomerAndSupplier (
	cust_id char(6) PRIMARY KEY CHECK (cust_id LIKE '[CS][0-9][0-9][0-9][0-9][0-9]'),
	cust_fname char(15) NOT NULL,
	cust_lname char(15),
	cust_address text,
	cust_telno char(12) CHECK (cust_telno LIKE '[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
	cust_city char(12) DEFAULT 'Rajshahi',
	sales_amnt MONEY CHECK (sales_amnt >= 0),
	proc_amnt MONEY CHECK (proc_amnt >= 0)
);

DROP TABLE CustomerAndSupplier;

INSERT INTO CustomerAndSupplier
(cust_id, cust_fname, cust_lname, cust_address, cust_telno, sales_amnt, proc_amnt)
VALUES
('C00027','BappY','HaldeR','binodpur','018-65788770',12,5),
('C00022','shuvo','mondol','meherchondi','019-65788870',02,4),
('C00031','dhrubo','roy','kazla','013-65788770',2,9);;

SELECT * FROM CustomerAndSupplier;


-- Task 4 (a)
USE master;
CREATE TABLE Item (
	item_id varchar(10) PRIMARY KEY CHECK (item_id LIKE '[P][0-9][0-9][0-9][0-9][0-9]'),
	item_name varchar(12),
	item_category varchar(15) CHECK (item_category IN ('Electrical', 'Stationery', 'Furniture', 'Books')),
	item_price float(12) CHECK (item_price >= 0),
	item_qoh int CHECK (item_qoh >= 0),
	item_last_sold DATE DEFAULT CAST(GETDATE() AS DATE)
);
DROP TABLE Item;
SELECT * FROM Item ;

INSERT INTO Item (item_id, item_name, item_category, item_price, item_qoh) VALUES

('P10001', 'Laptop', 'Electrical', 55000.00, 10),
('P10002', 'Pen', 'Stationery', 10.50, 100),
('P10003', 'Gora', 'Books', 335.50, 4),
('P10004', 'Chair', 'Furniture', 1200.00, 20);

--DELETE FROM Item
--WHERE item_id = 'P10004';

-- Task 4 (b)
USE master;
CREATE TABLE Transction (
	tran_id char(10) PRIMARY KEY CHECK (tran_id LIKE '[T][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
	item_id varchar(10),
	tran_type char(1) CHECK (tran_type IN ('S', 'O')),
	FOREIGN KEY (item_id) REFERENCES Item(item_id)
);
DROP TABLE Transction;
SELECT * FROM Transction;

INSERT INTO Transction (tran_id, item_id, tran_type)
VALUES  ('T000000001', 'P10001', 'O'),
		('T000000002', 'P10002', 'S'),
		('T000000003', 'P10003', 'O');


-- Sir
--Table : customer
CREATE TABLE CUSTOMER (
   CustomerID INT PRIMARY KEY,
   CustomerName VARCHAR (50),
   );

SELECT * FROM CUSTOMER;

INSERT INTO CUSTOMER (CustomerID,CustomerName) VALUES
(1,'Alice'),
(2,'Bob'),
(3,'Chorlie');

DROP TABLE CUSTOMER ; 

--Table : orders
CREATE TABLE ORDERS (
   OrderID INT PRIMARY KEY,
   CustomerID INT,
   OrderDate DATE,
   Amount DECIMAL (10,2),
   FOREIGN KEY (CustomerID) REFERENCES CUSTOMER (CustomerID) 
   );

SELECT * FROM ORDERS ;

INSERT INTO ORDERS (OrderID,CustomerID,OrderDate,Amount) VALUES
(101,1,'2025-08-12', 127.46),
(102,1,'2025-08-22', 131.06),
(104,2,'2025-10-20', 927.46),
(105,3,'2025-12-15', 27.46);

DROP TABLE ORDERS ; 

--Task 4: Get all orders with customer details

SELECT p.OrderID, p.OrderDate, p.Amount, p.CustomerID, c.CustomerName
FROM ORDERS p
JOIN CUSTOMER c ON p.CustomerID = c.CustomerID;

--Task 5: Find all orders placed by a specific customer (e.g., Alice)

SELECT p.OrderID, p.OrderDate, p.Amount, c.CustomerID, c.CustomerName
FROM ORDERS p
JOIN CUSTOMER c ON p.CustomerID = c.CustomerID
WHERE c.CustomerName = 'Alice';