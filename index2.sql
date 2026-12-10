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
