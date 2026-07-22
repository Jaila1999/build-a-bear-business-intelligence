CREATE DATABASE BuildABearBI;
GO

USE BuildABearBI;
GO

--store tables--
CREATE TABLE Stores
(
    StoreID INT PRIMARY KEY,
    StoreName VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    StateCode CHAR(2) NOT NULL,
    Region VARCHAR(20) NOT NULL,
    StoreType VARCHAR(30) NOT NULL,
    OpenDate DATE NOT NULL
);
GO

--categories table--
CREATE TABLE Categories
(
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL,
    Description VARCHAR(255)
);
GO

--product table--
CREATE TABLE Products
(
    ProductID INT PRIMARY KEY,
    CategoryID INT NOT NULL,
    ProductName VARCHAR(100) NOT NULL,
    ProductType VARCHAR(50) NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    UnitCost DECIMAL(10,2) NOT NULL,
    LaunchDate DATE,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID),

    CONSTRAINT CK_Products_UnitPrice
        CHECK (UnitPrice >= 0),

    CONSTRAINT CK_Products_UnitCost
        CHECK (UnitCost >= 0)
);
GO

--customer table--
CREATE TABLE Customers
(
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100),
    City VARCHAR(50),
    StateCode CHAR(2),
    Region VARCHAR(20),
    AgeGroup VARCHAR(20),
    LoyaltyMember BIT NOT NULL DEFAULT 0,
    LoyaltyJoinDate DATE,
    CustomerSince DATE NOT NULL
);
GO

--promotions table--
CREATE TABLE Promotions
(
    PromotionID INT PRIMARY KEY,
    PromotionName VARCHAR(100) NOT NULL,
    PromotionType VARCHAR(50) NOT NULL,
    DiscountPercent DECIMAL(5,2),
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    PromotionChannel VARCHAR(50),
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT CK_Promotions_DiscountPercent
        CHECK
        (
            DiscountPercent IS NULL
            OR DiscountPercent BETWEEN 0 AND 100
        ),

    CONSTRAINT CK_Promotions_Dates
        CHECK (EndDate >= StartDate)
);
GO

--orders table--
CREATE TABLE Orders
(
    OrderID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    StoreID INT NOT NULL,
    PromotionID INT NULL,
    OrderDate DATETIME2 NOT NULL,
    OrderChannel VARCHAR(30) NOT NULL,
    PaymentMethod VARCHAR(30) NOT NULL,
    Subtotal DECIMAL(12,2) NOT NULL,
    DiscountAmount DECIMAL(12,2) NOT NULL DEFAULT 0,
    TaxAmount DECIMAL(12,2) NOT NULL DEFAULT 0,
    TotalAmount DECIMAL(12,2) NOT NULL,
    OrderStatus VARCHAR(30) NOT NULL,

    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT FK_Orders_Stores
        FOREIGN KEY (StoreID)
        REFERENCES Stores(StoreID),

    CONSTRAINT FK_Orders_Promotions
        FOREIGN KEY (PromotionID)
        REFERENCES Promotions(PromotionID),

    CONSTRAINT CK_Orders_Subtotal
        CHECK (Subtotal >= 0),

    CONSTRAINT CK_Orders_Discount
        CHECK (DiscountAmount >= 0),

    CONSTRAINT CK_Orders_Tax
        CHECK (TaxAmount >= 0),

    CONSTRAINT CK_Orders_Total
        CHECK (TotalAmount >= 0)
);
GO

--orderdetails table--
CREATE TABLE OrderDetails
(
    OrderDetailID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    UnitCost DECIMAL(10,2) NOT NULL,
    LineDiscount DECIMAL(10,2) NOT NULL DEFAULT 0,

    CONSTRAINT FK_OrderDetails_Orders
        FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT FK_OrderDetails_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT CK_OrderDetails_Quantity
        CHECK (Quantity > 0),

    CONSTRAINT CK_OrderDetails_UnitPrice
        CHECK (UnitPrice >= 0),

    CONSTRAINT CK_OrderDetails_UnitCost
        CHECK (UnitCost >= 0),

    CONSTRAINT CK_OrderDetails_LineDiscount
        CHECK (LineDiscount >= 0)
);
GO

--inventory table--
CREATE TABLE Inventory
(
    InventoryID INT PRIMARY KEY,
    StoreID INT NOT NULL,
    ProductID INT NOT NULL,
    StockOnHand INT NOT NULL,
    ReorderLevel INT NOT NULL,
    ReorderQuantity INT NOT NULL,
    LastRestockDate DATE,
    InventoryStatus VARCHAR(30) NOT NULL,

    CONSTRAINT FK_Inventory_Stores
        FOREIGN KEY (StoreID)
        REFERENCES Stores(StoreID),

    CONSTRAINT FK_Inventory_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),

    CONSTRAINT UQ_Inventory_StoreProduct
        UNIQUE (StoreID, ProductID),

    CONSTRAINT CK_Inventory_StockOnHand
        CHECK (StockOnHand >= 0),

    CONSTRAINT CK_Inventory_ReorderLevel
        CHECK (ReorderLevel >= 0),

    CONSTRAINT CK_Inventory_ReorderQuantity
        CHECK (ReorderQuantity >= 0)
);
GO

--confirm--
SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

--key relationships--
SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS ChildColumn,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS ParentColumn
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
    ON fk.object_id = fkc.constraint_object_id
ORDER BY ChildTable, ForeignKeyName;
GO

--business data--
INSERT INTO Categories
(
    CategoryID,
    CategoryName,
    Description
)
VALUES
(1, 'Stuffed Animals', 'Core plush animals and character products'),
(2, 'Clothing', 'Outfits, shirts, dresses and costumes'),
(3, 'Accessories', 'Shoes, bags, glasses and wearable accessories'),
(4, 'Sounds', 'Recordable and pre-recorded sound products'),
(5, 'Scents', 'Scent products placed inside stuffed animals'),
(6, 'Gift Items', 'Gift cards, boxes and celebration products');
GO

--stores--
INSERT INTO Stores
(
    StoreID,
    StoreName,
    City,
    StateCode,
    Region,
    StoreType,
    OpenDate
)
VALUES
(1, 'St. Louis Galleria Workshop', 'Richmond Heights', 'MO', 'Midwest', 'Mall', '2005-03-15'),
(2, 'Mall of America Workshop', 'Bloomington', 'MN', 'Midwest', 'Flagship', '2001-06-10'),
(3, 'Water Tower Place Workshop', 'Chicago', 'IL', 'Midwest', 'Mall', '2007-09-20'),
(4, 'Times Square Workshop', 'New York', 'NY', 'Northeast', 'Flagship', '2003-11-01'),
(5, 'King of Prussia Workshop', 'King of Prussia', 'PA', 'Northeast', 'Mall', '2008-04-12'),
(6, 'Disney Springs Workshop', 'Lake Buena Vista', 'FL', 'South', 'Flagship', '2010-05-25'),
(7, 'Houston Galleria Workshop', 'Houston', 'TX', 'South', 'Mall', '2006-08-18'),
(8, 'South Coast Plaza Workshop', 'Costa Mesa', 'CA', 'West', 'Mall', '2009-02-14'),
(9, 'Las Vegas Premium Workshop', 'Las Vegas', 'NV', 'West', 'Outlet', '2012-07-07'),
(10, 'Seattle Center Workshop', 'Seattle', 'WA', 'West', 'Mall', '2014-10-04');
GO

--products--
INSERT INTO Products
(
    ProductID,
    CategoryID,
    ProductName,
    ProductType,
    UnitPrice,
    UnitCost,
    LaunchDate,
    IsActive
)
VALUES
(1, 1, 'Classic Teddy Bear', 'Bear', 24.00, 9.50, '2023-01-10', 1),
(2, 1, 'Happy Hugs Teddy', 'Bear', 28.00, 11.00, '2023-02-14', 1),
(3, 1, 'Spring Green Frog', 'Frog', 26.00, 10.25, '2023-03-01', 1),
(4, 1, 'Pastel Swirl Kitty', 'Cat', 30.00, 12.00, '2023-04-15', 1),
(5, 1, 'Rainbow Sparkle Bear', 'Bear', 32.00, 13.00, '2023-05-20', 1),
(6, 2, 'Denim Overall Set', 'Casual Outfit', 16.00, 6.00, '2023-01-20', 1),
(7, 2, 'Birthday Party Dress', 'Celebration Outfit', 18.00, 7.00, '2023-02-01', 1),
(8, 2, 'Superhero Costume', 'Costume', 20.00, 8.00, '2023-03-10', 1),
(9, 2, 'Holiday Pajama Set', 'Seasonal Outfit', 18.00, 7.25, '2023-10-01', 1),
(10, 3, 'Classic Sneakers', 'Shoes', 9.00, 3.25, '2023-01-15', 1),
(11, 3, 'Pink Heart Purse', 'Bag', 8.00, 2.75, '2023-02-12', 1),
(12, 3, 'Sparkle Sunglasses', 'Eyewear', 7.00, 2.00, '2023-04-01', 1),
(13, 4, 'Happy Birthday Sound', 'Pre-recorded Sound', 8.00, 1.75, '2023-01-01', 1),
(14, 4, 'Custom Voice Recording', 'Recordable Sound', 10.00, 2.50, '2023-01-01', 1),
(15, 5, 'Strawberry Scent', 'Fruit Scent', 5.00, 1.00, '2023-02-10', 1),
(16, 5, 'Cotton Candy Scent', 'Sweet Scent', 5.00, 1.00, '2023-03-05', 1),
(17, 6, 'Cub Condo Gift Box', 'Gift Packaging', 6.00, 1.80, '2023-01-01', 1),
(18, 6, 'Birthday Gift Card', 'Gift Card', 25.00, 25.00, '2023-01-01', 1),
(19, 3, 'Red Roller Skates', 'Shoes', 12.00, 4.50, '2023-06-15', 1),
(20, 2, 'St. Louis Sports Shirt', 'Regional Outfit', 15.00, 5.50, '2023-07-01', 1);
GO

--promations--
INSERT INTO Promotions
(
    PromotionID,
    PromotionName,
    PromotionType,
    DiscountPercent,
    StartDate,
    EndDate,
    PromotionChannel,
    IsActive
)
VALUES
(1, 'Birthday Month Celebration', 'Customer Event', 15.00, '2024-01-01', '2025-12-31', 'All Channels', 1),
(2, 'Loyalty Member Savings', 'Loyalty', 10.00, '2024-01-01', '2025-12-31', 'All Channels', 1),
(3, 'Holiday Gift Event', 'Seasonal', 20.00, '2024-11-01', '2024-12-31', 'In Store and Online', 0),
(4, 'Spring Friendship Event', 'Seasonal', 12.00, '2025-03-01', '2025-04-30', 'All Channels', 0),
(5, 'Mobile App Exclusive', 'Digital', 10.00, '2025-01-01', '2025-12-31', 'Mobile App', 1);
GO

--customers--
INSERT INTO Customers
(
    CustomerID,
    FirstName,
    LastName,
    Email,
    City,
    StateCode,
    Region,
    AgeGroup,
    LoyaltyMember,
    LoyaltyJoinDate,
    CustomerSince
)
VALUES
(1, 'Avery', 'Johnson', 'avery.johnson@example.com', 'St. Louis', 'MO', 'Midwest', '25-34', 1, '2023-04-12', '2023-04-12'),
(2, 'Morgan', 'Smith', 'morgan.smith@example.com', 'Chicago', 'IL', 'Midwest', '35-44', 1, '2023-06-18', '2023-06-18'),
(3, 'Jordan', 'Williams', 'jordan.williams@example.com', 'New York', 'NY', 'Northeast', '25-34', 0, NULL, '2024-01-07'),
(4, 'Riley', 'Brown', 'riley.brown@example.com', 'Houston', 'TX', 'South', '18-24', 1, '2024-02-20', '2024-02-20'),
(5, 'Taylor', 'Davis', 'taylor.davis@example.com', 'Seattle', 'WA', 'West', '35-44', 0, NULL, '2024-03-14'),
(6, 'Cameron', 'Miller', 'cameron.miller@example.com', 'Las Vegas', 'NV', 'West', '25-34', 1, '2024-05-09', '2024-05-09'),
(7, 'Parker', 'Wilson', 'parker.wilson@example.com', 'Philadelphia', 'PA', 'Northeast', '45-54', 1, '2023-11-02', '2023-11-02'),
(8, 'Quinn', 'Moore', 'quinn.moore@example.com', 'Orlando', 'FL', 'South', '25-34', 0, NULL, '2024-06-22'),
(9, 'Skyler', 'Taylor', 'skyler.taylor@example.com', 'Minneapolis', 'MN', 'Midwest', '18-24', 1, '2024-07-11', '2024-07-11'),
(10, 'Reese', 'Anderson', 'reese.anderson@example.com', 'Los Angeles', 'CA', 'West', '35-44', 1, '2024-08-30', '2024-08-30'),
(11, 'Casey', 'Thomas', 'casey.thomas@example.com', 'St. Louis', 'MO', 'Midwest', '45-54', 0, NULL, '2024-09-05'),
(12, 'Jamie', 'Jackson', 'jamie.jackson@example.com', 'Chicago', 'IL', 'Midwest', '25-34', 1, '2024-09-16', '2024-09-16'),
(13, 'Drew', 'White', 'drew.white@example.com', 'New York', 'NY', 'Northeast', '35-44', 1, '2024-10-01', '2024-10-01'),
(14, 'Alexis', 'Harris', 'alexis.harris@example.com', 'Houston', 'TX', 'South', '25-34', 0, NULL, '2024-10-12'),
(15, 'Rowan', 'Martin', 'rowan.martin@example.com', 'Seattle', 'WA', 'West', '18-24', 1, '2024-11-08', '2024-11-08');
GO

--starter data--
SELECT 'Categories' AS TableName, COUNT(*) AS RecordCount
FROM Categories

UNION ALL

SELECT 'Customers', COUNT(*)
FROM Customers

UNION ALL

SELECT 'Products', COUNT(*)
FROM Products

UNION ALL

SELECT 'Promotions', COUNT(*)
FROM Promotions

UNION ALL

SELECT 'Stores', COUNT(*)
FROM Stores;
GO

--business analysis--
SELECT
    c.CategoryName,
    COUNT(p.ProductID) AS NumberOfProducts,
    CAST(AVG(p.UnitPrice) AS DECIMAL(10,2)) AS AveragePrice,
    CAST(AVG(p.UnitCost) AS DECIMAL(10,2)) AS AverageCost,
    CAST(AVG(p.UnitPrice - p.UnitCost) AS DECIMAL(10,2)) AS AverageUnitProfit
FROM Categories AS c
LEFT JOIN Products AS p
    ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryName
ORDER BY AverageUnitProfit DESC;
GO

--sales transactions--
INSERT INTO Orders
(
    OrderID,
    CustomerID,
    StoreID,
    PromotionID,
    OrderDate,
    OrderChannel,
    PaymentMethod,
    Subtotal,
    DiscountAmount,
    TaxAmount,
    TotalAmount,
    OrderStatus
)
VALUES
(1, 1, 1, NULL, '2025-01-05 11:15:00', 'In Store', 'Credit Card', 49.00, 0.00, 4.17, 53.17, 'Completed'),
(2, 2, 3, 2, '2025-01-18 14:20:00', 'Website', 'Debit Card', 36.00, 3.60, 2.75, 35.15, 'Completed'),
(3, 3, 4, NULL, '2025-02-03 16:45:00', 'In Store', 'Credit Card', 56.00, 0.00, 4.76, 60.76, 'Completed'),
(4, 4, 7, 1, '2025-02-14 13:10:00', 'Mobile App', 'Digital Wallet', 56.00, 8.40, 4.05, 51.65, 'Completed'),
(5, 5, 10, NULL, '2025-03-02 12:30:00', 'In Store', 'Cash', 44.00, 0.00, 3.74, 47.74, 'Completed'),
(6, 6, 9, 2, '2025-03-19 17:05:00', 'Website', 'Credit Card', 30.00, 3.00, 2.30, 29.30, 'Completed'),
(7, 7, 5, 2, '2025-04-08 15:25:00', 'In Store', 'Debit Card', 49.00, 4.90, 3.75, 47.85, 'Completed'),
(8, 8, 6, NULL, '2025-04-22 10:40:00', 'Mobile App', 'Digital Wallet', 43.00, 0.00, 3.66, 46.66, 'Completed'),
(9, 9, 2, 2, '2025-05-11 13:55:00', 'In Store', 'Credit Card', 62.00, 6.20, 4.74, 60.54, 'Completed'),
(10, 10, 8, NULL, '2025-05-27 18:15:00', 'Website', 'Credit Card', 60.00, 0.00, 5.10, 65.10, 'Completed'),
(11, 11, 1, 2, '2025-06-06 12:05:00', 'In Store', 'Cash', 44.00, 4.40, 3.37, 42.97, 'Completed'),
(12, 12, 3, 2, '2025-06-21 16:30:00', 'Mobile App', 'Digital Wallet', 53.00, 5.30, 4.05, 51.75, 'Completed'),
(13, 13, 4, NULL, '2025-07-07 11:50:00', 'In Store', 'Credit Card', 48.00, 0.00, 4.08, 52.08, 'Completed'),
(14, 14, 7, 2, '2025-07-19 14:35:00', 'Website', 'Debit Card', 43.00, 4.30, 3.29, 41.99, 'Completed'),
(15, 15, 10, 1, '2025-08-03 13:45:00', 'In Store', 'Credit Card', 69.00, 10.35, 4.99, 63.64, 'Completed');
GO

--order details--
INSERT INTO OrderDetails
(
    OrderDetailID,
    OrderID,
    ProductID,
    Quantity,
    UnitPrice,
    UnitCost,
    LineDiscount
)
VALUES
(1, 1, 1, 1, 24.00, 9.50, 0.00),
(2, 1, 6, 1, 16.00, 6.00, 0.00),
(3, 1, 10, 1, 9.00, 3.25, 0.00),

(4, 2, 2, 1, 28.00, 11.00, 2.80),
(5, 2, 13, 1, 8.00, 1.75, 0.80),

(6, 3, 3, 1, 26.00, 10.25, 0.00),
(7, 3, 8, 1, 20.00, 8.00, 0.00),
(8, 3, 14, 1, 10.00, 2.50, 0.00),

(9, 4, 4, 1, 30.00, 12.00, 4.50),
(10, 4, 7, 1, 18.00, 7.00, 2.70),
(11, 4, 11, 1, 8.00, 2.75, 1.20),

(12, 5, 5, 1, 32.00, 13.00, 0.00),
(13, 5, 12, 1, 7.00, 2.00, 0.00),
(14, 5, 16, 1, 5.00, 1.00, 0.00),

(15, 6, 1, 1, 24.00, 9.50, 2.40),
(16, 6, 17, 1, 6.00, 1.80, 0.60),

(17, 7, 2, 1, 28.00, 11.00, 2.80),
(18, 7, 6, 1, 16.00, 6.00, 1.60),
(19, 7, 15, 1, 5.00, 1.00, 0.50),

(20, 8, 3, 1, 26.00, 10.25, 0.00),
(21, 8, 10, 1, 9.00, 3.25, 0.00),
(22, 8, 13, 1, 8.00, 1.75, 0.00),

(23, 9, 4, 1, 30.00, 12.00, 3.00),
(24, 9, 8, 1, 20.00, 8.00, 2.00),
(25, 9, 19, 1, 12.00, 4.50, 1.20),

(26, 10, 5, 1, 32.00, 13.00, 0.00),
(27, 10, 9, 1, 18.00, 7.25, 0.00),
(28, 10, 14, 1, 10.00, 2.50, 0.00),

(29, 11, 1, 1, 24.00, 9.50, 2.40),
(30, 11, 20, 1, 15.00, 5.50, 1.50),
(31, 11, 15, 1, 5.00, 1.00, 0.50),

(32, 12, 2, 1, 28.00, 11.00, 2.80),
(33, 12, 7, 1, 18.00, 7.00, 1.80),
(34, 12, 12, 1, 7.00, 2.00, 0.70),

(35, 13, 3, 1, 26.00, 10.25, 0.00),
(36, 13, 6, 1, 16.00, 6.00, 0.00),
(37, 13, 17, 1, 6.00, 1.80, 0.00),

(38, 14, 4, 1, 30.00, 12.00, 3.00),
(39, 14, 11, 1, 8.00, 2.75, 0.80),
(40, 14, 16, 1, 5.00, 1.00, 0.50),

(41, 15, 5, 1, 32.00, 13.00, 4.80),
(42, 15, 8, 1, 20.00, 8.00, 3.00),
(43, 15, 10, 1, 9.00, 3.25, 1.35),
(44, 15, 13, 1, 8.00, 1.75, 1.20);
GO

--order totals--
SELECT
    o.OrderID,
    o.Subtotal AS StoredSubtotal,
    SUM(od.Quantity * od.UnitPrice) AS CalculatedSubtotal,
    o.DiscountAmount AS StoredDiscount,
    SUM(od.LineDiscount) AS CalculatedDiscount
FROM Orders AS o
INNER JOIN OrderDetails AS od
    ON o.OrderID = od.OrderID
GROUP BY
    o.OrderID,
    o.Subtotal,
    o.DiscountAmount
ORDER BY o.OrderID;
GO

--inventory data--
INSERT INTO Inventory
(
    InventoryID,
    StoreID,
    ProductID,
    StockOnHand,
    ReorderLevel,
    ReorderQuantity,
    LastRestockDate,
    InventoryStatus
)
VALUES
(1, 1, 1, 22, 10, 20, '2025-07-25', 'In Stock'),
(2, 1, 2, 8, 10, 20, '2025-07-20', 'Low Stock'),
(3, 1, 3, 15, 8, 15, '2025-07-22', 'In Stock'),
(4, 1, 4, 5, 8, 15, '2025-07-18', 'Low Stock'),
(5, 1, 5, 0, 8, 15, '2025-07-10', 'Out of Stock'),

(6, 2, 1, 35, 12, 25, '2025-07-26', 'In Stock'),
(7, 2, 2, 25, 12, 25, '2025-07-24', 'In Stock'),
(8, 2, 3, 18, 10, 20, '2025-07-22', 'In Stock'),
(9, 2, 4, 9, 10, 20, '2025-07-18', 'Low Stock'),
(10, 2, 5, 7, 10, 20, '2025-07-19', 'Low Stock'),

(11, 3, 1, 20, 10, 20, '2025-07-23', 'In Stock'),
(12, 3, 2, 14, 10, 20, '2025-07-20', 'In Stock'),
(13, 3, 3, 6, 8, 15, '2025-07-16', 'Low Stock'),
(14, 3, 4, 11, 8, 15, '2025-07-21', 'In Stock'),
(15, 3, 5, 3, 8, 15, '2025-07-15', 'Low Stock'),

(16, 4, 1, 40, 15, 30, '2025-07-26', 'In Stock'),
(17, 4, 2, 33, 15, 30, '2025-07-25', 'In Stock'),
(18, 4, 3, 27, 12, 25, '2025-07-24', 'In Stock'),
(19, 4, 4, 20, 12, 25, '2025-07-23', 'In Stock'),
(20, 4, 5, 12, 12, 25, '2025-07-20', 'Low Stock'),

(21, 5, 1, 17, 10, 20, '2025-07-22', 'In Stock'),
(22, 5, 2, 9, 10, 20, '2025-07-19', 'Low Stock'),
(23, 5, 3, 13, 8, 15, '2025-07-21', 'In Stock'),
(24, 5, 4, 4, 8, 15, '2025-07-16', 'Low Stock'),
(25, 5, 5, 0, 8, 15, '2025-07-12', 'Out of Stock'),

(26, 6, 1, 30, 12, 25, '2025-07-25', 'In Stock'),
(27, 6, 2, 24, 12, 25, '2025-07-23', 'In Stock'),
(28, 6, 3, 19, 10, 20, '2025-07-22', 'In Stock'),
(29, 6, 4, 15, 10, 20, '2025-07-20', 'In Stock'),
(30, 6, 5, 6, 10, 20, '2025-07-18', 'Low Stock'),

(31, 7, 1, 18, 10, 20, '2025-07-22', 'In Stock'),
(32, 7, 2, 10, 10, 20, '2025-07-20', 'Low Stock'),
(33, 7, 3, 7, 8, 15, '2025-07-18', 'Low Stock'),
(34, 7, 4, 12, 8, 15, '2025-07-21', 'In Stock'),
(35, 7, 5, 2, 8, 15, '2025-07-14', 'Low Stock'),

(36, 8, 1, 26, 10, 20, '2025-07-25', 'In Stock'),
(37, 8, 2, 21, 10, 20, '2025-07-23', 'In Stock'),
(38, 8, 3, 16, 8, 15, '2025-07-22', 'In Stock'),
(39, 8, 4, 8, 8, 15, '2025-07-19', 'Low Stock'),
(40, 8, 5, 5, 8, 15, '2025-07-17', 'Low Stock'),

(41, 9, 1, 14, 10, 20, '2025-07-21', 'In Stock'),
(42, 9, 2, 6, 10, 20, '2025-07-17', 'Low Stock'),
(43, 9, 3, 9, 8, 15, '2025-07-19', 'In Stock'),
(44, 9, 4, 3, 8, 15, '2025-07-15', 'Low Stock'),
(45, 9, 5, 0, 8, 15, '2025-07-10', 'Out of Stock'),

(46, 10, 1, 23, 10, 20, '2025-07-24', 'In Stock'),
(47, 10, 2, 16, 10, 20, '2025-07-22', 'In Stock'),
(48, 10, 3, 12, 8, 15, '2025-07-20', 'In Stock'),
(49, 10, 4, 7, 8, 15, '2025-07-18', 'Low Stock'),
(50, 10, 5, 4, 8, 15, '2025-07-16', 'Low Stock');
GO

--all table counts--
SELECT 'Categories' AS TableName, COUNT(*) AS RecordCount FROM Categories
UNION ALL
SELECT 'Customers', COUNT(*) FROM Customers
UNION ALL
SELECT 'Inventory', COUNT(*) FROM Inventory
UNION ALL
SELECT 'OrderDetails', COUNT(*) FROM OrderDetails
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Promotions', COUNT(*) FROM Promotions
UNION ALL
SELECT 'Stores', COUNT(*) FROM Stores;
GO

--initial business analysis--
SELECT
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    COUNT(DISTINCT o.CustomerID) AS TotalCustomers,
    SUM(o.TotalAmount) AS TotalRevenue,
    AVG(o.TotalAmount) AS AverageOrderValue,
    SUM(o.DiscountAmount) AS TotalDiscounts
FROM Orders AS o
WHERE o.OrderStatus = 'Completed';
GO

--gross profit--
SELECT
    SUM((od.UnitPrice * od.Quantity) - od.LineDiscount) AS NetProductRevenue,
    SUM(od.UnitCost * od.Quantity) AS TotalProductCost,
    SUM(
        ((od.UnitPrice * od.Quantity) - od.LineDiscount)
        - (od.UnitCost * od.Quantity)
    ) AS GrossProfit
FROM OrderDetails AS od;
GO

--sales for store--
SELECT
    s.StoreName,
    s.Region,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    SUM(o.TotalAmount) AS TotalRevenue,
    AVG(o.TotalAmount) AS AverageOrderValue
FROM Stores AS s
LEFT JOIN Orders AS o
    ON s.StoreID = o.StoreID
GROUP BY
    s.StoreName,
    s.Region
ORDER BY TotalRevenue DESC;
GO

--product performance--
SELECT
    p.ProductName,
    c.CategoryName,
    SUM(od.Quantity) AS UnitsSold,
    SUM((od.UnitPrice * od.Quantity) - od.LineDiscount) AS NetRevenue,
    SUM(
        ((od.UnitPrice * od.Quantity) - od.LineDiscount)
        - (od.UnitCost * od.Quantity)
    ) AS GrossProfit
FROM OrderDetails AS od
INNER JOIN Products AS p
    ON od.ProductID = p.ProductID
INNER JOIN Categories AS c
    ON p.CategoryID = c.CategoryID
GROUP BY
    p.ProductName,
    c.CategoryName
ORDER BY GrossProfit DESC;
GO

--inventory reorder report--
SELECT
    s.StoreName,
    p.ProductName,
    i.StockOnHand,
    i.ReorderLevel,
    i.ReorderQuantity,
    i.InventoryStatus
FROM Inventory AS i
INNER JOIN Stores AS s
    ON i.StoreID = s.StoreID
INNER JOIN Products AS p
    ON i.ProductID = p.ProductID
WHERE i.StockOnHand <= i.ReorderLevel
ORDER BY
    i.StockOnHand ASC,
    s.StoreName;
GO

--sales by order channel--
SELECT
    OrderChannel,
    COUNT(*) AS TotalOrders,
    SUM(TotalAmount) AS TotalRevenue,
    AVG(TotalAmount) AS AverageOrderValue
FROM Orders
GROUP BY OrderChannel
ORDER BY TotalRevenue DESC;
GO

--sales detail view--
CREATE VIEW vw_SalesDetail
AS
SELECT
    o.OrderID,
    o.OrderDate,
    YEAR(o.OrderDate) AS OrderYear,
    MONTH(o.OrderDate) AS OrderMonthNumber,
    DATENAME(MONTH, o.OrderDate) AS OrderMonth,
    o.OrderChannel,
    o.PaymentMethod,
    o.OrderStatus,

    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS CustomerName,
    c.AgeGroup,
    c.Region AS CustomerRegion,
    c.LoyaltyMember,

    s.StoreID,
    s.StoreName,
    s.City AS StoreCity,
    s.StateCode AS StoreState,
    s.Region AS StoreRegion,
    s.StoreType,

    p.ProductID,
    p.ProductName,
    p.ProductType,

    cat.CategoryID,
    cat.CategoryName,

    od.Quantity,
    od.UnitPrice,
    od.UnitCost,
    od.LineDiscount,

    od.Quantity * od.UnitPrice AS GrossSales,

    (od.Quantity * od.UnitPrice)
        - od.LineDiscount AS NetSales,

    od.Quantity * od.UnitCost AS ProductCost,

    ((od.Quantity * od.UnitPrice)
        - od.LineDiscount)
        - (od.Quantity * od.UnitCost) AS GrossProfit

FROM Orders AS o

INNER JOIN Customers AS c
    ON o.CustomerID = c.CustomerID

INNER JOIN Stores AS s
    ON o.StoreID = s.StoreID

INNER JOIN OrderDetails AS od
    ON o.OrderID = od.OrderID

INNER JOIN Products AS p
    ON od.ProductID = p.ProductID

INNER JOIN Categories AS cat
    ON p.CategoryID = cat.CategoryID;
GO

--store performance view--
CREATE VIEW vw_StorePerformance
AS
SELECT
    s.StoreID,
    s.StoreName,
    s.City,
    s.StateCode,
    s.Region,
    s.StoreType,

    COUNT(DISTINCT o.OrderID) AS TotalOrders,

    COUNT(DISTINCT o.CustomerID) AS UniqueCustomers,

    ISNULL(SUM(o.TotalAmount), 0) AS TotalRevenue,

    ISNULL(AVG(o.TotalAmount), 0) AS AverageOrderValue

FROM Stores AS s

LEFT JOIN Orders AS o
    ON s.StoreID = o.StoreID
    AND o.OrderStatus = 'Completed'

GROUP BY
    s.StoreID,
    s.StoreName,
    s.City,
    s.StateCode,
    s.Region,
    s.StoreType;
GO

--product performance view--
CREATE VIEW vw_ProductPerformance
AS
SELECT
    p.ProductID,
    p.ProductName,
    p.ProductType,
    c.CategoryName,
    p.UnitPrice AS CurrentPrice,
    p.UnitCost AS CurrentCost,

    ISNULL(SUM(od.Quantity), 0) AS UnitsSold,

    ISNULL(
        SUM((od.UnitPrice * od.Quantity) - od.LineDiscount),
        0
    ) AS NetRevenue,

    ISNULL(
        SUM(od.UnitCost * od.Quantity),
        0
    ) AS TotalCost,

    ISNULL(
        SUM(
            ((od.UnitPrice * od.Quantity) - od.LineDiscount)
            - (od.UnitCost * od.Quantity)
        ),
        0
    ) AS GrossProfit

FROM Products AS p

INNER JOIN Categories AS c
    ON p.CategoryID = c.CategoryID

LEFT JOIN OrderDetails AS od
    ON p.ProductID = od.ProductID

GROUP BY
    p.ProductID,
    p.ProductName,
    p.ProductType,
    c.CategoryName,
    p.UnitPrice,
    p.UnitCost;
GO

--inventory status view--
CREATE VIEW vw_InventoryStatus
AS
SELECT
    i.InventoryID,
    s.StoreID,
    s.StoreName,
    s.Region,
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    i.StockOnHand,
    i.ReorderLevel,
    i.ReorderQuantity,
    i.LastRestockDate,

    CASE
        WHEN i.StockOnHand = 0
            THEN 'Out of Stock'

        WHEN i.StockOnHand <= i.ReorderLevel
            THEN 'Reorder Required'

        ELSE 'Healthy Stock'
    END AS CalculatedInventoryStatus

FROM Inventory AS i

INNER JOIN Stores AS s
    ON i.StoreID = s.StoreID

INNER JOIN Products AS p
    ON i.ProductID = p.ProductID

INNER JOIN Categories AS c
    ON p.CategoryID = c.CategoryID;
GO

--monthly sales trend--
SELECT
    OrderYear,
    OrderMonthNumber,
    OrderMonth,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(NetSales) AS NetSales,
    SUM(GrossProfit) AS GrossProfit
FROM vw_SalesDetail
GROUP BY
    OrderYear,
    OrderMonthNumber,
    OrderMonth
ORDER BY
    OrderYear,
    OrderMonthNumber;
GO

--revenue and profit by region--
SELECT
    StoreRegion,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(NetSales) AS NetSales,
    SUM(GrossProfit) AS GrossProfit,

    CAST(
        SUM(GrossProfit)
        / NULLIF(SUM(NetSales), 0)
        * 100
        AS DECIMAL(10,2)
    ) AS GrossMarginPercent

FROM vw_SalesDetail

GROUP BY StoreRegion

ORDER BY NetSales DESC;
GO

--top five products--
SELECT TOP 5
    ProductName,
    CategoryName,
    UnitsSold,
    NetRevenue,
    GrossProfit
FROM vw_ProductPerformance
ORDER BY GrossProfit DESC;
GO

--bottom five products--
SELECT TOP 5
    ProductName,
    CategoryName,
    UnitsSold,
    NetRevenue,
    GrossProfit
FROM vw_ProductPerformance
ORDER BY GrossProfit ASC;
GO

--loyalty member performance--
SELECT
    CASE
        WHEN LoyaltyMember = 1
            THEN 'Loyalty Member'
        ELSE 'Non-Loyalty Customer'
    END AS CustomerType,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS UniqueCustomers,

    SUM(NetSales) AS NetSales,

    AVG(NetSales) AS AverageLineRevenue

FROM vw_SalesDetail

GROUP BY LoyaltyMember

ORDER BY NetSales DESC;
GO

--customer age group analysis--
SELECT
    AgeGroup,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(NetSales) AS NetSales,
    SUM(GrossProfit) AS GrossProfit
FROM vw_SalesDetail
GROUP BY AgeGroup
ORDER BY NetSales DESC;
GO

--category performance--
SELECT
    CategoryName,
    SUM(Quantity) AS UnitsSold,
    SUM(NetSales) AS NetSales,
    SUM(GrossProfit) AS GrossProfit,

    CAST(
        SUM(GrossProfit)
        / NULLIF(SUM(NetSales), 0)
        * 100
        AS DECIMAL(10,2)
    ) AS GrossMarginPercent

FROM vw_SalesDetail

GROUP BY CategoryName

ORDER BY NetSales DESC;
GO

--promotion performance--
SELECT
    CASE
        WHEN o.PromotionID IS NULL
            THEN 'No Promotion'
        ELSE p.PromotionName
    END AS PromotionName,

    COUNT(DISTINCT o.OrderID) AS TotalOrders,

    SUM(o.Subtotal) AS SubtotalSales,

    SUM(o.DiscountAmount) AS TotalDiscounts,

    SUM(o.TotalAmount) AS FinalRevenue

FROM Orders AS o

LEFT JOIN Promotions AS p
    ON o.PromotionID = p.PromotionID

GROUP BY
    CASE
        WHEN o.PromotionID IS NULL
            THEN 'No Promotion'
        ELSE p.PromotionName
    END

ORDER BY FinalRevenue DESC;
GO

--inventory summary--
SELECT
    CalculatedInventoryStatus,
    COUNT(*) AS InventoryRecords,
    SUM(StockOnHand) AS TotalUnitsAvailable
FROM vw_InventoryStatus
GROUP BY CalculatedInventoryStatus
ORDER BY InventoryRecords DESC;
GO

--products requiring reorder--
SELECT
    StoreName,
    ProductName,
    CategoryName,
    StockOnHand,
    ReorderLevel,
    ReorderQuantity,
    CalculatedInventoryStatus
FROM vw_InventoryStatus
WHERE CalculatedInventoryStatus IN
(
    'Out of Stock',
    'Reorder Required'
)
ORDER BY
    StockOnHand ASC,
    StoreName,
    ProductName;
GO
--verify--
SELECT *
FROM vw_InventoryStatus
ORDER BY
    CalculatedInventoryStatus,
    StockOnHand;
GO
--to check--
SELECT *
FROM Inventory
ORDER BY InventoryID;
GO

--check--
SELECT
    ProductID,
    ProductName,
    CategoryID,
    UnitPrice,
    UnitCost,
    UnitPrice - UnitCost AS UnitProfit
FROM Products
ORDER BY ProductID;
GO