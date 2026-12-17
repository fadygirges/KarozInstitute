// ============================================================
// Services/Implementations/AuthStudentServices.cs - نسخة نهائية
// يدعم: Phone-only login, Pending, SubAdmin, ApproveUser
// ============================================================

using Microsoft.EntityFrameworkCore;
using KarozInstitute.API.Data;
using KarozInstitute.API.DTOs;
using KarozInstitute.API.Helpers;
using KarozInstitute.API.Models;
using KarozInstitute.API.Repositories.Interfaces;
using KarozInstitute.API.Services.Interfaces;

namespace KarozInstitute.API.Services.Implementations;

// ════════════════════════════════════════════════════════════
// AUTH SERVICE
// ════════════════════════════════════════════════════════════
public class AuthService : IAuthService
{
    private readonly IUserRepository _userRepo;
    private readonly IStudentRepository _studentRepo;
    private readonly IJwtHelper _jwtHelper;
    private readonly KarozDbContext _context;

    public AuthService(
        IUserRepository userRepo,
        IStudentRepository studentRepo,
        IJwtHelper jwtHelper,
        KarozDbContext context)
    {
        _userRepo = userRepo;
        _studentRepo = studentRepo;
        _jwtHelper = jwtHelper;
        _context = context;
    }

    public async Task<AuthResponseDto?> RegisterAsync(RegisterDto dto)
    {
        var phone = dto.Phone?.Trim() ?? "";
        var internalEmail = $"{phone}@karoz.app";

        if (await _userRepo.EmailExistsAsync(internalEmail))
            return null;

        var user = new User
        {
            FullName = dto.FullName.Trim(),
            Phone = phone,
            Email = internalEmail,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password),
            Role = "Pending",
            CreatedAt = DateTime.UtcNow
        };

        var created = await _userRepo.CreateAsync(user);

        // سجل طالب مؤقت بحالة Pending
        var student = new Student
        {
            UserId = created.Id,
            FullName = dto.FullName.Trim(),
            Phone = phone,
            StudentCode = dto.StudentCode,
            LevelId = 1,
            TermId = 1,
            EnrollmentDate = DateTime.UtcNow,
            Status = "Pending"
        };
        await _studentRepo.CreateAsync(student);

        var fullUser = await _userRepo.GetByIdAsync(created.Id);
        var token = _jwtHelper.GenerateToken(fullUser!);

        return new AuthResponseDto
        {
            Token = token,
            FullName = created.FullName,
            Phone = created.Phone,
            Role = "Pending"
        };
    }

    public async Task<AuthResponseDto?> LoginAsync(LoginDto dto)
    {
        var phone = dto.Phone?.Trim() ?? "";
        var internalEmail = $"{phone}@karoz.app";

        var user = await _userRepo.GetByEmailAsync(internalEmail);
        if (user == null) return null;

        if (!BCrypt.Net.BCrypt.Verify(dto.Password, user.PasswordHash))
            return null;

        var adminLevelIds = new List<int>();
        if (user.Role == "Admin" || user.Role == "SuperAdmin")
        {
            adminLevelIds = await _context.AdminLevels
                .Where(al => al.UserId == user.Id)
                .Select(al => al.LevelId)
                .ToListAsync();
        }

        var token = _jwtHelper.GenerateTokenWithLevels(user, adminLevelIds);

        return new AuthResponseDto
        {
            Token = token,
            FullName = user.FullName,
            Phone = user.Phone,
            Role = user.Role,
            StudentId = user.Student?.Id,
            AdminLevelIds = adminLevelIds
        };
    }
}

// ════════════════════════════════════════════════════════════
// USER MANAGEMENT SERVICE
// ════════════════════════════════════════════════════════════
public class UserManagementService : IUserManagementService
{
    private readonly KarozDbContext _context;
    private readonly IStudentRepository _studentRepo;

    public UserManagementService(
        KarozDbContext context,
        IStudentRepository studentRepo)
    {
        _context = context;
        _studentRepo = studentRepo;
    }

    public async Task<IEnumerable<PendingUserDto>> GetPendingUsersAsync()
    {
        return await _context.Users
            .Where(u => u.Role == "Pending")
            .Include(u => u.Student)
            .OrderBy(u => u.CreatedAt)
            .Select(u => new PendingUserDto
            {
                UserId = u.Id,
                FullName = u.FullName,
                Phone = u.Phone,
                StudentCode = u.Student != null ? u.Student.StudentCode : null,
                CreatedAt = u.CreatedAt
            })
            .ToListAsync();
    }

    public async Task<bool> ApproveUserAsync(ApproveUserDto dto)
    {
        var user = await _context.Users
            .Include(u => u.Student)
            .Include(u => u.AdminLevels)
            .FirstOrDefaultAsync(u => u.Id == dto.UserId && u.Role == "Pending");

        if (user == null) return false;

        if (dto.ApproveAs == "Student")
        {
            user.Role = "Student";
            if (user.Student != null)
            {
                user.Student.LevelId = dto.LevelId!.Value;
                user.Student.TermId = dto.TermId!.Value;
                user.Student.Status = "Active";
                user.Student.EnrollmentDate = DateTime.UtcNow;
                _context.Students.Update(user.Student);
            }
        }
        else if (dto.ApproveAs == "Admin")
        {
            user.Role = "Admin";

            // حذف الطالب المؤقت
            if (user.Student != null)
                _context.Students.Remove(user.Student);

            // إضافة المراحل
            foreach (var levelId in dto.AdminLevelIds)
            {
                _context.AdminLevels.Add(new AdminLevel
                {
                    UserId = user.Id,
                    LevelId = levelId
                });
            }
        }

        _context.Users.Update(user);
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<bool> RejectUserAsync(int userId)
    {
        var user = await _context.Users
            .Include(u => u.Student)
            .FirstOrDefaultAsync(u => u.Id == userId && u.Role == "Pending");

        if (user == null) return false;
        _context.Users.Remove(user);
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<IEnumerable<AdminDto>> GetAllAdminsAsync()
    {
        return await _context.Users
            .Where(u => u.Role == "Admin")
            .Include(u => u.AdminLevels).ThenInclude(al => al.Level)
            .OrderBy(u => u.FullName)
            .Select(u => new AdminDto
            {
                UserId = u.Id,
                FullName = u.FullName,
                Phone = u.Phone,
                CreatedAt = u.CreatedAt,
                LevelIds = u.AdminLevels.Select(al => al.LevelId).ToList(),
                LevelNames = u.AdminLevels.Select(al => al.Level.Name).ToList()
            })
            .ToListAsync();
    }

    public async Task<bool> UpdateAdminLevelsAsync(int userId, List<int> levelIds)
    {
        var user = await _context.Users
            .FirstOrDefaultAsync(u => u.Id == userId && u.Role == "Admin");
        if (user == null) return false;

        var old = await _context.AdminLevels
            .Where(al => al.UserId == userId).ToListAsync();
        _context.AdminLevels.RemoveRange(old);

        foreach (var lid in levelIds)
            _context.AdminLevels.Add(new AdminLevel { UserId = userId, LevelId = lid });

        await _context.SaveChangesAsync();
        return true;
    }
}

// ════════════════════════════════════════════════════════════
// STUDENT SERVICE
// ════════════════════════════════════════════════════════════
public class StudentService : IStudentService
{
    private readonly IStudentRepository _studentRepo;
    private readonly IUserRepository _userRepo;
    private readonly KarozDbContext _context;

    public StudentService(
        IStudentRepository studentRepo,
        IUserRepository userRepo,
        KarozDbContext context)
    {
        _studentRepo = studentRepo;
        _userRepo = userRepo;
        _context = context;
    }

    public async Task<IEnumerable<StudentDto>> GetAllAsync(
        int? levelId, int? termId, List<int>? allowedLevelIds = null)
    {
        var query = _context.Students
            .Include(s => s.User)
            .Include(s => s.Level)
            .Include(s => s.Term)
            .Where(s => s.Status != "Pending")
            .AsQueryable();

        if (allowedLevelIds != null && allowedLevelIds.Any())
            query = query.Where(s => allowedLevelIds.Contains(s.LevelId));

        if (levelId.HasValue) query = query.Where(s => s.LevelId == levelId.Value);
        if (termId.HasValue) query = query.Where(s => s.TermId == termId.Value);

        return (await query.OrderBy(s => s.FullName).ToListAsync()).Select(MapToDto);
    }

    public async Task<StudentDto?> GetByIdAsync(int id)
    {
        var s = await _context.Students
            .Include(s => s.User).Include(s => s.Level).Include(s => s.Term)
            .FirstOrDefaultAsync(s => s.Id == id);
        return s == null ? null : MapToDto(s);
    }

    public async Task<StudentDto?> GetByUserIdAsync(int userId)
    {
        var s = await _context.Students
            .Include(s => s.Level).Include(s => s.Term)
            .FirstOrDefaultAsync(s => s.UserId == userId);
        return s == null ? null : MapToDto(s);
    }

    public async Task<IEnumerable<StudentDto>> SearchAsync(
        string query, List<int>? allowedLevelIds = null)
    {
        var q = _context.Students
            .Include(s => s.Level).Include(s => s.Term)
            .Where(s => s.Status != "Pending" &&
                       (s.FullName.Contains(query) ||
                        s.Phone.Contains(query) ||
                        (s.StudentCode != null && s.StudentCode.Contains(query))));

        if (allowedLevelIds != null && allowedLevelIds.Any())
            q = q.Where(s => allowedLevelIds.Contains(s.LevelId));

        return (await q.ToListAsync()).Select(MapToDto);
    }

    public async Task<StudentDto> CreateAsync(CreateStudentDto dto)
    {
        var phone = dto.Phone.Trim();
        var internalEmail = $"{phone}@karoz.app";

        var user = new User
        {
            FullName = dto.FullName,
            Phone = phone,
            Email = internalEmail,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password),
            Role = "Student",
            CreatedAt = DateTime.UtcNow
        };
        _context.Users.Add(user);
        await _context.SaveChangesAsync();

        var student = new Student
        {
            UserId = user.Id,
            FullName = dto.FullName,
            Phone = phone,
            StudentCode = dto.StudentCode,
            LevelId = dto.LevelId,
            TermId = dto.TermId,
            EnrollmentDate = dto.EnrollmentDate,
            Status = "Active"
        };
        _context.Students.Add(student);
        await _context.SaveChangesAsync();

        return MapToDto(await GetWithIncludes(student.Id));
    }

    public async Task<StudentDto?> UpdateAsync(int id, UpdateStudentDto dto)
    {
        var student = await _context.Students.FindAsync(id);
        if (student == null) return null;

        student.FullName = dto.FullName;
        student.Phone = dto.Phone.Trim();
        student.LevelId = dto.LevelId;
        student.TermId = dto.TermId;

        await _context.SaveChangesAsync();
        return MapToDto(await GetWithIncludes(id));
    }

    public async Task<bool> ApproveStudentAsync(int id, ApproveStudentDto dto)
    {
        var student = await _context.Students.FindAsync(id);
        if (student == null) return false;

        student.LevelId = dto.LevelId;
        student.TermId = dto.TermId;
        student.Status = "Active";
        student.EnrollmentDate = dto.EnrollmentDate;

        var user = await _context.Users.FindAsync(student.UserId);
        if (user != null) { user.Role = "Student"; _context.Users.Update(user); }

        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<bool> DeleteAsync(int id)
    {
        var student = await _context.Students.FindAsync(id);
        if (student == null) return false;
        _context.Students.Remove(student);
        await _context.SaveChangesAsync();
        return true;
    }

    private async Task<Student> GetWithIncludes(int id) =>
        await _context.Students
            .Include(s => s.User).Include(s => s.Level).Include(s => s.Term)
            .FirstAsync(s => s.Id == id);

    private static StudentDto MapToDto(Student s) => new()
    {
        Id = s.Id,
        UserId = s.UserId,
        FullName = s.FullName,
        Phone = s.Phone,
        StudentCode = s.StudentCode,
        LevelId = s.LevelId,
        LevelName = s.Level?.Name ?? "",
        TermId = s.TermId,
        TermNumber = s.Term?.TermNumber ?? 0,
        EnrollmentDate = s.EnrollmentDate,
        Status = s.Status,
        IsPending = s.Status == "Pending"
    };
}
