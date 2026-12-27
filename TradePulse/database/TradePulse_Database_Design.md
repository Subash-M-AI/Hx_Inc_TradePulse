# TradePulse Database Design

## 1. Project Overview

**Project Name:** TradePulse -- Real-Time Order Book and Trade Matching
Engine\
**Database Name:** `TradePulseDB`\
**Database Platform:** Microsoft SQL Server

TradePulse is designed to manage traders, financial instruments, orders,
executed trades, and price levels. The database stores the information
required by the order-book and trade-matching application.

## 2. Database Objectives

The database is designed to:

-   Store trader details and account balances.
-   Maintain the list of available financial instruments.
-   Store buy and sell orders submitted by traders.
-   Record trades executed by the matching engine.
-   Maintain price-level quantities for each instrument.
-   Enforce relationships between related records through primary and
    foreign keys.
-   Support order-book queries through an index on instrument, side, and
    price.

## 3. Entity Relationship Diagram

The database contains five entities:

1.  Trader
2.  Instrument
3.  Order
4.  Trade
5.  PriceLevel

The ER diagram represents the primary keys, foreign keys, and
relationships among these entities.

**ER diagram file:** `ER_Diagram/TradePulse_ER_Diagram.png`

> Keep the ER diagram in the project repository at the path above if
> that is the location selected for the project.

## 4. Entities and Relationships

### 4.1 Trader

Stores the details of traders who submit orders.

  Column           Data type           Description
  ---------------- ------------------- --------------------------
  TraderID         INT IDENTITY(1,1)   Primary key
  FirstName        NVARCHAR(50)        Trader's first name
  LastName         NVARCHAR(50)        Trader's last name
  AccountBalance   DECIMAL(15,2)       Trader's account balance

### 4.2 Instrument

Stores the financial instruments available for trading.

  Column          Data type           Description
  --------------- ------------------- ------------------------------------
  InstrumentID    INT IDENTITY(1,1)   Primary key
  Symbol          NVARCHAR(10)        Unique instrument symbol
  CompanyName     NVARCHAR(100)       Company name
  TradingStatus   NVARCHAR(20)        Trading status; defaults to `Open`

### 4.3 Order

Stores buy and sell orders submitted by traders.

  Column              Data type              Description
  ------------------- ---------------------- ------------------------------------
  OrderID             BIGINT IDENTITY(1,1)   Primary key
  TraderID            INT                    Foreign key referencing Trader
  InstrumentID        INT                    Foreign key referencing Instrument
  Side                NVARCHAR(4)            Order side, such as Buy or Sell
  OrderType           NVARCHAR(10)           Order type
  Price               DECIMAL(12,4)          Order price
  Quantity            INT                    Original order quantity
  RemainingQuantity   INT                    Quantity remaining to be executed
  SubmittedAt         DATETIME2(6)           Order submission timestamp
  Status              NVARCHAR(20)           Order status; defaults to `Open`

### 4.4 Trade

Stores details of executed trades.

  Column         Data type              Description
  -------------- ---------------------- ----------------------------------------
  TradeID        BIGINT IDENTITY(1,1)   Primary key
  BuyOrderID     BIGINT                 Foreign key referencing the buy order
  SellOrderID    BIGINT                 Foreign key referencing the sell order
  InstrumentID   INT                    Foreign key referencing Instrument
  Price          DECIMAL(12,4)          Executed trade price
  Quantity       INT                    Executed trade quantity
  ExecutedAt     DATETIME2(6)           Trade execution timestamp

### 4.5 PriceLevel

Stores aggregated quantities at price levels for an instrument.

  Column          Data type           Description
  --------------- ------------------- ------------------------------------
  LevelID         INT IDENTITY(1,1)   Primary key
  InstrumentID    INT                 Foreign key referencing Instrument
  Side            NVARCHAR(4)         Buy or Sell side
  Price           DECIMAL(12,4)       Price level
  TotalQuantity   INT                 Total quantity at the price level

## 5. Relationship Summary

  Parent entity             Child entity   Relationship   Foreign key
  ------------------------- -------------- -------------- -------------------------
  Trader                    Order          One-to-Many    Order.TraderID
  Instrument                Order          One-to-Many    Order.InstrumentID
  Order (buy-order role)    Trade          One-to-Many    Trade.BuyOrderID
  Order (sell-order role)   Trade          One-to-Many    Trade.SellOrderID
  Instrument                Trade          One-to-Many    Trade.InstrumentID
  Instrument                PriceLevel     One-to-Many    PriceLevel.InstrumentID

**Total entities:** 5\
**Total relationships:** 6

## 6. Keys and Constraints

### Primary Keys

Each table has a primary key:

-   `Trader.TraderID`
-   `Instrument.InstrumentID`
-   `Order.OrderID`
-   `Trade.TradeID`
-   `PriceLevel.LevelID`

### Foreign Keys

The database defines six foreign-key constraints:

-   `FK_Order_Trader`: Order.TraderID references Trader.TraderID.
-   `FK_Order_Instrument`: Order.InstrumentID references
    Instrument.InstrumentID.
-   `FK_Trade_BuyOrder`: Trade.BuyOrderID references Order.OrderID.
-   `FK_Trade_SellOrder`: Trade.SellOrderID references Order.OrderID.
-   `FK_Trade_Instrument`: Trade.InstrumentID references
    Instrument.InstrumentID.
-   `FK_PriceLevel_Instrument`: PriceLevel.InstrumentID references
    Instrument.InstrumentID.

### Unique Constraint

-   `UQ_Instrument_Symbol` ensures that an instrument symbol is unique.

### Default Constraints

-   `Instrument.TradingStatus` defaults to `Open`.
-   `Order.Status` defaults to `Open`.

**Scope note:** The current DDL defines the primary keys, foreign keys,
unique constraint, and defaults listed above. It does not define
additional `CHECK` or `NOT NULL` constraints.

## 7. Index

The database includes the following nonclustered index:

**Index name:** `IX_Order_Instrument_Side_Price`\
**Table:** `dbo.[Order]`\
**Indexed columns:**

1.  `InstrumentID`
2.  `Side`
3.  `Price`

This index is intended to support queries that filter or organize orders
by instrument, order side, and price.

## 8. Normalization

The database separates information into five related tables:

-   Trader details are stored in `Trader`.
-   Instrument details are stored in `Instrument`.
-   Submitted orders are stored in `Order`.
-   Executed trades are stored in `Trade`.
-   Aggregated price-level information is stored in `PriceLevel`.

This separation reduces unnecessary duplication and allows related
information to be connected through primary-key and foreign-key
relationships.

## 9. Implementation Order

The tables are created in an order that ensures referenced parent tables
exist before their dependent tables:

1.  `Trader`
2.  `Instrument`
3.  `Order`
4.  `Trade`
5.  `PriceLevel`

### Project Database Files

``` text
TradePulse/
└── database/
    ├── 01_TradePulse_Database_Setup.sql
    └── 02_TradePulse_Sample_Data.sql
```

-   `01_TradePulse_Database_Setup.sql` contains the database and table
    creation statements.
-   `02_TradePulse_Sample_Data.sql` contains the sample-data insertion
    statements.

## 10. Sprint 1 Validation

Sprint 1 covers database setup, the ER diagram, table creation, sample
data, and schema validation.

### Expected baseline sample-data counts

The original sample-data setup is intended to insert the following
baseline records:

  Table          Expected records
  ------------ ------------------
  Trader                       10
  Instrument                   10
  Order                       200
  Trade                        10
  PriceLevel                   10
  **Total**               **240**

These are the baseline sample-data insert counts. Additional records
inserted during validation may increase the current database totals.

### Validation checks

The following database features should be verified:

-   All five tables are created.
-   Primary keys are present.
-   Foreign keys reject references to non-existing parent records.
-   Duplicate instrument symbols are rejected.
-   Default values are applied to `Instrument.TradingStatus` and
    `Order.Status`.
-   The nonclustered order index is present.
-   Sample data is inserted successfully.

**Validation note:** The current schema does not define a `CHECK`
constraint, so no `CHECK`-constraint validation should be reported as
completed for this DDL.

### Sample-data distribution note

The initial sample-data insertion logic may place all ten sample trades
against the first instrument rather than distributing one trade across
each instrument. The corrected insertion logic should be retained in the
sample-data script for a fresh database setup. Do not assume that the
existing populated database has been corrected unless its trade
distribution has been checked separately.

## Project Python Package Structure

The Python application follows this package structure:

``` text
TradePulse/
├── database/
├── entity/
│   └── __init__.py
├── dao/
│   └── __init__.py
├── exception/
│   └── __init__.py
├── util/
│   └── __init__.py
├── main/
│   └── __init__.py
└── tests/
    └── __init__.py
```

-   `entity/`: Entity classes, one for each database table. No database
    access code belongs here.
-   `dao/`: Service interfaces and database-access implementations.
-   `exception/`: User-defined exception classes.
-   `util/`: Utility classes such as `PropertyUtil` and `DBConnection`.
-   `main/`: The menu-driven console application.
-   `tests/`: Unit tests.
-   `database/`: SQL Server database setup and sample-data scripts.

Each Python package folder contains an `__init__.py` file.
