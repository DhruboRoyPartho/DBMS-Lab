--1:
SELECT * FROM sysobjects
SELECT name FROM sysobjects WHERE xtype ='U'

--2:
SELECT * FROM authors;
SELECT AU_LNAME, STATE FROM authors;
SELECT * FROM authors WHERE STATE ='CA'
Select * FROM authors WHERE STATE ='CA' AND AU_LNAME='WHITE'

--task1
select title from titles where ytd_sales>8000;
--task2
select ytd_sales from titles where royalty between 12 and 24

--5:
SELECT * FROM titles;
SELECT TYPE, MAX(PRICE) FROM TITLES GROUP BY TYPE ;

--6
SELECT TYPE, AVG(PRICE) from TITLES GROUP BY TYPE HAVING AVG(PRICE) > 15;

--task3
--without coloum name
SELECT TYPE, AVG(PRICE),SUM(ytd_sales) from TITLES GROUP BY TYPE;
--with coloum name
SELECT TYPE, AVG(PRICE) AS AVG_PRICE, SUM(YTD_SALES) AS TOTAL_SALES
FROM TITLES GROUP BY TYPE;

--7

SELECT  SUBSTRING(AU_FNAME,1,1) + '. ' + AU_LNAME AS AUTHOR_NAME,PHONE FROM AUTHORS;