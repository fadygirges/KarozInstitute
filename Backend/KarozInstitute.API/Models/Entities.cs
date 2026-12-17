// ============================================================
// Models/Entities.cs - نسخة نهائية محدّثة
// يدعم: Phone بدل Email-only, AdminLevel, Pending, StudentCode
// ============================================================

namespace KarozInstitute.API.Models;

// ─── نموذج المستخدم ───────────────────────────────────────
public class User
{
    public int Id { get; set; }
    public string FullName { get; set; } = string.Empty;

    /// <summary>رقم الهاتف - معرّف الدخول الأساسي</summary>
    public string Phone { get; set; } = string.Empty;

    /// <summary>إيميل داخلي مولّد: phone@karoz.app</summary>
    public string Email { get; set; } = string.Empty;

    public string PasswordHash { get; set; } = string.Empty;

    /// <summary>SuperAdmin | Admin | Student | Pending</summary>
    public string Role { get; set; } = "Pending";

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    public Student? Student { get; set; }
    public ICollection<AdminLevel> AdminLevels { get; set; } = new List<AdminLevel>();
}

/// <summary>جدول ربط الأدمن بالمراحل التي يشرف عليها</summary>
public class AdminLevel
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public int LevelId { get; set; }

    public User User { get; set; } = null!;
    public Level Level { get; set; } = null!;
}

// ─── نموذج الطالب ────────────────────────────────────────
public class Student
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string? StudentCode { get; set; }
    public int LevelId { get; set; }
    public int TermId { get; set; }
    public DateTime EnrollmentDate { get; set; }

    /// <summary>Active | Pending | Failed | Repeated | Graduated</summary>
    public string Status { get; set; } = "Pending";

    // Navigation
    public User User { get; set; } = null!;
    public Level Level { get; set; } = null!;
    public Term Term { get; set; } = null!;
    public ICollection<StudentQuizResult> QuizResults { get; set; } = new List<StudentQuizResult>();
    public ICollection<StudentAnswer> Answers { get; set; } = new List<StudentAnswer>();
    public ICollection<TermResult> TermResults { get; set; } = new List<TermResult>();
    public ICollection<YearResult> YearResults { get; set; } = new List<YearResult>();
    public Graduate? Graduate { get; set; }
}

// ─── نموذج المرحلة الدراسية ──────────────────────────────
public class Level
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public int OrderNumber { get; set; }

    // Navigation
    public ICollection<Term> Terms { get; set; } = new List<Term>();
    public ICollection<Subject> Subjects { get; set; } = new List<Subject>();
    public ICollection<Student> Students { get; set; } = new List<Student>();
    public ICollection<AdminLevel> AdminLevels { get; set; } = new List<AdminLevel>();
}

// ─── نموذج الترم ──────────────────────────────────────────
public class Term
{
    public int Id { get; set; }
    public int LevelId { get; set; }
    public int TermNumber { get; set; }

    public Level Level { get; set; } = null!;
    public ICollection<Subject> Subjects { get; set; } = new List<Subject>();
    public ICollection<Quiz> Quizzes { get; set; } = new List<Quiz>();
    public ICollection<Student> Students { get; set; } = new List<Student>();
}

// ─── نموذج المادة ─────────────────────────────────────────
public class Subject
{
    public int Id { get; set; }
    public int TermId { get; set; }
    public int LevelId { get; set; }
    public string Name { get; set; } = string.Empty;

    public Term Term { get; set; } = null!;
    public Level Level { get; set; } = null!;
    public ICollection<Quiz> Quizzes { get; set; } = new List<Quiz>();
}

// ─── نموذج الكويز ─────────────────────────────────────────
public class Quiz
{
    public int Id { get; set; }
    public int SubjectId { get; set; }
    public int TermId { get; set; }
    public int LevelId { get; set; }
    public string Title { get; set; } = string.Empty;
    public decimal TotalMark { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    /// <summary>وقت وتاريخ بدء الكويز - لا يستطيع الطالب الدخول قبله</summary>
    public DateTime StartAt { get; set; }

    /// <summary>وقت وتاريخ انتهاء الكويز - يُقفل تلقائياً بعده ولا يُحسب أي سؤال غير محلول</summary>
    public DateTime EndAt { get; set; }

    public Subject Subject { get; set; } = null!;
    public Term Term { get; set; } = null!;
    public Level Level { get; set; } = null!;
    public ICollection<Question> Questions { get; set; } = new List<Question>();
    public ICollection<StudentQuizResult> StudentResults { get; set; } = new List<StudentQuizResult>();
}

// ─── نموذج السؤال ─────────────────────────────────────────
public class Question
{
    public int Id { get; set; }
    public int QuizId { get; set; }
    public string QuestionText { get; set; } = string.Empty;

    /// <summary>MultipleChoice | TrueFalse | Essay</summary>
    public string QuestionType { get; set; } = string.Empty;
    public decimal Marks { get; set; }

    public Quiz Quiz { get; set; } = null!;
    public ICollection<QuestionOption> Options { get; set; } = new List<QuestionOption>();
    public ICollection<StudentAnswer> StudentAnswers { get; set; } = new List<StudentAnswer>();
}

public class QuestionOption
{
    public int Id { get; set; }
    public int QuestionId { get; set; }
    public string OptionText { get; set; } = string.Empty;
    public bool IsCorrect { get; set; }

    public Question Question { get; set; } = null!;
}

public class StudentQuizResult
{
    public int Id { get; set; }
    public int StudentId { get; set; }
    public int QuizId { get; set; }
    public decimal TotalScore { get; set; }
    public bool IsGraded { get; set; } = false;
    public DateTime SubmittedAt { get; set; } = DateTime.UtcNow;

    public Student Student { get; set; } = null!;
    public Quiz Quiz { get; set; } = null!;
}

public class StudentAnswer
{
    public int Id { get; set; }
    public int StudentId { get; set; }
    public int QuestionId { get; set; }
    public string AnswerText { get; set; } = string.Empty;
    public bool? IsCorrect { get; set; }
    public decimal MarksObtained { get; set; }

    public Student Student { get; set; } = null!;
    public Question Question { get; set; } = null!;
}

public class TermResult
{
    public int Id { get; set; }
    public int StudentId { get; set; }
    public int TermId { get; set; }
    public decimal TotalScore { get; set; }

    /// <summary>Pending | Failed | Repeated | Continued</summary>
    public string Status { get; set; } = "Pending";

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public Student Student { get; set; } = null!;
    public Term Term { get; set; } = null!;
}

public class YearResult
{
    public int Id { get; set; }
    public int StudentId { get; set; }
    public int LevelId { get; set; }
    public decimal Term1Score { get; set; }
    public decimal Term2Score { get; set; }
    public decimal FinalScore { get; set; }

    /// <summary>Pending | Passed | Repeated | Failed</summary>
    public string FinalDecision { get; set; } = "Pending";

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public Student Student { get; set; } = null!;
    public Level Level { get; set; } = null!;
}

public class Graduate
{
    public int Id { get; set; }
    public int StudentId { get; set; }
    public DateTime GraduationDate { get; set; } = DateTime.UtcNow;
    public string Notes { get; set; } = string.Empty;

    public Student Student { get; set; } = null!;
}
