USE AdventureWorksDW2019;
GO

SELECT COUNT(*) AS Ridu FROM dbo.DimEmployee;
SELECT COUNT(*) AS Ridu FROM dbo.ProspectiveBuyer;

SELECT TOP 10 EmployeeKey, FirstName, LastName, Gender, BaseRate, DepartmentName
FROM dbo.DimEmployee;

SELECT EmployeeKey, FirstName, LastName, BaseRate
FROM dbo.DimEmployee
WHERE BaseRate > 20 AND BaseRate < 40;

CREATE INDEX IX_DimEmployee_BaseRate
ON dbo.DimEmployee (BaseRate ASC);

EXECUTE sp_helpindex 'dbo.DimEmployee';

DROP INDEX IX_DimEmployee_DepartmentName_GUI ON dbo.DimEmployee;

EXECUTE sp_helpindex 'dbo.DimEmployee';

-- 1) ilma indeksita
SELECT SalesOrderNumber, SalesAmount
FROM dbo.FactInternetSales
WHERE SalesAmount BETWEEN 1000 AND 1001;

-- 2) loo indeks
CREATE INDEX IX_FactInternetSales_SalesAmount
ON dbo.FactInternetSales (SalesAmount);

-- 3) sama päring uuesti
SELECT SalesOrderNumber, SalesAmount
FROM dbo.FactInternetSales
WHERE SalesAmount BETWEEN 1000 AND 1001;

EXECUTE sp_helpindex 'dbo.DimEmployee';

SELECT TOP 20 EmployeeKey, FirstName, LastName
FROM dbo.DimEmployee;

CREATE CLUSTERED INDEX IX_DimEmployee_LastName
ON dbo.DimEmployee (LastName);

DROP INDEX PK_DimEmployee_EmployeeKey ON dbo.DimEmployee;

EXECUTE sp_helpindex 'dbo.DimEmployee';

DROP INDEX PK_DimEmployee_EmployeeKey ON dbo.DimEmployee;

EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';

ALTER TABLE dbo.ProspectiveBuyer
DROP CONSTRAINT PK_ProspectiveBuyer_ProspectiveBuyerKey;

CREATE CLUSTERED INDEX IX_ProspectiveBuyer_Gender_YearlyIncome
ON dbo.ProspectiveBuyer (Gender DESC, YearlyIncome ASC);

SELECT TOP 20 ProspectiveBuyerKey, FirstName, Gender, YearlyIncome
FROM dbo.ProspectiveBuyer;

DROP INDEX IX_ProspectiveBuyer_Gender_YearlyIncome
ON dbo.ProspectiveBuyer;

ALTER TABLE dbo.ProspectiveBuyer
ADD CONSTRAINT PK_ProspectiveBuyer_ProspectiveBuyerKey
PRIMARY KEY CLUSTERED (ProspectiveBuyerKey);

EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';

CREATE NONCLUSTERED INDEX IX_DimEmployee_FirstName
ON dbo.DimEmployee (FirstName);

EXECUTE sp_helpindex 'dbo.DimEmployee';

EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';

BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.ProspectiveBuyer ON;

INSERT INTO dbo.ProspectiveBuyer (ProspectiveBuyerKey, FirstName, LastName)
VALUES (1, 'Mike', 'Sandoz');

SET IDENTITY_INSERT dbo.ProspectiveBuyer OFF;
ROLLBACK TRANSACTION;

ALTER TABLE dbo.ProspectiveBuyer
DROP CONSTRAINT PK_ProspectiveBuyer_ProspectiveBuyerKey;

BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.ProspectiveBuyer ON;

INSERT INTO dbo.ProspectiveBuyer
    (ProspectiveBuyerKey, FirstName, LastName)
VALUES (1, 'Mike', 'Sandoz');

SELECT ProspectiveBuyerKey, FirstName, LastName
FROM dbo.ProspectiveBuyer
WHERE ProspectiveBuyerKey = 1;

SET IDENTITY_INSERT dbo.ProspectiveBuyer OFF;
ROLLBACK TRANSACTION;

ALTER TABLE dbo.ProspectiveBuyer
ADD CONSTRAINT PK_ProspectiveBuyer_ProspectiveBuyerKey
PRIMARY KEY CLUSTERED (ProspectiveBuyerKey);

-- Kontrollime, et duplikaat eemaldati ja primaarvõti taastati.
SELECT ProspectiveBuyerKey, FirstName, LastName
FROM dbo.ProspectiveBuyer
WHERE ProspectiveBuyerKey = 1;

EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';

SELECT EmailAddress, COUNT(*) AS Kordi
FROM dbo.DimEmployee
GROUP BY EmailAddress
HAVING COUNT(*) > 1;

CREATE UNIQUE NONCLUSTERED INDEX UIX_DimEmployee_EmailAddress
ON dbo.DimEmployee (EmailAddress);

ALTER TABLE dbo.ProspectiveBuyer
ADD CONSTRAINT UQ_ProspectiveBuyer_ProspectAlternateKey
UNIQUE NONCLUSTERED (ProspectAlternateKey);

EXECUTE sp_helpconstraint 'dbo.ProspectiveBuyer';
EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';

SELECT ProspectAlternateKey, COUNT(*) AS Kordi
FROM dbo.ProspectiveBuyer
GROUP BY ProspectAlternateKey
HAVING COUNT(*) > 1;

EXECUTE sp_helpconstraint 'dbo.ProspectiveBuyer';
EXECUTE sp_helpindex 'dbo.ProspectiveBuyer';

BEGIN TRANSACTION;

-- Ajutiselt jätame iga väärtuse kohta alles ühe rea.
DELETE FROM dbo.ProspectiveBuyer
WHERE ProspectiveBuyerKey NOT IN
(
    SELECT MIN(ProspectiveBuyerKey)
    FROM dbo.ProspectiveBuyer
    GROUP BY ProspectAlternateKey
);

CREATE UNIQUE INDEX IX_ProspectiveBuyer_ProspectAlternateKey
ON dbo.ProspectiveBuyer (ProspectAlternateKey)
WITH (IGNORE_DUP_KEY = ON);

-- Sama lisamise katse nagu õpetaja ülesandes.
INSERT INTO dbo.ProspectiveBuyer
    (ProspectAlternateKey, FirstName, LastName)
SELECT 'EE-001', 'Ann', 'Kask'
UNION ALL
SELECT TOP 1 ProspectAlternateKey, 'Mart', 'Tamm'
FROM dbo.ProspectiveBuyer
UNION ALL
SELECT 'EE-003', 'Liis', 'Saar';

SELECT ProspectAlternateKey, FirstName, LastName
FROM dbo.ProspectiveBuyer
WHERE LastName IN ('Kask', 'Tamm', 'Saar');

-- Taastame read ja tühistame ka indeksi loomise.
ROLLBACK TRANSACTION;

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_DimEmployee_BaseRate')
    CREATE NONCLUSTERED INDEX IX_DimEmployee_BaseRate
    ON dbo.DimEmployee (BaseRate ASC);

EXECUTE sp_helpindex 'dbo.DimEmployee';

SELECT EmployeeKey, BaseRate
FROM dbo.DimEmployee
WHERE BaseRate > 40 AND BaseRate < 80;

BEGIN TRANSACTION;

UPDATE dbo.DimEmployee
SET BaseRate = BaseRate * 1.1
WHERE BaseRate > 100;

DELETE FROM dbo.ProspectiveBuyer
WHERE ProspectiveBuyerKey = 1;

ROLLBACK TRANSACTION;

SELECT EmployeeKey, BaseRate FROM dbo.DimEmployee ORDER BY BaseRate;
SELECT EmployeeKey, BaseRate FROM dbo.DimEmployee ORDER BY BaseRate DESC;

SELECT BaseRate, COUNT(BaseRate) AS Total
FROM dbo.DimEmployee
GROUP BY BaseRate;

SELECT BaseRate FROM dbo.DimEmployee WHERE BaseRate > 40;
SELECT BaseRate, FirstName FROM dbo.DimEmployee WHERE BaseRate > 40;

DROP INDEX IF EXISTS IX_DimEmployee_BaseRate ON dbo.DimEmployee;
DROP INDEX IF EXISTS IX_DimEmployee_FirstName ON dbo.DimEmployee;
DROP INDEX IF EXISTS UIX_DimEmployee_EmailAddress ON dbo.DimEmployee;
DROP INDEX IF EXISTS IX_FactInternetSales_SalesAmount ON dbo.FactInternetSales;

EXECUTE sp_helpindex 'dbo.DimEmployee';
EXECUTE sp_helpindex 'dbo.FactInternetSales';
