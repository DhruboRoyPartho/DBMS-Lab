--USE PUBS;

SELECT * FROM SYS.TABLES;

SELECT * FROM AUTHORS;

SELECT * FROM publishers;

SELECT * FROM titles;

SELECT * FROM TITLEAUTHOR;

--discussion-2 Task 1.i   Last name, title id show from authors and titleauthor tables based on au_id
--SELECT AU_LNAME, TITLE_ID FROM authors JOIN titleauthor on authors.au_id=titleauthor.au_id;

--Task 1.ii discussion-2
SELECT title_id, au_lname FROM authors JOIN titleauthor on authors.au_id = titleauthor.au_id;


-- Disscussion -2 Task-2.iii
SELECT au_lname, pub_name FROM authors, publishers

SELECT * FROM titles WHERE royalty = (SELECT avg(royalty) FROM titles);

SELECT avg(royalty) from titles;

USE master;


--SELECT
--    t.title,
--    a.au_fname,
--    a.au_lname
--FROM
--    authors AS a
--INNER JOIN
--    titleauthor AS ta ON a.au_id = ta.au_id
--INNER JOIN
--    titles AS t ON ta.title_id = t.title_id;

--SELECT title, au_fname, au_lname FROM authors, titleauthor, titles WHERE authors.au_id = titleauthor.au_id AND titleauthor.title_id = titles.title_id;

--SELECT
--    title,
--    au_fname,
--    au_lname
--FROM
--    authors INNER JOIN titleauthor ON authors.au_id = titleauthor.au_id INNER JOIN
--    titles ON titleauthor.title_id = titles.title_id;

SELECT title, au_fname, au_lname, pub_name FROM authors, titleauthor, titles, publishers WHERE authors.au_id = titleauthor.au_id AND titleauthor.title_id = titles.title_id AND titles.pub_id = publishers.pub_id;

SELECT title, au_fname, au_lname, pub_name
FROM authors INNER JOIN titleauthor ON authors.au_id = titleauthor.au_id
INNER JOIN titles ON titleauthor.title_id = titles.title_id
INNER JOIN publishers ON titles.pub_id = publishers.pub_id

SELECT title, au_fname, au_lname, pub_name FROM authors JOIN titleauthor JOIN titles JOIN  publishers ON titles.pub_id = publishers.pub_id ON titleauthor.title_id = titles.title_id ON authors.au_id = titleauthor.au_id 

SELECT au_fname, au_lname FROM authors, titleauthor, titles  WHERE royalty = (SELECT max(royalty) FROM titles) AND authors.au_id = titleauthor.au_id AND titleauthor.title_id = titles.title_id;



USE master;
CREATE TABLE CustomerAndSuppliers (
	cusl_id char(6) PRIMARY KEY CHECK (cusl_id LIKE '[CS][0-9][0-9][0-9][0-9][0-9]'),
	cusl_fname char(15) NOT NULL,
	cusl_lname char(15),
	cusl_address text,
	cusl_telno char(12) CHECK (cusl_telno LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
	cusl_city char(12) DEFAULT 'Rajshahi',
	sales_amnt MONEY CHECK (sales_amnt >= 0),
	proc_amnt MONEY CHECK (proc_amnt >= 0)
);



DROP TABLE CustomerAndSuppliers;

select * from CustomerAndSuppliers;

INSERT CustomerAndSuppliers 
(cusl_id, cusl_fname, cusl_lname, cusl_address, cusl_telno, cusl_city, sales_amnt, proc_amnt) VALUES
('C00003', 'Shreya', '', 'Mohammodpur', '018123456780', 'Dhaka', 9.0, 10.0);


-- Task 4
USE master;
CREATE TABLE Item (
	item_id varchar(10) PRIMARY KEY CHECK (item_id LIKE '[P][0-9][0-9][0-9][0-9][0-9]'),
	item_name varchar(12),
	item_category varchar(10) CHECK (item_category IN ('Electrical', 'Mechanical', 'Software', 'Books')),
	item_price float(12) CHECK (item_price >= 0),
	item_qoh int CHECK (item_qoh >= 0),
	item_last_sold DATE DEFAULT CAST(GETDATE() AS DATE)
);

SELECT * FROM Item;

INSERT Item (item_id, item_name, item_category, item_price, item_qoh) VALUES
('P10004', 'Gora', 'Books', 335.5, 4);

DELETE FROM Item
WHERE item_id = 'P10000';



-- Task 4
USE master;
CREATE TABLE Transactions (
	tran_id char(10) PRIMARY KEY CHECK (tran_id LIKE '[T][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
	item_id varchar(10),
	tran_type char(1) CHECK (tran_type IN ('S', 'O')),
	FOREIGN KEY (item_id) REFERENCES Item(item_id)
);

SELECT * FROM Transactions;

INSERT INTO Transactions (tran_id, item_id, tran_type)
VALUES ('T000000002', 'P10002', 'O');
