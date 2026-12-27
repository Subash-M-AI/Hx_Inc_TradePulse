
USE TradePulseDB;
GO
--check table is empty

IF EXISTS (SELECT 1 FROM dbo.Trader)
   OR EXISTS (SELECT 1 FROM dbo.Instrument)
   OR EXISTS (SELECT 1 FROM dbo.[Order])
   OR EXISTS (SELECT 1 FROM dbo.Trade)
   OR EXISTS (SELECT 1 FROM dbo.PriceLevel)
BEGIN
    THROW 50001,
    'Tables already contain data. Sample data insertion stopped.',
    1;
END;
GO
SET XACT_ABORT ON;
GO
BEGIN TRY
    BEGIN TRANSACTION;
    -- 2. INSERT 10 TRADERS

    INSERT INTO dbo.Trader
    (
        FirstName,
        LastName,
        AccountBalance
    )
    VALUES
        ('Arun', 'Kumar', 50000.00),
        ('Bala', 'Krishnan', 75000.00),
        ('Charan', 'Raj', 60000.00),
        ('Divya', 'Sharma', 90000.00),
        ('Ezhil', 'Kumar', 45000.00),
        ('Farhan', 'Ali', 85000.00),
        ('Gokul', 'Raj', 55000.00),
        ('Harini', 'Devi', 70000.00),
        ('Imran', 'Khan', 65000.00),
        ('Jeeva', 'Mohan', 80000.00);

    -- 3. INSERT 10 INSTRUMENTS

    INSERT INTO dbo.Instrument
    (
        Symbol,
        CompanyName
    )
    VALUES
        ('TCS', 'Tata Consultancy Services'),
        ('INFY', 'Infosys Limited'),
        ('RELIANCE', 'Reliance Industries'),
        ('HDFCBANK', 'HDFC Bank'),
        ('ICICIBANK', 'ICICI Bank'),
        ('WIPRO', 'Wipro Limited'),
        ('TATAMOTORS', 'Tata Motors'),
        ('SBIN', 'State Bank of India'),
        ('ITC', 'ITC Limited'),
        ('LT', 'Larsen and Toubro');

    -- 4. INSERT 200 ORDERS


    ;WITH OrderNumbers AS
    (
        SELECT 1 AS OrderNumber

        UNION ALL

        SELECT OrderNumber + 1
        FROM OrderNumbers
        WHERE OrderNumber < 200
    )
    INSERT INTO dbo.[Order]
    (
        TraderID,
        InstrumentID,
        Side,
        OrderType,
        Price,
        Quantity,
        RemainingQuantity,
        SubmittedAt
    )
    SELECT
        ((OrderNumber - 1) % 10) + 1,

        ((OrderNumber - 1) / 20) + 1,

        CASE
            WHEN OrderNumber % 2 = 1 THEN 'Buy'
            ELSE 'Sell'
        END,

        'Limit',

        CAST(
            100.00 + (OrderNumber % 20) * 5.00
            AS DECIMAL(12,4)
        ),

        10 + (OrderNumber % 10),

        CASE
            WHEN OrderNumber <= 20 THEN 5
            ELSE 10 + (OrderNumber % 10)
        END,

        DATEADD(
            SECOND,
            OrderNumber,
            CAST('2026-12-01T09:00:00' AS DATETIME2(6))
        )

    FROM OrderNumbers
    OPTION (MAXRECURSION 200);

    -- 5. INSERT 10 TRADES

    INSERT INTO dbo.Trade
    (
        BuyOrderID,
        SellOrderID,
        InstrumentID,
        Price,
        Quantity,
        ExecutedAt
    )
    SELECT
        B.OrderID,
        S.OrderID,
        B.InstrumentID,

        CAST(
            (B.Price + S.Price) / 2.0
            AS DECIMAL(12,4)
        ),

        5,

        DATEADD(
            MINUTE,
            B.OrderID,
            CAST('2026-12-01T10:00:00' AS DATETIME2(6))
        )

    FROM dbo.[Order] B

    INNER JOIN dbo.[Order] S
        ON B.InstrumentID = S.InstrumentID
        AND S.OrderID = B.OrderID + 1

    WHERE B.Side = 'Buy'
      AND S.Side = 'Sell'
      AND B.OrderID <= 199
      AND (B.OrderID - 1) % 20 = 0;

    -- 6. INSERT 10 PRICE LEVELS

    INSERT INTO dbo.PriceLevel
    (
        InstrumentID,
        Side,
        Price,
        TotalQuantity
    )
    VALUES
        (1, 'Buy', 200.0000, 500),
        (2, 'Sell', 250.0000, 400),
        (3, 'Buy', 300.0000, 600),
        (4, 'Sell', 350.0000, 350),
        (5, 'Buy', 400.0000, 450),
        (6, 'Sell', 450.0000, 300),
        (7, 'Buy', 500.0000, 550),
        (8, 'Sell', 550.0000, 250),
        (9, 'Buy', 600.0000, 650),
        (10, 'Sell', 650.0000, 200);

    -- 7. VERIFY EXPECTED RECORD COUNTS

    IF (SELECT COUNT(*) FROM dbo.Trader) <> 10
       OR (SELECT COUNT(*) FROM dbo.Instrument) <> 10
       OR (SELECT COUNT(*) FROM dbo.[Order]) <> 200
       OR (SELECT COUNT(*) FROM dbo.Trade) <> 10
       OR (SELECT COUNT(*) FROM dbo.PriceLevel) <> 10
    BEGIN
        THROW 50002,
        'Sample data count verification failed. Transaction rolled back.',
        1;
    END;

    -- 8. COMMIT TRANSACTION

    COMMIT TRANSACTION;

    PRINT 'Sample data inserted and verified successfully.';

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
    BEGIN
        ROLLBACK TRANSACTION;
    END;

    PRINT 'Sample data insertion failed.';
    PRINT ERROR_MESSAGE();

    THROW;

END CATCH;
GO

-- 9. VERIFY TRADER DATA

SELECT *
FROM dbo.Trader
ORDER BY TraderID;
GO

-- 10. VERIFY INSTRUMENT DATA

SELECT *
FROM dbo.Instrument
ORDER BY InstrumentID;
GO

-- 11. VERIFY ORDER DATA

SELECT COUNT(*) AS TotalOrders
FROM dbo.[Order];
GO

SELECT TOP (20) *
FROM dbo.[Order]
ORDER BY OrderID;
GO
-- 12. VERIFY TRADE DATA

SELECT *
FROM dbo.Trade
ORDER BY TradeID;
GO

-- 13. VERIFY PRICELEVEL DATA

SELECT *
FROM dbo.PriceLevel
ORDER BY LevelID;
GO

-- 14. FINAL RECORD COUNT VERIFICATION

SELECT
    'Trader' AS TableName,
    COUNT(*) AS TotalRecords
FROM dbo.Trader

UNION ALL

SELECT
    'Instrument',
    COUNT(*)
FROM dbo.Instrument

UNION ALL

SELECT
    'Order',
    COUNT(*)
FROM dbo.[Order]

UNION ALL

SELECT
    'Trade',
    COUNT(*)
FROM dbo.Trade

UNION ALL

SELECT
    'PriceLevel',
    COUNT(*)
FROM dbo.PriceLevel;
GO

PRINT 'TradePulse Sprint 1 - Task 4 completed.';
GO
