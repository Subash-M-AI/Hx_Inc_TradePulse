
USE TradePulseDB;
GO
--Unique key 
SELECT *
FROM dbo.Instrument
WHERE Symbol = 'TCS';
GO

BEGIN TRY
INSERT INTO dbo.Instrument(Symbol,CompanyName)VALUES(
'TCS','Duplicate TCS Company');
PRINT 'TEST FAILED: Duplicate Symbol was accepted.';
END TRY
BEGIN CATCH
PRINT 'TEST PASSED: Duplicate Symbol was rejected.';
PRINT ERROR_MESSAGE();
END CATCH;
GO

--Default key

INSERT INTO dbo.Instrument(Symbol,CompanyName)VALUES('TEST01','Default Test Instrument');

SELECT InstrumentID,Symbol,CompanyName,TradingStatus FROM dbo.Instrument WHERE Symbol = 'TEST01';
GO


INSERT INTO dbo.[Order](TraderID,InstrumentID,Side,OrderType,Price,Quantity,RemainingQuantity,SubmittedAt)
VALUES(1,(SELECT InstrumentID FROM dbo.Instrument WHERE Symbol = 'TEST01'),'Buy','Limit',150.0000,10,10,SYSDATETIME());

SELECT TOP (1) OrderID,TraderID,InstrumentID,Side,OrderType,Status FROM dbo.[Order] ORDER BY OrderID DESC;
GO

--Foreign key

BEGIN TRY
INSERT INTO dbo.[Order] ( TraderID, InstrumentID,Side,OrderType,Price, Quantity,RemainingQuantity,SubmittedAt)
VALUES ( 9999,1,'Buy','Limit', 150.0000,10,10, SYSDATETIME() );
PRINT 'TEST FAILED: Invalid TraderID was accepted.';
END TRY

BEGIN CATCH
PRINT 'TEST PASSED: Invalid TraderID was rejected.';
PRINT ERROR_MESSAGE();
END CATCH;
GO


BEGIN TRY INSERT INTO dbo.[Order](TraderID,InstrumentID,Side,OrderType,Price,Quantity,RemainingQuantity, SubmittedAt)
VALUES( 1,9999,'Buy', 'Limit', 150.0000, 10,10, SYSDATETIME());

PRINT 'TEST FAILED: Invalid InstrumentID was accepted.';
END TRY

BEGIN CATCH
PRINT 'TEST PASSED: Invalid InstrumentID was rejected.';
PRINT ERROR_MESSAGE();

END CATCH;
GO


-- Foreign Key Test: Invalid BuyOrderID
BEGIN TRY
INSERT INTO dbo.Trade( BuyOrderID, SellOrderID,InstrumentID,Price,Quantity,ExecutedAt)
VALUES (9999, 1,1,150.0000,5,SYSDATETIME() );
PRINT 'TEST FAILED: Invalid BuyOrderID was accepted.';
END TRY

BEGIN CATCH
PRINT 'TEST PASSED: Invalid BuyOrderID was rejected.';
PRINT ERROR_MESSAGE();

END CATCH;
GO


-- Foreign Key Test: Invalid SellOrderID

BEGIN TRY
INSERT INTO dbo.Trade(BuyOrderID,SellOrderID,InstrumentID,Price,Quantity,ExecutedAt)
VALUES(1,9999,1,150.0000, 5, SYSDATETIME());
PRINT 'TEST FAILED: Invalid SellOrderID was accepted.';
END TRY

BEGIN CATCH
PRINT 'TEST PASSED: Invalid SellOrderID was rejected.';
PRINT ERROR_MESSAGE();
END CATCH;
GO


-- Foreign Key Test: Invalid InstrumentID in Trade


BEGIN TRY
INSERT INTO dbo.Trade(BuyOrderID,SellOrderID,InstrumentID, Price,Quantity,ExecutedAt)
VALUES(1,2,9999,150.0000,5,SYSDATETIME());
PRINT 'TEST FAILED: Invalid InstrumentID was accepted.';
END TRY

BEGIN CATCH
PRINT 'TEST PASSED: Invalid InstrumentID was rejected.';
PRINT ERROR_MESSAGE();
END CATCH;
GO


-- Foreign Key Test: Invalid InstrumentID in PriceLevel
BEGIN TRY
INSERT INTO dbo.PriceLevel(InstrumentID,Side,Price, TotalQuantity)
VALUES(9999,'Buy', 200.0000,500);
PRINT 'TEST FAILED: Invalid InstrumentID was accepted.';
END TRY

BEGIN CATCH
PRINT 'TEST PASSED: Invalid InstrumentID was rejected.';
PRINT ERROR_MESSAGE();
END CATCH;
GO


-- Verify Instrument DEFAULT value

SELECT InstrumentID, Symbol,TradingStatus FROM dbo.Instrument WHERE Symbol = 'TEST01';
GO

-- Verify Order DEFAULT value

SELECT TOP (1) OrderID,TraderID,InstrumentID,Status FROM dbo.[Order]
WHERE InstrumentID = (
    SELECT InstrumentID FROM dbo.Instrument WHERE Symbol = 'TEST01')
ORDER BY OrderID DESC;
GO

