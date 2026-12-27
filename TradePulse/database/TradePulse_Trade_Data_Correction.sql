
USE TradePulseDB;
GO

SELECT 'Trader' AS TableName, COUNT(*) AS TotalRecords
FROM dbo.Trader

UNION ALL

SELECT 'Instrument', COUNT(*)
FROM dbo.Instrument

UNION ALL

SELECT 'Order', COUNT(*)
FROM dbo.[Order]

UNION ALL

SELECT 'Trade', COUNT(*)
FROM dbo.Trade

UNION ALL

SELECT 'PriceLevel', COUNT(*)
FROM dbo.PriceLevel;
GO

SELECT
    I.Symbol,
    COUNT(T.TradeID) AS TotalTrades
FROM dbo.Instrument I
LEFT JOIN dbo.Trade T
    ON I.InstrumentID = T.InstrumentID
GROUP BY I.Symbol, I.InstrumentID
ORDER BY I.InstrumentID;
GO

EXEC sp_helpindex 'dbo.[Order]';
GO



USE TradePulseDB;
GO

SELECT
    I.Symbol,
    B.OrderID AS BuyOrderID,
    S.OrderID AS SellOrderID,
    B.InstrumentID,
    CAST((B.Price + S.Price) / 2.0 AS DECIMAL(12,4)) AS TradePrice,
    5 AS TradeQuantity
FROM dbo.[Order] B
INNER JOIN dbo.[Order] S
    ON B.InstrumentID = S.InstrumentID
    AND S.OrderID = B.OrderID + 1
INNER JOIN dbo.Instrument I
    ON B.InstrumentID = I.InstrumentID
WHERE B.Side = 'Buy'
  AND S.Side = 'Sell'
  AND B.OrderID <= 199
  AND (B.OrderID - 1) % 20 = 0
ORDER BY B.InstrumentID;
GO



USE TradePulseDB;
GO


USE TradePulseDB;
GO

SELECT 'Trader' AS TableName, COUNT(*) AS TotalRecords
FROM dbo.Trader
UNION ALL
SELECT 'Instrument', COUNT(*) FROM dbo.Instrument
UNION ALL
SELECT 'Order', COUNT(*) FROM dbo.[Order]
UNION ALL
SELECT 'Trade', COUNT(*) FROM dbo.Trade
UNION ALL
SELECT 'PriceLevel', COUNT(*) FROM dbo.PriceLevel;
GO