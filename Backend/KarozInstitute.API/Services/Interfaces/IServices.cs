// ============================================================
// Services/Interfaces/IServices.cs - نسخة نهائية موحّدة ونظيفة
// ============================================================

using KarozInstitute.API.DTOs;

namespace KarozInstitute.API.Services.Interfaces;

public interface IAuthService
{
    Task<AuthResponseDto?> RegisterAsync(RegisterDto dto);
    Task<AuthResponseDto?> LoginAsync(LoginDto dto);
}

public interface IUserManagementService
{
    Task<IEnumerable<PendingUserDto>> GetPendingUsersAsync();
    Task<bool> ApproveUserAsync(ApproveUserDto dto);
    Task<bool> RejectUserAsync(int userId);
    Task<IEnumerable<AdminDto>> GetAllAdminsAsync();
    Task<bool> UpdateAdminLevelsAsync(int userId, List<int> levelIds);
}

public interface IStudentService
{
    Task<IEnumerable<StudentDto>> GetAllAsync(
        int? levelId, int? termId, List<int>? allowedLevelIds = null);
    Task<StudentDto?> GetByIdAsync(int id);
    Task<StudentDto?> GetByUserIdAsync(int userId);
    Task<IEnumerable<StudentDto>> SearchAsync(
        string query, List<int>? allowedLevelIds = null);
    Task<StudentDto> CreateAsync(CreateStudentDto dto);
    Task<StudentDto?> UpdateAsync(int id, UpdateStudentDto dto);
    Task<bool> ApproveStudentAsync(int id, ApproveStudentDto dto);
    Task<bool> DeleteAsync(int id);
}

public interface ILevelService
{
    Task<IEnumerable<LevelDto>> GetAllAsync();
    Task<LevelDto?> GetByIdAsync(int id);
    Task<LevelDto> CreateAsync(CreateLevelDto dto);
    Task<LevelDto?> UpdateAsync(int id, CreateLevelDto dto);
    Task<bool> DeleteAsync(int id);
}

public interface ISubjectService
{
    Task<IEnumerable<SubjectDto>> GetAllAsync(int? levelId, int? termId);
    Task<SubjectDto?> GetByIdAsync(int id);
    Task<SubjectDto> CreateAsync(CreateSubjectDto dto);
    Task<SubjectDto?> UpdateAsync(int id, CreateSubjectDto dto);
    Task<bool> DeleteAsync(int id);
}

public interface IQuizService
{
    /// <summary>
    /// قائمة الكويزات - allowedLevelIds يحدد فلترة الأدمن صاحب مرحلة معينة
    /// null = SuperAdmin يرى الكل
    /// </summary>
    Task<IEnumerable<QuizDto>> GetAllAsync(
        int? levelId, int? termId, List<int>? allowedLevelIds = null);
    Task<QuizDto?> GetByIdAsync(int id);
    Task<QuizDto> CreateAsync(CreateQuizDto dto);
    Task<bool> DeleteAsync(int id);
    Task<QuizResultDto> SubmitAsync(SubmitQuizDto dto);
    Task<bool> GradeEssayAsync(GradeEssayDto dto);

    /// <summary>قائمة الطلاب الذين سلّموا كويز معين - لشاشة التصحيح</summary>
    Task<IEnumerable<QuizSubmissionSummaryDto>> GetSubmissionsAsync(int quizId);

    /// <summary>إجابات طالب معين بالتفصيل على كويز معين - لشاشة تصحيح المقالي</summary>
    Task<IEnumerable<AnswerResultDto>> GetStudentAnswersAsync(int quizId, int studentId);
}

public interface IResultService
{
    Task<TermResultDto?> GetTermResultAsync(int studentId, int termId);
    Task<YearResultDto?> GetYearResultAsync(int studentId, int levelId);
    Task<LevelResultsReportDto> GetLevelReportAsync(int levelId);
    Task<FullInstituteReportDto> GetFullInstituteReportAsync();
    Task<string> PromoteTerm1Async(PromoteTerm1Dto dto);
    Task<string> PromoteTerm2Async(PromoteTerm2Dto dto);
    Task<DashboardDto> GetDashboardAsync(List<int>? adminLevelIds = null);
}

public interface IGraduateService
{
    Task<IEnumerable<GraduateDto>> GetAllAsync(List<int>? adminLevelIds = null);
}

/// <summary>تصدير تقرير النتيجة النهائية للطالب كملف Excel بالتفاصيل الكاملة</summary>
/// <summary>تصدير تقرير النتيجة النهائية كملف Excel شامل لكل طلاب مرحلة أو كل المراحل</summary>
public interface IExcelExportService
{
    /// <summary>تقرير مرحلة واحدة - sheet واحد بكل طلابها - يُستخدم من الأدمن</summary>
    byte[] GenerateLevelReportExcel(LevelResultsReportDto report);

    /// <summary>تقرير كل المراحل معاً - sheet لكل مرحلة في نفس الملف - يُستخدم من السوبر أدمن فقط</summary>
    byte[] GenerateFullInstituteReportExcel(FullInstituteReportDto report);
}
