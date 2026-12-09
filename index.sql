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
-- Harjutus 7–15: Indeksite loomine, kustutamine, testandmed ja klasterdatud / mitteklasterdatud indeksid
CREATE NONCLUSTERED INDEX IX_tblEmployee_City_GUI
ON tblEmployee (City);
GO

CREATE NONCLUSTERED INDEX IX_tblEmployee_Salary
ON tblEmployee (Salary ASC);
GO

SET NOCOUNT ON;
DECLARE @i int = 100;
WHILE @i < 20100
BEGIN
    INSERT INTO tblEmployee
    VALUES (@i, 'Nimi' + CAST(@i AS nvarchar(10)), 'Perenimi',
            1000 + (@i * 37) % 9000, 'Male', 'Linn');
    SET @i = @i + 1;
END;
GO

SELECT *
FROM tblEmployee
WHERE Salary > 5000 AND Salary < 5010;
GO

DELETE FROM tblEmployee WHERE Id >= 100;
GO

EXECUTE sp_helpindex tblEmployee;
SELECT * FROM tblEmployee;
GO

-- Harjutus 16–18: UNIQUE piirangud ja IGNORE_DUP_KEY
CREATE UNIQUE NONCLUSTERED INDEX UIX_tblEmployee_FirstName_LastName
ON tblEmployee (FirstName, LastName);
GO

ALTER TABLE tblEmployee
ADD CONSTRAINT UQ_tblEmployee_City
UNIQUE NONCLUSTERED (City);
GO

EXECUTE sp_helpconstraint tblEmployee;
GO

ALTER TABLE tblEmployee DROP CONSTRAINT UQ_tblEmployee_City;
GO

CREATE UNIQUE INDEX IX_tblEmployee_City
ON tblEmployee (City)
WITH (IGNORE_DUP_KEY = ON);
GO

INSERT INTO tblEmployee VALUES
    (20, 'Ann',  'Kask',  3000, 'Female', 'Pärnu'),
    (21, 'Mart', 'Tamm',  3200, 'Male',   'Tallinn'),
    (22, 'Liis', 'Saar',  3400, 'Female', 'Narva');
GO

SELECT * FROM tblEmployee;
GO

-- Harjutus 19–21: Salary indeks, vahemikupäring, DELETE ja UPDATE
CREATE NONCLUSTERED INDEX IX_tblEmployee_Salary
ON tblEmployee (Salary ASC);
GO

EXECUTE sp_helpindex tblEmployee;
SELECT * FROM tblEmployee;
GO

SELECT * FROM tblEmployee
WHERE Salary > 4000 AND Salary < 8000;
GO

DELETE FROM tblEmployee WHERE Salary = 2500;
UPDATE tblEmployee SET Salary = 9000 WHERE Salary = 7000;
SELECT * FROM tblEmployee;
GO

-- Harjutus 22: Sortimine kasvavalt ja kahanevalt
SELECT * FROM tblEmployee ORDER BY Salary;
SELECT * FROM tblEmployee ORDER BY Salary DESC;
GO

-- Harjutus 23: GROUP BY
SELECT Salary, COUNT(Salary) AS Total
FROM tblEmployee
GROUP BY Salary;
GO

-- Harjutus 24: Kaetud ja katmata päring
SELECT Salary FROM tblEmployee WHERE Salary > 4000;
SELECT Salary, FirstName FROM tblEmployee WHERE Salary > 4000;
GO

