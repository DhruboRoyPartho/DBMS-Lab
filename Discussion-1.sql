-- Discussion 1


-- Knowing the name of all tables
SELECT * FROM SYSOBJECTS WHERE XTYPE='U'
--or
SELECT * FROM sys.tables


-- Show records
SELECT * FROM authors   -- all records
SELECT au_id, au_fname, city FROM authors	-- specific records
SELECT au_id, au_fname, city FROM authors WHERE contract = '1'  -- more specific with condition


-- Task-1: Show the name of the books which have yearly total sales of more than 8000
SELECT 'Book Name'=title FROM titles WHERE ytd_sales > 8000

-- Task-2: Show the name of the books which have royalty of 12 to 24
SELECT 'Book Name'=title FROM titles WHERE royalty >= 12 AND royalty <= 24


-- Showing ordered list(ASC / DESC)
SELECT * FROM titles ORDER BY price ASC


-- Showing aggregate values
SELECT 'Maximum Price'=MAX(price) FROM titles
SELECT 'Average Price'=AVG(price) FROM titles


-- Showing aggregate values within groups
SELECT type, MAX(price) FROM titles GROUP BY type


-- Showing aggregate values within groups having some condition
SELECT type, AVG(price) FROM titles GROUP BY type HAVING AVG(price) > 15


-- Task-3: Show average price of the books of each type, the total yearly sales of that book type along with book type
SELECT type, 'Average Price'=AVG(price), 'Total Yearly Sale'=SUM(price) FROM titles GROUP BY type


-- Showing formatted String with customized header
SELECT 'Name'=SUBSTRING(au_fname,1, 1) + '. '+ au_lname, phone FROM authors

-- TEST
SELECT * from titles