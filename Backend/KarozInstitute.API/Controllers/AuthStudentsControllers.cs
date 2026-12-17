// ============================================================
// Backend: Controllers/AuthStudentsControllers.cs - محدّث
// يدعم حالة Pending للطلاب الجدد
// ============================================================

using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using KarozInstitute.API.DTOs;
using KarozInstitute.API.Services.Interfaces;

namespace KarozInstitute.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;
    public AuthController(IAuthService authService) =>
        _authService = authService;

    /// <summary>
    /// تسجيل طالب جديد - يدخل حالة Pending
    /// الحقول: الاسم + الكود + كلمة المرور + الهاتف
    /// </summary>
    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterDto dto)
    {
        if (string.IsNullOrEmpty(dto.FullName))
            return BadRequest(new
            {
                message = "الاسم الكامل مطلوب / Full name required"
            });

        if (string.IsNullOrEmpty(dto.Password) || dto.Password.Length < 6)
            return BadRequest(new
            {
                message = "كلمة المرور يجب أن تكون 6 أحرف على الأقل / Password must be at least 6 characters"
            });

        // تسجيل الطالب بحالة Pending تلقائياً
        dto.Role = "Pending";

        var result = await _authService.RegisterAsync(dto);
        if (result == null)
            return BadRequest(new
            {
                message = "رقم الهاتف مستخدم بالفعل / Phone already registered"
            });

        return Ok(result);
    }

    /// <summary>
    /// تسجيل الدخول:
    /// - رقم الهاتف + كلمة المرور للطالب
    /// - إيميل + كلمة المرور للأدمن
    /// </summary>
    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginDto dto)
    {
        if (string.IsNullOrEmpty(dto.Phone))
            return BadRequest(new
            {
                message = "رقم الهاتف مطلوب / Phone number is required"
            });

        var result = await _authService.LoginAsync(dto);
        if (result == null)
            return Unauthorized(new
            {
                message = "بيانات الدخول غير صحيحة / Invalid credentials"
            });

        return Ok(result);
    }
}

// ─── Students Controller ───────────────────────────────────
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class StudentsController : ControllerBase
{
    private readonly IStudentService _studentService;

    public StudentsController(IStudentService studentService) =>
        _studentService = studentService;

    [HttpGet]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> GetAll(
        [FromQuery] int? levelId,
        [FromQuery] int? termId,
        [FromQuery] bool? pendingOnly)
    {
        var role = User.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value ?? "";
        List<int>? adminLevelIds = null;
        if (role == "Admin")
        {
            adminLevelIds = User.FindAll("AdminLevelId")
                .Select(c => int.TryParse(c.Value, out var id) ? id : 0)
                .Where(id => id > 0).ToList();
        }

        var students = await _studentService.GetAllAsync(levelId, termId, adminLevelIds);
        return Ok(students);
    }

    /// <summary>الطلاب المنتظرون الموافقة</summary>
    [HttpGet("pending")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> GetPending()
    {
        var role = User.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value ?? "";
        List<int>? adminLevelIds = null;
        if (role == "Admin")
        {
            adminLevelIds = User.FindAll("AdminLevelId")
                .Select(c => int.TryParse(c.Value, out var id) ? id : 0)
                .Where(id => id > 0).ToList();
        }

        var students = await _studentService.GetAllAsync(null, null, adminLevelIds);
        return Ok(students);
    }

    [HttpGet("search")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Search([FromQuery] string query)
    {
        if (string.IsNullOrWhiteSpace(query))
            return BadRequest(new { message = "أدخل كلمة البحث" });

        var srole = User.FindFirst(System.Security.Claims.ClaimTypes.Role)?.Value ?? "";
        List<int>? sAdminLevelIds = null;
        if (srole == "Admin")
        {
            sAdminLevelIds = User.FindAll("AdminLevelId")
                .Select(c => int.TryParse(c.Value, out var id) ? id : 0)
                .Where(id => id > 0).ToList();
        }
        var students = await _studentService.SearchAsync(query, sAdminLevelIds);
        return Ok(students);
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetById(int id)
    {
        var student = await _studentService.GetByIdAsync(id);
        if (student == null)
            return NotFound(new { message = "الطالب غير موجود" });
        return Ok(student);
    }

    [HttpPost]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Create([FromBody] CreateStudentDto dto)
    {
        var student = await _studentService.CreateAsync(dto);
        return CreatedAtAction(nameof(GetById), new { id = student.Id }, student);
    }

    [HttpPut("{id}")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateStudentDto dto)
    {
        var student = await _studentService.UpdateAsync(id, dto);
        if (student == null)
            return NotFound(new { message = "الطالب غير موجود" });
        return Ok(student);
    }
    
    /// <summary>
    /// قبول الطالب المنتظر وتحديد السنة الدراسية له
    /// </summary>
    [HttpPut("{id}/approve")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Approve(
        int id, [FromBody] ApproveStudentDto dto)
    {
        var result = await _studentService.ApproveStudentAsync(id, dto);
        if (!result)
            return NotFound(new { message = "الطالب غير موجود" });
        return Ok(new
        {
            message = "تم قبول الطالب وتحديد السنة الدراسية بنجاح"
        });
    }

    /// <summary>رفض طالب منتظر</summary>
    [HttpDelete("{id}/reject")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Reject(int id)
    {
        var result = await _studentService.DeleteAsync(id);
        if (!result)
            return NotFound(new { message = "الطالب غير موجود" });
        return Ok(new { message = "تم رفض الطالب وحذفه" });
    }

    [HttpDelete("{id}")]
    [Authorize(Roles = "SuperAdmin,Admin")]
    public async Task<IActionResult> Delete(int id)
    {
        var result = await _studentService.DeleteAsync(id);
        if (!result)
            return NotFound(new { message = "الطالب غير موجود" });
        return Ok(new { message = "تم حذف الطالب بنجاح" });
    }
}
