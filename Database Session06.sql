USE Hospital;
GO

-- ====================================================================================

-- Question 1 — Count Patients per Ward
SELECT 
    WardId,
    COUNT(Id) AS PatientCount
FROM Patients
WHERE WardId IS NOT NULL
GROUP BY WardId;

-- Question 2 — Calculate the Average Consultant Salary
SELECT AVG(Salary) AS AverageSalary
FROM Consultants;

-- Question 3 — Display Salary Statistics for Consultants
SELECT 
    MIN(Salary) AS MinSalary,
    MAX(Salary) AS MaxSalary,
    AVG(Salary) AS AvgSalary,
    SUM(Salary) AS TotalSalary
FROM Consultants;

-- Question 4 — Count Patients by Ward
SELECT 
    WardId,
    COUNT(Id) AS PatientCount
FROM Patients
WHERE WardId IS NOT NULL
GROUP BY WardId
ORDER BY PatientCount DESC;

-- Question 5 — Medication Quantity per Patient
SELECT 
    PatientId,
    SUM(Quantity) AS TotalQuantity
FROM DrugAdministrations
GROUP BY PatientId;


-- Question 6 — Medication Administrations per Patient
SELECT 
    PatientId,
    COUNT(*) AS AdministrationCount
FROM DrugAdministrations
GROUP BY PatientId;

-- Question 7 — Patients per Ward with Ward Names
SELECT 
    W.[Name] AS WardName,
    COUNT(P.Id) AS PatientCount
FROM Wards W
LEFT JOIN Patients P ON W.Id = P.WardId
GROUP BY W.Id, W.[Name];

-- Question 8 — Average Nurse Salary per Ward
SELECT 
    W.[Name] AS WardName,
    AVG(N.Salary) AS AverageNurseSalary
FROM Wards W
INNER JOIN Nurses N ON W.Id = N.ServesInWardId
GROUP BY W.Id, W.[Name];

-- Question 9 — Wards with More Than 3 Patients
SELECT 
    W.[Name] AS WardName,
    COUNT(P.Id) AS PatientCount
FROM Wards W
INNER JOIN Patients P ON W.Id = P.WardId
GROUP BY W.Id, W.[Name]
HAVING COUNT(P.Id) > 3;

-- Question 10 — Patients with More Than 5 Medication Administrations
SELECT 
    P.[Name] AS PatientName,
    COUNT(DA.PatientId) AS AdministrationCount
FROM Patients P
INNER JOIN DrugAdministrations DA ON P.Id = DA.PatientId
GROUP BY P.Id, P.[Name]
HAVING COUNT(DA.PatientId) > 5;


-- ====================================================================================

-- Question 11 — Consultants Above Average Salary
SELECT [Name], Salary
FROM Consultants
WHERE Salary > (SELECT AVG(Salary) FROM Consultants);

-- Question 12 — Nurses Above Average Salary
SELECT [Name], Salary
FROM Nurses
WHERE Salary > (SELECT AVG(Salary) FROM Nurses);

-- Question 13 — Patients in the Largest Ward
SELECT [Name], WardId
FROM Patients
WHERE WardId = (
    SELECT TOP (1) WardId 
    FROM Patients
    WHERE WardId IS NOT NULL
    GROUP BY WardId
    ORDER BY COUNT(Id) DESC
);

-- Question 14 — Consultants with the Maximum Salary
SELECT [Name], Salary
FROM Consultants
WHERE Salary = (SELECT MAX(Salary) FROM Consultants);

-- Question 15 — Patients Who Received Medication
SELECT Id, [Name]
FROM Patients
WHERE Id IN (SELECT PatientId FROM DrugAdministrations);

-- Question 16 — Patients Who Never Received Medication
SELECT Id, [Name]
FROM Patients
WHERE Id NOT IN (SELECT PatientId FROM DrugAdministrations );

-- Question 17 — Count Medication Administrations per Patient
SELECT 
    P.Id,
    P.[Name],
    (SELECT COUNT(*) FROM DrugAdministrations DA WHERE DA.PatientId = P.Id) AS AdministrationCount
FROM Patients P;

-- Question 18 — Total Medication Quantity per Patient
SELECT 
    P.Id,
    P.[Name],
    ISNULL((SELECT SUM(Quantity) FROM DrugAdministrations DA WHERE DA.PatientId = P.Id), 0) AS TotalQuantity
FROM Patients P;

-- Question 19 — Derived Table for Consultant Salaries
SELECT C.[Name], C.Salary
FROM Consultants C
CROSS JOIN (
    SELECT AVG(Salary) AS AvgSalary
    FROM Consultants
) AS AvgTable
WHERE C.Salary > AvgTable.AvgSalary;

-- Question 20 — Patients with Above-Average Medication Quantity
SELECT 
    P.[Name],
    SUM(DA.Quantity) AS TotalQuantity
FROM Patients P
INNER JOIN DrugAdministrations DA ON P.Id = DA.PatientId
GROUP BY P.Id, P.[Name]
HAVING SUM(DA.Quantity) > (
    SELECT AVG(TotalQty)
    FROM (
        SELECT SUM(Quantity) AS TotalQty
        FROM DrugAdministrations
        GROUP BY PatientId
    ) AS PatientTotals
);


-- ====================================================================================
-- SELECT INTO (Questions 21 - 30)
-- ====================================================================================

-- Question 21 — Create a Patient new table 
SELECT *
INTO PatientsBackup
FROM Patients;

-- Question 22 — Create a Basic Patient Information Table
SELECT Id, [Name], DOB
INTO BasicPatientInfo
FROM Patients;

-- Question 23 — Create a Consultant Salary Report
SELECT Id, [Name], Salary
INTO ConsultantSalaryReport
FROM Consultants;

-- Question 24 — Create a Patient-Ward Report
SELECT 
    P.Id AS PatientId,
    P.[Name] AS PatientName,
    W.[Name] AS WardName
INTO PatientWardReport
FROM Patients P
LEFT JOIN Wards W ON P.WardId = W.Id;

-- Question 25 — Create a Patient-Consultant Report
SELECT 
    P.[Name] AS PatientName,
    C.[Name] AS ConsultantName
INTO PatientConsultantReport
FROM Patients P
INNER JOIN PatientConsultantAssignments PCA ON P.Id = PCA.PatientId
INNER JOIN Consultants C ON PCA.ConsultantId = C.Id;

-- Question 26 — Create a High-Salary Consultant Table
SELECT *
INTO HighSalaryConsultants
FROM Consultants
WHERE Salary > 50000;

-- Question 27 — Create a Young Patients Table
SELECT *
INTO YoungPatients
FROM Patients
WHERE DOB > '2000-01-01';

-- Question 28 — Create a High-Salary Nurse Report
SELECT 
    N.Number AS NurseId,
    N.[Name] AS NurseName,
    N.Salary,
    W.[Name] AS WardName
INTO HighSalaryNurseReport
FROM Nurses N
INNER JOIN Wards W ON N.ServesInWardId = W.Id
WHERE N.Salary > 30000;

-- Question 29 — Create a Ward Patient Summary
SELECT 
    W.[Name] AS WardName,
    COUNT(P.Id) AS PatientCount
INTO WardPatientSummary
FROM Wards W
LEFT JOIN Patients P ON W.Id = P.WardId
GROUP BY W.Id, W.[Name];

-- Question 30 — Create a Patient Medication Summary
SELECT 
    P.[Name] AS PatientName,
    ISNULL(SUM(DA.Quantity), 0) AS TotalQuantity
INTO PatientMedicationSummary
FROM Patients P
LEFT JOIN DrugAdministrations DA ON P.Id = DA.PatientId
GROUP BY P.Id, P.[Name];
GO


-- ====================================================================================

-- Question 31 — Calculate Patient Age (Scalar Function)
CREATE FUNCTION CalculatePatientAge (@DOB DATE)
RETURNS INT
AS
BEGIN
    RETURN DATEDIFF(YEAR, @DOB, GETDATE());
END;
GO

-- Question 32 — Calculate Annual Salary (Scalar Function)
CREATE FUNCTION CalculateAnnualSalary (@MonthlySalary DECIMAL(18,2))
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN @MonthlySalary * 12;
END;
GO

-- Question 33 — Calculate Medication Cost (Scalar Function)
CREATE FUNCTION dbo.CalculateMedicationCost (@Quantity INT, @UnitPrice DECIMAL(18,2))
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN @Quantity * @UnitPrice;
END;
GO

-- Question 34 — Get Patients by Ward (Inline TVF)
CREATE FUNCTION dbo.GetPatientsByWard (@WardId INT)
RETURNS TABLE
AS
RETURN (
    SELECT Id, [Name], DOB, WardId
    FROM Patients
    WHERE WardId = @WardId
);
GO

-- Question 35 — Get Consultants by Minimum Salary (Inline TVF)
CREATE FUNCTION dbo.GetConsultantsByMinimumSalary (@MinSalary DECIMAL(18,2))
RETURNS TABLE
AS
RETURN (
    SELECT Id, [Name], Salary
    FROM Consultants
    WHERE Salary >= @MinSalary
);
GO

-- Question 36 — Get Patients with Their Ward (Inline TVF)
CREATE FUNCTION dbo.GetPatientsWithWard (@WardId INT)
RETURNS TABLE
AS
RETURN (
    SELECT 
        P.Id AS PatientId,
        P.[Name] AS PatientName,
        W.[Name] AS WardName
    FROM Patients P
    INNER JOIN Wards W ON P.WardId = W.Id
    WHERE W.Id = @WardId
);
GO

-- Question 37 — Get Patients Above a Specific Age (Multi-Statement TVF)
CREATE FUNCTION dbo.GetPatientsWithAge (@MinAge INT)
RETURNS @Result TABLE (
    PatientId INT,
    PatientName VARCHAR(100),
    DOB DATE,
    Age INT
)
AS
BEGIN
    INSERT INTO @Result (PatientId, PatientName, DOB, Age)
    SELECT 
        Id,
        [Name],
        DOB,
        dbo.CalculatePatientAge(DOB)
    FROM Patients
    WHERE dbo.CalculatePatientAge(DOB) >= @MinAge;

    RETURN;
END;
GO

-- Question 38 — Get Patient Medication Summary (Multi-Statement TVF)
CREATE FUNCTION dbo.GetPatientMedicationSummary (@PatientId INT)
RETURNS @Summary TABLE (
    PatientId INT,
    TotalQuantity INT,
    AdministrationCount INT
)
AS
BEGIN
    INSERT INTO @Summary (PatientId, TotalQuantity, AdministrationCount)
    SELECT 
        @PatientId,
        ISNULL(SUM(Quantity), 0),
        COUNT(*)
    FROM DrugAdministrations
    WHERE PatientId = @PatientId;

    RETURN;
END;
GO

-- Question 39 — Classify Consultant Salaries (Multi-Statement TVF)
CREATE FUNCTION dbo.ClassifyConsultantSalaries (@MinSalary DECIMAL(18,2))
RETURNS @Result TABLE (
    ConsultantId INT,
    ConsultantName VARCHAR(100),
    Salary DECIMAL(18,2),
    SalaryClass VARCHAR(20)
)
AS
BEGIN
    INSERT INTO @Result (ConsultantId, ConsultantName, Salary, SalaryClass)
    SELECT 
        Id,
        [Name],
        Salary,
        CASE 
            WHEN Salary >= 60000 THEN 'High'
            WHEN Salary >= 40000 THEN 'Medium'
            ELSE 'Low'
        END
    FROM Consultants
    WHERE Salary >= @MinSalary;

    RETURN;
END;
GO


-- ====================================================================================


-- Question 40 — Patient Medication Statistics
SELECT 
    P.[Name] AS PatientName,
    COUNT(DA.PatientId) AS AdministrationCount,
    ISNULL(SUM(DA.Quantity), 0) AS TotalQuantity,
    ISNULL(AVG(CAST(DA.Quantity AS DECIMAL(10,2))), 0) AS AvgQuantity
FROM Patients P
LEFT JOIN DrugAdministrations DA ON P.Id = DA.PatientId
GROUP BY P.Id, P.[Name];

-- Question 41 — Above-Average Wards
SELECT 
    W.[Name] AS WardName,
    COUNT(P.Id) AS PatientCount
FROM Wards W
LEFT JOIN Patients P ON W.Id = P.WardId
GROUP BY W.Id, W.[Name]
HAVING COUNT(P.Id) > (
    SELECT AVG(CAST(WardCount AS DECIMAL(10,2)))
    FROM (
        SELECT COUNT(P2.Id) AS WardCount
        FROM Wards W2
        LEFT JOIN Patients P2 ON W2.Id = P2.WardId
        GROUP BY W2.Id
    ) AS WardCounts
);

-- Question 42 — Create a High-Activity Patient Report
SELECT 
    P.Id AS PatientId,
    P.[Name] AS PatientName,
    COUNT(DA.PatientId) AS AdministrationCount
INTO HighActivityPatientReport
FROM Patients P
INNER JOIN DrugAdministrations DA ON P.Id = DA.PatientId
GROUP BY P.Id, P.[Name]
HAVING COUNT(DA.PatientId) > 5;

-- Question 43 — Create a Consultant Salary Report Using a Scalar Function
SELECT 
    [Name] AS ConsultantName,
    Salary AS MonthlySalary,
    dbo.CalculateAnnualSalary(Salary) AS AnnualSalary
INTO ConsultantAnnualSalaryReport
FROM Consultants;

-- Question 44 — Use an Inline TVF with a Filter
SELECT Id, [Name], Salary
FROM dbo.GetConsultantsByMinimumSalary(50000)
WHERE [Name] LIKE 'A%';

-- Question 45 — Use a Multi-Statement TVF
SELECT PatientId, PatientName, DOB, Age
FROM dbo.GetPatientsWithAge(30)
ORDER BY Age DESC;

-- Question 46 — Final Hospital Patient Summary
SELECT 
    P.Id AS PatientId,
    P.[Name] AS PatientName,
    W.[Name] AS WardName,
    dbo.CalculatePatientAge(P.DOB) AS PatientAge,
    COUNT(DA.PatientId) AS AdministrationCount,
    ISNULL(SUM(DA.Quantity), 0) AS TotalMedicationQuantity
FROM Patients P
LEFT JOIN Wards W ON P.WardId = W.Id
LEFT JOIN DrugAdministrations DA ON P.Id = DA.PatientId
GROUP BY P.Id, P.[Name], W.[Name], P.DOB;
GO