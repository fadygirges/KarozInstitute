-- ============================================================
-- سكريبت إنشاء قاعدة بيانات معهد الكاروز
-- KarozInstitute Database Script
-- ============================================================

USE master;
GO

-- إنشاء قاعدة البيانات إن لم تكن موجودة
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'KarozDB')
BEGIN
    CREATE DATABASE KarozDB;
    PRINT 'تم إنشاء قاعدة البيانات KarozDB';
END
GO

USE KarozDB;
GO

-- ─── جدول المستخدمين ──────────────────────────────────────
CREATE TABLE Users (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(200) NOT NULL,
    Email NVARCHAR(256) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(MAX) NOT NULL,
    Role NVARCHAR(20) NOT NULL DEFAULT 'Student',
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);
GO

-- ─── جدول المراحل الدراسية ────────────────────────────────
CREATE TABLE Levels (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    OrderNumber INT NOT NULL
);
GO

-- ─── جدول الترمين ─────────────────────────────────────────
CREATE TABLE Terms (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    LevelId INT NOT NULL,
    TermNumber INT NOT NULL,
    CONSTRAINT FK_Terms_Levels FOREIGN KEY (LevelId)
        REFERENCES Levels(Id) ON DELETE CASCADE
);
GO

-- ─── جدول الطلاب ──────────────────────────────────────────
CREATE TABLE Students (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL UNIQUE,
    FullName NVARCHAR(200) NOT NULL,
    Age INT NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    LevelId INT NOT NULL,
    TermId INT NOT NULL,
    EnrollmentDate DATETIME2 NOT NULL,
    Status NVARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT FK_Students_Users FOREIGN KEY (UserId)
        REFERENCES Users(Id) ON DELETE CASCADE,
    CONSTRAINT FK_Students_Levels FOREIGN KEY (LevelId)
        REFERENCES Levels(Id),
    CONSTRAINT FK_Students_Terms FOREIGN KEY (TermId)
        REFERENCES Terms(Id)
);
GO

-- ─── جدول المواد ──────────────────────────────────────────
CREATE TABLE Subjects (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    TermId INT NOT NULL,
    LevelId INT NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    CONSTRAINT FK_Subjects_Terms FOREIGN KEY (TermId)
        REFERENCES Terms(Id),
    CONSTRAINT FK_Subjects_Levels FOREIGN KEY (LevelId)
        REFERENCES Levels(Id)
);
GO

-- ─── جدول الكويزات ────────────────────────────────────────
CREATE TABLE Quizzes (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    SubjectId INT NOT NULL,
    TermId INT NOT NULL,
    LevelId INT NOT NULL,
    Title NVARCHAR(300) NOT NULL,
    TotalMark DECIMAL(10,2) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_Quizzes_Subjects FOREIGN KEY (SubjectId) REFERENCES Subjects(Id),
    CONSTRAINT FK_Quizzes_Terms FOREIGN KEY (TermId) REFERENCES Terms(Id),
    CONSTRAINT FK_Quizzes_Levels FOREIGN KEY (LevelId) REFERENCES Levels(Id)
);
GO

-- ─── جدول الأسئلة ─────────────────────────────────────────
CREATE TABLE Questions (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    QuizId INT NOT NULL,
    QuestionText NVARCHAR(MAX) NOT NULL,
    QuestionType NVARCHAR(50) NOT NULL, -- MultipleChoice | TrueFalse | Essay
    Marks DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Questions_Quizzes FOREIGN KEY (QuizId)
        REFERENCES Quizzes(Id) ON DELETE CASCADE
);
GO

-- ─── جدول خيارات الأسئلة ──────────────────────────────────
CREATE TABLE QuestionOptions (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    QuestionId INT NOT NULL,
    OptionText NVARCHAR(500) NOT NULL,
    IsCorrect BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Options_Questions FOREIGN KEY (QuestionId)
        REFERENCES Questions(Id) ON DELETE CASCADE
);
GO

-- ─── جدول نتائج الطلاب في الكويزات ───────────────────────
CREATE TABLE StudentQuizResults (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    QuizId INT NOT NULL,
    TotalScore DECIMAL(10,2) NOT NULL DEFAULT 0,
    IsGraded BIT NOT NULL DEFAULT 0,
    SubmittedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_QuizResults_Students FOREIGN KEY (StudentId)
        REFERENCES Students(Id) ON DELETE CASCADE,
    CONSTRAINT FK_QuizResults_Quizzes FOREIGN KEY (QuizId)
        REFERENCES Quizzes(Id)
);
GO

-- ─── جدول إجابات الطلاب ───────────────────────────────────
CREATE TABLE StudentAnswers (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    QuestionId INT NOT NULL,
    AnswerText NVARCHAR(MAX) NOT NULL,
    IsCorrect BIT NULL, -- NULL للمقالي قبل التصحيح
    MarksObtained DECIMAL(10,2) NOT NULL DEFAULT 0,
    CONSTRAINT FK_Answers_Students FOREIGN KEY (StudentId)
        REFERENCES Students(Id) ON DELETE CASCADE,
    CONSTRAINT FK_Answers_Questions FOREIGN KEY (QuestionId)
        REFERENCES Questions(Id)
);
GO

-- ─── جدول نتائج الترم ─────────────────────────────────────
CREATE TABLE TermResults (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    TermId INT NOT NULL,
    TotalScore DECIMAL(10,2) NOT NULL DEFAULT 0,
    Status NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_TermResults_Students FOREIGN KEY (StudentId)
        REFERENCES Students(Id) ON DELETE CASCADE,
    CONSTRAINT FK_TermResults_Terms FOREIGN KEY (TermId)
        REFERENCES Terms(Id)
);
GO

-- ─── جدول النتائج السنوية ─────────────────────────────────
CREATE TABLE YearResults (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL,
    LevelId INT NOT NULL,
    Term1Score DECIMAL(10,2) NOT NULL DEFAULT 0,
    Term2Score DECIMAL(10,2) NOT NULL DEFAULT 0,
    FinalScore DECIMAL(10,2) NOT NULL DEFAULT 0,
    FinalDecision NVARCHAR(20) NOT NULL DEFAULT 'Pending',
    CreatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT FK_YearResults_Students FOREIGN KEY (StudentId)
        REFERENCES Students(Id) ON DELETE CASCADE,
    CONSTRAINT FK_YearResults_Levels FOREIGN KEY (LevelId)
        REFERENCES Levels(Id)
);
GO

-- ─── جدول الخريجين ────────────────────────────────────────
CREATE TABLE Graduates (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    StudentId INT NOT NULL UNIQUE,
    GraduationDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    Notes NVARCHAR(500) NOT NULL DEFAULT '',
    CONSTRAINT FK_Graduates_Students FOREIGN KEY (StudentId)
        REFERENCES Students(Id) ON DELETE CASCADE
);
GO

-- ============================================================
-- البيانات الأولية (Seed Data)
-- ============================================================

-- المراحل الدراسية
INSERT INTO Levels (Name, OrderNumber) VALUES
(N'سنة أولى كاروز', 1),
(N'سنة ثانية كاروز', 2),
(N'سنة ثالثة كاروز', 3),
(N'سنة رابعة كاروز', 4),
(N'سنة خامسة كاروز', 5);
GO

-- الترمين لكل مرحلة
INSERT INTO Terms (LevelId, TermNumber)
SELECT Id, 1 FROM Levels UNION ALL
SELECT Id, 2 FROM Levels
ORDER BY LevelId, TermNumber;
GO

-- المواد الدراسية
-- سنة أولى - ترم 1
INSERT INTO Subjects (LevelId, TermId, Name)
SELECT l.Id, t.Id, s.Name
FROM Levels l
JOIN Terms t ON t.LevelId = l.Id AND t.TermNumber = 1
CROSS JOIN (VALUES
    (N'بانوراما العهد القديم'),
    (N'بانوراما العهد الجديد'),
    (N'كيف وصل الكتاب المقدس'),
    (N'استحالة تحريف الكتاب المقدس'),
    (N'معجزة الأصم'),
    (N'معجزة المفلوج'),
    (N'الوحدانية والثالوث'),
    (N'جغرافيا 1')
) AS s(Name)
WHERE l.OrderNumber = 1;

-- سنة أولى - ترم 2
INSERT INTO Subjects (LevelId, TermId, Name)
SELECT l.Id, t.Id, s.Name
FROM Levels l
JOIN Terms t ON t.LevelId = l.Id AND t.TermNumber = 2
CROSS JOIN (VALUES
    (N'تاريخ 1'), (N'راعوث'), (N'مار مرقس'),
    (N'خروف الفصح'), (N'الحية النحاسية'), (N'عيد الفصح والفطير')
) AS s(Name)
WHERE l.OrderNumber = 1;
GO

-- المستخدم الأدمن الافتراضي
-- كلمة المرور: Admin@123456 (مشفرة بـ BCrypt)
INSERT INTO Users (FullName, Email, PasswordHash, Role)
VALUES (
    N'مدير النظام',
    'admin@karoz.com',
    '$2a$11$placeholder_hash_replace_with_bcrypt', -- يُنشأ تلقائياً من EF Seed
    'Admin'
);
GO

PRINT N'✅ تم إنشاء قاعدة البيانات بنجاح!';
GO
