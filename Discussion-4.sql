-- Task-1
CREATE TABLE CustomerAndSuppliers (
    cust_sup_id INT PRIMARY KEY,
    name VARCHAR(100),
    sold_amnt DECIMAL(10,2) DEFAULT 0,
    proc_amnt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Transactions (
    trans_id INT PRIMARY KEY,
    cust_sup_id INT,
    trans_type VARCHAR(10), -- 'SALE' or 'PURCHASE'
    trans_amount DECIMAL(10,2),
    trans_date DATE DEFAULT GETDATE(),
    FOREIGN KEY (cust_sup_id) REFERENCES CustomerAndSuppliers(cust_sup_id)
);

CREATE TRIGGER trg_UpdateCustomerAndSuppliers
ON Transactions
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Update sold_amnt for sales
    UPDATE cs
    SET cs.sold_amnt = cs.sold_amnt + i.trans_amount
    FROM CustomerAndSuppliers cs
    INNER JOIN inserted i ON cs.cust_sup_id = i.cust_sup_id
    WHERE i.trans_type = 'SALE';

    -- Update proc_amnt for purchases
    UPDATE cs
    SET cs.proc_amnt = cs.proc_amnt + i.trans_amount
    FROM CustomerAndSuppliers cs
    INNER JOIN inserted i ON cs.cust_sup_id = i.cust_sup_id
    WHERE i.trans_type = 'PURCHASE';
END;


-- Sample Data
INSERT INTO CustomerAndSuppliers VALUES (1, 'Dhrubo Traders', 0, 0);

-- Sale Transaction
INSERT INTO Transactions VALUES (101, 1, 'SALE', 5000, GETDATE());

-- Purchase Transaction
INSERT INTO Transactions VALUES (102, 1, 'PURCHASE', 2000, GETDATE());

-- Check update
SELECT * FROM CustomerAndSuppliers;

SELECT * FROM Transactions;




