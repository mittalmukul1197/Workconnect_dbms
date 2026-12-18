DROP DATABASE IF EXISTS WorkConnect;
CREATE DATABASE WorkConnect;
USE WorkConnect;

CREATE TABLE Customer (
    Customer_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Phone VARCHAR(15) NOT NULL UNIQUE,
    Address VARCHAR(255),
    Registration_Date DATE NOT NULL,
    Status ENUM('Active', 'Suspended') NOT NULL DEFAULT 'Active'
);

CREATE TABLE Worker (
    Worker_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Phone VARCHAR(15) NOT NULL UNIQUE,
    Address VARCHAR(255),
    Experience_Years INT NOT NULL DEFAULT 0,
    Joining_Date DATE NOT NULL,
    Status ENUM('Active', 'Inactive', 'Suspended') NOT NULL DEFAULT 'Active',
    CHECK (Experience_Years >= 0)
);

CREATE TABLE Skill (
    Skill_ID INT AUTO_INCREMENT PRIMARY KEY,
    Skill_Name VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(300),
    Skill_Level_Type VARCHAR(50)
);

CREATE TABLE Service (
    Service_ID INT AUTO_INCREMENT PRIMARY KEY,
    Service_Name VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(300),
    Base_Price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Duration INT,
    Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
    CHECK (Base_Price >= 0),
    CHECK (Duration IS NULL OR Duration > 0)
);

CREATE TABLE Location (
    Location_ID INT AUTO_INCREMENT PRIMARY KEY,
    Address_Line VARCHAR(255) NOT NULL,
    Area VARCHAR(100),
    City VARCHAR(100) NOT NULL,
    State VARCHAR(100) NOT NULL,
    Postal_Code VARCHAR(12) NOT NULL
) ;

CREATE TABLE Worker_Skill (
    Worker_ID INT NOT NULL,
    Skill_ID INT NOT NULL,
    Skill_Level VARCHAR(30),
    Years_Experience INT NOT NULL DEFAULT 0,
    PRIMARY KEY (Worker_ID, Skill_ID),
    FOREIGN KEY (Worker_ID) REFERENCES Worker(Worker_ID) ,
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID) ,
    CHECK (Years_Experience >= 0)
);

CREATE TABLE Service_Skill (
    Service_ID INT NOT NULL,
    Skill_ID INT NOT NULL,
    Required_Level VARCHAR(30) NOT NULL,
    PRIMARY KEY (Service_ID, Skill_ID),
    FOREIGN KEY (Service_ID) REFERENCES Service(Service_ID) ,
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID) 
);

CREATE TABLE Service_Request (
    Request_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Service_ID INT NOT NULL,
    Request_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Preferred_Date DATE,
    Preferred_Time TIME,
    Location_ID INT NOT NULL,
    Description VARCHAR(300),
    Status ENUM('Open', 'Assigned', 'In_Progress', 'Completed', 'Cancelled')  NOT NULL DEFAULT 'Open',
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ,
    FOREIGN KEY (Service_ID) REFERENCES Service(Service_ID) ,
    FOREIGN KEY (Location_ID) REFERENCES Location(Location_ID) 
);

CREATE TABLE Application (
    Application_ID INT AUTO_INCREMENT PRIMARY KEY,
    Request_ID INT NOT NULL,
    Worker_ID INT NOT NULL,
    Applied_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Proposed_Price DECIMAL(10,2) NOT NULL,
    Message VARCHAR(300),
    Status ENUM('Pending', 'Accepted', 'Rejected', 'Withdrawn') NOT NULL DEFAULT 'Pending',
    UNIQUE (Request_ID, Worker_ID),
    FOREIGN KEY (Request_ID) REFERENCES Service_Request(Request_ID),
    FOREIGN KEY (Worker_ID) REFERENCES Worker(Worker_ID),
    CHECK (Proposed_Price >= 0)
) ;

CREATE TABLE Assignment (
    Assignment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Request_ID INT NOT NULL UNIQUE,
    Worker_ID INT NOT NULL,
    Assigned_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Start_Time DATETIME,
    Completion_Time DATETIME,
    Final_Amount DECIMAL(10,2),
    Status ENUM('Assigned', 'In_Progress', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Assigned',
    FOREIGN KEY (Request_ID)REFERENCES Service_Request(Request_ID) ,
    FOREIGN KEY (Worker_ID) REFERENCES Worker(Worker_ID) ,
    CHECK (Final_Amount IS NULL OR Final_Amount >= 0),
    CHECK (Completion_Time IS NULL OR Start_Time IS NULL OR Completion_Time >= Start_Time)
);

CREATE TABLE Payment (
    Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Assignment_ID INT NOT NULL,
    Payment_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Method ENUM('Cash', 'UPI', 'Card', 'Bank_Transfer', 'Other') NOT NULL,
    Payment_Status ENUM('Pending', 'Paid', 'Failed', 'Refunded') NOT NULL DEFAULT 'Pending',
    Reference_No VARCHAR(100) UNIQUE,
    FOREIGN KEY (Assignment_ID) REFERENCES Assignment(Assignment_ID) ,
    CHECK (Amount > 0)
);

CREATE TABLE Review (
    Review_ID INT AUTO_INCREMENT PRIMARY KEY,
    Assignment_ID INT NOT NULL UNIQUE,
    Customer_ID INT NOT NULL,
    Worker_ID INT NOT NULL,
    Rating TINYINT NOT NULL,
    Review_Text VARCHAR(300),
    Review_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Assignment_ID) REFERENCES Assignment(Assignment_ID), 
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID) ,
    FOREIGN KEY (Worker_ID) REFERENCES Worker(Worker_ID), 
    CHECK (Rating BETWEEN 1 AND 5)
);

CREATE TABLE Availability (
    Availability_ID INT AUTO_INCREMENT PRIMARY KEY,
    Worker_ID INT NOT NULL,
    Available_Date DATE NOT NULL,
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    Availability_Status ENUM('Available', 'Unavailable', 'Booked') NOT NULL DEFAULT 'Available',
    FOREIGN KEY (Worker_ID)  REFERENCES Worker(Worker_ID),
    CHECK (End_Time > Start_Time)
   
) ;

CREATE TABLE Complaint (
    Complaint_ID INT AUTO_INCREMENT PRIMARY KEY,
    Assignment_ID INT NOT NULL,
    Customer_ID INT NOT NULL,
    Complaint_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Complaint_Type VARCHAR(80) NOT NULL,
    Description VARCHAR(300) NOT NULL,
    Status ENUM('Open', 'Under_Review', 'Resolved', 'Rejected') NOT NULL DEFAULT 'Open',
    Resolution_Text VARCHAR(300),
    Resolved_Date DATETIME,
    FOREIGN KEY (Assignment_ID) REFERENCES Assignment(Assignment_ID),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    CHECK (Resolved_Date IS NULL OR Resolved_Date >= Complaint_Date)
);

-- derived average rating
CREATE VIEW Worker_Average_Rating AS
SELECT w.Worker_ID, w.Name,
       ROUND(AVG(r.Rating), 2) AS Average_Rating,
       COUNT(r.Review_ID) AS Review_Count
FROM Worker AS w
LEFT JOIN Review AS r ON r.Worker_ID = w.Worker_ID
GROUP BY w.Worker_ID, w.Name;

SHOW TABLES;

-- The SQL statements below create all 17 normalized tables in MySQL. Primary keys identify records, while foreign keys connect related tables and help maintain referential integrity.
DROP DATABASE IF EXISTS workconnect;
CREATE DATABASE workconnect;
USE workconnect;

-- 1. Customer
CREATE TABLE Customer (
    Customer_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Phone VARCHAR(15) NOT NULL UNIQUE,
    Address VARCHAR(255),
    Registration_Date DATE NOT NULL,
    Status ENUM('Active', 'Suspended') NOT NULL DEFAULT 'Active'
);

-- 2. Worker
CREATE TABLE Worker (
    Worker_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Phone VARCHAR(15) NOT NULL UNIQUE,
    Address VARCHAR(255),
    Experience_Years INT NOT NULL DEFAULT 0,
    Joining_Date DATE NOT NULL,
    Status ENUM('Active', 'Inactive', 'Suspended') NOT NULL DEFAULT 'Active',
    CHECK (Experience_Years >= 0)
);

-- 3. Skill
CREATE TABLE Skill (
    Skill_ID INT AUTO_INCREMENT PRIMARY KEY,
    Skill_Name VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(300),
    Skill_Level_Type VARCHAR(50)
);

-- 4. Service
CREATE TABLE Service (
    Service_ID INT AUTO_INCREMENT PRIMARY KEY,
    Service_Name VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(300),
    Base_Price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Duration INT,
    Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
    CHECK (Base_Price >= 0),
    CHECK (Duration IS NULL OR Duration > 0)
);

-- 5. Postal_Region (NEW Table from Postal_Code -> City, State)
CREATE TABLE Postal_Region (
    Postal_Code VARCHAR(12) PRIMARY KEY,
    City VARCHAR(100) NOT NULL,
    State VARCHAR(100) NOT NULL
);

-- 6. Location (Depends on Postal_Region)
CREATE TABLE Location (
    Location_ID INT AUTO_INCREMENT PRIMARY KEY,
    Address_Line VARCHAR(255) NOT NULL,
    Area VARCHAR(100),
    Postal_Code VARCHAR(12) NOT NULL,
    FOREIGN KEY (Postal_Code) REFERENCES Postal_Region(Postal_Code)
);

-- 7. Worker_Skill
CREATE TABLE Worker_Skill (
    Worker_ID INT NOT NULL,
    Skill_ID INT NOT NULL,
    Skill_Level VARCHAR(30),
    Years_Experience INT NOT NULL DEFAULT 0,
    PRIMARY KEY (Worker_ID, Skill_ID),
    FOREIGN KEY (Worker_ID) REFERENCES Worker(Worker_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID),
    CHECK (Years_Experience >= 0)
);

-- 8. Service_Skill
CREATE TABLE Service_Skill (
    Service_ID INT NOT NULL,
    Skill_ID INT NOT NULL,
    Required_Level VARCHAR(30) NOT NULL,
    PRIMARY KEY (Service_ID, Skill_ID),
    FOREIGN KEY (Service_ID) REFERENCES Service(Service_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID)
);

-- 9. Service_Request
CREATE TABLE Service_Request (
    Request_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Service_ID INT NOT NULL,
    Request_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Preferred_Date DATE,
    Preferred_Time TIME,
    Location_ID INT NOT NULL,
    Description VARCHAR(300),
    Status ENUM('Open', 'Assigned', 'In_Progress', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Open',
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    FOREIGN KEY (Service_ID) REFERENCES Service(Service_ID),
    FOREIGN KEY (Location_ID) REFERENCES Location(Location_ID)
);

-- 10. Application
CREATE TABLE Application (
    Application_ID INT AUTO_INCREMENT PRIMARY KEY,
    Request_ID INT NOT NULL,
    Worker_ID INT NOT NULL,
    Applied_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Proposed_Price DECIMAL(10,2) NOT NULL,
    Message VARCHAR(300),
    Status ENUM('Pending', 'Accepted', 'Rejected', 'Withdrawn') NOT NULL DEFAULT 'Pending',
    UNIQUE (Request_ID, Worker_ID),
    FOREIGN KEY (Request_ID) REFERENCES Service_Request(Request_ID),
    FOREIGN KEY (Worker_ID) REFERENCES Worker(Worker_ID),
    CHECK (Proposed_Price >= 0)
);

-- 11. Assignment
CREATE TABLE Assignment (
    Assignment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Request_ID INT NOT NULL UNIQUE,
    Worker_ID INT NOT NULL,
    Assigned_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status ENUM('Assigned', 'In_Progress', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Assigned',
    FOREIGN KEY (Request_ID) REFERENCES Service_Request(Request_ID),
    FOREIGN KEY (Worker_ID) REFERENCES Worker(Worker_ID)
);

-- 12. Assignment_Execution (NEW 1:1 Dependent Table for Execution Timestamps & Billing)
CREATE TABLE Assignment_Execution (
    Assignment_ID INT PRIMARY KEY,
    Start_Time DATETIME NOT NULL,
    Completion_Time DATETIME,
    Final_Amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (Assignment_ID) REFERENCES Assignment(Assignment_ID),
    CHECK (Final_Amount >= 0),
    CHECK (Completion_Time IS NULL OR Completion_Time >= Start_Time)
);

-- 13. Payment
CREATE TABLE Payment (
    Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Assignment_ID INT NOT NULL,
    Payment_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Method ENUM('Cash', 'UPI', 'Card', 'Bank_Transfer', 'Other') NOT NULL,
    Payment_Status ENUM('Pending', 'Paid', 'Failed', 'Refunded') NOT NULL DEFAULT 'Pending',
    Reference_No VARCHAR(100) UNIQUE,
    FOREIGN KEY (Assignment_ID) REFERENCES Assignment(Assignment_ID),
    CHECK (Amount > 0)
);

-- 14. Review (Transitive Customer_ID & Worker_ID Removed)
CREATE TABLE Review (
    Review_ID INT AUTO_INCREMENT PRIMARY KEY,
    Assignment_ID INT NOT NULL UNIQUE,
    Rating TINYINT NOT NULL,
    Review_Text VARCHAR(300),
    Review_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Assignment_ID) REFERENCES Assignment(Assignment_ID),
    CHECK (Rating BETWEEN 1 AND 5)
);

-- 15. Availability
CREATE TABLE Availability (
    Availability_ID INT AUTO_INCREMENT PRIMARY KEY,
    Worker_ID INT NOT NULL,
    Available_Date DATE NOT NULL,
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    Availability_Status ENUM('Available', 'Unavailable', 'Booked') NOT NULL DEFAULT 'Available',
    FOREIGN KEY (Worker_ID) REFERENCES Worker(Worker_ID),
    CHECK (End_Time > Start_Time)
);

-- 16. Complaint (Transitive Customer_ID Removed)
CREATE TABLE Complaint (
    Complaint_ID INT AUTO_INCREMENT PRIMARY KEY,
    Assignment_ID INT NOT NULL,
    Complaint_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Complaint_Type VARCHAR(80) NOT NULL,
    Description VARCHAR(300) NOT NULL,
    Status ENUM('Open', 'Under_Review', 'Resolved', 'Rejected') NOT NULL DEFAULT 'Open',
    FOREIGN KEY (Assignment_ID) REFERENCES Assignment(Assignment_ID)
);

-- 17. Complaint_Resolution (NEW 1:1 Dependent Table for Closed Complaints)
CREATE TABLE Complaint_Resolution (
    Complaint_ID INT PRIMARY KEY,
    Resolution_Text VARCHAR(300) NOT NULL,
    Resolved_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Complaint_ID) REFERENCES Complaint(Complaint_ID)
);

-- Derived View for Worker Average Rating
CREATE VIEW Worker_Average_Rating AS
SELECT w.Worker_ID, w.Name,
       ROUND(AVG(r.Rating), 2) AS Average_Rating,
       COUNT(r.Review_ID) AS Review_Count
FROM Worker AS w
LEFT JOIN Assignment AS a ON a.Worker_ID = w.Worker_ID
LEFT JOIN Review AS r ON r.Assignment_ID = a.Assignment_ID
GROUP BY w.Worker_ID, w.Name;

INSERT INTO Customer VALUES
(1, 'Aarav Sharma', 'aarav.sharma@email.com', '9876543210', '12 MG Road, Chandigarh', '2026-01-15', 'Active'),
(2, 'Priya Verma', 'priya.verma@email.com', '9876543211', '45 Sector 17, Panchkula', '2026-02-02', 'Active'),
(3, 'Rohan Gupta', 'rohan.gupta@email.com', '9876543212', '89 Phase 7, Mohali', '2026-02-18', 'Active');

INSERT INTO Worker VALUES
(101, 'Rajesh Kumar', 'rajesh.k@workconnect.in', '9811122233', 'Plot 8, Zirakpur', 6, '2025-11-10', 'Active'),
(102, 'Suresh Singh', 'suresh.s@workconnect.in', '9811122234', 'House 21, Kharar', 4, '2025-12-05', 'Active'),
(103, 'Anita Devi', 'anita.d@workconnect.in', '9811122235', 'Sector 22, Chandigarh', 8, '2025-10-20', 'Active');

INSERT INTO Skill VALUES
(1, 'Residential Wiring', 'Domestic electrical circuit installation and fault repair', 'Certification'),
(2, 'Pipe Fitting & Leak Repair', 'Water supply and drainage plumbing maintenance', 'Trade_Grade'),
(3, 'Split AC Servicing', 'AC gas refill, filter cleaning, and compressor diagnostics', 'Certification');

INSERT INTO Service VALUES
(10, 'Electrical Repair & Wiring', 'Complete home electrical troubleshooting and wiring', 500.00, 90, 'Active'),
(20, 'Plumbing Maintenance', 'Tap replacement, pipe leak fixing, and bathroom fitting', 400.00, 60, 'Active'),
(30, 'AC Service & Gas Refill', 'Deep cleaning and refrigerant top-up for split ACs', 1200.00, 120, 'Active');

INSERT INTO Postal_Region VALUES
('134116', 'Panchkula', 'Haryana'),
('140603', 'Mohali', 'Punjab'),
('160017', 'Chandigarh', 'Chandigarh');

INSERT INTO Location VALUES
(501, 'Flat 302, Green View Apartments', 'Sector 20', '134116'),
(502, 'House 114, Shivalik Vihar', 'Zirakpur', '140603'),
(503, 'SCO 54, Sector 17-C', 'Sector 17', '160017');

INSERT INTO Worker_Skill VALUES
(101, 1, 'Expert', 6),
(101, 3, 'Intermediate', 3),
(102, 2, 'Expert', 4),
(103, 3, 'Expert', 8);

INSERT INTO Service_Skill VALUES
(10, 1, 'Intermediate'),
(20, 2, 'Intermediate'),
(30, 3, 'Expert');

INSERT INTO Service_Request VALUES
(1001, 1, 10, '2026-03-01 09:30:00', '2026-03-02', '10:00:00', 503, 'Short circuit in living room switchboard', 'Completed'),
(1002, 2, 20, '2026-03-02 11:00:00', '2026-03-03', '14:00:00', 501, 'Kitchen sink pipe leaking continuously', 'Assigned'),
(1003, 3, 30, '2026-03-04 16:15:00', '2026-03-05', '11:30:00', 502, 'Split AC cooling low, needs servicing', 'Open');

INSERT INTO Application VALUES
(2001, 1001, 101, '2026-03-01 10:05:00', 550.00, 'Experienced electrician, can visit at 10 AM sharp.', 'Accepted'),
(2002, 1002, 102, '2026-03-02 11:45:00', 450.00, 'Will bring replacement PVC joints and sealant.', 'Accepted'),
(2003, 1003, 103, '2026-03-04 17:00:00', 1150.00, 'Certified HVAC technician with 8 years experience.', 'Pending'),
(2004, 1003, 101, '2026-03-04 17:20:00', 1200.00, 'Available tomorrow morning for AC checkup.', 'Pending');

INSERT INTO Assignment VALUES
(3001, 1001, 101, '2026-03-01 10:30:00', 'Completed'),
(3002, 1002, 102, '2026-03-02 12:15:00', 'Assigned');


INSERT INTO Assignment_Execution VALUES
(3001, '2026-03-02 10:05:00', '2026-03-02 11:20:00', 550.00);

INSERT INTO Payment VALUES
(4001, 3001, '2026-03-02 11:25:00', 550.00, 'UPI', 'Paid', 'UPI-20260302-88912');


INSERT INTO Review VALUES
(5001, 3001, 5, 'Quick diagnosis and clean wiring work. Highly recommended!', '2026-03-02 12:00:00');

INSERT INTO Availability VALUES
(6001, 101, '2026-03-05', '09:00:00', '17:00:00', 'Available'),
(6002, 102, '2026-03-05', '10:00:00', '18:00:00', 'Available'),
(6003, 103, '2026-03-05', '09:30:00', '16:30:00', 'Booked');

INSERT INTO Complaint VALUES
(7001, 3001, '2026-03-02 18:00:00', 'Minor Debris Left', 'Small wire clippings left near balcony corner.', 'Resolved'),
(7002, 3001, '2026-03-02 19:00:00', 'Invoice Copy Requested', 'Need digital receipt copy on email.', 'Open');


INSERT INTO Complaint_Resolution VALUES
(7001, 'Worker apologized and customer confirmed cleanup.', '2026-03-02 20:15:00');








-- Query 1: Verify All 17 Created Tables
SHOW TABLES;

-- Query 2: End-to-End Service Request, Postal_Region, Assignment_Execution, Payment & Review Summary
SELECT sr.Request_ID, c.Name AS Customer_Name, s.Service_Name,
       l.Area, pr.City, pr.State,
       w.Name AS Assigned_Worker, ae.Final_Amount, p.Payment_Method, p.Payment_Status, r.Rating
FROM Service_Request sr
JOIN Customer c ON sr.Customer_ID = c.Customer_ID
JOIN Service s ON sr.Service_ID = s.Service_ID
JOIN Location l ON sr.Location_ID = l.Location_ID
JOIN Postal_Region pr ON l.Postal_Code = pr.Postal_Code
JOIN Assignment a ON sr.Request_ID = a.Request_ID
JOIN Worker w ON a.Worker_ID = w.Worker_ID
LEFT JOIN Assignment_Execution ae ON a.Assignment_ID = ae.Assignment_ID
LEFT JOIN Payment p ON a.Assignment_ID = p.Assignment_ID
LEFT JOIN Review r ON a.Assignment_ID = r.Assignment_ID;

-- Query 3: Complaint & Resolution Tracking with Derived Customer Info (4-Table JOIN)
SELECT cmp.Complaint_ID, c.Name AS Customer_Name, cmp.Complaint_Type, cmp.Status,
       cr.Resolution_Text, cr.Resolved_Date
FROM Complaint cmp
JOIN Assignment a ON cmp.Assignment_ID = a.Assignment_ID
JOIN Service_Request sr ON a.Request_ID = sr.Request_ID
JOIN Customer c ON sr.Customer_ID = c.Customer_ID
LEFT JOIN Complaint_Resolution cr ON cmp.Complaint_ID = cr.Complaint_ID;

-- Query 4: Constraint Verification Tests (Expected to Fail)
INSERT INTO Review (Review_ID, Assignment_ID, Rating, Review_Text)
VALUES (5002, 3001, 6, 'Invalid rating test');

INSERT INTO Assignment_Execution (Assignment_ID, Start_Time, Completion_Time, Final_Amount)
VALUES (9999, '2026-03-05 10:00:00', '2026-03-05 11:00:00', 500.00);



-- CURSOR 1
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_worker_payment_summary_cursor$$
CREATE PROCEDURE sp_worker_payment_summary_cursor()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_name VARCHAR(100);
    DECLARE v_total DECIMAL(12,2);
    DECLARE cur CURSOR FOR
        SELECT w.Worker_ID, w.Name,
               COALESCE(SUM(
                   CASE
                       WHEN p.Payment_Status = 'Paid'
                       THEN p.Amount
                       ELSE 0
                   END
               ), 0)
        FROM Worker w
        LEFT JOIN Assignment a ON w.Worker_ID = a.Worker_ID
        LEFT JOIN Payment p ON a.Assignment_ID = p.Assignment_ID
        GROUP BY w.Worker_ID, w.Name;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DROP TABLE IF EXISTS tmp_worker_payment;
    CREATE  TABLE tmp_worker_payment (
        Worker_ID INT,
        Worker_Name VARCHAR(100),
        Total_Paid DECIMAL(12,2)
    );
    
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_id, v_name, v_total;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO tmp_worker_payment
        VALUES (v_id, v_name, v_total);
    END LOOP;
    CLOSE cur;
    SELECT * FROM tmp_worker_payment;
END$$
DELIMITER ;
CALL sp_worker_payment_summary_cursor();



-- cursor 2
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_open_complaint_review_cursor$$

CREATE PROCEDURE sp_open_complaint_review_cursor()
BEGIN

    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_assignment INT;
    DECLARE v_type VARCHAR(80);
    DECLARE v_date DATETIME;

    DECLARE cur CURSOR FOR
        SELECT Complaint_ID, Assignment_ID, Complaint_Type, Complaint_Date
        FROM Complaint
        WHERE Status IN ('Open', 'Under_Review');

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DROP TABLE IF EXISTS tmp_complaints;

    CREATE TABLE tmp_complaints (
        Complaint_ID INT,
        Assignment_ID INT,
        Complaint_Type VARCHAR(80),
        Complaint_Date DATETIME,
        Days_Open INT
    );

    OPEN cur;

    read_loop: LOOP

        FETCH cur INTO v_id, v_assignment, v_type, v_date;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO tmp_complaints
        VALUES (
            v_id,
            v_assignment,
            v_type,
            v_date,
            DATEDIFF(CURRENT_DATE(), DATE(v_date))
        );

    END LOOP;

    CLOSE cur;

    SELECT * FROM tmp_complaints;
END$$
DELIMITER ;

UPDATE Complaint
SET Status = 'Open'
WHERE Complaint_ID = 7002;

CALL sp_open_complaint_review_cursor();



-- procedure 1
-- UPDATE Service_Request
-- SET Status = 'Open'
-- WHERE Request_ID = 1003;

-- UPDATE Application
-- SET Status = 'Pending'
-- WHERE Request_ID = 1003;
 
 DELIMITER $$
DROP PROCEDURE IF EXISTS sp_accept_worker_application;

CREATE PROCEDURE sp_accept_worker_application(
    IN p_application_id INT,
    OUT p_assignment_id INT
)
BEGIN

    DECLARE v_request_id INT;
    DECLARE v_worker_id INT;
    DECLARE v_request_status VARCHAR(20);
    DECLARE v_application_status VARCHAR(20);

    SET p_assignment_id = NULL;

    SELECT Request_ID, Worker_ID, Status
    INTO v_request_id, v_worker_id, v_application_status
    FROM Application
    WHERE Application_ID = p_application_id;

    SELECT Status INTO v_request_status
    FROM Service_Request
    WHERE Request_ID = v_request_id;

    IF v_request_status = 'Open' AND v_application_status = 'Pending' THEN

        INSERT INTO Assignment (Request_ID, Worker_ID, Status)
        VALUES (v_request_id, v_worker_id, 'Assigned');

        SET p_assignment_id = LAST_INSERT_ID();

        UPDATE Application
        SET Status = 'Accepted'
        WHERE Application_ID = p_application_id;

        UPDATE Application
        SET Status = 'Rejected'
        WHERE Request_ID = v_request_id
        AND Application_ID <> p_application_id
        AND Status = 'Pending';

        UPDATE Service_Request
        SET Status = 'Assigned'
        WHERE Request_ID = v_request_id;

    END IF;

END$$

DELIMITER ;

CALL sp_accept_worker_application(2003, @assignment_id);

SELECT @assignment_id;

SELECT * FROM Assignment
WHERE Request_ID = 1003;

SELECT Application_ID, Status
FROM Application
WHERE Request_ID = 1003;

SELECT Request_ID, Status
FROM Service_Request
WHERE Request_ID = 1003;




-- procedure 2
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_resolve_complaint$$

CREATE PROCEDURE sp_resolve_complaint(
    IN p_complaint_id INT,
    IN p_resolution_text VARCHAR(300)
)
BEGIN

    DECLARE v_status VARCHAR(20);

    SELECT Status INTO v_status
    FROM Complaint
    WHERE Complaint_ID = p_complaint_id;

    IF v_status IN ('Open', 'Under_Review')
       AND p_resolution_text IS NOT NULL
       AND TRIM(p_resolution_text) <> '' THEN

        INSERT INTO Complaint_Resolution
        VALUES (
            p_complaint_id,
            p_resolution_text,
            CURRENT_TIMESTAMP
        );

        UPDATE Complaint
        SET Status = 'Resolved'
        WHERE Complaint_ID = p_complaint_id;

    END IF;

END$$

DELIMITER ;
CALL sp_resolve_complaint(
    7002,
    'Digital invoice sent to customer email.'
);

SELECT * FROM Complaint
WHERE Complaint_ID = 7002;

SELECT * FROM Complaint_Resolution
WHERE Complaint_ID = 7002;
 
 
 -- function 1
 DELIMITER $$

DROP FUNCTION IF EXISTS fn_worker_average_rating$$

CREATE FUNCTION fn_worker_average_rating(p_worker_id INT)
RETURNS DECIMAL(4,2)
READS SQL DATA
BEGIN

    DECLARE v_average DECIMAL(4,2);

    SELECT COALESCE(ROUND(AVG(r.Rating), 2), 0)
    INTO v_average
    FROM Assignment a
    LEFT JOIN Review r
    ON a.Assignment_ID = r.Assignment_ID
    WHERE a.Worker_ID = p_worker_id;

    RETURN v_average;

END$$

DELIMITER ;

 SELECT fn_worker_average_rating(101);





-- function 2
DELIMITER $$

DROP FUNCTION IF EXISTS fn_assignment_balance$$

CREATE FUNCTION fn_assignment_balance(p_assignment_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN

    DECLARE v_amount DECIMAL(12,2) DEFAULT 0;
    DECLARE v_paid DECIMAL(12,2) DEFAULT 0;

    SELECT COALESCE(Final_Amount, 0)
    INTO v_amount
    FROM Assignment_Execution
    WHERE Assignment_ID = p_assignment_id;

    SELECT COALESCE(SUM(Amount), 0)
    INTO v_paid
    FROM Payment
    WHERE Assignment_ID = p_assignment_id
    AND Payment_Status = 'Paid';

    RETURN GREATEST(v_amount - v_paid, 0);

END$$

DELIMITER ;
SELECT fn_assignment_balance(3001);








--  trigger 1
DELIMITER $$

DROP TRIGGER IF EXISTS trg_validate_payment_before_insert;

CREATE TRIGGER trg_validate_payment_before_insert
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN

    DECLARE v_status VARCHAR(20);

    SELECT Status INTO v_status
    FROM Assignment
    WHERE Assignment_ID = NEW.Assignment_ID;

    IF NEW.Amount <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment amount must be greater than zero';

    END IF;

    IF v_status <> 'Completed' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Assignment must be completed before payment';

    END IF;

END$$

DELIMITER ;

INSERT INTO Payment
(Assignment_ID, Amount, Payment_Method, Payment_Status, Reference_No)
VALUES
(3001, 100, 'UPI', 'Paid', 'TEST-UPI-001');

INSERT INTO Payment
(Assignment_ID, Amount, Payment_Method, Payment_Status, Reference_No)
VALUES
(3002, 100, 'UPI', 'Paid', 'TEST-UPI-002');


-- trigger 2
DELIMITER $$

DROP TRIGGER IF EXISTS trg_validate_assignment_completion;

CREATE TRIGGER trg_validate_assignment_completion
BEFORE UPDATE ON Assignment
FOR EACH ROW
BEGIN

    DECLARE v_count INT;

    IF NEW.Status = 'Completed' THEN

        SELECT COUNT(*)
        INTO v_count
        FROM Assignment_Execution
        WHERE Assignment_ID = OLD.Assignment_ID
        AND Completion_Time IS NOT NULL;

        IF v_count = 0 THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Completion time is required';

        END IF;

    END IF;

END$$

DELIMITER ;

UPDATE Assignment
SET Status = 'Completed'
WHERE Assignment_ID = 3002;

INSERT INTO Assignment_Execution
(Assignment_ID, Start_Time, Completion_Time, Final_Amount)
VALUES
(3002, '2026-03-03 10:00:00',
 '2026-03-03 11:30:00', 450.00);
 
 UPDATE Assignment
SET Status = 'Completed'
WHERE Assignment_ID = 3002;