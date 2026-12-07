USE Hospital;
GO

/* ===== Q1 — Clustered index on a copy of Patients ===== */
CREATE TABLE PatientIndexDemo (
    PatientId   INT           NOT NULL,
    PatientName NVARCHAR(100) NULL,
    DOB         DATE          NULL,
    WardId      INT           NULL
);

INSERT INTO PatientIndexDemo (PatientId, PatientName, DOB, WardId)
SELECT PatientId, Name, DOB, WardId
FROM Patients;

CREATE CLUSTERED INDEX CIX_PatientIndexDemo_PatientId
ON PatientIndexDemo (PatientId);
GO

/* ===== Q2 — Clustered index on a copy of Consultants ===== */
CREATE TABLE ConsultantIndexDemo (
    ConsultantId   INT           NOT NULL,
    ConsultantName NVARCHAR(100) NULL,
    Salary         DECIMAL(12,2) NULL
);

INSERT INTO ConsultantIndexDemo (ConsultantId, ConsultantName, Salary)
SELECT ConsultantId, Name, Salary
FROM Consultants;

CREATE CLUSTERED INDEX CIX_ConsultantIndexDemo_ConsultantId
ON ConsultantIndexDemo (ConsultantId);
GO

/* ===== Q3 — Nonclustered index on Patients.WardId ===== */
CREATE NONCLUSTERED INDEX IX_Patients_WardId
ON Patients (WardId);
GO

/* ===== Q4 — Nonclustered index on Consultants.Salary ===== */
CREATE NONCLUSTERED INDEX IX_Consultants_Salary
ON Consultants (Salary);
GO

/* ===== Q5 — Composite nonclustered index ===== */
CREATE NONCLUSTERED INDEX IX_DrugAdministrations_PatientId_DrugCode
ON DrugAdministrations (PatientId, DrugCode);
GO

/* ===== Q6 — Nonclustered index with included columns =====
   (different name from Q3, since an index on WardId already exists) */
CREATE NONCLUSTERED INDEX IX_Patients_WardId_Covering
ON Patients (WardId)
INCLUDE (Name, DOB);
GO

/* ===== Q7 — Unique index on consultant names ===== */
CREATE UNIQUE NONCLUSTERED INDEX UX_Consultants_Name
ON Consultants (Name);
GO

/* ===== Q8 — Composite unique index ===== */
CREATE TABLE PatientDrugAssignmentDemo (
    PatientId INT         NOT NULL,
    DrugCode  VARCHAR(20) NOT NULL,
    StartDate DATE        NULL
);

CREATE UNIQUE NONCLUSTERED INDEX UX_PatientDrugAssignmentDemo_Patient_Drug
ON PatientDrugAssignmentDemo (PatientId, DrugCode);
GO

/* ===== Q9 — Test the unique index ===== */
-- Valid row
INSERT INTO PatientDrugAssignmentDemo (PatientId, DrugCode, StartDate)
VALUES (1, 'D001', '2025-01-01');

-- Same PatientId + DrugCode, different date -> fails (duplicate key)
BEGIN TRY
    INSERT INTO PatientDrugAssignmentDemo (PatientId, DrugCode, StartDate)
    VALUES (1, 'D001', '2025-02-01');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER()  AS ErrorNumber,   -- 2601
           ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

/* ===== Q10 — Indexes on the Patients table ===== */
EXEC sp_helpindex 'Patients';
GO

/* ===== Q11 — All indexes in the database (system catalogs) ===== */
SELECT t.name      AS TableName,
       i.name      AS IndexName,
       i.type_desc AS IndexType
FROM sys.indexes AS i
JOIN sys.tables  AS t ON t.object_id = i.object_id
WHERE i.type > 0            -- skip heaps (no index)
ORDER BY t.name, i.name;
GO

/* ===== Q12 — Drop the index from Q4 ===== */
DROP INDEX IX_Consultants_Salary ON Consultants;
GO

/* ===== Q13 — Index for searches by WardId and DOB ===== */
CREATE NONCLUSTERED INDEX IX_Patients_WardId_DOB
ON Patients (WardId, DOB);
GO

/* ===== Q14 — Reporting index (covering) ===== */
CREATE NONCLUSTERED INDEX IX_DrugAdministrations_PatientId_Date_Covering
ON DrugAdministrations (PatientId, [Date])
INCLUDE (DrugCode, Dosage, Quantity);
GO
