DROP DATABASE IF EXISTS clothing_store;
CREATE DATABASE clothing_store;
USE clothing_store;

CREATE TABLE Customer (
  CustomerID INT AUTO_INCREMENT PRIMARY KEY,
  Name VARCHAR(100) NOT NULL,
  Email VARCHAR(100) NOT NULL UNIQUE,
  Password VARCHAR(100) NOT NULL,
  PhoneNumber VARCHAR(20),
  Address VARCHAR(255)
);

CREATE TABLE Administrator (
  AdminID INT AUTO_INCREMENT PRIMARY KEY,
  Username VARCHAR(50) NOT NULL UNIQUE,
  Password VARCHAR(100) NOT NULL
);

CREATE TABLE Category (
  CategoryID INT AUTO_INCREMENT PRIMARY KEY,
  CategoryName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
  ProductID INT AUTO_INCREMENT PRIMARY KEY,
  ProductName VARCHAR(100) NOT NULL,
  Description VARCHAR(255),
  Price DECIMAL(10, 2) NOT NULL CHECK (Price >= 0),
  StockQuantity INT NOT NULL CHECK (StockQuantity >= 0),
  CategoryID INT NOT NULL,
  AdminID INT NOT NULL,
  FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID),
  FOREIGN KEY (AdminID) REFERENCES Administrator(AdminID)
);

CREATE TABLE OrderTable (
  OrderID INT AUTO_INCREMENT PRIMARY KEY,
  CustomerID INT NOT NULL,
  OrderDate DATETIME NOT NULL,
  TotalAmount DECIMAL(10, 2) NOT NULL CHECK (TotalAmount >= 0),
  OrderStatus VARCHAR(30) NOT NULL DEFAULT 'Processing',
  FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Order_Item (
  OrderID INT NOT NULL,
  ProductID INT NOT NULL,
  Quantity INT NOT NULL CHECK (Quantity > 0),
  Subtotal DECIMAL(10, 2) NOT NULL CHECK (Subtotal >= 0),
  Size VARCHAR(20) NOT NULL,
  Color VARCHAR(30) NOT NULL,
  PRIMARY KEY (OrderID, ProductID, Size, Color),
  FOREIGN KEY (OrderID) REFERENCES OrderTable(OrderID) ON DELETE CASCADE,
  FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);

CREATE TABLE Payment (
  PaymentID INT AUTO_INCREMENT PRIMARY KEY,
  OrderID INT NOT NULL UNIQUE,
  PaymentMethod VARCHAR(50) NOT NULL,
  PaymentStatus VARCHAR(30) NOT NULL,
  PaymentDate DATETIME NOT NULL,
  FOREIGN KEY (OrderID) REFERENCES OrderTable(OrderID) ON DELETE CASCADE
);

CREATE TABLE Shipment (
  ShipmentID INT AUTO_INCREMENT PRIMARY KEY,
  OrderID INT NOT NULL UNIQUE,
  ShippingAddress VARCHAR(255) NOT NULL,
  ShipmentStatus VARCHAR(30) NOT NULL,
  TrackingNumber VARCHAR(50) UNIQUE,
  FOREIGN KEY (OrderID) REFERENCES OrderTable(OrderID) ON DELETE CASCADE
);

-- Administrators
INSERT INTO Administrator (Username, Password) VALUES
('admin1',   'admin123'),
('manager1', 'manager123'),
('sara_k',   'sara2026');

-- Categories
INSERT INTO Category (CategoryName) VALUES
('Tops'),
('Bottoms'),
('Shoes'),
('Outerwear'),
('Accessories'),
('Dresses'),
('Activewear');

-- Products
INSERT INTO Product (ProductName, Description, Price, StockQuantity, CategoryID, AdminID) VALUES
-- Tops (1)
('Classic White T-Shirt',  'Soft cotton short sleeve crew neck',           19.99, 80, 1, 1),
('Black Graphic Tee',      'Pre-shrunk cotton, screen-printed logo',       24.99, 60, 1, 1),
('Navy Polo Shirt',        'Pique cotton polo with two-button placket',    34.99, 45, 1, 1),
('Striped Long Sleeve',    'Breton-style striped long sleeve',             29.99, 35, 1, 2),
('Oversized Cotton Shirt', 'Loose-fit button-down for layering',           44.99, 28, 1, 2),

-- Bottoms (2)
('Blue Denim Jeans',       'Regular fit straight leg jeans',               49.99, 50, 2, 1),
('Black Skinny Jeans',     'Mid-rise stretch denim',                       54.99, 40, 2, 1),
('Khaki Chino Pants',      'Slim fit cotton chinos',                       44.99, 30, 2, 2),
('Cargo Shorts',           'Knee-length with side pockets',                32.99, 55, 2, 2),
('Pleated Mini Skirt',     'A-line pleated skirt with elastic waist',      28.99, 25, 2, 3),

-- Shoes (3)
('Running Sneakers',       'Lightweight mesh upper, cushioned sole',       69.99, 40, 3, 2),
('Leather Loafers',        'Hand-finished leather slip-ons',               89.99, 20, 3, 2),
('Canvas Low-Tops',        'Classic vulcanized rubber sole',               49.99, 60, 3, 1),
('Hiking Boots',           'Waterproof leather with grip outsole',        119.99, 18, 3, 3),
('Ankle Strap Heels',      '3-inch block heel with adjustable strap',      64.99, 22, 3, 3),

-- Outerwear (4)
('Black Hoodie',           'Heavyweight pullover with kangaroo pocket',    39.99, 50, 4, 2),
('Denim Jacket',           'Classic blue trucker jacket',                  59.99, 30, 4, 1),
('Puffer Coat',            'Insulated mid-length with detachable hood',   129.99, 15, 4, 3),
('Wool Peacoat',           'Double-breasted wool blend overcoat',         149.99, 12, 4, 3),
('Lightweight Windbreaker','Packable water-resistant shell',               54.99, 35, 4, 2),

-- Accessories (5)
('Leather Belt',           'Full-grain leather with brushed buckle',       24.99, 70, 5, 1),
('Knit Beanie',            'Soft acrylic ribbed beanie',                   14.99, 90, 5, 1),
('Canvas Tote Bag',        'Heavyweight cotton canvas with inner pocket',  19.99, 65, 5, 2),
('Aviator Sunglasses',     'UV400 polarized lenses, metal frame',          39.99, 40, 5, 2),
('Silk Scarf',             'Lightweight printed silk scarf',               29.99, 30, 5, 3),

-- Dresses (6)
('Floral Summer Dress',    'Sleeveless midi with tie waist',               54.99, 25, 6, 3),
('Little Black Dress',     'Classic A-line knee-length dress',             64.99, 20, 6, 3),
('Maxi Wrap Dress',        'Full-length wrap with V-neckline',             74.99, 18, 6, 3),

-- Activewear (7)
('Yoga Leggings',          'High-waist 4-way stretch leggings',            39.99, 60, 7, 2),
('Sports Bra',             'Medium-impact removable padding',              29.99, 70, 7, 2),
('Training Shorts',        'Quick-dry with hidden zip pocket',             27.99, 50, 7, 1);

-- Customers
INSERT INTO Customer (Name, Email, Password, PhoneNumber, Address) VALUES
('Alice Johnson',  'alice@example.com',   'alice123',  '555-111-2222', '100 Main Street, Springfield'),
('Brian Smith',    'brian@example.com',   'brian123',  '555-333-4444', '200 Oak Avenue, Riverside'),
('Cindy Lee',      'cindy@example.com',   'cindy123',  '555-555-6666', '300 Pine Road, Lakeview'),
('David Chen',     'david@example.com',   'david123',  '555-777-8888', '400 Maple Drive, Hillcrest'),
('Emily Wang',     'emily@example.com',   'pass456',   '0988-123-456', '12 Zhongshan Rd, Taipei'),
('Frank Miller',   'frank@example.com',   'frank321',  '555-222-3333', '500 Cedar Lane, Brookville'),
('Grace Park',     'grace@example.com',   'grace789',  '555-444-5555', '600 Elm Street, Westwood'),
('Henry Adams',    'henry@example.com',   'henry555',  '555-666-7777', '700 Birch Boulevard, Easton');

-- Orders
INSERT INTO OrderTable (CustomerID, OrderDate, TotalAmount, OrderStatus) VALUES
(1, '2026-05-01 10:30:00',  39.98, 'Completed'),  -- 1
(2, '2026-05-02 14:15:00',  69.99, 'Shipped'),    -- 2
(3, '2026-05-05 09:05:00',  84.98, 'Completed'),  -- 3
(1, '2026-05-10 16:42:00', 129.99, 'Shipped'),    -- 4
(4, '2026-05-12 11:20:00', 174.97, 'Processing'), -- 5
(5, '2026-05-15 13:00:00',  54.99, 'Processing'), -- 6
(2, '2026-05-18 18:30:00',  44.98, 'Processing'), -- 7
(6, '2026-05-20 10:00:00', 219.98, 'Shipped'),    -- 8
(7, '2026-05-22 15:45:00',  94.97, 'Completed'),  -- 9
(3, '2026-05-25 12:10:00',  79.98, 'Processing'); -- 10

-- Order Items
INSERT INTO Order_Item (OrderID, ProductID, Quantity, Subtotal, Size, Color) VALUES
(1,  1, 2,  39.98, 'M',  'White'),
(2, 11, 1,  69.99, '9',  'Black'),
(3,  6, 1,  49.99, '32', 'Blue'),
(3, 22, 1,  14.99, 'OS', 'Gray'),
(3,  1, 1,  19.99, 'L',  'White'),
(4, 18, 1, 129.99, 'L',  'Navy'),
(5, 14, 1, 119.99, '10', 'Brown'),
(5,  9, 1,  32.99, 'M',  'Olive'),
(5, 21, 1,  21.99, '34', 'Black'),
(6, 26, 1,  54.99, 'S',  'Floral'),
(7, 23, 1,  19.99, 'OS', 'Beige'),
(7,  2, 1,  24.99, 'M',  'Black'),
(8, 19, 1, 149.99, 'L',  'Charcoal'),
(8, 16, 1,  39.99, 'L',  'Black'),
(8, 22, 2,  29.99, 'OS', 'Black'),
(9, 12, 1,  89.99, '10', 'Brown'),
(9, 22, 1,   4.98, 'OS', 'Navy'),
(10, 29, 1, 39.99, 'M',  'Black'),
(10, 30, 1, 29.99, 'M',  'Pink'),
(10,  4, 1,  9.99, 'M',  'White');

-- Payments
INSERT INTO Payment (OrderID, PaymentMethod, PaymentStatus, PaymentDate) VALUES
(1,  'Credit Card',      'Paid',    '2026-05-01 10:31:00'),
(2,  'PayPal',           'Paid',    '2026-05-02 14:16:00'),
(3,  'Credit Card',      'Paid',    '2026-05-05 09:06:00'),
(4,  'Credit Card',      'Paid',    '2026-05-10 16:43:00'),
(5,  'Debit Card',       'Pending', '2026-05-12 11:21:00'),
(6,  'PayPal',           'Paid',    '2026-05-15 13:01:00'),
(7,  'Cash on Delivery', 'Pending', '2026-05-18 18:31:00'),
(8,  'Credit Card',      'Paid',    '2026-05-20 10:01:00'),
(9,  'PayPal',           'Paid',    '2026-05-22 15:46:00'),
(10, 'Credit Card',      'Paid',    '2026-05-25 12:11:00');

-- Shipments (one TrackingNumber intentionally NULL for the NULL query example)
INSERT INTO Shipment (OrderID, ShippingAddress, ShipmentStatus, TrackingNumber) VALUES
(1,  '100 Main Street, Springfield',     'Delivered', 'TRK1001'),
(2,  '200 Oak Avenue, Riverside',        'Shipped',   'TRK1002'),
(3,  '300 Pine Road, Lakeview',          'Delivered', 'TRK1003'),
(4,  '100 Main Street, Springfield',     'Shipped',   'TRK1004'),
(5,  '400 Maple Drive, Hillcrest',       'Preparing', NULL),
(6,  '12 Zhongshan Rd, Taipei',          'Preparing', NULL),
(7,  '200 Oak Avenue, Riverside',        'Preparing', 'TRK1007'),
(8,  '500 Cedar Lane, Brookville',       'Shipped',   'TRK1008'),
(9,  '600 Elm Street, Westwood',         'Delivered', 'TRK1009'),
(10, '300 Pine Road, Lakeview',          'Preparing', 'TRK1010');
