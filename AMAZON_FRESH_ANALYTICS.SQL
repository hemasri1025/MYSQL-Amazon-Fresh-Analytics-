CREATE DATABASE amazon_fresh;
USE amazon_fresh;

-- TASK-2
CREATE TABLE Customers (
  CustomerID CHAR(36) PRIMARY KEY,
  Name VARCHAR(100) NOT NULL UNIQUE,
  Age INT NOT NULL CHECK (Age > 18),
  Gender VARCHAR(10),
  City VARCHAR(100),
  State VARCHAR(100),
  Country VARCHAR(50),
  SignupDate DATE,
  PrimeMember VARCHAR(3) DEFAULT 'No'
);
CREATE TABLE Suppliers (
  SupplierID CHAR(36) PRIMARY KEY,
  SupplierName VARCHAR(150),
  ContactPerson VARCHAR(100),
  Phone VARCHAR(30),
  City VARCHAR(100),
  State VARCHAR(100)
);
CREATE TABLE Products (
  ProductID CHAR(36) PRIMARY KEY,
  ProductName VARCHAR(100),
  Category VARCHAR(50),
  SubCategory VARCHAR(50),
  PricePerUnit DECIMAL(10,2),
  StockQuantity INT,
  SupplierID CHAR(36),
  FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);
CREATE TABLE Orders (
  OrderID CHAR(36) PRIMARY KEY,
  CustomerID CHAR(36),
  OrderDate DATE,
  OrderAmount DECIMAL(10,2),
  DeliveryFee DECIMAL(10,2),
  DiscountApplied DECIMAL(10,2),
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
CREATE TABLE Order_Details (
  OrderDetailID INT AUTO_INCREMENT PRIMARY KEY,
  OrderID CHAR(36),
  ProductID CHAR(36),
  Quantity INT,
  UnitPrice DECIMAL(10,2),
  Discount DECIMAL(10,2),
  FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
  FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
CREATE TABLE Reviews (
  ReviewID CHAR(36) PRIMARY KEY,
  ProductID CHAR(36),
  CustomerID CHAR(36),
  Rating TINYINT CHECK (Rating BETWEEN 1 AND 5),
  ReviewText TEXT,
  FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

SELECT * FROM Customers;
SELECT * FROM Products;
SELECT * FROM Suppliers;
SELECT * FROM Orders;
SELECT * FROM Order_Details;
SELECT * FROM Reviews;
SELECT * FROM Order_Details
LIMIT 10;

-- TASK-3
select * from customers where city ='castillostad';
select * from products where category = 'fruits';

-- TASK-4
CREATE TABLE Customers_Practice (
  CustomerID CHAR(36) PRIMARY KEY,
  Name VARCHAR(100) NOT NULL UNIQUE,
  Age INT NOT NULL CHECK (Age > 18),
  Gender VARCHAR(10),
  City VARCHAR(100),
  State VARCHAR(100),
  Country VARCHAR(50),
  SignupDate DATE,
  PrimeMember VARCHAR(3) DEFAULT 'No' 
);

-- TASK-5
INSERT INTO Products
(ProductID, ProductName, Category, Subcategory,
 PriceperUnit, StockQuantity, SupplierID)
VALUES
(901, 'Apple', 'Fruits', 'Fresh Fruits', 120, 50, 1),
(902, 'Milk', 'Dairy', 'Milk Products', 60, 100, 2),
(903, 'Carrot', 'Vegetables', 'Fresh Vegetables', 40, 75, 1);
SELECT * FROM Products WHERE ProductID IN (901, 902, 903);
SELECT * FROM Products WHERE ProductID = 901;

-- TASK-6
UPDATE Products SET StockQuantity = 280 WHERE ProductID = '0006853b-74cb-44a2-91ed-699aa31c5b5b';
SELECT ProductID, ProductName, StockQuantity FROM Products WHERE ProductID ='0006853b-74cb-44a2-91ed-699aa31c5b5b' ;

-- TASK-7
SELECT * FROM Suppliers WHERE City = 'Millerburgh';
DELETE FROM Suppliers WHERE City = 'Millerburgh';
SELECT * FROM Suppliers WHERE City = 'Millerburgh';
SELECT count(*) FROM Suppliers;

-- TASK-8
ALTER TABLE Reviews ADD CONSTRAINT chk_rating CHECK (Rating BETWEEN 1 AND 5);
ALTER TABLE Customers ALTER COLUMN PrimeMember SET DEFAULT 'No';

-- TASK-9
SELECT * FROM Orders WHERE OrderDate > '2024-01-01';
SELECT
    p.ProductID,
    p.ProductName,
    AVG(r.Rating) AS AverageRating
FROM Products p
JOIN Reviews r
ON p.ProductID = r.ProductID
GROUP BY p.ProductID, p.ProductName
HAVING AVG(r.Rating) > 4;

SELECT
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity) AS TotalSales
FROM Products p
JOIN Order_Details od
ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalSales DESC;

-- TASK-10
SELECT
    c.CustomerID,
    c.Name,
    SUM(o.OrderAmount) AS Total_Spending
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.Name
ORDER BY Total_Spending DESC;

SELECT
    c.CustomerID,
    c.Name,
    SUM(o.OrderAmount) AS Total_Spending,
    RANK() OVER (
        ORDER BY SUM(o.OrderAmount) DESC
    ) AS Customer_Rank
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.Name
ORDER BY Customer_Rank limit 10;

SELECT
    c.CustomerID,
    c.Name,
    SUM(o.OrderAmount) AS Total_Spending
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.Name
HAVING SUM(o.OrderAmount) > 5000
ORDER BY Total_Spending DESC;

-- TASK-11
SELECT
    o.OrderID, 
    o.OrderDate,
    SUM(od.quantity * od.UnitPrice) AS Total_Revenue
FROM Orders o
JOIN Order_Details od
ON o.OrderID = od.OrderID
GROUP BY o.OrderID, o.OrderDate
ORDER BY Total_Revenue DESC;

SELECT
    c.CustomerID,
    c.Name,
    COUNT(o.OrderID) AS Total_Orders
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID 
WHERE o.OrderDate BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY c.CustomerID, c.Name
ORDER BY Total_Orders DESC;

SELECT
    s.SupplierID,
    s.SupplierName,
    SUM(p.StockQuantity) AS Total_Stock
FROM Suppliers s
JOIN Products p
ON s.SupplierID = p.SupplierID
GROUP BY s.SupplierID, s.SupplierName
ORDER BY Total_Stock DESC;

-- TASK-12
CREATE TABLE Categories (
    CategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE SubCategories (
    SubCategoryID INT AUTO_INCREMENT PRIMARY KEY,
    CategoryID INT NOT NULL,
    SubCategoryName VARCHAR(100) NOT NULL,

    UNIQUE (CategoryID, SubCategoryName),

    FOREIGN KEY (CategoryID)
    REFERENCES Categories(CategoryID)
);

INSERT INTO Categories (CategoryName)
SELECT DISTINCT Category
FROM Products
WHERE Category IS NOT NULL;

INSERT INTO SubCategories (CategoryID, SubCategoryName)
SELECT DISTINCT
    c.CategoryID,
    p.SubCategory
FROM Products p
JOIN Categories c
ON p.Category = c.CategoryName
WHERE p.SubCategory IS NOT NULL;


CREATE TABLE Products_3NF (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    CategoryID INT,
    Price DECIMAL(10,2),
    StockQuantity INT,
    SupplierID INT,
    FOREIGN KEY (CategoryID)
    REFERENCES Categories(CategoryID)
);

SELECT 'Categories', COUNT(*) FROM Categories
UNION ALL SELECT 'SubCategories', COUNT(*) FROM SubCategories
UNION ALL SELECT 'Products_3NF', COUNT(*) FROM Products_3NF;

-- TASK-13
SELECT
    ProductID,
    ProductName,
    Total_Revenue
FROM (
    SELECT
        p.ProductID,
        p.ProductName,
        SUM(quantity * UnitPrice) AS Total_Revenue
    FROM Products p
    JOIN Order_Details od
    ON p.ProductID = od.ProductID
    GROUP BY p.ProductID, p.ProductName
) AS ProductSales
ORDER BY Total_Revenue DESC
LIMIT 3;

SELECT
    CustomerID,
    Name,
    City
FROM Customers
WHERE CustomerID NOT IN (
    SELECT CustomerID
    FROM Orders
);

-- TASK-14
SELECT
    City,
    COUNT(*) AS PrimeCustomers
FROM Customers
WHERE PrimeMember = 'Yes'
GROUP BY City
ORDER BY PrimeCustomers DESC;

SELECT
    p.Category,
    SUM(od.Quantity) AS TotalQuantity
FROM Products p
JOIN Order_Details od
ON p.ProductID = od.ProductID
GROUP BY p.Category
ORDER BY TotalQuantity DESC
LIMIT 3;


-- TRANSCATION

START TRANSACTION;
UPDATE Products SET StockQuantity = 280 WHERE ProductID = '0006853b-74cb-44a2-91ed-699aa31c5b5b';
SELECT * FROM Products WHERE ProductID ='0006853b-74cb-44a2-91ed-699aa31c5b5b';
COMMIT;
ROLLBACK;










