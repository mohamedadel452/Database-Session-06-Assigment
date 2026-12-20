USE Hospital;
GO

-- ====================================================================================
-- INNER JOIN
-- ====================================================================================

-- Question 1: Display every patient together with the name of the ward they belong to.
SELECT 
    P.[Name] AS PatientName,
    W.[Name] AS WardName
FROM Patients P
INNER JOIN Wards W ON P.WardId = W.Id;

-- Question 2: Display every drug administration together with the patient's name and the administered drug code.
SELECT 
    P.[Name] AS PatientName,
    DA.DrugCode,
    DA.NurseId,
    DA.Dosage,
    DA.[DATE],
    DA.[Time],
    DA.Quantity
    FROM DrugAdministrations DA
INNER JOIN Patients P ON DA.PatientId = P.Id;

-- Question 3: Display every patient together with the consultant who examined them.
SELECT 
    P.[Name] AS PatientName,
    C.[Name] AS ConsultantName
FROM Patients P
INNER JOIN PatientExaminations PE ON P.Id = PE.PatientId
INNER JOIN Consultants C ON PE.ConsultantId = C.Id;


-- ====================================================================================
-- LEFT JOIN
-- ====================================================================================

-- Question 4: Display every patient together with their ward, including patients who are not assigned to a ward.
SELECT 
    P.[Name] AS PatientName,
    W.[Name] AS WardName
FROM Patients P
LEFT JOIN Wards W ON P.WardId = W.Id;

-- Question 5: Display every ward together with its patients, including wards that currently have no patients.
SELECT 
    W.[Name] AS WardName,
    P.[Name] AS PatientName
FROM Wards W
LEFT JOIN Patients P ON W.Id = P.WardId;

-- Question 6: Display every consultant together with the patients they examined, including consultants who have not examined any patient.
SELECT 
    C.[Name] AS ConsultantName,
    P.[Name] AS PatientName
FROM Consultants C
LEFT JOIN PatientExaminations PE ON C.Id = PE.ConsultantId
LEFT JOIN Patients P ON PE.PatientId = P.Id;


-- ====================================================================================
-- RIGHT JOIN
-- ====================================================================================

-- Question 7: Display every ward together with the patients assigned to it, including wards that have no patients.
SELECT 
    W.[Name] AS WardName,
    P.[Name] AS PatientName
FROM Patients P
RIGHT JOIN Wards W ON P.WardId = W.Id;

-- Question 8: Display every consultant together with their patient assignments, including consultants who have no assignments.
SELECT 
    C.[Name] AS ConsultantName,
    PCA.PatientId
FROM PatientConsultantAssignments PCA
RIGHT JOIN Consultants C ON PCA.ConsultantId = C.Id;


-- ====================================================================================
-- FULL JOIN
-- ====================================================================================

-- Question 9: Display all patients and all wards, including patients without a ward and wards without patients.
SELECT 
    P.[Name] AS PatientName,
    W.[Name] AS WardName
FROM Patients P
FULL OUTER JOIN Wards W ON P.WardId = W.Id;

-- Question 10: Display all consultants and their patient assignments, including consultants without assignments and assignments without consultants.
SELECT 
    C.[Name] AS ConsultantName,
    PCA.PatientId
FROM Consultants C
FULL OUTER JOIN PatientConsultantAssignments PCA ON C.Id = PCA.ConsultantId;


-- ====================================================================================
-- SELF JOIN
-- ====================================================================================

-- Question 11: Display every nurse together with the name of their manager.
SELECT 
    N.[Name] AS NurseName,
    M.[Name] AS ManagerName
FROM Nurses N
lEFT JOIN Nurses M ON N.ManagerId = M.Number;

-- Question 12: Display only nurses who have a manager.
SELECT 
    N.[Name] AS NurseName,
    M.[Name] AS ManagerName
FROM Nurses N
INNER JOIN Nurses M ON N.ManagerId = M.Number;

-- Question 13: Display every manager together with the nurses they manage.
SELECT 
    M.[Name] AS ManagerName,
    N.[Name] AS NurseName
FROM Nurses M
INNER JOIN Nurses N ON M.Number = N.ManagerId;


-- ====================================================================================
-- CROSS JOIN
-- ====================================================================================

-- Question 14: Generate every possible combination of patients and consultants.
SELECT 
    P.[Name] AS PatientName,
    C.[Name] AS ConsultantName
FROM Patients P
CROSS JOIN Consultants C;

-- Question 15: Generate every possible combination of wards and consultants.
SELECT 
    W.[Name] AS WardName,
    C.[Name] AS ConsultantName
FROM Wards W
CROSS JOIN Consultants C;


-- ====================================================================================
-- MULTIPLE JOINS
-- ====================================================================================

-- Question 16: Display each patient's name, ward, and consultant who examined the patient.
SELECT 
    P.[Name] AS PatientName,
    W.[Name] AS WardName,
    C.[Name] AS ConsultantName
FROM Patients P
INNER JOIN Wards W ON P.WardId = W.Id
INNER JOIN PatientExaminations PE ON P.Id = PE.PatientId
INNER JOIN Consultants C ON PE.ConsultantId = C.Id;

-- Question 17: Display each patient's name, the nurse who administered the drug, and the drug code.
SELECT 
    P.[Name] AS PatientName,
    N.[Name] AS NurseName,
    DA.DrugCode
FROM DrugAdministrations DA
INNER JOIN Patients P ON DA.PatientId = P.Id
INNER JOIN Nurses N ON DA.NurseId = N.Number;

-- Question 18: Display each patient, their ward, the nurse who administered the drug, and the drug dosage.
SELECT 
    P.[Name] AS PatientName,
    W.[Name] AS WardName,
    N.[Name] AS NurseName,
    DA.Dosage
FROM DrugAdministrations DA
INNER JOIN Patients P ON DA.PatientId = P.Id
INNER JOIN Wards W ON P.WardId = W.Id
INNER JOIN Nurses N ON DA.NurseId = N.Number;

-- Question 19: Display the patient name, consultant name, and ward name for every patient who has been examined by a consultant.
SELECT 
    P.[Name] AS PatientName,
    C.[Name] AS ConsultantName,
    W.[Name] AS WardName
FROM PatientExaminations PE
INNER JOIN Patients P ON PE.PatientId = P.Id
INNER JOIN Consultants C ON PE.ConsultantId = C.Id
INNER JOIN Wards W ON P.WardId = W.Id;

-- Question 20: Display the patient name, nurse name, drug code, dosage, administration date, and administration time.
SELECT 
    P.[Name] AS PatientName,
    N.[Name] AS NurseName,
    DA.DrugCode,
    DA.Dosage,
    DA.[DATE] AS AdministrationDate,
    DA.[Time] AS AdministrationTime
FROM DrugAdministrations DA
INNER JOIN Patients P ON DA.PatientId = P.Id
INNER JOIN Nurses N ON DA.NurseId = N.Number;


-- ====================================================================================
-- RANKING FUNCTIONS
-- ====================================================================================

-- Question 21: Assign a unique row number to every consultant based on salary, starting with the highest-paid consultant.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    ROW_NUMBER() OVER (ORDER BY Salary DESC) AS RowNum
FROM Consultants;

-- Question 22: Assign a unique row number to every consultant based on salary, starting with the lowest-paid consultant.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    ROW_NUMBER() OVER (ORDER BY Salary ASC) AS RowNum
FROM Consultants;

-- Question 23: Assign a unique row number to every consultant based on salary. If two consultants have the same salary, order them alphabetically by name.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    ROW_NUMBER() OVER (ORDER BY Salary DESC, [Name] ASC) AS RowNum
FROM Consultants;

-- Question 24: Rank all consultants based on salary, with the highest salary receiving rank 1.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
FROM Consultants;

-- Question 25: Rank all consultants based on salary from lowest to highest.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    RANK() OVER (ORDER BY Salary ASC) AS SalaryRank
FROM Consultants;

-- Question 26: Display each consultant's salary rank and sort the result from the highest salary to the lowest.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    RANK() OVER (ORDER BY Salary DESC) AS SalaryRank
FROM Consultants
ORDER BY Salary DESC;

-- Question 27: Assign a dense rank to every consultant based on salary, with the highest salary receiving rank 1.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    DENSE_RANK() OVER (ORDER BY Salary DESC) AS DenseSalaryRank
FROM Consultants;

-- Question 28: Display the salary and dense rank of every consultant, sorted by salary from highest to lowest.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    DENSE_RANK() OVER (ORDER BY Salary DESC) AS DenseSalaryRank
FROM Consultants
ORDER BY Salary DESC;

-- Question 29: Display the consultant name, salary, RANK, and DENSE_RANK so you can compare how ties are handled.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    RANK() OVER (ORDER BY Salary DESC) AS SalaryRank,
    DENSE_RANK() OVER (ORDER BY Salary DESC) AS DenseSalaryRank
FROM Consultants;

-- Question 30: Divide all consultants into two salary groups, with the highest-paid consultants placed in the first group.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    NTILE(2) OVER (ORDER BY Salary DESC) AS SalaryGroup
FROM Consultants;

-- Question 31: Divide all consultants into three approximately equal salary groups.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    NTILE(3) OVER (ORDER BY Salary DESC) AS SalaryGroup
FROM Consultants;

-- Question 32: Divide all consultants into four salary groups and display the highest-paid group first.
SELECT 
    [Name] AS ConsultantName,
    Salary,
    NTILE(4) OVER (ORDER BY Salary DESC) AS SalaryGroup
FROM Consultants
ORDER BY SalaryGroup ASC, Salary DESC;

-- Question 33: Rank nurses by salary within each ward. The ranking should start from 1 for every ward.
SELECT 
    [Name] AS NurseName,
    ServesInWardId AS WardId,
    Salary,
    RANK() OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS WardSalaryRank
FROM Nurses;

-- Question 34: Assign a unique row number to nurses based on salary within each ward.
SELECT 
    [Name] AS NurseName,
    ServesInWardId AS WardId,
    Salary,
    ROW_NUMBER() OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS WardRowNum
FROM Nurses;

-- Question 35: Assign a dense salary rank to nurses within each ward. Nurses with the same salary should have the same rank.
SELECT 
    [Name] AS NurseName,
    ServesInWardId AS WardId,
    Salary,
    DENSE_RANK() OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS WardDenseRank
FROM Nurses;

-- Question 36: Divide the nurses in each ward into two salary groups.
SELECT 
    [Name] AS NurseName,
    ServesInWardId AS WardId,
    Salary,
    NTILE(2) OVER (PARTITION BY ServesInWardId ORDER BY Salary DESC) AS WardSalaryGroup
FROM Nurses;

-- Question 37: Display every nurse together with their ward and salary rank within that ward.
SELECT 
    N.[Name] AS NurseName,
    W.[Name] AS WardName,
    Salary,
    RANK() OVER (PARTITION BY N.ServesInWardId ORDER BY N.Salary DESC) AS WardSalaryRank
FROM Nurses N
INNER JOIN Wards W ON N.ServesInWardId = W.Id;

-- Question 38: Display every patient, their ward, and the salary rank of the consultant who examined them among all consultants.
SELECT 
    P.[Name] AS PatientName,
    W.[Name] AS WardName,
    C.[Name] AS ConsultantName,
    RANK() OVER (ORDER BY C.Salary DESC) AS ConsultantSalaryRank
FROM Patients P
INNER JOIN Wards W ON P.WardId = W.Id
INNER JOIN PatientExaminations PE ON P.Id = PE.PatientId
INNER JOIN Consultants C ON PE.ConsultantId = C.Id;

-- Question 39: Display every patient, the nurse who administered their medication, the drug dosage, and the nurse's salary rank within their ward.
SELECT 
    P.[Name] AS PatientName,
    N.[Name] AS NurseName,
    DA.Dosage,
    RANK() OVER (PARTITION BY N.ServesInWardId ORDER BY N.Salary DESC) AS NurseSalaryRankInWard
FROM DrugAdministrations DA
INNER JOIN Patients P ON DA.PatientId = P.Id
INNER JOIN Nurses N ON DA.NurseId = N.Number;
GO