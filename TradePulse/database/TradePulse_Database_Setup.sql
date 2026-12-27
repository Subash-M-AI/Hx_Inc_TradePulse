
-- 1. CREATE DATABASE
IF DB_ID('TradePulseDB') IS NULL
BEGIN
    CREATE DATABASE TradePulseDB;
END;
GO

USE TradePulseDB;
GO

-- 2. TRADER TABLE
CREATE TABLE dbo.Trader
(
    TraderID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    AccountBalance DECIMAL(15,2)
);
GO

-- 3. INSTRUMENT TABLE
CREATE TABLE dbo.Instrument
(
    InstrumentID INT IDENTITY(1,1) PRIMARY KEY,
    Symbol NVARCHAR(10),
    CompanyName NVARCHAR(100),
    TradingStatus NVARCHAR(20) DEFAULT ('Open'),

    CONSTRAINT UQ_Instrument_Symbol
        UNIQUE (Symbol)
);
GO

-- 4. ORDER TABLE
CREATE TABLE dbo.[Order]
(
    OrderID BIGINT IDENTITY(1,1) PRIMARY KEY,
    TraderID INT,
    InstrumentID INT,
    Side NVARCHAR(4),
    OrderType NVARCHAR(10),
    Price DECIMAL(12,4),
    Quantity INT,
    RemainingQuantity INT,
    SubmittedAt DATETIME2(6),
    Status NVARCHAR(20) DEFAULT ('Open'),

    CONSTRAINT FK_Order_Trader
        FOREIGN KEY (TraderID)
        REFERENCES dbo.Trader(TraderID),

    CONSTRAINT FK_Order_Instrument
        FOREIGN KEY (InstrumentID)
        REFERENCES dbo.Instrument(InstrumentID)
);
GO

-- 5. ORDER INDEX
CREATE INDEX IX_Order_Instrument_Side_Price
ON dbo.[Order] (InstrumentID, Side, Price);
GO

-- 6. TRADE TABLE
CREATE TABLE dbo.Trade
(
    TradeID BIGINT IDENTITY(1,1) PRIMARY KEY,
    BuyOrderID BIGINT,
    SellOrderID BIGINT,
    InstrumentID INT,
    Price DECIMAL(12,4),
    Quantity INT,
    ExecutedAt DATETIME2(6),

    CONSTRAINT FK_Trade_BuyOrder
        FOREIGN KEY (BuyOrderID)
        REFERENCES dbo.[Order](OrderID),

    CONSTRAINT FK_Trade_SellOrder
        FOREIGN KEY (SellOrderID)
        REFERENCES dbo.[Order](OrderID),

    CONSTRAINT FK_Trade_Instrument
        FOREIGN KEY (InstrumentID)
        REFERENCES dbo.Instrument(InstrumentID)
);
GO

-- 7. PRICELEVEL TABLE
CREATE TABLE dbo.PriceLevel
(
    LevelID INT IDENTITY(1,1) PRIMARY KEY,
    InstrumentID INT,
    Side NVARCHAR(4),
    Price DECIMAL(12,4),
    TotalQuantity INT,

    CONSTRAINT FK_PriceLevel_Instrument
        FOREIGN KEY (InstrumentID)
        REFERENCES dbo.Instrument(InstrumentID)
);
GO

PRINT 'TradePulseDB tables created successfully.';
GO

-- 8. VERIFY TABLES
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

-- 9. VERIFY TABLE COLUMNS AND DATA TYPES
USE TradePulseDB;
GO

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO

-- 10. VERIFY PRIMARY KEYS
USE TradePulseDB;
GO

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE CONSTRAINT_NAME IN
(
    SELECT CONSTRAINT_NAME
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'PRIMARY KEY'
)
ORDER BY TABLE_NAME;
GO

USE TradePulseDB;
GO

SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS ChildColumn,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS ParentColumn
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
ORDER BY ChildTable, ForeignKeyName;
GO


-- 11. VERIFY FOREIGN KEYS
USE TradePulseDB;
GO

SELECT
    name AS ConstraintName,
    OBJECT_NAME(parent_object_id) AS TableName
FROM sys.key_constraints
WHERE type = 'UQ';
GO

        SELECT
            dc.name AS ConstraintName,
            OBJECT_NAME(dc.parent_object_id) AS TableName,
            COL_NAME(dc.parent_object_id, dc.parent_column_id) AS ColumnName,
            dc.definition AS DefaultValue
        FROM sys.default_constraints dc;
        GO

USE TradePulseDB;
GO

EXEC sp_helpindex 'dbo.Order';
GO