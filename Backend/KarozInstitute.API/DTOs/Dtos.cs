// ============================================================
// DTOs/Dtos.cs - محدّث مع دعم Pending وApprove
// ============================================================

namespace KarozInstitute.API.DTOs;

// ─── Auth DTOs ─────────────────────────────────────────────
public class RegisterDto
{
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string Role { get; set; } = "Pending";
    public string Phone { get; set; } = string.Empty;
    public string? StudentCode { get; set; }
    public int? LevelId { get; set; }
}

public class LoginDto
{
    public string? Email { get; set; }
    public string Phone { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}

public class AuthResponseDto
{
    public string Token { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public int? StudentId { get; set; }
    public List<int> AdminLevelIds { get; set; } = new();
}

// ─── Student DTOs ──────────────────────────────────────────
public class CreateStudentDto
{
    public string FullName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
    public string? StudentCode { get; set; }
    public int LevelId { get; set; }
    public int TermId { get; set; }
    public DateTime EnrollmentDate { get; set; }
}

public class UpdateStudentDto
{
    public string FullName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public int LevelId { get; set; }
    public int TermId { get; set; }
}

/// <summary>DTO لقبول الطالب وتحديد سنته الدراسية</summary>
public class ApproveStudentDto
{
    public int LevelId { get; set; }
    public int TermId { get; set; }
    public DateTime EnrollmentDate { get; set; } = DateTime.UtcNow;
}

public class StudentDto
{
    public int Id { get; set; }
    public int UserId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string? StudentCode { get; set; }
    public int LevelId { get; set; }
    public string LevelName { get; set; } = string.Empty;
    public int TermId { get; set; }
    public int TermNumber { get; set; }
    public DateTime EnrollmentDate { get; set; }
    public string Status { get; set; } = string.Empty;
    public bool IsPending { get; set; }
}

// ─── Level & Term DTOs ─────────────────────────────────────
public class LevelDto
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public int OrderNumber { get; set; }
    public List<TermDto> Terms { get; set; } = new();
}

public class CreateLevelDto
{
    public string Name { get; set; } = string.Empty;
    public int OrderNumber { get; set; }
}

public class TermDto
{
    public int Id { get; set; }
    public int LevelId { get; set; }
    public string LevelName { get; set; } = string.Empty;
    public int TermNumber { get; set; }
    public List<SubjectDto> Subjects { get; set; } = new();
}

// ─── Subject DTOs ──────────────────────────────────────────
public class SubjectDto
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public int LevelId { get; set; }
    public string LevelName { get; set; } = string.Empty;
    public int TermId { get; set; }
    public int TermNumber { get; set; }
}

public class CreateSubjectDto
{
    public int TermId { get; set; }
    public int LevelId { get; set; }
    public string Name { get; set; } = string.Empty;
}

// ─── Quiz DTOs ─────────────────────────────────────────────
public class CreateQuizDto
{
    public int SubjectId { get; set; }
    public int TermId { get; set; }
    public int LevelId { get; set; }
    public string Title { get; set; } = string.Empty;
    public decimal TotalMark { get; set; }

    /// <summary>تاريخ ووقت بدء الكويز</summary>
    public DateTime StartAt { get; set; }

    /// <summary>تاريخ ووقت انتهاء الكويز - يُقفل تلقائياً بعده</summary>
    public DateTime EndAt { get; set; }

    public List<CreateQuestionDto> Questions { get; set; } = new();
}

public class QuizDto
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string SubjectName { get; set; } = string.Empty;
    public string LevelName { get; set; } = string.Empty;
    public int LevelId { get; set; }
    public int TermId { get; set; }
    public int TermNumber { get; set; }
    public decimal TotalMark { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime StartAt { get; set; }
    public DateTime EndAt { get; set; }

    /// <summary>NotStarted | Active | Closed - يُحسب على السيرفر بمقارنة الوقت الحالي بـ StartAt/EndAt</summary>
    public string TimeStatus { get; set; } = string.Empty;

    public int SubmissionsCount { get; set; }
    public int PendingGradingCount { get; set; }
    public List<QuestionDto> Questions { get; set; } = new();
}

/// <summary>ملخص نتيجة طالب واحد في كويز - لشاشة الأدمن</summary>
public class QuizSubmissionSummaryDto
{
    public int StudentId { get; set; }
    public string StudentName { get; set; } = string.Empty;
    public decimal TotalScore { get; set; }
    public decimal MaxScore { get; set; }
    public bool IsGraded { get; set; }
    public bool HasEssay { get; set; }
    public DateTime SubmittedAt { get; set; }
}

public class CreateQuestionDto
{
    public string QuestionText { get; set; } = string.Empty;
    public string QuestionType { get; set; } = string.Empty;
    public decimal Marks { get; set; }
    public List<CreateOptionDto> Options { get; set; } = new();
}

public class QuestionDto
{
    public int Id { get; set; }
    public string QuestionText { get; set; } = string.Empty;
    public string QuestionType { get; set; } = string.Empty;
    public decimal Marks { get; set; }
    public List<OptionDto> Options { get; set; } = new();
}

public class CreateOptionDto
{
    public string OptionText { get; set; } = string.Empty;
    public bool IsCorrect { get; set; }
}

public class OptionDto
{
    public int Id { get; set; }
    public string OptionText { get; set; } = string.Empty;
    public bool IsCorrect { get; set; }
}

// ─── Quiz Submission DTOs ──────────────────────────────────
public class SubmitQuizDto
{
    public int QuizId { get; set; }
    public int StudentId { get; set; }
    public List<SubmitAnswerDto> Answers { get; set; } = new();
}

public class SubmitAnswerDto
{
    public int QuestionId { get; set; }
    public string AnswerText { get; set; } = string.Empty;
}

public class QuizResultDto
{
    public int QuizId { get; set; }
    public string QuizTitle { get; set; } = string.Empty;
    public decimal TotalScore { get; set; }
    public decimal MaxScore { get; set; }
    public bool HasEssayQuestions { get; set; }
    public List<AnswerResultDto> AnswerResults { get; set; } = new();
}

public class AnswerResultDto
{
    public int QuestionId { get; set; }
    public string QuestionText { get; set; } = string.Empty;
    public string QuestionType { get; set; } = string.Empty;
    public string AnswerGiven { get; set; } = string.Empty;
    public bool? IsCorrect { get; set; }
    public decimal MarksObtained { get; set; }
    public decimal MaxMarks { get; set; }
}

public class GradeEssayDto
{
    public int StudentId { get; set; }
    public int QuestionId { get; set; }
    public decimal MarksObtained { get; set; }
}

// ─── Term Result DTOs ──────────────────────────────────────
public class TermResultDto
{
    public int StudentId { get; set; }
    public string StudentName { get; set; } = string.Empty;
    public int TermId { get; set; }
    public int TermNumber { get; set; }
    public int LevelId { get; set; }
    public string LevelName { get; set; } = string.Empty;
    public decimal TotalScore { get; set; }
    public string Status { get; set; } = string.Empty;
    public List<QuizScoreDto> QuizScores { get; set; } = new();
}

public class QuizScoreDto
{
    public int QuizId { get; set; }
    public string QuizTitle { get; set; } = string.Empty;
    public string SubjectName { get; set; } = string.Empty;
    public decimal Score { get; set; }
    public decimal MaxScore { get; set; }
}

public class PromoteTerm1Dto
{
    public int StudentId { get; set; }
    public string Decision { get; set; } = string.Empty;
}

public class PromoteTerm2Dto
{
    public int StudentId { get; set; }
    public string Decision { get; set; } = string.Empty;
}

public class YearResultDto
{
    public int StudentId { get; set; }
    public string StudentName { get; set; } = string.Empty;
    public string? StudentCode { get; set; }
    public string Phone { get; set; } = string.Empty;
    public int LevelId { get; set; }
    public string LevelName { get; set; } = string.Empty;
    public decimal Term1Score { get; set; }
    public decimal Term2Score { get; set; }
    public decimal FinalScore { get; set; }
    public string FinalDecision { get; set; } = string.Empty;

    /// <summary>تفاصيل كويزات الترم الأول - للتصدير لملف إكسيل</summary>
    public List<QuizScoreDto> Term1Quizzes { get; set; } = new();

    /// <summary>تفاصيل كويزات الترم الثاني - للتصدير لملف إكسيل</summary>
    public List<QuizScoreDto> Term2Quizzes { get; set; } = new();
}

/// <summary>تقرير شامل لكل طلاب مرحلة واحدة - يُستخدم في تصدير الإكسيل للأدمن</summary>
public class LevelResultsReportDto
{
    public int LevelId { get; set; }
    public string LevelName { get; set; } = string.Empty;
    public List<YearResultDto> Students { get; set; } = new();
}

/// <summary>تقرير شامل لكل المراحل الخمس معاً - يُستخدم في تصدير الإكسيل للسوبر أدمن</summary>
public class FullInstituteReportDto
{
    public List<LevelResultsReportDto> Levels { get; set; } = new();
}

public class GraduateDto
{
    public int Id { get; set; }
    public int StudentId { get; set; }
    public string StudentName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public DateTime GraduationDate { get; set; }
    public string Notes { get; set; } = string.Empty;
}

public class DashboardDto
{
    public int TotalStudents { get; set; }
    public int TotalQuizzes { get; set; }
    public int TotalGraduates { get; set; }
    public int PendingStudents { get; set; }
    public int PendingUsers { get; set; }
    public int TotalAdmins { get; set; }
    public List<LevelDistributionDto> LevelDistribution { get; set; } = new();
}

public class LevelDistributionDto
{
    public string LevelName { get; set; } = string.Empty;
    public int Term1Count { get; set; }
    public int Term2Count { get; set; }
    public int TotalCount { get; set; }
}

// ─── Missing DTOs - Added ──────────────────────────────────

/// <summary>قبول مستخدم منتظر - كطالب أو أدمن</summary>
public class ApproveUserDto
{
    public int UserId { get; set; }

    /// <summary>Student أو Admin</summary>
    public string ApproveAs { get; set; } = "Student";

    // إذا كان Student
    public int? LevelId { get; set; }
    public int? TermId { get; set; }

    // إذا كان Admin
    public List<int> AdminLevelIds { get; set; } = new();
}

/// <summary>بيانات المستخدمين المنتظرين</summary>
public class PendingUserDto
{
    public int UserId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public string? StudentCode { get; set; }
    public DateTime CreatedAt { get; set; }
}

/// <summary>بيانات الأدمنية (Sub-Admin)</summary>
public class AdminDto
{
    public int UserId { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Phone { get; set; } = string.Empty;
    public List<string> LevelNames { get; set; } = new();
    public List<int> LevelIds { get; set; } = new();
    public DateTime CreatedAt { get; set; }
}
