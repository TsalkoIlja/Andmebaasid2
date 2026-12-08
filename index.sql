CREATE DATABASE IndeksidDB;
GO

USE IndeksidDB;
GO

-- Kui tabel on olemas, kustutame selle, et alustada puhtalt lehelt
IF OBJECT_ID('tblEmployee') IS NOT NULL
    DROP TABLE tblEmployee;
GO

CREATE TABLE tblEmployee
(
    Id        int PRIMARY KEY,
    FirstName nvarchar(50),
    LastName  nvarchar(50),
    Salary    int,
    Gender    nvarchar(10),
    City      nvarchar(50)
);
GO

-- Harjutus 1: Id väärtused on meelega segamini
INSERT INTO tblEmployee VALUES (3, 'John',  'Menco',   4500, 'Male',   'New York');
INSERT INTO tblEmployee VALUES (1, 'Sam',   'Grant',   2500, 'Male',   'London');
INSERT INTO tblEmployee VALUES (4, 'Sara',  'Lacy',    5500, 'Female', 'Tokyo');
INSERT INTO tblEmployee VALUES (5, 'Todd',  'Wilson',  3100, 'Male',   'Toronto');
INSERT INTO tblEmployee VALUES (2, 'Pam',   'Hart',    6500, 'Female', 'Sydney');
INSERT INTO tblEmployee VALUES (6, 'Mary',  'Lambeth', 8000, 'Female', 'Tallinn');
INSERT INTO tblEmployee VALUES (7, 'Ben',   'Hoskins', 7000, 'Male',   'Tartu');
GO

SELECT * FROM tblEmployee;
GO

-- Harjutus 2: Päring ilma indeksita
SELECT *
FROM tblEmployee
WHERE Salary > 5000 AND Salary < 7000;
GO

-- Harjutus 3: Loome indeks Salary veerule
CREATE INDEX IX_tblEmployee_Salary
ON tblEmployee (Salary ASC);
GO

SELECT *
FROM tblEmployee
WHERE Salary > 5000 AND Salary < 7000;
GO

-- Harjutus 4: Indeks IX_tblEmployee_City_GUI loodi SSMS graafilise liidese (GUI) kaudu

-- Harjutus 5: Vaatame tabeli indekseid
EXECUTE sp_helpindex tblEmployee;
GO

-- Harjutus 6: Kustutame indeksi IX_tblEmployee_Salary
DROP INDEX tblEmployee.IX_tblEmployee_Salary;
GO

EXECUTE sp_helpindex tblEmployee;
GO
