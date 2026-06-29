CREATE DATABASE RestaurantDB;
USE RestaurantDB;

CREATE TABLE Customer (
    Customer_ID INT PRIMARY KEY,
    Full_Name   VARCHAR(100) NOT NULL,
    Phone_Number VARCHAR(20) UNIQUE,
    Reg_Date    DATE,
    Email       VARCHAR(100) UNIQUE
);

CREATE TABLE Feedback (
    Feedback_ID   INT PRIMARY KEY,
    Feedback_Date DATE,
    Rating        INT CHECK (Rating BETWEEN 1 AND 5),
    Content       VARCHAR(500),
    Customer_ID   INT,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Comments (
    Feedback_ID INT,
    Customer_ID INT,
    FOREIGN KEY (Feedback_ID) REFERENCES Feedback(Feedback_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    PRIMARY KEY (Feedback_ID, Customer_ID)
);

CREATE TABLE Menu_Category (
    Category_ID   INT PRIMARY KEY,
    Category_Name VARCHAR(100),
    Description   VARCHAR(500)
);

-- FIX 1: Removed orphaned Order_Item_ID column from Menu_Item.
-- The original script declared the column but never defined a FOREIGN KEY for it,
-- and Order_Item does not reference Menu_Item — making it a dangling column with no purpose.
CREATE TABLE Menu_Item (
    Item_ID      INT PRIMARY KEY,
    Availability BOOLEAN DEFAULT TRUE,
    Item_Name    VARCHAR(100),
    Price        DECIMAL(10,2),
    Description  VARCHAR(500),
    Category_ID  INT,
    FOREIGN KEY (Category_ID) REFERENCES Menu_Category(Category_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE Reservation (
    Reservation_ID   INT PRIMARY KEY,
    Reservation_Date DATE,
    Reservation_Time TIME,
    Number_of_Guests INT,
    Status           VARCHAR(50),
    Customer_ID      INT,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE `Table` (
    Table_ID         INT PRIMARY KEY,
    Table_Number     VARCHAR(10),
    Seating_Capacity INT,
    Status           VARCHAR(50),
    Reservation_ID   INT,
    FOREIGN KEY (Reservation_ID) REFERENCES Reservation(Reservation_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE `Order` (
    Order_ID       INT PRIMARY KEY,
    Order_Date     DATE,
    Order_Status   VARCHAR(50),
    Reservation_ID INT,
    FOREIGN KEY (Reservation_ID) REFERENCES Reservation(Reservation_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE TABLE Order_Item (
    Order_Item_ID INT PRIMARY KEY,
    Quantity      INT,
    Subtotal      DECIMAL(10,2),
    Order_ID      INT,
    FOREIGN KEY (Order_ID) REFERENCES `Order`(Order_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Payment (
    Payment_ID     INT PRIMARY KEY,
    Amount         DECIMAL(10,2),
    Payment_Status VARCHAR(50),
    Payment_Method VARCHAR(50),
    Payment_Date   DATE,
    Order_ID       INT,
    FOREIGN KEY (Order_ID) REFERENCES `Order`(Order_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Staff (
    Staff_ID     INT PRIMARY KEY,
    Full_Name    VARCHAR(100),
    Role         VARCHAR(50),
    Hire_Date    DATE,
    Phone_Number VARCHAR(20),
    Email        VARCHAR(100)
);

CREATE TABLE Manages (
    Staff_ID INT,
    Order_ID INT,
    PRIMARY KEY (Staff_ID, Order_ID),
    FOREIGN KEY (Staff_ID) REFERENCES Staff(Staff_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Order_ID) REFERENCES `Order`(Order_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ==============================================================
--  DDL 
-- ==============================================================

-- Add a new column to Customer
ALTER TABLE Customer ADD COLUMN Loyalty_Points INT DEFAULT 0;

-- Modify column size
ALTER TABLE Staff MODIFY COLUMN Role VARCHAR(100);

-- Add a CHECK constraint to Reservation
ALTER TABLE Reservation ADD CONSTRAINT chk_guests CHECK (Number_of_Guests > 0);

-- Add UNIQUE constraint on Staff email
ALTER TABLE Staff ADD CONSTRAINT uq_staff_email UNIQUE (Email);

-- Drop the column we added (demonstrating DROP)
ALTER TABLE Customer DROP COLUMN Loyalty_Points;

-- Rename a table (rename and rename back so rest of script still works)
RENAME TABLE Menu_Category TO Restaurant_Category;
RENAME TABLE Restaurant_Category TO Menu_Category;

-- TRUNCATE example on a temp table
CREATE TABLE Temp_Log (Log_ID INT PRIMARY KEY, Log_Message VARCHAR(200));
INSERT INTO Temp_Log VALUES (1, 'Test log entry');
TRUNCATE TABLE Temp_Log;
DROP TABLE Temp_Log;

-- ==============================================================
--  DML 
-- ==============================================================

-- Customer (10 records)
INSERT INTO Customer (Customer_ID, Full_Name, Phone_Number, Reg_Date, Email) VALUES
(101, 'Elias Vance',    '555-0101', '2023-10-15', 'elias.vance@example.com'),
(102, 'Sarah Chen',     '555-0102', '2023-11-20', 'sarah.c@example.com'),
(103, 'Maria Gomez',    '555-0103', '2024-01-05', 'maria.g@example.com'),
(104, 'Ali Khan',       '555-0104', '2024-02-10', 'ali.khan@example.com'),
(105, 'James Carter',   '555-0105', '2024-03-18', 'james.c@example.com'),
(106, 'Fatima Malik',   '555-0106', '2024-04-22', 'fatima.m@example.com'),
(107, 'David Lee',      '555-0107', '2024-05-01', 'david.l@example.com'),
(108, 'Aisha Raza',     '555-0108', '2024-05-15', 'aisha.r@example.com'),
(109, 'Tom Wilson',     '555-0109', '2024-06-03', 'tom.w@example.com'),
(110, 'Zara Ahmed',     '555-0110', '2024-06-20', 'zara.a@example.com');

-- Staff (10 records)
INSERT INTO Staff (Staff_ID, Full_Name, Role, Hire_Date, Phone_Number, Email) VALUES
(201, 'Liam O''Connell', 'Waiter',   '2022-05-01', '555-0201', 'liam.o@rest.com'),
(202, 'Ava Kim',         'Manager',  '2021-01-10', '555-0202', 'ava.k@rest.com'),
(203, 'Noah Patel',      'Chef',     '2023-03-15', '555-0203', 'noah.p@rest.com'),
(204, 'Emma Davis',      'Waiter',   '2023-06-01', '555-0204', 'emma.d@rest.com'),
(205, 'Omar Sheikh',     'Chef',     '2022-09-20', '555-0205', 'omar.s@rest.com'),
(206, 'Lily Zhang',      'Cashier',  '2024-01-05', '555-0206', 'lily.z@rest.com'),
(207, 'Jake Morris',     'Waiter',   '2023-11-11', '555-0207', 'jake.m@rest.com'),
(208, 'Sara Noor',       'Host',     '2024-02-14', '555-0208', 'sara.n@rest.com'),
(209, 'Chris Brown',     'Chef',     '2021-07-30', '555-0209', 'chris.b@rest.com'),
(210, 'Hina Baig',       'Manager',  '2020-12-01', '555-0210', 'hina.b@rest.com');

-- Menu_Category (4 records)
INSERT INTO Menu_Category (Category_ID, Category_Name, Description) VALUES
(301, 'Appetizers',  'Small dishes to start the meal.'),
(302, 'Main Course', 'Hearty entrees, including seafood and steak.'),
(303, 'Desserts',    'Sweet treats and coffee.'),
(304, 'Drinks',      'Hot and cold non-alcoholic beverages.');

-- FIX 1 (continued): Removed Order_Item_ID from INSERT to match updated table definition.
-- Menu_Item (10 records)
INSERT INTO Menu_Item (Item_ID, Availability, Item_Name, Price, Description, Category_ID) VALUES
(401, TRUE,  'Bruschetta',          8.50,  'Toasted bread with fresh tomato and basil.',  301),
(402, TRUE,  'Grilled Salmon',     26.00,  'Served with roasted vegetables.',             302),
(403, TRUE,  'Chocolate Lava Cake', 9.50,  'Warm cake with a molten center.',             303),
(404, TRUE,  'Iced Tea',            3.00,  'Freshly brewed black iced tea.',              304),
(405, TRUE,  'Caesar Salad',       11.00,  'Romaine lettuce, croutons, parmesan.',        301),
(406, TRUE,  'Ribeye Steak',       38.00,  '300g prime cut with fries.',                 302),
(407, TRUE,  'Tiramisu',           10.00,  'Classic Italian dessert.',                   303),
(408, TRUE,  'Fresh Lemonade',      4.50,  'Squeezed lemon with mint.',                  304),
(409, FALSE, 'Stuffed Mushrooms',   9.00,  'Cream cheese stuffed button mushrooms.',     301),
(410, TRUE,  'Pasta Alfredo',      18.00,  'Fettuccine in creamy white sauce.',          302);

-- Reservation (10 records)
INSERT INTO Reservation (Reservation_ID, Reservation_Date, Reservation_Time, Number_of_Guests, Status, Customer_ID) VALUES
(501, '2024-07-25', '19:00:00', 4,  'Confirmed',  101),
(502, '2024-07-25', '18:30:00', 2,  'Completed',  102),
(503, '2024-07-26', '20:00:00', 6,  'Confirmed',  103),
(504, '2024-07-27', '13:00:00', 3,  'Completed',  104),
(505, '2024-07-27', '19:30:00', 5,  'Cancelled',  105),
(506, '2024-07-28', '12:00:00', 2,  'Confirmed',  106),
(507, '2024-07-28', '20:30:00', 8,  'Completed',  107),
(508, '2024-07-29', '18:00:00', 4,  'Confirmed',  108),
(509, '2024-07-30', '19:00:00', 2,  'Completed',  109),
(510, '2024-07-30', '21:00:00', 3,  'Confirmed',  110);

-- Table (10 records)
INSERT INTO `Table` (Table_ID, Table_Number, Seating_Capacity, Status, Reservation_ID) VALUES
(601, 'T1', 4,  'Reserved',  501),
(602, 'T2', 2,  'Occupied',  502),
(603, 'T3', 6,  'Available', NULL),
(604, 'T4', 3,  'Reserved',  504),
(605, 'T5', 5,  'Available', NULL),
(606, 'T6', 2,  'Reserved',  506),
(607, 'T7', 8,  'Occupied',  507),
(608, 'T8', 4,  'Reserved',  508),
(609, 'T9', 2,  'Occupied',  509),
(610, 'T10',3,  'Available', NULL);

-- Order (10 records)
INSERT INTO `Order` (Order_ID, Order_Date, Order_Status, Reservation_ID) VALUES
(701, '2024-07-25', 'Completed',  502),
(702, '2024-07-25', 'Preparing',  501),
(703, '2024-07-27', 'Completed',  504),
(704, '2024-07-28', 'Completed',  507),
(705, '2024-07-29', 'Completed',  509),
(706, '2024-07-28', 'Preparing',  506),
(707, '2024-07-29', 'Served',     508),
(708, '2024-07-30', 'Pending',    510),
(709, '2024-07-26', 'Completed',  503),
(710, '2024-07-30', 'Preparing',  NULL);

-- Order_Item (10 records)
INSERT INTO Order_Item (Order_Item_ID, Quantity, Subtotal, Order_ID) VALUES
(801, 2, 17.00,  701),
(802, 1, 26.00,  701),
(803, 4, 12.00,  702),
(804, 2, 22.00,  703),
(805, 1, 38.00,  704),
(806, 3, 13.50,  704),
(807, 1, 18.00,  705),
(808, 2,  9.00,  706),
(809, 1, 10.00,  707),
(810, 2,  8.00,  708);

-- Payment (10 records)
INSERT INTO Payment (Payment_ID, Amount, Payment_Status, Payment_Method, Payment_Date, Order_ID) VALUES
(901, 43.00,  'Paid',    'Credit Card', '2024-07-25', 701),
(902, 60.00,  'Paid',    'Cash',        '2024-07-27', 703),
(903, 51.50,  'Paid',    'Credit Card', '2024-07-28', 704),
(904, 18.00,  'Paid',    'Cash',        '2024-07-29', 705),
(905, 18.00,  'Pending', 'Credit Card', '2024-07-28', 706),
(906, 10.00,  'Paid',    'Cash',        '2024-07-29', 707),
(907, 16.00,  'Pending', 'Online',      '2024-07-30', 708),
(908, 35.00,  'Paid',    'Credit Card', '2024-07-26', 709),
(909, 22.00,  'Paid',    'Cash',        '2024-07-25', 702),
(910, 9.00,   'Paid',    'Online',      '2024-07-30', 710);

-- Manages (10 records)
INSERT INTO Manages (Staff_ID, Order_ID) VALUES
(201, 701),
(201, 702),
(204, 703),
(207, 704),
(201, 705),
(204, 706),
(207, 707),
(201, 708),
(204, 709),
(207, 710);

-- Feedback (10 records)
INSERT INTO Feedback (Feedback_ID, Feedback_Date, Rating, Customer_ID, Content) VALUES
(1001, '2024-07-26', 5, 102, 'Excellent food and service!'),
(1002, '2024-07-27', 4, 101, 'Great ambiance, will come again.'),
(1003, '2024-07-28', 3, 103, 'Food was okay but service was slow.'),
(1004, '2024-07-28', 5, 104, 'Absolutely loved the steak!'),
(1005, '2024-07-29', 2, 105, 'Reservation was cancelled without notice.'),
(1006, '2024-07-29', 4, 106, 'Nice place, good value for money.'),
(1007, '2024-07-29', 5, 107, 'Best restaurant in town!'),
(1008, '2024-07-30', 3, 108, 'Average experience overall.'),
(1009, '2024-07-30', 4, 109, 'Loved the pasta and desserts.'),
(1010, '2024-07-31', 5, 110, 'Will definitely recommend to friends.');

-- Comments (10 records)
INSERT INTO Comments (Feedback_ID, Customer_ID) VALUES
(1001, 102),
(1002, 101),
(1003, 103),
(1004, 104),
(1005, 105),
(1006, 106),
(1007, 107),
(1008, 108),
(1009, 109),
(1010, 110);

-- Update reservation status after completion
UPDATE Reservation SET Status = 'Completed' WHERE Reservation_ID = 501;

-- Update order status to Served
UPDATE `Order` SET Order_Status = 'Served' WHERE Order_ID = 702;

-- Update payment status to Paid
UPDATE Payment SET Payment_Status = 'Paid' WHERE Payment_ID = 905;

-- Update menu item price
UPDATE Menu_Item SET Price = 10.00 WHERE Item_ID = 401;

-- Mark a menu item unavailable
UPDATE Menu_Item SET Availability = FALSE WHERE Item_ID = 407;

-- Delete a cancelled reservation (no FK children pointing to it)
DELETE FROM Reservation WHERE Reservation_ID = 505 AND Status = 'Cancelled';

-- Delete a pending payment
DELETE FROM Payment WHERE Payment_Status = 'Pending' AND Payment_ID = 907;

-- ==============================================================
--  JOINS
-- ==============================================================

-- INNER JOIN: customers with their reservations
SELECT c.Full_Name, c.Email, r.Reservation_Date, r.Reservation_Time, r.Status
FROM Customer c
INNER JOIN Reservation r ON c.Customer_ID = r.Customer_ID;

-- LEFT JOIN: all customers, even those without reservations
SELECT c.Full_Name, r.Reservation_Date, r.Status
FROM Customer c
LEFT JOIN Reservation r ON c.Customer_ID = r.Customer_ID;

-- RIGHT JOIN: all reservations, even if customer data missing
SELECT c.Full_Name, r.Reservation_ID, r.Reservation_Date
FROM Customer c
RIGHT JOIN Reservation r ON c.Customer_ID = r.Customer_ID;

-- FULL OUTER JOIN: simulated in MySQL using UNION of LEFT and RIGHT
SELECT c.Full_Name, r.Reservation_ID, r.Status
FROM Customer c
LEFT JOIN Reservation r ON c.Customer_ID = r.Customer_ID
UNION
SELECT c.Full_Name, r.Reservation_ID, r.Status
FROM Customer c
RIGHT JOIN Reservation r ON c.Customer_ID = r.Customer_ID;

-- NATURAL JOIN: Customer and Reservation (on Customer_ID)
SELECT Full_Name, Reservation_Date, Status
FROM Customer
NATURAL JOIN Reservation;

-- SELF JOIN: find customers who registered in the same month
SELECT A.Full_Name AS Customer1, B.Full_Name AS Customer2,
       A.Reg_Date
FROM Customer A
INNER JOIN Customer B
    ON MONTH(A.Reg_Date) = MONTH(B.Reg_Date)
    AND YEAR(A.Reg_Date)  = YEAR(B.Reg_Date)
    AND A.Customer_ID < B.Customer_ID;

-- 3-table JOIN: customer -> reservation -> order
SELECT c.Full_Name, r.Reservation_Date, o.Order_Status
FROM Customer c
INNER JOIN Reservation r ON c.Customer_ID = r.Customer_ID
INNER JOIN `Order` o     ON r.Reservation_ID = o.Reservation_ID;

-- 4-table JOIN: customer -> reservation -> order -> payment
SELECT c.Full_Name, r.Reservation_Date, o.Order_ID,
       p.Amount, p.Payment_Method, p.Payment_Status
FROM Customer c
INNER JOIN Reservation r ON c.Customer_ID   = r.Customer_ID
INNER JOIN `Order` o     ON r.Reservation_ID = o.Reservation_ID
INNER JOIN Payment p     ON o.Order_ID       = p.Order_ID;

-- ==============================================================
--  NESTED SUBQUERIES
-- ==============================================================

-- IN: customers who have made a reservation
SELECT Full_Name, Email
FROM Customer
WHERE Customer_ID IN (SELECT Customer_ID FROM Reservation);

-- NOT IN: customers who have never made a reservation
SELECT Full_Name, Email
FROM Customer
WHERE Customer_ID NOT IN (SELECT Customer_ID FROM Reservation);

-- ANY: menu items more expensive than any appetizer
SELECT Item_Name, Price
FROM Menu_Item
WHERE Price > ANY (
    SELECT Price FROM Menu_Item
    WHERE Category_ID = (SELECT Category_ID FROM Menu_Category WHERE Category_Name = 'Appetizers')
);

-- NOT ANY (same as <= ALL): items not more expensive than any drink
SELECT Item_Name, Price
FROM Menu_Item
WHERE Price <= ALL (
    SELECT Price FROM Menu_Item
    WHERE Category_ID = (SELECT Category_ID FROM Menu_Category WHERE Category_Name = 'Drinks')
);

-- ALL: orders where payment exceeds all cash payments
SELECT Order_ID, Amount
FROM Payment
WHERE Amount > ALL (
    SELECT Amount FROM Payment WHERE Payment_Method = 'Cash'
);

-- NOT ALL (at least one cash payment is >= this amount)
SELECT Order_ID, Amount
FROM Payment
WHERE Amount <= ANY (
    SELECT Amount FROM Payment WHERE Payment_Method = 'Cash'
);

-- Derived table: max daily revenue
SELECT MAX(Daily_Total) AS Max_Revenue
FROM (
    SELECT Payment_Date, SUM(Amount) AS Daily_Total
    FROM Payment
    GROUP BY Payment_Date
) AS Sales_Summary;

-- ==============================================================
-- CORRELATED SUBQUERIES
-- ==============================================================

-- EXISTS: staff managing at least one order
SELECT Full_Name, Role
FROM Staff s
WHERE EXISTS (
    SELECT 1 FROM Manages m WHERE m.Staff_ID = s.Staff_ID
);

-- NOT EXISTS: staff not managing any order
SELECT Full_Name, Role
FROM Staff s
WHERE NOT EXISTS (
    SELECT 1 FROM Manages m WHERE m.Staff_ID = s.Staff_ID
);

-- Correlated COUNT: total reservations per customer
SELECT Full_Name,
       (SELECT COUNT(*) FROM Reservation r
        WHERE r.Customer_ID = c.Customer_ID) AS Total_Reservations
FROM Customer c;

-- Correlated MAX: most expensive item per category
SELECT Item_Name, Price, Category_ID
FROM Menu_Item m1
WHERE Price = (
    SELECT MAX(Price) FROM Menu_Item m2
    WHERE m2.Category_ID = m1.Category_ID
);

-- ==============================================================
-- AGGREGATE QUERIES
-- ==============================================================

-- COUNT: total number of customers
SELECT COUNT(*) AS Total_Customers FROM Customer;

-- SUM: total revenue collected
SELECT SUM(Amount) AS Total_Revenue FROM Payment WHERE Payment_Status = 'Paid';

-- AVG: average menu item price
SELECT AVG(Price) AS Avg_Price FROM Menu_Item;

-- MIN / MAX: cheapest and most expensive item
SELECT MIN(Price) AS Cheapest, MAX(Price) AS Most_Expensive FROM Menu_Item;

-- GROUP BY: total revenue per payment method
SELECT Payment_Method, COUNT(*) AS Transactions, SUM(Amount) AS Revenue
FROM Payment
GROUP BY Payment_Method;

-- GROUP BY + HAVING: categories with more than 2 items
SELECT Category_ID, COUNT(*) AS Item_Count
FROM Menu_Item
GROUP BY Category_ID
HAVING COUNT(*) > 2;

-- GROUP BY + HAVING: customers with more than 1 reservation
SELECT c.Full_Name, COUNT(r.Reservation_ID) AS Res_Count
FROM Customer c
JOIN Reservation r ON c.Customer_ID = r.Customer_ID
GROUP BY c.Customer_ID, c.Full_Name
HAVING COUNT(r.Reservation_ID) > 1;

-- ==============================================================
-- SET OPERATIONS
-- ==============================================================

-- UNION: all people (customers and staff) by name
SELECT Full_Name, 'Customer' AS Type FROM Customer
UNION
SELECT Full_Name, 'Staff'    AS Type FROM Staff;

-- UNION ALL: includes duplicates (if any names match)
SELECT Full_Name FROM Customer
UNION ALL
SELECT Full_Name FROM Staff;

-- INTERSECT (simulated with INNER JOIN in MySQL):
-- customers who are also registered as staff (same name)
SELECT c.Full_Name
FROM Customer c
INNER JOIN Staff s ON c.Full_Name = s.Full_Name;

-- EXCEPT / MINUS (simulated with LEFT JOIN + IS NULL in MySQL):
-- customers who have NOT given any feedback
SELECT c.Full_Name
FROM Customer c
LEFT JOIN Feedback f ON c.Customer_ID = f.Customer_ID
WHERE f.Feedback_ID IS NULL;

-- ==============================================================
--  VIEWS
-- ==============================================================

-- 1. Customer Reservation Summary
CREATE VIEW Customer_Reservation_Summary AS
SELECT c.Customer_ID, c.Full_Name, c.Phone_Number,
       r.Reservation_ID, r.Reservation_Date,
       r.Reservation_Time, r.Status AS Reservation_Status
FROM Customer c
JOIN Reservation r ON c.Customer_ID = r.Customer_ID;
SELECT * FROM Customer_Reservation_Summary;

-- 2. Daily Revenue Report
CREATE VIEW Daily_Revenue_Report AS
SELECT Payment_Date,
       COUNT(Payment_ID) AS Total_Transactions,
       SUM(Amount)       AS Total_Revenue
FROM Payment
GROUP BY Payment_Date;
SELECT * FROM Daily_Revenue_Report;

-- 3. Staff Workload
CREATE VIEW Staff_Workload AS
SELECT s.Staff_ID, s.Full_Name, s.Role,
       COUNT(m.Order_ID) AS Orders_Managed
FROM Staff s
JOIN Manages m ON s.Staff_ID = m.Staff_ID
GROUP BY s.Staff_ID, s.Full_Name, s.Role;
SELECT * FROM Staff_Workload;

-- 4. Available Tables
CREATE VIEW Available_Tables AS
SELECT Table_ID, Table_Number, Seating_Capacity
FROM `Table`
WHERE Reservation_ID IS NULL;
SELECT * FROM Available_Tables;

-- 5. High Rated Feedback
CREATE VIEW High_Rated_Feedback AS
SELECT f.Feedback_ID, c.Full_Name, f.Rating, f.Feedback_Date
FROM Feedback f
JOIN Customer c ON f.Customer_ID = c.Customer_ID
WHERE f.Rating >= 4;
SELECT * FROM High_Rated_Feedback;

-- ==============================================================
-- CASCADING OPERATIONS 
-- ==============================================================

-- Before delete: show current reservations and orders for Customer 109
SELECT * FROM Reservation WHERE Customer_ID = 109;
SELECT * FROM `Order`    WHERE Reservation_ID = 509;
SELECT * FROM Payment    WHERE Order_ID = 705;

-- ON DELETE CASCADE: deleting customer removes reservations and feedback
-- (Orders referencing reservation become NULL via ON DELETE SET NULL)
DELETE FROM Customer WHERE Customer_ID = 109;

-- After delete: verify cascade
SELECT * FROM Reservation WHERE Customer_ID = 109;   
SELECT * FROM Feedback    WHERE Customer_ID = 109;  

-- ON DELETE SET NULL: deleting reservation sets Table.Reservation_ID to NULL
SELECT * FROM `Table` WHERE Reservation_ID = 508;
DELETE FROM Reservation WHERE Reservation_ID = 508;
SELECT * FROM `Table` WHERE Table_ID = 608;         

-- ==============================================================
--  STORED PROCEDURES
-- ==============================================================

-- FIX 2: Added missing DELIMITER // declaration before stored procedures.
-- Without this, MySQL treats // as part of the procedure body and fails to
-- parse the END // terminator, causing a syntax error for all 5 procedures.
DELIMITER //

-- 1. Add new customer
CREATE PROCEDURE Add_Customer(
    IN p_Customer_ID  INT,
    IN p_Full_Name    VARCHAR(100),
    IN p_Phone        VARCHAR(20),
    IN p_Email        VARCHAR(100),
    IN p_Reg_Date     DATE
)
BEGIN
    INSERT INTO Customer (Customer_ID, Full_Name, Phone_Number, Email, Reg_Date)
    VALUES (p_Customer_ID, p_Full_Name, p_Phone, p_Email, p_Reg_Date);
END //

-- 2. Get customer reservation history
CREATE PROCEDURE Get_Customer_History(IN p_Customer_ID INT)
BEGIN
    SELECT * FROM Customer_Reservation_Summary
    WHERE Customer_ID = p_Customer_ID;
END //

-- 3. Update order status
CREATE PROCEDURE Update_Order_Status(
    IN p_Order_ID    INT,
    IN p_New_Status  VARCHAR(50)
)
BEGIN
    UPDATE `Order` SET Order_Status = p_New_Status
    WHERE Order_ID = p_Order_ID;
END //

-- 4. Get payments by method
CREATE PROCEDURE Get_Payments_By_Method(IN p_Method VARCHAR(50))
BEGIN
    SELECT Order_ID, Amount, Payment_Date, Payment_Status
    FROM Payment
    WHERE Payment_Method = p_Method;
END //

-- 5. Assign table to reservation
CREATE PROCEDURE Assign_Table_To_Reservation(
    IN p_Table_ID       INT,
    IN p_Reservation_ID INT
)
BEGIN
    UPDATE `Table`
    SET Reservation_ID = p_Reservation_ID,
        Status = 'Reserved'
    WHERE Table_ID = p_Table_ID;
END //

DELIMITER ;

-- ==============================================================
-- PROCEDURE CALLS
-- ==============================================================

CALL Add_Customer(111, 'Hassan Siddiqui', '0321-9876543', 'hassan.s@example.com', '2025-05-01');
CALL Get_Customer_History(101);
CALL Update_Order_Status(710, 'Served');
CALL Get_Payments_By_Method('Cash');
CALL Assign_Table_To_Reservation(603, 503);