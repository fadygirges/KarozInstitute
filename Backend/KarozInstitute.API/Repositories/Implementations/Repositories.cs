// ============================================================
// Repository Implementations - تنفيذ المستودعات
// ============================================================

using Microsoft.EntityFrameworkCore;
using KarozInstitute.API.Data;
using KarozInstitute.API.Models;
using KarozInstitute.API.Repositories.Interfaces;

namespace KarozInstitute.API.Repositories.Implementations;

// ─── User Repository ───────────────────────────────────────
public class UserRepository : IUserRepository
{
    private readonly KarozDbContext _context;
    public UserRepository(KarozDbContext context) => _context = context;

    public async Task<User?> GetByEmailAsync(string email)
        => await _context.Users.Include(u => u.Student)
                               .FirstOrDefaultAsync(u => u.Email == email);

    public async Task<User?> GetByIdAsync(int id)
        => await _context.Users.Include(u => u.Student).FirstOrDefaultAsync(u => u.Id == id);

    public async Task<User> CreateAsync(User user)
    {
        _context.Users.Add(user);
        await _context.SaveChangesAsync();
        return user;
    }

    public async Task<bool> EmailExistsAsync(string email)
        => await _context.Users.AnyAsync(u => u.Email == email);
}

// ─── Student Repository ────────────────────────────────────
public class StudentRepository : IStudentRepository
{
    private readonly KarozDbContext _context;
    public StudentRepository(KarozDbContext context) => _context = context;

    public async Task<IEnumerable<Student>> GetAllAsync(int? levelId = null, int? termId = null)
    {
        var query = _context.Students
            .Include(s => s.User)
            .Include(s => s.Level)
            .Include(s => s.Term)
            .AsQueryable();

        if (levelId.HasValue) query = query.Where(s => s.LevelId == levelId.Value);
        if (termId.HasValue)  query = query.Where(s => s.TermId == termId.Value);

        return await query.OrderBy(s => s.FullName).ToListAsync();
    }

    public async Task<Student?> GetByIdAsync(int id)
        => await _context.Students
                         .Include(s => s.User)
                         .Include(s => s.Level)
                         .Include(s => s.Term)
                         .FirstOrDefaultAsync(s => s.Id == id);

    public async Task<Student?> GetByUserIdAsync(int userId)
        => await _context.Students
                         .Include(s => s.Level)
                         .Include(s => s.Term)
                         .FirstOrDefaultAsync(s => s.UserId == userId);

    public async Task<Student> CreateAsync(Student student)
    {
        _context.Students.Add(student);
        await _context.SaveChangesAsync();
        return student;
    }

    public async Task<Student> UpdateAsync(Student student)
    {
        _context.Students.Update(student);
        await _context.SaveChangesAsync();
        return student;
    }

    public async Task DeleteAsync(int id)
    {
        var student = await _context.Students.FindAsync(id);
        if (student != null)
        {
            _context.Students.Remove(student);
            await _context.SaveChangesAsync();
        }
    }

    public async Task<IEnumerable<Student>> SearchAsync(string query)
        => await _context.Students
                         .Include(s => s.Level)
                         .Include(s => s.Term)
                         .Where(s => s.FullName.Contains(query) || s.Phone.Contains(query))
                         .ToListAsync();

    public async Task<int> GetTotalCountAsync()
        => await _context.Students.CountAsync();
}

// ─── Level Repository ──────────────────────────────────────
public class LevelRepository : ILevelRepository
{
    private readonly KarozDbContext _context;
    public LevelRepository(KarozDbContext context) => _context = context;

    public async Task<IEnumerable<Level>> GetAllAsync()
        => await _context.Levels
                         .Include(l => l.Terms)
                         .OrderBy(l => l.OrderNumber)
                         .ToListAsync();

    public async Task<Level?> GetByIdAsync(int id)
        => await _context.Levels.Include(l => l.Terms).FirstOrDefaultAsync(l => l.Id == id);

    public async Task<Level> CreateAsync(Level level)
    {
        _context.Levels.Add(level);
        await _context.SaveChangesAsync();
        return level;
    }

    public async Task<Level> UpdateAsync(Level level)
    {
        _context.Levels.Update(level);
        await _context.SaveChangesAsync();
        return level;
    }

    public async Task DeleteAsync(int id)
    {
        var level = await _context.Levels.FindAsync(id);
        if (level != null) { _context.Levels.Remove(level); await _context.SaveChangesAsync(); }
    }
}

// ─── Term Repository ───────────────────────────────────────
public class TermRepository : ITermRepository
{
    private readonly KarozDbContext _context;
    public TermRepository(KarozDbContext context) => _context = context;

    public async Task<IEnumerable<Term>> GetAllAsync()
        => await _context.Terms.Include(t => t.Level).Include(t => t.Subjects).ToListAsync();

    public async Task<IEnumerable<Term>> GetByLevelAsync(int levelId)
        => await _context.Terms.Include(t => t.Subjects)
                               .Where(t => t.LevelId == levelId)
                               .OrderBy(t => t.TermNumber)
                               .ToListAsync();

    public async Task<Term?> GetByIdAsync(int id)
        => await _context.Terms.Include(t => t.Level).Include(t => t.Subjects)
                               .FirstOrDefaultAsync(t => t.Id == id);

    public async Task<Term?> GetByLevelAndNumberAsync(int levelId, int termNumber)
        => await _context.Terms.FirstOrDefaultAsync(t => t.LevelId == levelId && t.TermNumber == termNumber);
}

// ─── Subject Repository ────────────────────────────────────
public class SubjectRepository : ISubjectRepository
{
    private readonly KarozDbContext _context;
    public SubjectRepository(KarozDbContext context) => _context = context;

    public async Task<IEnumerable<Subject>> GetAllAsync(int? levelId = null, int? termId = null)
    {
        var query = _context.Subjects.Include(s => s.Level).Include(s => s.Term).AsQueryable();
        if (levelId.HasValue) query = query.Where(s => s.LevelId == levelId.Value);
        if (termId.HasValue)  query = query.Where(s => s.TermId == termId.Value);
        return await query.OrderBy(s => s.Name).ToListAsync();
    }

    public async Task<Subject?> GetByIdAsync(int id)
        => await _context.Subjects.Include(s => s.Level).Include(s => s.Term)
                                  .FirstOrDefaultAsync(s => s.Id == id);

    public async Task<Subject> CreateAsync(Subject subject)
    {
        _context.Subjects.Add(subject);
        await _context.SaveChangesAsync();
        return subject;
    }

    public async Task<Subject> UpdateAsync(Subject subject)
    {
        _context.Subjects.Update(subject);
        await _context.SaveChangesAsync();
        return subject;
    }

    public async Task DeleteAsync(int id)
    {
        var subject = await _context.Subjects.FindAsync(id);
        if (subject != null) { _context.Subjects.Remove(subject); await _context.SaveChangesAsync(); }
    }
}

// ─── Quiz Repository ───────────────────────────────────────
public class QuizRepository : IQuizRepository
{
    private readonly KarozDbContext _context;
    public QuizRepository(KarozDbContext context) => _context = context;

    public async Task<IEnumerable<Quiz>> GetAllAsync(int? levelId = null, int? termId = null)
    {
        var query = _context.Quizzes
            .Include(q => q.Subject)
            .Include(q => q.Level)
            .Include(q => q.Term)
            .AsQueryable();

        if (levelId.HasValue) query = query.Where(q => q.LevelId == levelId.Value);
        if (termId.HasValue)  query = query.Where(q => q.TermId == termId.Value);
        return await query.OrderByDescending(q => q.CreatedAt).ToListAsync();
    }

    public async Task<Quiz?> GetByIdWithQuestionsAsync(int id)
        => await _context.Quizzes
                         .Include(q => q.Subject)
                         .Include(q => q.Level)
                         .Include(q => q.Term)
                         .Include(q => q.Questions)
                             .ThenInclude(q => q.Options)
                         .FirstOrDefaultAsync(q => q.Id == id);

    public async Task<Quiz> CreateAsync(Quiz quiz)
    {
        _context.Quizzes.Add(quiz);
        await _context.SaveChangesAsync();
        return quiz;
    }

    public async Task<Quiz> UpdateAsync(Quiz quiz)
    {
        _context.Quizzes.Update(quiz);
        await _context.SaveChangesAsync();
        return quiz;
    }

    public async Task DeleteAsync(int id)
    {
        var quiz = await _context.Quizzes.FindAsync(id);
        if (quiz != null) { _context.Quizzes.Remove(quiz); await _context.SaveChangesAsync(); }
    }

    public async Task<int> GetTotalCountAsync() => await _context.Quizzes.CountAsync();
}

// ─── Quiz Result Repository ────────────────────────────────
public class QuizResultRepository : IQuizResultRepository
{
    private readonly KarozDbContext _context;
    public QuizResultRepository(KarozDbContext context) => _context = context;

    public async Task<StudentQuizResult?> GetAsync(int studentId, int quizId)
        => await _context.StudentQuizResults
                         .FirstOrDefaultAsync(r => r.StudentId == studentId && r.QuizId == quizId);

    public async Task<IEnumerable<StudentQuizResult>> GetByStudentAndTermAsync(int studentId, int termId)
        => await _context.StudentQuizResults
                         .Include(r => r.Quiz)
                             .ThenInclude(q => q.Subject)
                         .Where(r => r.StudentId == studentId && r.Quiz.TermId == termId)
                         .ToListAsync();

    public async Task<IEnumerable<StudentQuizResult>> GetByQuizAsync(int quizId)
        => await _context.StudentQuizResults
                         .Include(r => r.Student)
                         .Where(r => r.QuizId == quizId)
                         .OrderByDescending(r => r.SubmittedAt)
                         .ToListAsync();

    public async Task<StudentQuizResult> CreateAsync(StudentQuizResult result)
    {
        _context.StudentQuizResults.Add(result);
        await _context.SaveChangesAsync();
        return result;
    }

    public async Task<StudentQuizResult> UpdateAsync(StudentQuizResult result)
    {
        _context.StudentQuizResults.Update(result);
        await _context.SaveChangesAsync();
        return result;
    }

    public async Task<IEnumerable<StudentAnswer>> GetAnswersByStudentAndQuizAsync(int studentId, int quizId)
        => await _context.StudentAnswers
                         .Include(a => a.Question)
                         .Where(a => a.StudentId == studentId && a.Question.QuizId == quizId)
                         .ToListAsync();

    public async Task CreateAnswersAsync(IEnumerable<StudentAnswer> answers)
    {
        _context.StudentAnswers.AddRange(answers);
        await _context.SaveChangesAsync();
    }

    public async Task<StudentAnswer?> GetAnswerAsync(int studentId, int questionId)
        => await _context.StudentAnswers
                         .FirstOrDefaultAsync(a => a.StudentId == studentId && a.QuestionId == questionId);

    public async Task UpdateAnswerAsync(StudentAnswer answer)
    {
        _context.StudentAnswers.Update(answer);
        await _context.SaveChangesAsync();
    }
}

// ─── Term Result Repository ────────────────────────────────
public class TermResultRepository : ITermResultRepository
{
    private readonly KarozDbContext _context;
    public TermResultRepository(KarozDbContext context) => _context = context;

    public async Task<TermResult?> GetAsync(int studentId, int termId)
        => await _context.TermResults
                         .FirstOrDefaultAsync(r => r.StudentId == studentId && r.TermId == termId);

    public async Task<TermResult> CreateAsync(TermResult result)
    {
        _context.TermResults.Add(result);
        await _context.SaveChangesAsync();
        return result;
    }

    public async Task<TermResult> UpdateAsync(TermResult result)
    {
        _context.TermResults.Update(result);
        await _context.SaveChangesAsync();
        return result;
    }
}

// ─── Year Result Repository ────────────────────────────────
public class YearResultRepository : IYearResultRepository
{
    private readonly KarozDbContext _context;
    public YearResultRepository(KarozDbContext context) => _context = context;

    public async Task<YearResult?> GetAsync(int studentId, int levelId)
        => await _context.YearResults
                         .Include(r => r.Level)
                         .Include(r => r.Student)
                             .ThenInclude(s => s.User)
                         .FirstOrDefaultAsync(r => r.StudentId == studentId && r.LevelId == levelId);

    public async Task<YearResult> CreateAsync(YearResult result)
    {
        _context.YearResults.Add(result);
        await _context.SaveChangesAsync();
        return result;
    }

    public async Task<YearResult> UpdateAsync(YearResult result)
    {
        _context.YearResults.Update(result);
        await _context.SaveChangesAsync();
        return result;
    }
}

// ─── Graduate Repository ───────────────────────────────────
public class GraduateRepository : IGraduateRepository
{
    private readonly KarozDbContext _context;
    public GraduateRepository(KarozDbContext context) => _context = context;

    public async Task<IEnumerable<Graduate>> GetAllAsync()
        => await _context.Graduates
                         .Include(g => g.Student)
                             .ThenInclude(s => s.User)
                         .OrderByDescending(g => g.GraduationDate)
                         .ToListAsync();

    public async Task<Graduate> CreateAsync(Graduate graduate)
    {
        _context.Graduates.Add(graduate);
        await _context.SaveChangesAsync();
        return graduate;
    }

    public async Task<int> GetTotalCountAsync() => await _context.Graduates.CountAsync();
}
