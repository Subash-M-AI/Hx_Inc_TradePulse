# TradePulse Data Dictionary

This document describes the columns used in the five tables of `TradePulseDB`, including their data types, keys, nullability and descriptions.

**Note:**
- `IDENTITY(1,1)` means SQL Server automatically generates the next numeric ID.
- `PK`, `FK` and `UK` mean Primary Key, Foreign Key and Unique Key.
- `NOT NULL` means a column must contain a value.
- `NULL` means a column can contain a NULL value.
- In SQL Server, columns are nullable by default unless `NOT NULL` is specified. Primary-key columns are automatically `NOT NULL`.

## 1. Trader

Stores information about traders who participate in trading activities.

| Column | SQL Server data type | Key / rule | Nullability | Description |
|---|---|---|---|---|
| TraderID | `INT IDENTITY(1,1)` | PK | NOT NULL | Unique ID for each trader. |
| FirstName | `NVARCHAR(50)` | — | NULL | First name of the trader. |
| LastName | `NVARCHAR(50)` | — | NULL | Last name of the trader. |
| AccountBalance | `DECIMAL(15,2)` | — | NULL | Available account balance of the trader. |

## 2. Instrument

Stores information about financial instruments available for trading.

| Column | SQL Server data type | Key / rule | Nullability | Description |
|---|---|---|---|---|
| InstrumentID | `INT IDENTITY(1,1)` | PK | NOT NULL | Unique ID for each instrument. |
| Symbol | `NVARCHAR(10)` | UK | NULL | Unique trading symbol of the instrument. |
| CompanyName | `NVARCHAR(100)` | — | NULL | Name of the company associated with the instrument. |
| TradingStatus | `NVARCHAR(20)` | DEFAULT `Open` | NULL | Current trading status of the instrument. |

## 3. Order

Stores buy and sell orders submitted by traders.

| Column | SQL Server data type | Key / rule | Nullability | Description |
|---|---|---|---|---|
| OrderID | `BIGINT IDENTITY(1,1)` | PK | NOT NULL | Unique ID for each order. |
| TraderID | `INT` | FK | NULL | References `Trader.TraderID`. Identifies the trader who submitted the order. |
| InstrumentID | `INT` | FK | NULL | References `Instrument.InstrumentID`. Identifies the instrument being traded. |
| Side | `NVARCHAR(4)` | — | NULL | Indicates whether the order is a `Buy` or `Sell` order. |
| OrderType | `NVARCHAR(10)` | — | NULL | Specifies the type of order. |
| Price | `DECIMAL(12,4)` | — | NULL | Price specified for the order. |
| Quantity | `INT` | — | NULL | Total quantity requested in the order. |
| RemainingQuantity | `INT` | — | NULL | Quantity remaining to be executed. |
| SubmittedAt | `DATETIME2(6)` | — | NULL | Date and time when the order was submitted. |
| Status | `NVARCHAR(20)` | DEFAULT `Open` | NULL | Current status of the order. |

**Index:** A nonclustered index named `IX_Order_Instrument_Side_Price` is created on `(InstrumentID, Side, Price)` to support efficient order-book retrieval.

## 4. Trade

Stores details of successfully matched buy and sell orders.

| Column | SQL Server data type | Key / rule | Nullability | Description |
|---|---|---|---|---|
| TradeID | `BIGINT IDENTITY(1,1)` | PK | NOT NULL | Unique ID for each executed trade. |
| BuyOrderID | `BIGINT` | FK | NULL | References `Order.OrderID` and identifies the matched buy order. |
| SellOrderID | `BIGINT` | FK | NULL | References `Order.OrderID` and identifies the matched sell order. |
| InstrumentID | `INT` | FK | NULL | References `Instrument.InstrumentID` and identifies the traded instrument. |
| Price | `DECIMAL(12,4)` | — | NULL | Price at which the trade was executed. |
| Quantity | `INT` | — | NULL | Quantity executed in the trade. |
| ExecutedAt | `DATETIME2(6)` | — | NULL | Date and time when the trade was executed. |

## 5. PriceLevel

Stores aggregated quantities for each instrument, side and price level in the order book.

| Column | SQL Server data type | Key / rule | Nullability | Description |
|---|---|---|---|---|
| LevelID | `INT IDENTITY(1,1)` | PK | NOT NULL | Unique ID for each price level record. |
| InstrumentID | `INT` | FK | NULL | References `Instrument.InstrumentID`. Identifies the instrument. |
| Side | `NVARCHAR(4)` | — | NULL | Indicates whether the price level represents `Buy` or `Sell` orders. |
| Price | `DECIMAL(12,4)` | — | NULL | Price associated with the order-book level. |
| TotalQuantity | `INT` | — | NULL | Total quantity aggregated at the specified price level. |

## 6. Relationship Reference

| Foreign-key column | References |
|---|---|
| `Order.TraderID` | `Trader.TraderID` |
| `Order.InstrumentID` | `Instrument.InstrumentID` |
| `Trade.BuyOrderID` | `Order.OrderID` |
| `Trade.SellOrderID` | `Order.OrderID` |
| `Trade.InstrumentID` | `Instrument.InstrumentID` |
| `PriceLevel.InstrumentID` | `Instrument.InstrumentID` |

## 7. Important Notes

- The database contains five tables: `Trader`, `Instrument`, `Order`, `Trade` and `PriceLevel`.
- All primary-key columns are automatically generated using `IDENTITY(1,1)` and are `NOT NULL`.
- `OrderID` and `TradeID` use `BIGINT`; the other primary-key columns use `INT`.
- `Instrument.Symbol` has a unique constraint. Although it is nullable in the current DDL, SQL Server's unique constraint allows at most one NULL value in this single-column unique key.
- `Instrument.TradingStatus` has a default value of `Open`.
- `Order.Status` has a default value of `Open`.
- A default value is applied when an insert omits the column or uses the `DEFAULT` keyword. It does not prevent explicitly inserting NULL.
- All non-primary-key columns are nullable in the current DDL, including foreign-key columns.
- The current DDL does not define additional `CHECK` or `NOT NULL` constraints.
- The nonclustered index `IX_Order_Instrument_Side_Price` is created on `dbo.[Order]` using `(InstrumentID, Side, Price)`.
- The exact constraints and data types should be checked against `database/01_TradePulse_Database_Setup.sql` if that file is changed later.
