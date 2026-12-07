USE BIAS_Retail360;
GO

CREATE TABLE dbo.DimDate (
    DateKey            INT           NOT NULL PRIMARY KEY,
    FullDate           DATE          NOT NULL UNIQUE,
    [Year]             SMALLINT      NOT NULL,
    [Quarter]          CHAR(2)       NOT NULL,
    MonthNumber        TINYINT       NOT NULL,
    MonthName          VARCHAR(15)   NOT NULL,
    YearMonth          CHAR(7)       NOT NULL,
    DayOfMonth         TINYINT       NOT NULL,
    DayOfWeekNumber    TINYINT       NOT NULL,
    DayName            VARCHAR(12)  NOT NULL,
    IsWeekend          BIT           NOT NULL
);
GO

CREATE TABLE dbo.DimBranch (
    BranchKey          INT           NOT NULL PRIMARY KEY,
    BranchCode         VARCHAR(10)   NOT NULL UNIQUE,
    BranchName         VARCHAR(100)  NOT NULL,
    City               VARCHAR(50)   NOT NULL,
    Region             VARCHAR(50)   NOT NULL,
    OpeningDate        DATE          NOT NULL,
    StoreType          VARCHAR(20)   NOT NULL
);
GO

CREATE TABLE dbo.DimProduct (
    ProductKey         INT            NOT NULL PRIMARY KEY,
    SKU                VARCHAR(20)    NOT NULL UNIQUE,
    ProductName        VARCHAR(150)   NOT NULL,
    Category           VARCHAR(50)    NOT NULL,
    Subcategory        VARCHAR(60)    NOT NULL,
    Brand              VARCHAR(60)    NOT NULL,
    UnitCost           DECIMAL(12,2)  NOT NULL CHECK (UnitCost >= 0),
    ListPrice          DECIMAL(12,2)  NOT NULL CHECK (ListPrice >= 0),
    LaunchDate         DATE           NOT NULL,
    IsActive           BIT            NOT NULL
);
GO

CREATE TABLE dbo.DimCustomer (
    CustomerKey        INT           NOT NULL PRIMARY KEY,
    CustomerID         VARCHAR(20)   NOT NULL UNIQUE,
    CustomerName       VARCHAR(100)  NOT NULL,
    City               VARCHAR(50)   NOT NULL,
    CustomerSegment    VARCHAR(30)   NOT NULL,
    AcquisitionChannel VARCHAR(40)   NOT NULL,
    SignupDate         DATE          NOT NULL
);
GO

CREATE TABLE dbo.FactSales (
    SalesLineKey       BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    OrderID            VARCHAR(20)   NOT NULL,
    OrderLineNumber    TINYINT       NOT NULL,
    DateKey            INT           NOT NULL,
    BranchKey          INT           NOT NULL,
    ProductKey         INT           NOT NULL,
    CustomerKey        INT           NOT NULL,
    SalesChannel       VARCHAR(30)   NOT NULL,
    PaymentMethod      VARCHAR(30)   NOT NULL,
    Quantity           SMALLINT      NOT NULL CHECK (Quantity > 0),
    UnitPrice          DECIMAL(12,2) NOT NULL,
    DiscountPct        DECIMAL(5,4)  NOT NULL,
    GrossSales         DECIMAL(14,2) NOT NULL,
    DiscountAmount     DECIMAL(14,2) NOT NULL,
    NetSales           DECIMAL(14,2) NOT NULL,
    UnitCost           DECIMAL(12,2) NOT NULL,
    COGS               DECIMAL(14,2) NOT NULL,
    GrossProfit        DECIMAL(14,2) NOT NULL,
    CONSTRAINT FK_FactSales_DimDate FOREIGN KEY (DateKey) REFERENCES dbo.DimDate(DateKey),
    CONSTRAINT FK_FactSales_DimBranch FOREIGN KEY (BranchKey) REFERENCES dbo.DimBranch(BranchKey),
    CONSTRAINT FK_FactSales_DimProduct FOREIGN KEY (ProductKey) REFERENCES dbo.DimProduct(ProductKey),
    CONSTRAINT FK_FactSales_DimCustomer FOREIGN KEY (CustomerKey) REFERENCES dbo.DimCustomer(CustomerKey),
    CONSTRAINT UQ_FactSales_OrderLine UNIQUE (OrderID, OrderLineNumber)
);
GO

CREATE TABLE dbo.FactInventoryMonthly (
    InventorySnapshotKey BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    SnapshotDateKey    INT           NOT NULL,
    BranchKey          INT           NOT NULL,
    ProductKey         INT           NOT NULL,
    OpeningStock       INT           NOT NULL,
    ReceivedQty        INT           NOT NULL,
    SoldQty            INT           NOT NULL,
    ClosingStock       INT           NOT NULL,
    ReorderPoint       INT           NOT NULL,
    StockValue         DECIMAL(16,2) NOT NULL,
    StockStatus        VARCHAR(20)   NOT NULL,
    CONSTRAINT FK_FactInventory_DimDate FOREIGN KEY (SnapshotDateKey) REFERENCES dbo.DimDate(DateKey),
    CONSTRAINT FK_FactInventory_DimBranch FOREIGN KEY (BranchKey) REFERENCES dbo.DimBranch(BranchKey),
    CONSTRAINT FK_FactInventory_DimProduct FOREIGN KEY (ProductKey) REFERENCES dbo.DimProduct(ProductKey),
    CONSTRAINT UQ_FactInventory_Monthly UNIQUE (SnapshotDateKey, BranchKey, ProductKey)
);
GO

CREATE INDEX IX_FactSales_Date_Branch ON dbo.FactSales(DateKey, BranchKey);
CREATE INDEX IX_FactSales_Product_Date ON dbo.FactSales(ProductKey, DateKey);
CREATE INDEX IX_FactSales_Customer_Date ON dbo.FactSales(CustomerKey, DateKey);
CREATE INDEX IX_FactInventory_Date_Branch ON dbo.FactInventoryMonthly(SnapshotDateKey, BranchKey);
GO
