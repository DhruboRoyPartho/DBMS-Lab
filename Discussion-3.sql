-- Discussion 3

-----------------------
-- 1. Stored Procedure
-----------------------

-- Create procedure
CREATE PROC sp_showTitleAndAuthor
AS
BEGIN
SELECT 'Author Last Name'=au_lname FROM authors WHERE au_id in (
SELECT au_id FROM titleauthor WHERE title_id = 'BU1032'
)
END;

-- Execute procedure
EXEC sp_showTitleAndAuthor

-- Modify the procedure
ALTER PROC sp_showTitleAndAuthor
AS
BEGIN
SELECT 'Author Last Name'=au_lname FROM authors WHERE au_id in (
SELECT au_id FROM titleauthor WHERE title_id = 'BU1032'		-- change anything
)
END;

-- Delete stored procedure
DROP PROC sp_showTitleAndAuthor



------------------------------------
-- 2. Parameterized Stored Procedure
------------------------------------

-- You can create or alter the procedure
CREATE PROC sp_showTitleAndAuthor @titleid char(15)
AS
BEGIN
SELECT 'Author Last Name'=au_lname FROM authors WHERE au_id in (
SELECT au_id FROM titleauthor WHERE title_id = @titleid
)
END;

-- Execute the procedure
EXEC sp_showTitleAndAuthor 'BU7832'


---------
-- Task 1
---------

CREATE PROCEDURE dbo.sp_ItemCategorySummary
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        item_category AS Category,
        COUNT(*) AS [Total number of items],
        ROUND(AVG(item_price), 2) AS [Average Price]
    FROM dbo.Item
    GROUP BY item_category;
END;

EXEC dbo.sp_ItemCategorySummary;


-----------
-- Task - 2
-----------

CREATE PROCEDURE dbo.sp_ItemsCheaperThan
    @i_category VARCHAR(15),
    @i_price FLOAT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Item WHERE item_category = @i_category)
    BEGIN
        PRINT 'No items found for category: ' + ISNULL(@i_category,'(null)');
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Item WHERE item_category = @i_category AND item_price < @i_price)
    BEGIN
        PRINT 'No items in category "' + @i_category + '" are cheaper than ' + CONVERT(VARCHAR(30), @i_price);
        RETURN;
    END

    SELECT 
        item_id,
        item_name,
        item_category,
        item_price,
        item_qoh,
        item_last_sold
    FROM dbo.Item
    WHERE item_category = @i_category
      AND item_price < @i_price
    ORDER BY item_price;
END;


-- Example:
-- items in 'Books' cheaper than 500
EXEC dbo.sp_ItemsCheaperThan @i_category = 'Books', @i_price = 500;

-- items in 'Electrical' cheaper than 60000
EXEC dbo.sp_ItemsCheaperThan @i_category = 'Electrical', @i_price = 60000;



-----------
-- Task - 3
-----------

CREATE PROCEDURE dbo.sp_RaisePriceUntilAvg
    @i_category VARCHAR(15),
    @desired_avg FLOAT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @current_avg FLOAT, @multiplier_power INT, @multiplier FLOAT;

    SELECT @current_avg = AVG(item_price) FROM dbo.Item WHERE item_category = @i_category;

    IF @current_avg IS NULL
    BEGIN
        PRINT 'Category not found or no items.';
        RETURN;
    END

    IF @current_avg >= @desired_avg
    BEGIN
        PRINT 'No change: current average already >= desired.';
        SELECT item_id,item_name,item_price FROM dbo.Item WHERE item_category = @i_category;
        RETURN;
    END

    -- compute minimal number of 10% increases needed: n = ceil( log(desired/current) / log(1.1) )
    SET @multiplier_power = CEILING( LOG(@desired_avg / @current_avg) / LOG(1.1) );
    IF @multiplier_power < 1 SET @multiplier_power = 1;

    SET @multiplier = POWER(1.1, @multiplier_power);

    UPDATE dbo.Item
    SET item_price = item_price * @multiplier
    WHERE item_category = @i_category;

    SELECT 
        item_id, item_name, item_price
    FROM dbo.Item
    WHERE item_category = @i_category
    ORDER BY item_price;

    SELECT ROUND(AVG(item_price),2) AS Final_AvgPrice FROM dbo.Item WHERE item_category = @i_category;

    PRINT 'Applied 10% increase ' + CONVERT(VARCHAR(5), @multiplier_power) + ' time(s).';
END;

-- Run example:
EXEC dbo.sp_RaisePriceUntilAvg 'Books', 800;



-- test
select * from sys.tables
select * from CustomerAndSupplier
select * from Item
select * from Transction
