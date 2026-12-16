-- ============================================================
-- HOUSE PARTY & EVENT MANAGEMENT SYSTEM (HPEMS)
-- Combined SQL Script: Phase 2, Phase 3 and Phase 4
-- Reference layout follows the supplied Formula_Racing_DB.sql file.
-- Run the complete file in MySQL on a fresh/reset HPEMS database.
-- IMPORTANT: The setup below drops and recreates HPEMS tables.
-- Back up any existing HPEMS data before running this script.
-- ============================================================

CREATE DATABASE IF NOT EXISTS HPEMS;
USE HPEMS;

 SET FOREIGN_KEY_CHECKS = 0;
 DROP TABLE IF EXISTS Audit_Log, Feedback, Menu_Item, Food_Item, Food_Menu,
      Party_Vendor, Vendor, Party_Organizer, Organizer, Task, Expense,
      Invitation, Guest, Party, Theme, Venue, Host;
 SET FOREIGN_KEY_CHECKS = 1;

 CREATE TABLE Host (
      Host_ID INT AUTO_INCREMENT PRIMARY KEY,
      Name    VARCHAR(100) NOT NULL,
      Email   VARCHAR(254) NOT NULL UNIQUE,
      Phone   VARCHAR(20)    NOT NULL
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

 CREATE TABLE Venue (
      Venue_ID     INT AUTO_INCREMENT PRIMARY KEY,
      Address      VARCHAR(255) NOT NULL,
      Capacity     INT UNSIGNED NOT NULL CHECK (Capacity > 0),
      Venue_Type VARCHAR(50)    NOT NULL
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

 CREATE TABLE Theme (
      Theme_ID     INT AUTO_INCREMENT PRIMARY KEY,
      Theme_Name VARCHAR(100) NOT NULL UNIQUE,
      Description VARCHAR(500)
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

 CREATE TABLE Party (
      Party_ID          INT AUTO_INCREMENT PRIMARY KEY,
      Party_Name        VARCHAR(150) NOT NULL,
      Party_Date        DATE NOT NULL,

    Start_Time         TIME NOT NULL,
    Status             VARCHAR(20) NOT NULL
                       CHECK (Status IN ('Planned', 'Confirmed', 'Completed',
'Cancelled')),
    Host_ID            INT NOT NULL,
    Venue_ID           INT NOT NULL,
    Theme_ID           INT NOT NULL,
    Estimated_Budget DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Estimated_Budget
>= 0),
    FOREIGN KEY (Host_ID)     REFERENCES Host(Host_ID),
    FOREIGN KEY (Venue_ID) REFERENCES Venue(Venue_ID),
    FOREIGN KEY (Theme_ID) REFERENCES Theme(Theme_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Guest (
    Guest_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name     VARCHAR(100) NOT NULL,
    Contact    VARCHAR(20),
    Email    VARCHAR(254)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Invitation (
    Invitation_ID     INT AUTO_INCREMENT PRIMARY KEY,
    Party_ID            INT NOT NULL,
    Guest_ID            INT NOT NULL,
    RSVP_Status         VARCHAR(10) NOT NULL DEFAULT 'Pending'
                        CHECK (RSVP_Status IN ('Accepted', 'Declined',
'Pending')),
    Sent_Date         DATE NOT NULL,
    Attendance_Status VARCHAR(12) NOT NULL DEFAULT 'NotRecorded'
                        CHECK (Attendance_Status IN ('Present', 'Absent',
'NotRecorded')),
    UNIQUE (Party_ID, Guest_ID),
    FOREIGN KEY (Party_ID) REFERENCES Party(Party_ID),
    FOREIGN KEY (Guest_ID) REFERENCES Guest(Guest_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Organizer (
    Organizer_ID INT AUTO_INCREMENT PRIMARY KEY,
    Name          VARCHAR(100) NOT NULL,
    Contact       VARCHAR(20)    NOT NULL,
    Role          VARCHAR(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Party_Organizer (
    Party_ID            INT NOT NULL,

      Organizer_ID       INT NOT NULL,
      Assigned_Role      VARCHAR(100) NOT NULL,
      Assignment_Status VARCHAR(12) NOT NULL DEFAULT 'Assigned'
                          CHECK (Assignment_Status IN ('Assigned', 'InProgress',
'Completed')),
      PRIMARY KEY (Party_ID, Organizer_ID),
      FOREIGN KEY (Party_ID)       REFERENCES Party(Party_ID),
      FOREIGN KEY (Organizer_ID) REFERENCES Organizer(Organizer_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Vendor (
    Vendor_ID    INT AUTO_INCREMENT PRIMARY KEY,
      Vendor_Name    VARCHAR(100) NOT NULL,
      Service_Type VARCHAR(50)     NOT NULL,
      Contact        VARCHAR(20)   NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Party_Vendor (
    Party_ID        INT NOT NULL,
      Vendor_ID        INT NOT NULL,
      Service_Details VARCHAR(255) NOT NULL,
      Agreed_Cost      DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Agreed_Cost >=
0),
      PRIMARY KEY (Party_ID, Vendor_ID),
      FOREIGN KEY (Party_ID) REFERENCES Party(Party_ID),
      FOREIGN KEY (Vendor_ID) REFERENCES Vendor(Vendor_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Food_Menu (
      Menu_ID     INT AUTO_INCREMENT PRIMARY KEY,
      Party_ID INT NOT NULL,
      Menu_Name VARCHAR(100) NOT NULL,
      Food_Type VARCHAR(30)     NOT NULL,
      FOREIGN KEY (Party_ID) REFERENCES Party(Party_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Food_Item (
      Food_ID   INT AUTO_INCREMENT PRIMARY KEY,
      Food_Name VARCHAR(100) NOT NULL,
      Price       DECIMAL(8,2) NOT NULL CHECK (Price >= 0),
      Category    VARCHAR(30)   NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Menu_Item (
    Menu_ID    INT NOT NULL,
      Food_ID     INT NOT NULL,

    Quantity     INT NOT NULL DEFAULT 1 CHECK (Quantity > 0),
    Item_Notes VARCHAR(255),
    PRIMARY KEY (Menu_ID, Food_ID),
    FOREIGN KEY (Menu_ID) REFERENCES Food_Menu(Menu_ID),
    FOREIGN KEY (Food_ID) REFERENCES Food_Item(Food_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Expense (
    Expense_ID     INT AUTO_INCREMENT PRIMARY KEY,
    Party_ID       INT NOT NULL,
    Amount       DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    Expense_Date DATE NOT NULL,
    Description    VARCHAR(255),
    FOREIGN KEY (Party_ID) REFERENCES Party(Party_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Task (
    Task_ID    INT AUTO_INCREMENT PRIMARY KEY,
    Party_ID   INT NOT NULL,
    Task_Name VARCHAR(150) NOT NULL,
    Deadline   DATE NOT NULL,
    Status     VARCHAR(12) NOT NULL DEFAULT 'Pending'
                 CHECK (Status IN ('Pending', 'InProgress', 'Completed',
'Overdue')),
    FOREIGN KEY (Party_ID) REFERENCES Party(Party_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Feedback (
    Feedback_ID    INT AUTO_INCREMENT PRIMARY KEY,
    Party_ID       INT NOT NULL,
    Guest_ID       INT NOT NULL,
    Rating         TINYINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comments       VARCHAR(500),
    Submitted_At DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (Party_ID, Guest_ID),
    FOREIGN KEY (Party_ID) REFERENCES Party(Party_ID),
    FOREIGN KEY (Guest_ID) REFERENCES Guest(Guest_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Audit_Log (
    Log_ID            INT AUTO_INCREMENT PRIMARY KEY,
    Source_Program VARCHAR(100) NOT NULL,
    Table_Name        VARCHAR(50)   NOT NULL,

    Record_ID        INT         NOT NULL,
    Message          VARCHAR(255) NOT NULL,
    Logged_At        TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO Host (Host_ID, Name, Email, Phone) VALUES
(1, 'Yuvraj Dixit', 'yuvraj.dixit@gmail.com', '+91-9811122233'),
(2, 'Riya Khanna', 'riya.khanna@outlook.com', '+91-9822233344');

INSERT INTO Venue (Venue_ID, Address, Capacity, Venue_Type) VALUES
(1, 'Villa 18, Sector 9, Chandigarh', 45, 'Private Lawn & Patio'),
(2, 'Penthouse 702, Golf Link, Mohali', 30, 'Rooftop Terrace');

INSERT INTO Theme (Theme_ID, Theme_Name, Description) VALUES
(1, 'Retro Bollywood Night', '90s music, neon signage, and vintage photo booth'),
(2, 'Acoustic Sunset Dinner', 'Warm fairy lights, unplugged acoustic set, and sit-down dinner');

INSERT INTO Party (Party_ID, Party_Name, Party_Date, Start_Time, Status,
Host_ID, Venue_ID, Theme_ID, Estimated_Budget) VALUES
(1, 'New Year House Bash', '2026-12-31', '20:00:00', 'Completed', 1, 1, 1,
45000.00),
(2, 'Winter Rooftop Mixer', '2026-12-18', '19:30:00', 'Confirmed', 2, 2, 2,
30000.00);

INSERT INTO Guest (Guest_ID, Name, Contact, Email) VALUES
(1, 'Arjun Verma', '+91-9876500011', 'arjun.verma@gmail.com'),
(2, 'Sneha Kapoor', '+91-9876500022', 'sneha.kapoor@gmail.com'),
(3, 'Manav Arora', '+91-9876500033', 'manav.arora@yahoo.com'),
(4, 'Tanya Sethi', '+91-9876500044', 'tanya.sethi@gmail.com');

INSERT INTO Invitation (Invitation_ID, Party_ID, Guest_ID, RSVP_Status,
Sent_Date, Attendance_Status) VALUES
(1, 1, 1, 'Accepted', '2026-12-15', 'Present'),
(2, 1, 2, 'Accepted', '2026-12-15', 'Present'),
(3, 1, 3, 'Declined', '2026-12-16', 'Absent'),
(4, 2, 2, 'Accepted', '2026-12-05', 'NotRecorded'),
(5, 2, 4, 'Pending',   '2026-12-06', 'NotRecorded');

INSERT INTO Organizer (Organizer_ID, Name, Contact, Role) VALUES
(1, 'Karan Gill', '+91-9814099001', 'Floor & Guest Coordinator'),
(2, 'Meera Joshi', '+91-9814099002', 'Decor & Logistics Lead');

INSERT INTO Party_Organizer (Party_ID, Organizer_ID, Assigned_Role,
Assignment_Status) VALUES

 (1, 1, 'Entry & Attendance Desk', 'Completed'),
 (1, 2, 'Stage & Lighting Setup', 'Completed'),
 (2, 2, 'Rooftop Decor Coordination', 'Assigned');

 INSERT INTO Vendor (Vendor_ID, Vendor_Name, Service_Type, Contact) VALUES
 (1, 'SpiceRoute Caterers', 'Catering', '+91-9815511001'),
 (2, 'BeatBox Sound & Lights', 'DJ & Audio', '+91-9815511002'),
 (3, 'BloomCraft Decor', 'Floral & Theme Decor', '+91-9815511003');

 INSERT INTO Party_Vendor (Party_ID, Vendor_ID, Service_Details, Agreed_Cost)
 VALUES
 (1, 1, 'Buffet dinner and mocktail counter for 40 guests', 22000.00),
 (1, 2, 'Console, speakers, and retro LED setup', 12000.00),
 (2, 1, 'Finger food platters and live pasta station', 15000.00),
 (2, 3, 'Fairy light canopy and table centerpieces', 8000.00);

 INSERT INTO Expense (Expense_ID, Party_ID, Amount, Expense_Date, Description)
 VALUES
 (1, 1, 18500.00, '2026-12-20', 'Venue rental balance'),
 (2, 1, 12000.00, '2026-12-22', 'Sound system hire'),
 (3, 1, 10000.00, '2026-12-23', 'Decor and lighting materials'),
 (4, 2, 15000.00, '2026-12-08', 'Rooftop permit and security deposit');

 INSERT INTO Task (Task_ID, Party_ID, Task_Name, Deadline, Status) VALUES
 (1, 2, 'Confirm rooftop access permit', '2026-12-10', 'Pending'),
 (2, 1, 'Send thank-you messages to guests', '2026-12-05', 'Completed'),
 (3, 2, 'Finalize fairy-light layout', '2026-12-20', 'Pending');


-- ============================================================
-- PHASE 3: BASIC VERIFICATION AND RELATIONSHIP QUERIES
-- ============================================================

SHOW TABLES;

SELECT p.Party_ID, p.Party_Name, h.Name AS Host_Name,
       v.Address AS Venue_Address, t.Theme_Name
FROM Party p
JOIN Host h ON p.Host_ID = h.Host_ID
JOIN Venue v ON p.Venue_ID = v.Venue_ID
JOIN Theme t ON p.Theme_ID = t.Theme_ID;

SELECT p.Party_Name, g.Name AS Guest_Name,
       i.RSVP_Status, i.Attendance_Status
FROM Invitation i
JOIN Party p ON i.Party_ID = p.Party_ID
JOIN Guest g ON i.Guest_ID = g.Guest_ID
ORDER BY p.Party_ID, g.Guest_ID;

SELECT p.Party_ID, p.Party_Name,
       COALESCE(SUM(e.Amount), 0) AS Actual_Expenses
FROM Party p
LEFT JOIN Expense e ON p.Party_ID = e.Party_ID
GROUP BY p.Party_ID, p.Party_Name;

SELECT p.Party_ID, p.Party_Name, p.Estimated_Budget,
       COALESCE(SUM(e.Amount), 0) AS Actual_Expenses,
       p.Estimated_Budget - COALESCE(SUM(e.Amount), 0) AS Remaining_Budget
FROM Party p
LEFT JOIN Expense e ON p.Party_ID = e.Party_ID
GROUP BY p.Party_ID, p.Party_Name, p.Estimated_Budget;

SELECT p.Party_Name, v.Vendor_Name, pv.Service_Details, pv.Agreed_Cost
FROM Party_Vendor pv
JOIN Party p ON pv.Party_ID = p.Party_ID
JOIN Vendor v ON pv.Vendor_ID = v.Vendor_ID
ORDER BY p.Party_ID, v.Vendor_ID;

SELECT p.Party_Name, o.Name AS Organizer_Name,
       po.Assigned_Role, po.Assignment_Status
FROM Party_Organizer po
JOIN Party p ON po.Party_ID = p.Party_ID
JOIN Organizer o ON po.Organizer_ID = o.Organizer_ID;

-- ============================================================
-- PHASE 4: CURSORS, PROCEDURES, FUNCTIONS AND TRIGGERS
-- ============================================================

DELIMITER $$

 DROP PROCEDURE IF EXISTS sp_cursor_party_readiness_check $$

 CREATE PROCEDURE sp_cursor_party_readiness_check (
     OUT p_parties_checked INT,
      OUT p_warnings_raised INT
 )
 BEGIN
      DECLARE v_done          INT DEFAULT 0;
      DECLARE v_party_id      INT;
      DECLARE v_party_name VARCHAR(150);
      DECLARE v_status     VARCHAR(20);
      DECLARE v_capacity      INT;
      DECLARE v_accepted      INT;
      DECLARE v_pending       INT;
      DECLARE v_warning       TINYINT DEFAULT 0;
      DECLARE v_message       VARCHAR(255);

      DECLARE cur_parties CURSOR FOR
          SELECT p.Party_ID, p.Party_Name, p.Status, v.Capacity
          FROM Party p
          JOIN Venue v ON p.Venue_ID = v.Venue_ID
          WHERE p.Status <> 'Cancelled'
          ORDER BY p.Party_ID;

      DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
          ROLLBACK;
          RESIGNAL;
      END;

      SET p_parties_checked = 0;
      SET p_warnings_raised = 0;

      START TRANSACTION;

    OPEN cur_parties;

    read_loop: LOOP
        FETCH cur_parties INTO v_party_id, v_party_name, v_status,
v_capacity;
           IF v_done = 1 THEN
               LEAVE read_loop;
           END IF;

           SELECT COUNT(*) INTO v_accepted
           FROM Invitation
           WHERE Party_ID = v_party_id AND RSVP_Status = 'Accepted';

           SELECT COUNT(*) INTO v_pending
           FROM Invitation
           WHERE Party_ID = v_party_id AND RSVP_Status = 'Pending';

           IF v_accepted > v_capacity THEN
               SET v_warning = 1;
                  SET v_message = CONCAT('OVER CAPACITY: ', v_accepted,
                                         ' accepted vs venue capacity ',
v_capacity);
        ELSEIF v_status = 'Confirmed' AND v_pending > 0 THEN
             SET v_warning = 1;
                  SET v_message = CONCAT('PENDING RSVPs: ', v_pending,
                                         ' guest(s) have not responded');
           ELSE
                  SET v_warning = 0;
               SET v_message = 'READY: capacity and RSVPs in order';
           END IF;

           INSERT INTO Audit_Log (Source_Program, Table_Name, Record_ID,
Message)
           VALUES ('sp_cursor_party_readiness_check', 'Party', v_party_id,
                   CONCAT(v_party_name, ' - ', v_message));

           SET p_parties_checked = p_parties_checked + 1;
           IF v_warning = 1 THEN
               SET p_warnings_raised = p_warnings_raised + 1;
           END IF;
    END LOOP read_loop;

    CLOSE cur_parties;

      COMMIT;
 END $$

 DELIMITER ;

DELIMITER $$

 DROP PROCEDURE IF EXISTS sp_cursor_escalate_overdue_tasks $$

 CREATE PROCEDURE sp_cursor_escalate_overdue_tasks (
      IN p_as_of_date       DATE,
      OUT p_escalated_count INT
 )
 BEGIN
     DECLARE v_done           INT DEFAULT 0;
      DECLARE v_task_id       INT;
      DECLARE v_party_id      INT;
      DECLARE v_task_name VARCHAR(150);
      DECLARE v_deadline DATE;

      DECLARE cur_overdue CURSOR FOR
          SELECT Task_ID, Party_ID, Task_Name, Deadline
           FROM Task
           WHERE Status = 'Pending' AND Deadline < p_as_of_date
           ORDER BY Deadline, Task_ID;

      DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
          ROLLBACK;
          RESIGNAL;
      END;

      IF p_as_of_date IS NULL THEN
          SIGNAL SQLSTATE '45000'

                SET MESSAGE_TEXT = 'As-of date must not be NULL';
      END IF;

      SET p_escalated_count = 0;

      START TRANSACTION;
      OPEN cur_overdue;

      escalate_loop: LOOP
            FETCH cur_overdue INTO v_task_id, v_party_id, v_task_name,
 v_deadline;
         IF v_done = 1 THEN
                LEAVE escalate_loop;
            END IF;

            UPDATE Task
            SET Status = 'Overdue'
            WHERE Task_ID = v_task_id;

            INSERT INTO Audit_Log (Source_Program, Table_Name, Record_ID,
 Message)
            VALUES ('sp_cursor_escalate_overdue_tasks', 'Task', v_task_id,
                    CONCAT('Escalated to Overdue: "', v_task_name,
                           '" was due ', DATE_FORMAT(v_deadline, '%Y-%m-%d')));

            SET p_escalated_count = p_escalated_count + 1;
      END LOOP escalate_loop;

      CLOSE cur_overdue;
      COMMIT;
 END $$

 DELIMITER ;

DELIMITER $$

 DROP PROCEDURE IF EXISTS sp_send_party_invitation $$

 CREATE PROCEDURE sp_send_party_invitation (
      IN   p_party_id   INT,
      IN   p_guest_id   INT,
      IN p_sent_date DATE,
      OUT p_result   VARCHAR(255)
 )
 BEGIN
     DECLARE v_party_count         INT DEFAULT 0;
      DECLARE v_guest_count        INT DEFAULT 0;
      DECLARE v_party_status       VARCHAR(20);
      DECLARE v_capacity       INT;
      DECLARE v_active_invites INT DEFAULT 0;
      DECLARE v_new_id             INT;
      DECLARE v_err_text           VARCHAR(255);

      DECLARE EXIT HANDLER FOR 1062
      BEGIN
           ROLLBACK;
           SET p_result = 'Duplicate: this guest already has an invitation for this party';
      END;

      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
           ROLLBACK;
           GET DIAGNOSTICS CONDITION 1 v_err_text = MESSAGE_TEXT;
           SET p_result = CONCAT('Invitation failed: ', v_err_text);
      END;

      SET p_result = NULL;

      IF p_sent_date IS NULL THEN
          SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sent date is required';
      END IF;

    SELECT COUNT(*) INTO v_party_count FROM Party WHERE Party_ID =
p_party_id;
    IF v_party_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Party not found';
    END IF;

    SELECT COUNT(*) INTO v_guest_count FROM Guest WHERE Guest_ID =
p_guest_id;
    IF v_guest_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Guest not found';
    END IF;

    START TRANSACTION;

    SELECT p.Status, v.Capacity INTO v_party_status, v_capacity
    FROM Party p
    JOIN Venue v ON p.Venue_ID = v.Venue_ID
    WHERE p.Party_ID = p_party_id
    FOR UPDATE;

    IF v_party_status IN ('Completed', 'Cancelled') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invitations cannot be sent for a Completed or Cancelled party';
    END IF;

    SELECT COUNT(*) INTO v_active_invites
    FROM Invitation
    WHERE Party_ID = p_party_id AND RSVP_Status <> 'Declined';

    IF v_active_invites + 1 > v_capacity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Venue capacity reached: no further invitations allowed';
    END IF;

    INSERT INTO Invitation (Party_ID, Guest_ID, RSVP_Status, Sent_Date)
    VALUES (p_party_id, p_guest_id, 'Pending', p_sent_date);

    SET v_new_id = LAST_INSERT_ID();
    COMMIT;

     SET p_result = CONCAT('Invitation sent. Invitation_ID = ', v_new_id);
 END $$

 DELIMITER ;

DELIMITER $$

 DROP PROCEDURE IF EXISTS sp_book_vendor_for_party $$

 CREATE PROCEDURE sp_book_vendor_for_party (
      IN      p_party_id           INT,
      IN      p_vendor_id          INT,
      IN      p_service_details    VARCHAR(255),
      IN      p_agreed_cost        DECIMAL(10,2),
      INOUT p_budget_remaining DECIMAL(12,2),
      OUT   p_message          VARCHAR(255)
 )
 BEGIN
     DECLARE v_party_count       INT DEFAULT 0;
      DECLARE v_vendor_count INT DEFAULT 0;
      DECLARE v_party_status VARCHAR(20);
      DECLARE v_estimated        DECIMAL(10,2);
      DECLARE v_committed        DECIMAL(12,2);
      DECLARE v_err_text         VARCHAR(255);

      DECLARE EXIT HANDLER FOR 1062
      BEGIN
           ROLLBACK;
           SET p_message = 'Rejected: this vendor is already booked for the party';
      END;

      DECLARE EXIT HANDLER FOR SQLEXCEPTION

    BEGIN
          ROLLBACK;
          GET DIAGNOSTICS CONDITION 1 v_err_text = MESSAGE_TEXT;
          SET p_message = CONCAT('Rejected: ', v_err_text);
    END;

    SET p_message = NULL;

    IF p_agreed_cost IS NULL OR p_agreed_cost < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Agreed cost must be zero or more';
    END IF;

    SELECT COUNT(*) INTO v_party_count FROM Party WHERE Party_ID =
p_party_id;
    IF v_party_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Party not found';
    END IF;

    SELECT COUNT(*) INTO v_vendor_count FROM Vendor WHERE Vendor_ID =
p_vendor_id;
    IF v_vendor_count = 0 THEN
          SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vendor not found';
    END IF;

    START TRANSACTION;

    SELECT Status, Estimated_Budget INTO v_party_status, v_estimated
    FROM Party
    WHERE Party_ID = p_party_id
    FOR UPDATE;

    IF v_party_status = 'Cancelled' THEN
          SIGNAL SQLSTATE '45000'
              SET MESSAGE_TEXT = 'Vendors cannot be booked for a Cancelled party';
    END IF;

    -- First call: the caller passes NULL, so the balance is set from the
party budget
    IF p_budget_remaining IS NULL THEN
        SELECT COALESCE(SUM(Agreed_Cost), 0) INTO v_committed
          FROM Party_Vendor
          WHERE Party_ID = p_party_id;

          SET p_budget_remaining = v_estimated - v_committed;

      END IF;

      IF p_agreed_cost > p_budget_remaining THEN
           SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Booking exceeds the remaining party budget';
      END IF;

      INSERT INTO Party_Vendor (Party_ID, Vendor_ID, Service_Details,
 Agreed_Cost)
     VALUES (p_party_id, p_vendor_id, p_service_details, p_agreed_cost);

      SET p_budget_remaining = p_budget_remaining - p_agreed_cost;
      COMMIT;

      SET p_message = CONCAT('Vendor booked. Remaining budget: ',
 FORMAT(p_budget_remaining, 2));
 END $$

 DELIMITER ;

DELIMITER $$

 DROP FUNCTION IF EXISTS fn_party_remaining_budget $$

 CREATE FUNCTION fn_party_remaining_budget (p_party_id INT)
 RETURNS DECIMAL(12,2)
 NOT DETERMINISTIC
 READS SQL DATA
 BEGIN
     DECLARE v_estimated DECIMAL(10,2);
      DECLARE v_spent       DECIMAL(12,2);
      DECLARE v_found       INT DEFAULT 1;

      DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

      SELECT Estimated_Budget INTO v_estimated
      FROM Party
      WHERE Party_ID = p_party_id;

      IF v_found = 0 THEN
          SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'fn_party_remaining_budget: party does not exist';
     END IF;

      SELECT COALESCE(SUM(Amount), 0) INTO v_spent
      FROM Expense
      WHERE Party_ID = p_party_id;

     RETURN v_estimated - v_spent;
 END $$

 DELIMITER ;

DELIMITER $$

 DROP FUNCTION IF EXISTS fn_show_up_rate $$

 CREATE FUNCTION fn_show_up_rate (p_party_id INT)
 RETURNS DECIMAL(5,2)
 NOT DETERMINISTIC
 READS SQL DATA
 BEGIN
         DECLARE v_party_count INT DEFAULT 0;

         DECLARE v_recorded    INT DEFAULT 0;
         DECLARE v_present     INT DEFAULT 0;

         SELECT COUNT(*) INTO v_party_count
         FROM Party
         WHERE Party_ID = p_party_id;

         IF v_party_count = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'fn_show_up_rate: party does not exist';
         END IF;

         SELECT COUNT(*) INTO v_recorded
         FROM Invitation
         WHERE Party_ID = p_party_id
          AND Attendance_Status IN ('Present', 'Absent');

         IF v_recorded = 0 THEN
             RETURN NULL;   -- attendance not taken yet: NULL, not a misleading 0
         END IF;

         SELECT COUNT(*) INTO v_present
         FROM Invitation
         WHERE Party_ID = p_party_id
           AND Attendance_Status = 'Present';

     RETURN ROUND(v_present * 100.0 / v_recorded, 2);
 END $$

 DELIMITER ;

DELIMITER $$

 DROP TRIGGER IF EXISTS trg_expense_before_insert_guard $$

 CREATE TRIGGER trg_expense_before_insert_guard
 BEFORE INSERT ON Expense

 FOR EACH ROW
 BEGIN
     DECLARE v_status       VARCHAR(20);
     DECLARE v_budget       DECIMAL(10,2);
      DECLARE v_spent     DECIMAL(12,2);
      DECLARE v_remaining DECIMAL(12,2);
      DECLARE v_msg       VARCHAR(255);

      IF NEW.Amount IS NULL OR NEW.Amount <= 0 THEN
          SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Expense amount must be greater than zero';
      END IF;

      IF (SELECT COUNT(*) FROM Party WHERE Party_ID = NEW.Party_ID) = 0 THEN
          SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Expense rejected: party does not exist';
      END IF;

      SELECT Status, Estimated_Budget INTO v_status, v_budget
      FROM Party
      WHERE Party_ID = NEW.Party_ID;

      IF v_status = 'Cancelled' THEN
          SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Expense rejected: party is Cancelled';
      END IF;

      SELECT COALESCE(SUM(Amount), 0) INTO v_spent
      FROM Expense
      WHERE Party_ID = NEW.Party_ID;

      SET v_remaining = v_budget - v_spent;

      IF NEW.Amount > v_remaining THEN
          SET v_msg = CONCAT('Expense rejected: amount exceeds remaining party budget of ',
                             v_remaining);
          SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
     END IF;
 END $$

 DELIMITER ;

DELIMITER $$

DROP TRIGGER IF EXISTS trg_invitation_before_update_guard $$

CREATE TRIGGER trg_invitation_before_update_guard
BEFORE UPDATE ON Invitation
FOR EACH ROW
BEGIN
       DECLARE v_msg VARCHAR(255);

       IF NEW.Party_ID <> OLD.Party_ID OR NEW.Guest_ID <> OLD.Guest_ID THEN
        SIGNAL SQLSTATE '45000'
             SET MESSAGE_TEXT = 'Party_ID and Guest_ID of an invitation cannot be changed';
       END IF;

       IF OLD.RSVP_Status <> 'Pending' AND NEW.RSVP_Status = 'Pending' THEN
           SIGNAL SQLSTATE '45000'
               SET MESSAGE_TEXT = 'RSVP cannot return to Pending after a response is recorded';
    END IF;

       IF NEW.Attendance_Status = 'Present' AND NEW.RSVP_Status <> 'Accepted'
THEN
           SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Attendance can be Present only for an Accepted RSVP';
    END IF;

       IF NEW.Attendance_Status = 'Absent' AND NEW.RSVP_Status = 'Pending' THEN
           SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Attendance cannot be Absent while the RSVP is still Pending';
       END IF;

       IF NEW.RSVP_Status <> OLD.RSVP_Status
          OR NEW.Attendance_Status <> OLD.Attendance_Status THEN
           SET v_msg = CONCAT('RSVP ', OLD.RSVP_Status, ' -> ', NEW.RSVP_Status,
                              '; Attendance ', OLD.Attendance_Status, ' -> ',
                              NEW.Attendance_Status);
           INSERT INTO Audit_Log (Source_Program, Table_Name, Record_ID,
Message)
           VALUES ('trg_invitation_before_update_guard', 'Invitation',
                   OLD.Invitation_ID, v_msg);

      END IF;
 END $$

 DELIMITER ;

-- ============================================================
-- PHASE 4: STORED PROGRAM EXECUTION / TEST COMMANDS
-- ============================================================

-- 1. Cursor: check party readiness against venue capacity and RSVP status.
CALL sp_cursor_party_readiness_check(@parties_checked, @warnings_raised);
SELECT @parties_checked AS Parties_Checked,
       @warnings_raised AS Warnings_Raised;

-- 2. Cursor: mark pending tasks overdue before the supplied date.
CALL sp_cursor_escalate_overdue_tasks('2026-12-11', @escalated_count);
SELECT @escalated_count AS Tasks_Escalated;

-- 3. Procedure: send an invitation to Guest 3 for Party 2.
CALL sp_send_party_invitation(2, 3, '2026-12-16', @invitation_result);
SELECT @invitation_result AS Invitation_Result;

-- 4. Procedure: book Vendor 2 for Party 2 within the remaining vendor budget.
SET @remaining_budget = NULL;
CALL sp_book_vendor_for_party(2, 2, 'DJ and sound setup', 5000.00,
                              @remaining_budget, @vendor_result);
SELECT @vendor_result AS Vendor_Result,
       @remaining_budget AS Remaining_Vendor_Budget;

-- 5. Function: calculate the remaining expense budget for each party.
SELECT Party_ID, Party_Name,
       fn_party_remaining_budget(Party_ID) AS Remaining_Expense_Budget
FROM Party;

-- 6. Function: calculate the attendance show-up rate for each party.
SELECT Party_ID, Party_Name,
       fn_show_up_rate(Party_ID) AS Show_Up_Rate_Percent
FROM Party;

-- 7. Trigger verification: a valid expense insert is guarded by the budget trigger.
-- 8. Trigger verification: invitation updates are validated and logged by the invitation trigger.
SELECT * FROM Audit_Log ORDER BY Log_ID;

-- OPTIONAL NEGATIVE TESTS (run separately; these are expected to raise errors):
-- INSERT INTO Expense (Party_ID, Amount, Expense_Date, Description)
-- VALUES (1, 5000.00, '2026-12-16', 'Budget guard test');
-- UPDATE Invitation SET Attendance_Status = 'Present' WHERE Invitation_ID = 5;
