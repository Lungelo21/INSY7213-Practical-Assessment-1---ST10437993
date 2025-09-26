
CREATE TABLE Customers(
    CUSTOMER_ID NUMBER PRIMARY KEY,
    FIRST_NAME VARCHAR2(20) NOT NULL,
    SURNAME VARCHAR2(20) NOT NULL,
    ADDRESS VARCHAR2(50) NOT NULL,
    PHONE_NUM VARCHAR2(10) NOT NULL,
    EMAIL VARCHAR2(50) NOT NULL
);

SELECT * FROM Customers;

CREATE TABLE Staff(
    STAFF_ID NUMBER PRIMARY KEY,
    FIRST_NAME VARCHAR2(20) NOT NULL,
    SURNAME VARCHAR2(20) NOT NULL,
    POSITION VARCHAR2(30) NOT NULL,    
    PHONE_NUM VARCHAR2(10) NOT NULL,
    ADDRESS VARCHAR2(50) NOT NULL,
    EMAIL VARCHAR2(50) NOT NULL
);

SELECT * FROM Staff;

CREATE TABLE Vehicle(
    VIN_NUMBER VARCHAR2(13) PRIMARY KEY,
    VEHICLE_TYPE VARCHAR2(30) NOT NULL,
    MILEAGE NUMBER NOT NULL,
    COLOUR VARCHAR2(10),
    MANUFACTURER VARCHAR2(10)
);

SELECT * FROM Vehicle;

CREATE TABLE Billing(
    BILL_ID NUMBER PRIMARY KEY,
    CUSTOMER_ID NUMBER NOT NULL,
    STAFF_ID NUMBER NOT NULL,
    BILL_DATE DATE NOT NULL,
    
    FOREIGN KEY (CUSTOMER_ID) REFERENCES Customers(CUSTOMER_ID),
    FOREIGN KEY (STAFF_ID) REFERENCES Staff(STAFF_ID)
);

SELECT * FROM Billing;

CREATE TABLE Delivery_Items(
    DELIVERY_ITEM NUMBER PRIMARY KEY,
    DESCIPTION VARCHAR2(50) NOT NULL,
    STAFF_ID NUMBER NOT NULL,
    
    FOREIGN KEY (STAFF_ID) REFERENCES Staff(STAFF_ID)
);

SELECT * FROM Delivery_Items;

CREATE TABLE Driver(
    DRIVER_ID NUMBER PRIMARY KEY,
    FIRST_NAME VARCHAR2(20) NOT NULL,
    SURNAME VARCHAR2(20) NOT NULL,
    DRIVER_CODE VARCHAR2(3) NOT NULL,    
    PHONE_NUM VARCHAR2(10) NOT NULL,
    ADDRESS VARCHAR2(50) NOT NULL
);

SELECT * FROM Driver;

CREATE TABLE Driver_Deliveries(
    DRIVER_DELIVERY_ID NUMBER PRIMARY KEY,
    VIN_NUMBER VARCHAR2(13) NOT NULL,
    DRIVER_ID NUMBER NOT NULL,
    DELIVERY_ITEM_ID NUMBER NOT NULL,
    
    FOREIGN KEY (VIN_NUMBER) REFERENCES Vehicle(VIN_NUMBER),
    FOREIGN KEY (DRIVER_ID) REFERENCES Driver(DRIVER_ID),
    FOREIGN KEY (DELIVERY_ITEM_ID) REFERENCES Delivery_Items(DELIVERY_ITEM)
);

SELECT * FROM Driver_Deliveries;



-- Q 3.1

CREATE USER C##John IDENTIFIED BY Johnch2024;

CREATE USER C##Hannah  IDENTIFIED BY Hannahch2024;

GRANT SELECT ANY TABLE TO C##John;

GRANT INSERT ANY TABLE TO C##Hannah;


-- Q4.1
SELECT d.FIRST_NAME|| ' '||d.SURNAME AS Driver_Name,
    d.DRIVER_CODE,
    v.VIN_NUMBER,
    v.MILEAGE
FROM Driver_Deliveries dd
JOIN Driver d
    ON dd.DRIVER_ID = d.DRIVER_ID
JOIN Vehicle v
    ON dd.VIN_NUMBER = v.VIN_NUMBER
WHERE v.MILEAGE < 80000;

-- 5.1

SET SERVEROUTPUT ON;

DECLARE
    v_staff_id Staff.STAFF_ID%TYPE;
    v_first_name Staff.FIRST_NAME%TYPE;
    v_surname Staff.SURNAME%TYPE;
    v_deliveries NUMBER;
BEGIN
    SELECT staff_id, first_name, surname, delivery_count
    INTO v_staff_id, v_first_name, v_surname, v_deliveries
    FROM (
        SELECT s.staff_id,
               s.first_name,
               s.surname,
               COUNT(d.delivery_item) AS delivery_count
        FROM Staff s
        JOIN Delivery_Items d
        ON s.staff_id = d.staff_id
        GROUP BY s.staff_id, s.first_name, s.surname
        ORDER BY COUNT(d.delivery_item) DESC
    )
    WHERE ROWNUM = 1;
    
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('STAFF ID: ' || v_staff_id);
    DBMS_OUTPUT.PUT_LINE('FIRST NAME: ' || v_first_name);
    DBMS_OUTPUT.PUT_LINE('SURNAME: ' || v_surname);
    DBMS_OUTPUT.PUT_LINE('DELIVERIES PROCESSED: ' || v_deliveries);
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
END;
/


-- Q 5.3
-- make the view for staff delivery counts
CREATE OR REPLACE VIEW Staff_Delivery_Count AS
SELECT s.staff_id,
       s.first_name,
       s.surname,
       COUNT(d.delivery_item) AS delivery_count
FROM Staff s
JOIN Delivery_Items d
    ON s.staff_id = d.staff_id
GROUP BY s.staff_id, s.first_name, s.surname;

-- Declare the parameters
DECLARE
    v_staff_id Staff.STAFF_ID%TYPE;
    v_first_name Staff.FIRST_NAME%TYPE;
    v_surname Staff.SURNAME%TYPE;
    v_deliveries NUMBER;
BEGIN
    -- gGet staff member with most deliveries from view
    SELECT staff_id, first_name, surname, delivery_count
    INTO v_staff_id, v_first_name, v_surname, v_deliveries
    FROM (
        SELECT staff_id, first_name, surname, delivery_count
        FROM Staff_Delivery_Count
        ORDER BY delivery_count DESC
    )
    WHERE ROWNUM = 1;

    -- Output result
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('STAFF ID: ' || v_staff_id);
    DBMS_OUTPUT.PUT_LINE('FIRST NAME: ' || v_first_name);
    DBMS_OUTPUT.PUT_LINE('SURNAME: ' || v_surname);
    DBMS_OUTPUT.PUT_LINE('DELIVERIES PROCESSED: ' || v_deliveries);
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------');
END;
/



-- Q 6.1

-- Implicit Cursors

DECLARE
    v_email Customers.EMAIL%TYPE;
BEGIN
    -- Implicit cursor here
    SELECT email INTO v_email FROM Customers
    WHERE customer_id = 11112;
    
    DBMS_OUTPUT.PUT_LINE('Custome 101 Email: ' || v_email);
END;
/

-- Explicit Cursor

DECLARE
    -- Explicit cursor to fetch vehicle details
    CURSOR c_vehicle IS
        SELECT vin_number, vehicle_type, colour
        FROM Vehicle
        WHERE COLOUR = 'RED';

    v_vin Vehicle.VIN_NUMBER%TYPE;
    v_type Vehicle.VEHICLE_TYPE%TYPE;
    v_colour Vehicle.COLOUR%TYPE;
BEGIN
    OPEN c_vehicle;  -- Open cursor
    
    LOOP
        FETCH c_vehicle INTO v_vin, v_type, v_colour;
        EXIT WHEN c_vehicle%NOTFOUND; -- Stop when no more rows
        
        DBMS_OUTPUT.PUT_LINE('VIN: ' || v_vin ||
                             ', Type: ' || v_type ||
                             ', Colour: ' || NVL(v_colour, 'N/A'));
    END LOOP;
    
    -- Close cursor
    CLOSE c_vehicle; 
END;
/


-- Q.6.2

-- Sequence
CREATE SEQUENCE delivery_item_seq
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE;


-- count how many orders there are
SELECT COUNT(*) AS total_orders
FROM Delivery_Items;


SELECT * FROM delivery_items;