// ============================================================
// Repository Interfaces - واجهات المستودعات
// ============================================================

using KarozInstitute.API.Models;

namespace KarozInstitute.API.Repositories.Interfaces;

public interface IUserRepository
{
    Task<User?> GetByEmailAsync(string email);
    Task<User?> GetByIdAsync(int id);
    Task<User> CreateAsync(User user);
    Task<bool> EmailExistsAsync(string email);
}

public interface IStudentRepository
{
    Task<IEnumerable<Student>> GetAllAsync(int? levelId = null, int? termId = null);
    Task<Student?> GetByIdAsync(int id);
    Task<Student?> GetByUserIdAsync(int userId);
    Task<Student> CreateAsync(Student student);
    Task<Student> UpdateAsync(Student student);
    Task DeleteAsync(int id);
    Task<IEnumerable<Student>> SearchAsync(string query);
    Task<int> GetTotalCountAsync();
}

public interface ILevelRepository
{
    Task<IEnumerable<Level>> GetAllAsync();
    Task<Level?> GetByIdAsync(int id);
    Task<Level> CreateAsync(Level level);
    Task<Level> UpdateAsync(Level level);
    Task DeleteAsync(int id);
}

public interface ITermRepository
{
    Task<IEnumerable<Term>> GetAllAsync();
    Task<IEnumerable<Term>> GetByLevelAsync(int levelId);
    Task<Term?> GetByIdAsync(int id);
    Task<Term?> GetByLevelAndNumberAsync(int levelId, int termNumber);
}

public interface ISubjectRepository
{
    Task<IEnumerable<Subject>> GetAllAsync(int? levelId = null, int? termId = null);
    Task<Subject?> GetByIdAsync(int id);
    Task<Subject> CreateAsync(Subject subject);
    Task<Subject> UpdateAsync(Subject subject);
    Task DeleteAsync(int id);
}

public interface IQuizRepository
{
    Task<IEnumerable<Quiz>> GetAllAsync(int? levelId = null, int? termId = null);
    Task<Quiz?> GetByIdWithQuestionsAsync(int id);
    Task<Quiz> CreateAsync(Quiz quiz);
    Task<Quiz> UpdateAsync(Quiz quiz);
    Task DeleteAsync(int id);
    Task<int> GetTotalCountAsync();
}

public interface IQuizResultRepository
{
    Task<StudentQuizResult?> GetAsync(int studentId, int quizId);
    Task<IEnumerable<StudentQuizResult>> GetByStudentAndTermAsync(int studentId, int termId);
    Task<IEnumerable<StudentQuizResult>> GetByQuizAsync(int quizId);
    Task<StudentQuizResult> CreateAsync(StudentQuizResult result);
    Task<StudentQuizResult> UpdateAsync(StudentQuizResult result);
    Task<IEnumerable<StudentAnswer>> GetAnswersByStudentAndQuizAsync(int studentId, int quizId);
    Task CreateAnswersAsync(IEnumerable<StudentAnswer> answers);
    Task<StudentAnswer?> GetAnswerAsync(int studentId, int questionId);
    Task UpdateAnswerAsync(StudentAnswer answer);
}

public interface ITermResultRepository
{
    Task<TermResult?> GetAsync(int studentId, int termId);
    Task<TermResult> CreateAsync(TermResult result);
    Task<TermResult> UpdateAsync(TermResult result);
}

public interface IYearResultRepository
{
    Task<YearResult?> GetAsync(int studentId, int levelId);
    Task<YearResult> CreateAsync(YearResult result);
    Task<YearResult> UpdateAsync(YearResult result);
}

public interface IGraduateRepository
{
    Task<IEnumerable<Graduate>> GetAllAsync();
    Task<Graduate> CreateAsync(Graduate graduate);
    Task<int> GetTotalCountAsync();
}
