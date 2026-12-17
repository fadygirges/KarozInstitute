// ============================================================
// Controllers - Part 2
// LevelsController + SubjectsController + QuizzesController
// ResultsController + GraduatesController + DashboardController
// ============================================================

using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using KarozInstitute.API.DTOs;
using KarozInstitute.API.Services.Interfaces;

namespace KarozInstitute.API.Controllers;

// ─── Levels Controller ─────────────────────────────────────
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class LevelsController : ControllerBase
{
    private readonly ILevelService _levelService;
    public LevelsController(ILevelService levelService) => _levelService = levelService;

    [HttpGet]
    public async Task<IActionResult> GetAll() => Ok(await _levelService.GetAllAsync());

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var level = await _levelService.GetByIdAsync(id);
        return level == null ? NotFound() : Ok(level);
    }

    [HttpPost]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Create([FromBody] CreateLevelDto dto)
    {
        var level = await _levelService.CreateAsync(dto);
        return CreatedAtAction(nameof(GetById), new { id = level.Id }, level);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Update(int id, [FromBody] CreateLevelDto dto)
    {
        var level = await _levelService.UpdateAsync(id, dto);
        return level == null ? NotFound() : Ok(level);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Delete(int id)
    {
        var result = await _levelService.DeleteAsync(id);
        return result ? Ok(new { message = "تم الحذف" }) : NotFound();
    }
}

// ─── Subjects Controller ───────────────────────────────────
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class SubjectsController : ControllerBase
{
    private readonly ISubjectService _subjectService;
    public SubjectsController(ISubjectService subjectService) => _subjectService = subjectService;

    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] int? levelId, [FromQuery] int? termId)
        => Ok(await _subjectService.GetAllAsync(levelId, termId));

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var subject = await _subjectService.GetByIdAsync(id);
        return subject == null ? NotFound() : Ok(subject);
    }

    [HttpPost]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Create([FromBody] CreateSubjectDto dto)
    {
        var subject = await _subjectService.CreateAsync(dto);
        return CreatedAtAction(nameof(GetById), new { id = subject.Id }, subject);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Update(int id, [FromBody] CreateSubjectDto dto)
    {
        var subject = await _subjectService.UpdateAsync(id, dto);
        return subject == null ? NotFound() : Ok(subject);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Delete(int id)
    {
        var result = await _subjectService.DeleteAsync(id);
        return result ? Ok(new { message = "تم الحذف" }) : NotFound();
    }
}

// ─── Quizzes Controller ────────────────────────────────────
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class QuizzesController : ControllerBase
{
    private readonly IQuizService _quizService;
    public QuizzesController(IQuizService quizService) => _quizService = quizService;

    private List<int>? GetAdminLevelIdsIfAdmin()
    {
        var role = User.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value ?? "";
        if (role != "Admin") return null; // SuperAdmin أو Student: بدون فلترة من هنا

        return User.FindAll("AdminLevelId")
            .Select(c => int.TryParse(c.Value, out var id) ? id : 0)
            .Where(id => id > 0).ToList();
    }

    [HttpGet]
    public async Task<IActionResult> GetAll([FromQuery] int? levelId, [FromQuery] int? termId)
    {
        var adminLevelIds = GetAdminLevelIdsIfAdmin();
        return Ok(await _quizService.GetAllAsync(levelId, termId, adminLevelIds));
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var quiz = await _quizService.GetByIdAsync(id);
        return quiz == null ? NotFound() : Ok(quiz);
    }

    /// <summary>قائمة الطلاب الذين سلّموا كويز معين - لتصحيح الأدمن</summary>
    [HttpGet("{id}/submissions")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> GetSubmissions(int id)
        => Ok(await _quizService.GetSubmissionsAsync(id));

    /// <summary>إجابات طالب معين على كويز معين - تُستخدم في شاشة تصحيح المقالي</summary>
    [HttpGet("{id}/answers/{studentId}")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> GetStudentAnswers(int id, int studentId)
        => Ok(await _quizService.GetStudentAnswersAsync(id, studentId));

    [HttpPost]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Create([FromBody] CreateQuizDto dto)
    {
        var adminLevelIds = GetAdminLevelIdsIfAdmin();
        if (adminLevelIds != null && !adminLevelIds.Contains(dto.LevelId))
            return Forbid();

        var quiz = await _quizService.CreateAsync(dto);
        return CreatedAtAction(nameof(GetById), new { id = quiz.Id }, quiz);
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Delete(int id)
    {
        var result = await _quizService.DeleteAsync(id);
        return result ? Ok(new { message = "تم حذف الكويز" }) : NotFound();
    }

    /// <summary>تسليم الكويز من الطالب</summary>
    [HttpPost("submit")]
    public async Task<IActionResult> Submit([FromBody] SubmitQuizDto dto)
    {
        try
        {
            var result = await _quizService.SubmitAsync(dto);
            return Ok(result);
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    /// <summary>تصحيح سؤال مقالي (أدمن فقط)</summary>
    [HttpPut("grade-essay")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> GradeEssay([FromBody] GradeEssayDto dto)
    {
        var result = await _quizService.GradeEssayAsync(dto);
        return result
            ? Ok(new { message = "تم حفظ الدرجة بنجاح" })
            : NotFound(new { message = "الإجابة غير موجودة" });
    }
}

// ─── Results Controller ────────────────────────────────────
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class ResultsController : ControllerBase
{
    private readonly IResultService _resultService;
    private readonly IExcelExportService _excelExportService;

    public ResultsController(IResultService resultService, IExcelExportService excelExportService)
    {
        _resultService = resultService;
        _excelExportService = excelExportService;
    }

    /// <summary>تقرير درجات الطالب في ترم معين</summary>
    [HttpGet("term/{studentId}/{termId}")]
    public async Task<IActionResult> GetTermResult(int studentId, int termId)
    {
        var result = await _resultService.GetTermResultAsync(studentId, termId);
        return result == null ? NotFound() : Ok(result);
    }

    /// <summary>التقرير السنوي النهائي للطالب</summary>
    [HttpGet("year/{studentId}/{levelId}")]
    public async Task<IActionResult> GetYearResult(int studentId, int levelId)
    {
        var result = await _resultService.GetYearResultAsync(studentId, levelId);
        return result == null ? NotFound() : Ok(result);
    }

    /// <summary>
    /// تصدير تقرير شامل لكل طلاب مرحلة واحدة كملف Excel (sheet واحد)
    /// الأدمن: يصدّر مرحلته فقط (يُرفض لو طلب مرحلة غير مرحلته)
    /// السوبر أدمن: يصدّر أي مرحلة يريدها بهذا الـ endpoint
    /// </summary>
    [HttpGet("level/{levelId}/export")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> ExportLevelReport(int levelId)
    {
        var role = User.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value ?? "";

        if (role == "Admin")
        {
            var adminLevelIds = User.FindAll("AdminLevelId")
                .Select(c => int.TryParse(c.Value, out var id) ? id : 0)
                .Where(id => id > 0).ToList();

            // ✅ الأدمن لا يستطيع تصدير مرحلة لا يديرها
            if (!adminLevelIds.Contains(levelId))
                return Forbid();
        }

        var report = await _resultService.GetLevelReportAsync(levelId);
        var fileBytes = _excelExportService.GenerateLevelReportExcel(report);

        var safeLevelName = SanitizeFileName(report.LevelName);
        var fileName = $"تقرير_نتائج_{safeLevelName}_{DateTime.Now:yyyyMMdd}.xlsx";

        return File(
            fileBytes,
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            fileName);
    }

    /// <summary>
    /// تصدير تقرير شامل لكل المراحل الخمس معاً في ملف واحد (sheet لكل مرحلة)
    /// السوبر أدمن فقط
    /// </summary>
    [HttpGet("export-all-levels")]
    [Authorize(Roles = "SuperAdmin")]
    public async Task<IActionResult> ExportFullInstituteReport()
    {
        var report = await _resultService.GetFullInstituteReportAsync();
        var fileBytes = _excelExportService.GenerateFullInstituteReportExcel(report);
        var fileName = $"تقرير_نتائج_جميع_المراحل_{DateTime.Now:yyyyMMdd}.xlsx";

        return File(
            fileBytes,
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            fileName);
    }

    private static string SanitizeFileName(string name)
    {
        var invalid = System.IO.Path.GetInvalidFileNameChars();
        var clean = name;
        foreach (var ch in invalid) clean = clean.Replace(ch.ToString(), "");
        return clean.Replace(" ", "_");
    }

    /// <summary>قرار الأدمن بعد الترم الأول (راسب/إعادة/متابعة)</summary>
    [HttpPost("promote-term1")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> PromoteTerm1([FromBody] PromoteTerm1Dto dto)
    {
        var message = await _resultService.PromoteTerm1Async(dto);
        return Ok(new { message });
    }

    /// <summary>قرار الأدمن بعد الترم الثاني (ناجح/إعادة/راسب)</summary>
    [HttpPost("promote-term2")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> PromoteTerm2([FromBody] PromoteTerm2Dto dto)
    {
        var message = await _resultService.PromoteTerm2Async(dto);
        return Ok(new { message });
    }
}

// ─── Graduates Controller ──────────────────────────────────
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class GraduatesController : ControllerBase
{
    private readonly IGraduateService _graduateService;
    public GraduatesController(IGraduateService graduateService) => _graduateService = graduateService;

    [HttpGet]
    public async Task<IActionResult> GetAll()
    {
        var role = User.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value ?? "";
        List<int>? adminLevelIds = null;
        if (role == "Admin")
        {
            adminLevelIds = User.FindAll("AdminLevelId")
                .Select(c => int.TryParse(c.Value, out var id) ? id : 0)
                .Where(id => id > 0).ToList();
        }
        return Ok(await _graduateService.GetAllAsync(adminLevelIds));
    }
}

// ─── Dashboard Controller ──────────────────────────────────
[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "SuperAdmin,Admin")]
public class DashboardController : ControllerBase
{
    private readonly IResultService _resultService;
    public DashboardController(IResultService resultService) => _resultService = resultService;

    [HttpGet]
    public async Task<IActionResult> GetStats()
    {
        var role = User.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value ?? "";
        List<int>? adminLevelIds = null;
        if (role == "Admin")
        {
            adminLevelIds = User.FindAll("AdminLevelId")
                .Select(c => int.TryParse(c.Value, out var id) ? id : 0)
                .Where(id => id > 0).ToList();
        }
        return Ok(await _resultService.GetDashboardAsync(adminLevelIds));
    }
}

// ════════════════════════════════════════════════════════════
// PENDING CONTROLLER
// ════════════════════════════════════════════════════════════
[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "SuperAdmin,Admin")]
public class PendingController : ControllerBase
{
    private readonly IUserManagementService _userMgmt;
    public PendingController(IUserManagementService userMgmt) => _userMgmt = userMgmt;

    /// <summary>قائمة المستخدمين المنتظرين</summary>
    [HttpGet]
    public async Task<IActionResult> GetPending()
        => Ok(await _userMgmt.GetPendingUsersAsync());

    /// <summary>قبول مستخدم - كطالب أو أدمن</summary>
    [HttpPost("approve")]
    public async Task<IActionResult> Approve([FromBody] ApproveUserDto dto)
    {
        if (dto.ApproveAs == "Student" && (!dto.LevelId.HasValue || !dto.TermId.HasValue))
            return BadRequest(new { message = "حدد المرحلة والترم للطالب" });

        if (dto.ApproveAs == "Admin" && !dto.AdminLevelIds.Any())
            return BadRequest(new { message = "حدد مرحلة واحدة على الأقل للأدمن" });

        var result = await _userMgmt.ApproveUserAsync(dto);
        if (!result) return NotFound(new { message = "المستخدم غير موجود" });

        return Ok(new
        {
            message = dto.ApproveAs == "Student"
                ? "تم قبول الطالب وتحديد مرحلته"
                : "تم قبول الأدمن وتحديد مراحله"
        });
    }

    /// <summary>رفض وحذف مستخدم منتظر</summary>
    [HttpDelete("{userId}")]
    public async Task<IActionResult> Reject(int userId)
    {
        var result = await _userMgmt.RejectUserAsync(userId);
        if (!result) return NotFound(new { message = "المستخدم غير موجود" });
        return Ok(new { message = "تم رفض المستخدم وحذفه" });
    }
}

// ════════════════════════════════════════════════════════════
// ADMINS CONTROLLER - للسوبر أدمن فقط
// ════════════════════════════════════════════════════════════
[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "SuperAdmin")]
public class AdminsController : ControllerBase
{
    private readonly IUserManagementService _userMgmt;
    public AdminsController(IUserManagementService userMgmt) => _userMgmt = userMgmt;

    /// <summary>قائمة جميع الأدمنية</summary>
    [HttpGet]
    public async Task<IActionResult> GetAll()
        => Ok(await _userMgmt.GetAllAdminsAsync());

    /// <summary>تحديث مراحل أدمن</summary>
    [HttpPut("{userId}/levels")]
    public async Task<IActionResult> UpdateLevels(int userId, [FromBody] List<int> levelIds)
    {
        var result = await _userMgmt.UpdateAdminLevelsAsync(userId, levelIds);
        if (!result) return NotFound();
        return Ok(new { message = "تم تحديث مراحل الأدمن" });
    }
}
