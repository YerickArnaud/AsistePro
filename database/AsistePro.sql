-- ASISTEPRO - SQL Server. Se puede ejecutar varias veces sin romper nada.
IF DB_ID('AsistePro') IS NULL CREATE DATABASE AsistePro;
GO
USE AsistePro;
GO

IF OBJECT_ID('Control') IS NULL
CREATE TABLE Control(
    usuario nvarchar(128),
    fecha   datetime,
    accion  varchar(10),
    tabla   varchar(30)
);

IF OBJECT_ID('Curso') IS NULL
CREATE TABLE Curso(
    id_cur int IDENTITY(1,1) PRIMARY KEY,
    grado_cur nvarchar(30) NOT NULL,
    modalidad_cur nvarchar(50) NOT NULL,
    CONSTRAINT UQ_Curso UNIQUE (grado_cur, modalidad_cur)
);

IF OBJECT_ID('Estudiante') IS NULL
CREATE TABLE Estudiante(
    id_est int IDENTITY(1,1) PRIMARY KEY,
    nom_est nvarchar(80) NOT NULL,
    id_cur1 int NOT NULL FOREIGN KEY REFERENCES Curso(id_cur) ON DELETE CASCADE,
    CONSTRAINT UQ_Estudiante UNIQUE (id_cur1, nom_est)
);

IF OBJECT_ID('Registro') IS NULL
CREATE TABLE Registro(
    id_reg int IDENTITY(1,1) PRIMARY KEY,
    materia_reg nvarchar(60) NOT NULL,
    fecha_reg date NOT NULL,
    id_cur2 int NOT NULL FOREIGN KEY REFERENCES Curso(id_cur) ON DELETE CASCADE,
    CONSTRAINT UQ_Registro UNIQUE (id_cur2, materia_reg, fecha_reg)
);

IF OBJECT_ID('Asistencia') IS NULL
CREATE TABLE Asistencia(
    id_asi int IDENTITY(1,1) PRIMARY KEY,
    estado_asi varchar(10) NOT NULL
        CHECK (estado_asi IN ('Presente','Ausente','Excusa','Tardanza')),
    id_reg1 int NOT NULL FOREIGN KEY REFERENCES Registro(id_reg) ON DELETE CASCADE,
    id_est1 int NOT NULL FOREIGN KEY REFERENCES Estudiante(id_est),
    CONSTRAINT UQ_Asistencia UNIQUE (id_reg1, id_est1)
);
GO

-- Un trigger por tabla: guarda quién hizo insert, update o delete
CREATE OR ALTER TRIGGER T_Control_Curso ON Curso AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Control VALUES (SUSER_NAME(), GETDATE(),
        CASE WHEN EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted) THEN 'update'
             WHEN EXISTS(SELECT 1 FROM inserted) THEN 'insert' ELSE 'delete' END, 'Curso');
END
GO
CREATE OR ALTER TRIGGER T_Control_Estudiante ON Estudiante AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Control VALUES (SUSER_NAME(), GETDATE(),
        CASE WHEN EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted) THEN 'update'
             WHEN EXISTS(SELECT 1 FROM inserted) THEN 'insert' ELSE 'delete' END, 'Estudiante');
END
GO
CREATE OR ALTER TRIGGER T_Control_Registro ON Registro AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Control VALUES (SUSER_NAME(), GETDATE(),
        CASE WHEN EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted) THEN 'update'
             WHEN EXISTS(SELECT 1 FROM inserted) THEN 'insert' ELSE 'delete' END, 'Registro');
END
GO
CREATE OR ALTER TRIGGER T_Control_Asistencia ON Asistencia AFTER INSERT, UPDATE, DELETE AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Control VALUES (SUSER_NAME(), GETDATE(),
        CASE WHEN EXISTS(SELECT 1 FROM inserted) AND EXISTS(SELECT 1 FROM deleted) THEN 'update'
             WHEN EXISTS(SELECT 1 FROM inserted) THEN 'insert' ELSE 'delete' END, 'Asistencia');
END
GO

CREATE OR ALTER PROCEDURE ResumenRegistro @id_reg int AS
BEGIN
    SELECT estado_asi, COUNT(*) AS total FROM Asistencia
    WHERE id_reg1 = @id_reg GROUP BY estado_asi;
END
GO

-- Cursos iniciales (solo se insertan si no existen)
INSERT INTO Curso (grado_cur, modalidad_cur)
SELECT v.g, v.m FROM (VALUES
 (N'3ro',N'A'),(N'3ro',N'B'),(N'3ro',N'C'),
 (N'4to',N'Agropecuaria'),(N'4to',N'Acondicionamiento Físico'),(N'4to',N'Informática'),
 (N'5to',N'Agropecuaria'),(N'5to',N'Acondicionamiento Físico'),(N'5to',N'Informática'),
 (N'6to',N'Agropecuaria'),(N'6to',N'Acondicionamiento Físico'),(N'6to',N'Informática')
) v(g,m)
WHERE NOT EXISTS (SELECT 1 FROM Curso c WHERE c.grado_cur = v.g AND c.modalidad_cur = v.m);
GO

SELECT * FROM Curso;
