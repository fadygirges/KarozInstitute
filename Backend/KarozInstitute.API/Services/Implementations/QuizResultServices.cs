// ============================================================
// Service Implementations - Part 2
// LevelService + SubjectService + QuizService + ResultService + GraduateService
// نسخة مصححة: فلترة المراحل للأدمن + submissions + بدون أخطاء الواجهات
// ============================================================

using Microsoft.EntityFrameworkCore;
using KarozInstitute.API.Data;
using KarozInstitute.API.DTOs;
using KarozInstitute.API.Models;
using KarozInstitute.API.Repositories.Interfaces;
using KarozInstitute.API.Services.Interfaces;

namespace KarozInstitute.API.Services.Implementations;

// ─── Level Service ─────────────────────────────────────────
public class LevelService : ILevelService
{
    private readonly ILevelRepository _levelRepo;

    public LevelService(ILevelRepository levelRepo)
    {
        _levelRepo = levelRepo;
    }

    public async Task<IEnumerable<LevelDto>> GetAllAsync()
    {
        var levels = await _levelRepo.GetAllAsync();
        return levels.Select(l => new LevelDto
        {
            Id = l.Id,
            Name = l.Name,
            OrderNumber = l.OrderNumber,
            Terms = l.Terms.Select(t => new TermDto
            {
                Id = t.Id,
                LevelId = t.LevelId,
                LevelName = l.Name,
                TermNumber = t.TermNumber
            }).ToList()
        });
    }

    public async Task<LevelDto?> GetByIdAsync(int id)
    {
        var level = await _levelRepo.GetByIdAsync(id);
        if (level == null) return null;
        return new LevelDto
        {
            Id = level.Id,
            Name = level.Name,
            OrderNumber = level.OrderNumber,
            Terms = level.Terms.Select(t => new TermDto
            {
                Id = t.Id,
                LevelId = t.LevelId,
                LevelName = level.Name,
                TermNumber = t.TermNumber
            }).ToList()
        };
    }

    public async Task<LevelDto> CreateAsync(CreateLevelDto dto)
    {
        var level = new Level { Name = dto.Name, OrderNumber = dto.OrderNumber };
        var created = await _levelRepo.CreateAsync(level);
        return new LevelDto { Id = created.Id, Name = created.Name, OrderNumber = created.OrderNumber };
    }

    public async Task<LevelDto?> UpdateAsync(int id, CreateLevelDto dto)
    {
        var level = await _levelRepo.GetByIdAsync(id);
        if (level == null) return null;
        level.Name = dto.Name;
        level.OrderNumber = dto.OrderNumber;
        var updated = await _levelRepo.UpdateAsync(level);
        return new LevelDto { Id = updated.Id, Name = updated.Name, OrderNumber = updated.OrderNumber };
    }

    public async Task<bool> DeleteAsync(int id)
    {
        var level = await _levelRepo.GetByIdAsync(id);
        if (level == null) return false;
        await _levelRepo.DeleteAsync(id);
        return true;
    }
}

// ─── Subject Service ───────────────────────────────────────
public class SubjectService : ISubjectService
{
    private readonly ISubjectRepository _subjectRepo;

    public SubjectService(ISubjectRepository subjectRepo)
    {
        _subjectRepo = subjectRepo;
    }

    public async Task<IEnumerable<SubjectDto>> GetAllAsync(int? levelId, int? termId)
    {
        var subjects = await _subjectRepo.GetAllAsync(levelId, termId);
        return subjects.Select(MapToDto);
    }

    public async Task<SubjectDto?> GetByIdAsync(int id)
    {
        var s = await _subjectRepo.GetByIdAsync(id);
        return s == null ? null : MapToDto(s);
    }

    public async Task<SubjectDto> CreateAsync(CreateSubjectDto dto)
    {
        var subject = new Subject { TermId = dto.TermId, LevelId = dto.LevelId, Name = dto.Name };
        var created = await _subjectRepo.CreateAsync(subject);
        var full = await _subjectRepo.GetByIdAsync(created.Id);
        return MapToDto(full!);
    }

    public async Task<SubjectDto?> UpdateAsync(int id, CreateSubjectDto dto)
    {
        var subject = await _subjectRepo.GetByIdAsync(id);
        if (subject == null) return null;
        subject.Name = dto.Name;
        subject.TermId = dto.TermId;
        subject.LevelId = dto.LevelId;
        var updated = await _subjectRepo.UpdateAsync(subject);
        var full = await _subjectRepo.GetByIdAsync(updated.Id);
        return MapToDto(full!);
    }

    public async Task<bool> DeleteAsync(int id)
    {
        var subject = await _subjectRepo.GetByIdAsync(id);
        if (subject == null) return false;
        await _subjectRepo.DeleteAsync(id);
        return true;
    }

    private static SubjectDto MapToDto(Subject s) => new()
    {
        Id = s.Id,
        Name = s.Name,
        LevelId = s.LevelId,
        LevelName = s.Level?.Name ?? "",
        TermId = s.TermId,
        TermNumber = s.Term?.TermNumber ?? 0
    };
}

// ─── Quiz Service ──────────────────────────────────────────
public class QuizService : IQuizService
{
    private readonly IQuizRepository _quizRepo;
    private readonly IQuizResultRepository _resultRepo;

    public QuizService(IQuizRepository quizRepo, IQuizResultRepository resultRepo)
    {
        _quizRepo = quizRepo;
        _resultRepo = resultRepo;
    }

    /// <summary>
    /// قائمة الكويزات مع فلترة حسب مراحل الأدمن (allowedLevelIds)
    /// كل كويز يحمل عدد التسليمات وعدد المقاليات التي تنتظر التصحيح
    /// </summary>
    public async Task<IEnumerable<QuizDto>> GetAllAsync(
        int? levelId, int? termId, List<int>? allowedLevelIds = null)
    {
        var quizzes = await _quizRepo.GetAllAsync(levelId, termId);

        // فلترة حسب مراحل الأدمن - SuperAdmin (allowedLevelIds == null) يرى الكل
        if (allowedLevelIds != null && allowedLevelIds.Any())
            quizzes = quizzes.Where(q => allowedLevelIds.Contains(q.LevelId));

        var result = new List<QuizDto>();
        foreach (var quiz in quizzes)
        {
            var dto = MapToDto(quiz);

            // حساب عدد التسليمات وعدد المقاليات غير المصححة
            var submissions = await _resultRepo.GetByQuizAsync(quiz.Id);
            dto.SubmissionsCount = submissions.Count();
            dto.PendingGradingCount = submissions.Count(s => !s.IsGraded);

            result.Add(dto);
        }

        return result.OrderByDescending(q => q.CreatedAt);
    }

    public async Task<QuizDto?> GetByIdAsync(int id)
    {
        var quiz = await _quizRepo.GetByIdWithQuestionsAsync(id);
        if (quiz == null) return null;

        var dto = MapToDto(quiz);
        var submissions = await _resultRepo.GetByQuizAsync(id);
        dto.SubmissionsCount = submissions.Count();
        dto.PendingGradingCount = submissions.Count(s => !s.IsGraded);
        return dto;
    }

    public async Task<QuizDto> CreateAsync(CreateQuizDto dto)
    {
        if (dto.EndAt <= dto.StartAt)
            throw new Exception("وقت انتهاء الكويز يجب أن يكون بعد وقت البدء");

        var quiz = new Quiz
        {
            SubjectId = dto.SubjectId,
            TermId = dto.TermId,
            LevelId = dto.LevelId,
            Title = dto.Title,
            TotalMark = dto.TotalMark,
            CreatedAt = DateTime.UtcNow,
            StartAt = dto.StartAt,
            EndAt = dto.EndAt,
            Questions = dto.Questions.Select(q => new Question
            {
                QuestionText = q.QuestionText,
                QuestionType = q.QuestionType,
                Marks = q.Marks,
                Options = q.Options.Select(o => new QuestionOption
                {
                    OptionText = o.OptionText,
                    IsCorrect = o.IsCorrect
                }).ToList()
            }).ToList()
        };

        var created = await _quizRepo.CreateAsync(quiz);
        var full = await _quizRepo.GetByIdWithQuestionsAsync(created.Id);
        return MapToDto(full!);
    }

    public async Task<bool> DeleteAsync(int id)
    {
        var quiz = await _quizRepo.GetByIdWithQuestionsAsync(id);
        if (quiz == null) return false;
        await _quizRepo.DeleteAsync(id);
        return true;
    }

    /// <summary>
    /// تسليم إجابات الكويز - يحسب الدرجات تلقائياً لـ MC و TF
    /// المقالي يُترك للتصحيح اليدوي
    /// النتيجة تُحفظ دائماً في قاعدة البيانات (StudentQuizResult)
    /// حتى يراها الأدمن في شاشة التصحيح فوراً
    ///
    /// قيود الوقت:
    /// - لا يُسمح بالتسليم قبل StartAt
    /// - بعد EndAt: يُقبل تسليم واحد فقط (تلقائي عند انتهاء الوقت) ويُحسب فقط
    ///   ما أجاب عليه الطالب فعلاً حتى لحظة الانتهاء - أي سؤال لم يُحَل لا تُحسب له درجة
    /// </summary>
    public async Task<QuizResultDto> SubmitAsync(SubmitQuizDto dto)
    {
        var quiz = await _quizRepo.GetByIdWithQuestionsAsync(dto.QuizId);
        if (quiz == null) throw new Exception("الكويز غير موجود");

        var now = DateTime.UtcNow;
        if (now < quiz.StartAt)
            throw new Exception("لم يبدأ وقت الكويز بعد");

        // منع التسليم المزدوج لنفس الطالب على نفس الكويز - يقفل الكويز نهائياً بعد أول تسليم
        var existing = await _resultRepo.GetAsync(dto.StudentId, dto.QuizId);
        if (existing != null)
            throw new Exception("تم تسليم هذا الكويز من قبل، لا يمكن إعادة التسليم");

        decimal totalScore = 0;
        bool hasEssay = false;
        var answerResults = new List<AnswerResultDto>();
        var answersToSave = new List<StudentAnswer>();

        foreach (var question in quiz.Questions)
        {
            var submitted = dto.Answers.FirstOrDefault(a => a.QuestionId == question.Id);

            // ✅ أي سؤال بدون إجابة مسجَّلة (لم يلحق الطالب حله قبل انتهاء الوقت)
            // يُسجَّل بإجابة فاضية ودرجة صفر - لا تُحسب له درجة أبداً
            var answerText = submitted?.AnswerText ?? string.Empty;

            decimal marksObtained = 0;
            bool? isCorrect = null;

            if (question.QuestionType == "MultipleChoice" || question.QuestionType == "TrueFalse")
            {
                var correctOption = question.Options.FirstOrDefault(o => o.IsCorrect);
                isCorrect = !string.IsNullOrEmpty(answerText) &&
                            correctOption?.OptionText.Trim().ToLower() == answerText.Trim().ToLower();
                marksObtained = isCorrect == true ? question.Marks : 0;
                totalScore += marksObtained;
            }
            else if (question.QuestionType == "Essay")
            {
                hasEssay = true;
                isCorrect = null;
                marksObtained = 0;
            }

            answersToSave.Add(new StudentAnswer
            {
                StudentId = dto.StudentId,
                QuestionId = question.Id,
                AnswerText = answerText,
                IsCorrect = isCorrect,
                MarksObtained = marksObtained
            });

            answerResults.Add(new AnswerResultDto
            {
                QuestionId = question.Id,
                QuestionText = question.QuestionText,
                QuestionType = question.QuestionType,
                AnswerGiven = answerText,
                IsCorrect = isCorrect,
                MarksObtained = marksObtained,
                MaxMarks = question.Marks
            });
        }

        // حفظ كل الإجابات دفعة واحدة
        await _resultRepo.CreateAnswersAsync(answersToSave);

        // حفظ نتيجة الكويز - هذا ما يجعلها تظهر فوراً للأدمن
        var result = new StudentQuizResult
        {
            StudentId = dto.StudentId,
            QuizId = dto.QuizId,
            TotalScore = totalScore,
            IsGraded = !hasEssay,
            SubmittedAt = now
        };
        await _resultRepo.CreateAsync(result);

        return new QuizResultDto
        {
            QuizId = quiz.Id,
            QuizTitle = quiz.Title,
            TotalScore = totalScore,
            MaxScore = quiz.TotalMark,
            HasEssayQuestions = hasEssay,
            AnswerResults = answerResults
        };
    }

    /// <summary>تصحيح المقالي يدوياً من الأدمن</summary>
    public async Task<bool> GradeEssayAsync(GradeEssayDto dto)
    {
        var answer = await _resultRepo.GetAnswerAsync(dto.StudentId, dto.QuestionId);
        if (answer == null) return false;

        // طرح الدرجة القديمة لهذا السؤال (لو كان مُصحَّح من قبل) قبل إضافة الجديدة
        var oldMarks = answer.MarksObtained;

        answer.MarksObtained = dto.MarksObtained;
        answer.IsCorrect = dto.MarksObtained > 0;
        await _resultRepo.UpdateAnswerAsync(answer);

        var question = answer.Question;
        if (question == null) return false;

        var quizResult = await _resultRepo.GetAsync(dto.StudentId, question.QuizId);
        if (quizResult != null)
        {
            quizResult.TotalScore = quizResult.TotalScore - oldMarks + dto.MarksObtained;

            var allAnswers = await _resultRepo.GetAnswersByStudentAndQuizAsync(dto.StudentId, question.QuizId);
            quizResult.IsGraded = allAnswers.Where(a => a.Question?.QuestionType == "Essay")
                                            .All(a => a.IsCorrect.HasValue);
            await _resultRepo.UpdateAsync(quizResult);
        }

        return true;
    }

    /// <summary>قائمة الطلاب الذين سلّموا كويز معين - لشاشة التصحيح عند الأدمن</summary>
    public async Task<IEnumerable<QuizSubmissionSummaryDto>> GetSubmissionsAsync(int quizId)
    {
        var quiz = await _quizRepo.GetByIdWithQuestionsAsync(quizId);
        var hasEssayQuestions = quiz?.Questions.Any(q => q.QuestionType == "Essay") ?? false;

        var submissions = await _resultRepo.GetByQuizAsync(quizId);

        return submissions.Select(s => new QuizSubmissionSummaryDto
        {
            StudentId = s.StudentId,
            StudentName = s.Student?.FullName ?? "",
            TotalScore = s.TotalScore,
            MaxScore = quiz?.TotalMark ?? 0,
            IsGraded = s.IsGraded,
            HasEssay = hasEssayQuestions,
            SubmittedAt = s.SubmittedAt
        });
    }

    /// <summary>إجابات طالب معين بالتفصيل على كويز معين - لشاشة تصحيح المقالي</summary>
    public async Task<IEnumerable<AnswerResultDto>> GetStudentAnswersAsync(int quizId, int studentId)
    {
        var quiz = await _quizRepo.GetByIdWithQuestionsAsync(quizId);
        if (quiz == null) return Enumerable.Empty<AnswerResultDto>();

        var answers = await _resultRepo.GetAnswersByStudentAndQuizAsync(studentId, quizId);
        var answersByQuestion = answers.ToDictionary(a => a.QuestionId);

        return quiz.Questions.Select(q =>
        {
            answersByQuestion.TryGetValue(q.Id, out var ans);
            return new AnswerResultDto
            {
                QuestionId = q.Id,
                QuestionText = q.QuestionText,
                QuestionType = q.QuestionType,
                AnswerGiven = ans?.AnswerText ?? string.Empty,
                IsCorrect = ans?.IsCorrect,
                MarksObtained = ans?.MarksObtained ?? 0,
                MaxMarks = q.Marks
            };
        });
    }

    private static QuizDto MapToDto(Quiz q) => new()
    {
        Id = q.Id,
        Title = q.Title,
        SubjectName = q.Subject?.Name ?? "",
        LevelName = q.Level?.Name ?? "",
        LevelId = q.LevelId,
        TermId = q.TermId,
        TermNumber = q.Term?.TermNumber ?? 0,
        TotalMark = q.TotalMark,
        CreatedAt = q.CreatedAt,
        StartAt = q.StartAt,
        EndAt = q.EndAt,
        TimeStatus = GetTimeStatus(q.StartAt, q.EndAt),
        Questions = q.Questions.Select(question => new QuestionDto
        {
            Id = question.Id,
            QuestionText = question.QuestionText,
            QuestionType = question.QuestionType,
            Marks = question.Marks,
            Options = question.Options.Select(o => new OptionDto
            {
                Id = o.Id,
                OptionText = o.OptionText,
                IsCorrect = o.IsCorrect
            }).ToList()
        }).ToList()
    };

    /// <summary>يحسب حالة الكويز الزمنية الحالية: قبل البدء / نشط / مُقفل</summary>
    private static string GetTimeStatus(DateTime startAt, DateTime endAt)
    {
        var now = DateTime.UtcNow;
        if (now < startAt) return "NotStarted";
        if (now > endAt) return "Closed";
        return "Active";
    }
}

// ─── Result Service ────────────────────────────────────────
public class ResultService : IResultService
{
    private readonly IStudentRepository _studentRepo;
    private readonly ITermRepository _termRepo;
    private readonly ILevelRepository _levelRepo;
    private readonly IQuizResultRepository _quizResultRepo;
    private readonly ITermResultRepository _termResultRepo;
    private readonly IYearResultRepository _yearResultRepo;
    private readonly IGraduateRepository _graduateRepo;
    private readonly KarozDbContext _context;

    public ResultService(
        IStudentRepository studentRepo,
        ITermRepository termRepo,
        ILevelRepository levelRepo,
        IQuizResultRepository quizResultRepo,
        ITermResultRepository termResultRepo,
        IYearResultRepository yearResultRepo,
        IGraduateRepository graduateRepo,
        KarozDbContext context)
    {
        _studentRepo = studentRepo;
        _termRepo = termRepo;
        _levelRepo = levelRepo;
        _quizResultRepo = quizResultRepo;
        _termResultRepo = termResultRepo;
        _yearResultRepo = yearResultRepo;
        _graduateRepo = graduateRepo;
        _context = context;
    }

    public async Task<TermResultDto?> GetTermResultAsync(int studentId, int termId)
    {
        var student = await _studentRepo.GetByIdAsync(studentId);
        if (student == null) return null;

        var term = await _termRepo.GetByIdAsync(termId);
        if (term == null) return null;

        var quizResults = await _quizResultRepo.GetByStudentAndTermAsync(studentId, termId);
        var totalScore = quizResults.Sum(r => r.TotalScore);

        var termResult = await _termResultRepo.GetAsync(studentId, termId);
        if (termResult == null)
        {
            termResult = new TermResult
            {
                StudentId = studentId,
                TermId = termId,
                TotalScore = totalScore,
                Status = "Pending"
            };
            await _termResultRepo.CreateAsync(termResult);
        }
        else
        {
            termResult.TotalScore = totalScore;
            await _termResultRepo.UpdateAsync(termResult);
        }

        return new TermResultDto
        {
            StudentId = studentId,
            StudentName = student.FullName,
            TermId = termId,
            TermNumber = term.TermNumber,
            LevelId = term.LevelId,
            LevelName = term.Level?.Name ?? student.Level?.Name ?? "",
            TotalScore = totalScore,
            Status = termResult.Status,
            QuizScores = quizResults.Select(r => new QuizScoreDto
            {
                QuizId = r.QuizId,
                QuizTitle = r.Quiz?.Title ?? "",
                SubjectName = r.Quiz?.Subject?.Name ?? "",
                Score = r.TotalScore,
                MaxScore = r.Quiz?.TotalMark ?? 0
            }).ToList()
        };
    }

    public async Task<YearResultDto?> GetYearResultAsync(int studentId, int levelId)
    {
        var student = await _studentRepo.GetByIdAsync(studentId);
        if (student == null) return null;

        var level = await _levelRepo.GetByIdAsync(levelId);
        if (level == null) return null;

        var term1 = await _termRepo.GetByLevelAndNumberAsync(levelId, 1);
        var term2 = await _termRepo.GetByLevelAndNumberAsync(levelId, 2);

        decimal term1Score = 0, term2Score = 0;
        var term1Quizzes = new List<QuizScoreDto>();
        var term2Quizzes = new List<QuizScoreDto>();

        if (term1 != null)
        {
            var t1Results = await _quizResultRepo.GetByStudentAndTermAsync(studentId, term1.Id);
            term1Score = t1Results.Sum(r => r.TotalScore);
            term1Quizzes = t1Results.Select(r => new QuizScoreDto
            {
                QuizId = r.QuizId,
                QuizTitle = r.Quiz?.Title ?? "",
                SubjectName = r.Quiz?.Subject?.Name ?? "",
                Score = r.TotalScore,
                MaxScore = r.Quiz?.TotalMark ?? 0
            }).ToList();
        }
        if (term2 != null)
        {
            var t2Results = await _quizResultRepo.GetByStudentAndTermAsync(studentId, term2.Id);
            term2Score = t2Results.Sum(r => r.TotalScore);
            term2Quizzes = t2Results.Select(r => new QuizScoreDto
            {
                QuizId = r.QuizId,
                QuizTitle = r.Quiz?.Title ?? "",
                SubjectName = r.Quiz?.Subject?.Name ?? "",
                Score = r.TotalScore,
                MaxScore = r.Quiz?.TotalMark ?? 0
            }).ToList();
        }

        var yearResult = await _yearResultRepo.GetAsync(studentId, levelId);
        var finalScore = term1Score + term2Score;

        if (yearResult == null)
        {
            yearResult = new YearResult
            {
                StudentId = studentId,
                LevelId = levelId,
                Term1Score = term1Score,
                Term2Score = term2Score,
                FinalScore = finalScore,
                FinalDecision = "Pending"
            };
            await _yearResultRepo.CreateAsync(yearResult);
        }
        else
        {
            yearResult.Term1Score = term1Score;
            yearResult.Term2Score = term2Score;
            yearResult.FinalScore = finalScore;
            await _yearResultRepo.UpdateAsync(yearResult);
        }

        return new YearResultDto
        {
            StudentId = studentId,
            StudentName = student.FullName,
            StudentCode = student.StudentCode,
            Phone = student.Phone,
            LevelId = levelId,
            LevelName = level.Name,
            Term1Score = term1Score,
            Term2Score = term2Score,
            FinalScore = finalScore,
            FinalDecision = yearResult.FinalDecision,
            Term1Quizzes = term1Quizzes,
            Term2Quizzes = term2Quizzes
        };
    }

    /// <summary>
    /// تقرير شامل لكل طلاب مرحلة واحدة - يُستخدم لتصدير الإكسيل للأدمن (مرحلته فقط)
    /// يستثني الطلاب بحالة Pending (لم تُحدَّد مرحلتهم بعد من السوبر أدمن)
    /// </summary>
    public async Task<LevelResultsReportDto> GetLevelReportAsync(int levelId)
    {
        var level = await _levelRepo.GetByIdAsync(levelId);
        var levelName = level?.Name ?? "";

        var students = await _context.Students
            .Where(s => s.LevelId == levelId && s.Status != "Pending")
            .OrderBy(s => s.FullName)
            .ToListAsync();

        var report = new LevelResultsReportDto { LevelId = levelId, LevelName = levelName };

        foreach (var student in students)
        {
            var yearResult = await GetYearResultAsync(student.Id, levelId);
            if (yearResult != null)
                report.Students.Add(yearResult);
        }

        return report;
    }

    /// <summary>
    /// تقرير شامل لكل المراحل الخمس معاً - يُستخدم لتصدير الإكسيل للسوبر أدمن فقط
    /// </summary>
    public async Task<FullInstituteReportDto> GetFullInstituteReportAsync()
    {
        var levels = await _levelRepo.GetAllAsync();
        var report = new FullInstituteReportDto();

        foreach (var level in levels.OrderBy(l => l.OrderNumber))
        {
            var levelReport = await GetLevelReportAsync(level.Id);
            report.Levels.Add(levelReport);
        }

        return report;
    }

    public async Task<string> PromoteTerm1Async(PromoteTerm1Dto dto)
    {
        var student = await _studentRepo.GetByIdAsync(dto.StudentId);
        if (student == null) return "الطالب غير موجود";

        var term1 = await _termRepo.GetByLevelAndNumberAsync(student.LevelId, 1);
        if (term1 == null) return "الترم غير موجود";

        switch (dto.Decision)
        {
            case "Failed":
                await _studentRepo.DeleteAsync(dto.StudentId);
                return "تم حذف الطالب نهائياً من قاعدة البيانات";

            case "Repeated":
                var term1Results = await _quizResultRepo.GetByStudentAndTermAsync(dto.StudentId, term1.Id);
                foreach (var result in term1Results)
                {
                    result.TotalScore = 0;
                    await _quizResultRepo.UpdateAsync(result);
                }
                var termResult = await _termResultRepo.GetAsync(dto.StudentId, term1.Id);
                if (termResult != null)
                {
                    termResult.TotalScore = 0;
                    termResult.Status = "Repeated";
                    await _termResultRepo.UpdateAsync(termResult);
                }
                student.Status = "Repeated";
                await _studentRepo.UpdateAsync(student);
                return "تم تصفير درجات الطالب وإعادته للترم الأول";

            case "Continued":
                var term2 = await _termRepo.GetByLevelAndNumberAsync(student.LevelId, 2);
                if (term2 == null) return "الترم الثاني غير موجود";

                var t1Result = await _termResultRepo.GetAsync(dto.StudentId, term1.Id);
                if (t1Result != null)
                {
                    t1Result.Status = "Continued";
                    await _termResultRepo.UpdateAsync(t1Result);
                }

                student.TermId = term2.Id;
                student.Status = "Active";
                await _studentRepo.UpdateAsync(student);
                return "تم ترقية الطالب للترم الثاني";

            default:
                return "قرار غير صحيح";
        }
    }

    public async Task<string> PromoteTerm2Async(PromoteTerm2Dto dto)
    {
        var student = await _studentRepo.GetByIdAsync(dto.StudentId);
        if (student == null) return "الطالب غير موجود";

        var currentLevel = await _levelRepo.GetByIdAsync(student.LevelId);
        if (currentLevel == null) return "المرحلة غير موجودة";

        switch (dto.Decision)
        {
            case "Passed":
                if (currentLevel.OrderNumber == 5)
                {
                    var graduate = new Graduate
                    {
                        StudentId = dto.StudentId,
                        GraduationDate = DateTime.UtcNow
                    };
                    await _graduateRepo.CreateAsync(graduate);
                    student.Status = "Graduated";
                    await _studentRepo.UpdateAsync(student);
                    return "مبروك! تم تخريج الطالب وإضافته لقائمة الخريجين";
                }
                else
                {
                    var nextLevel = await _context.Levels
                        .FirstOrDefaultAsync(l => l.OrderNumber == currentLevel.OrderNumber + 1);
                    if (nextLevel == null) return "لا توجد مرحلة تالية";

                    var nextTerm1 = await _termRepo.GetByLevelAndNumberAsync(nextLevel.Id, 1);
                    if (nextTerm1 == null) return "ترم المرحلة التالية غير موجود";

                    var yearResult = await _yearResultRepo.GetAsync(dto.StudentId, student.LevelId);
                    if (yearResult != null)
                    {
                        yearResult.FinalDecision = "Passed";
                        await _yearResultRepo.UpdateAsync(yearResult);
                    }

                    student.LevelId = nextLevel.Id;
                    student.TermId = nextTerm1.Id;
                    student.Status = "Active";
                    await _studentRepo.UpdateAsync(student);
                    return $"تم ترقية الطالب إلى {nextLevel.Name}";
                }

            case "Repeated":
                var term1ForRepeat = await _termRepo.GetByLevelAndNumberAsync(student.LevelId, 1);
                if (term1ForRepeat == null) return "الترم الأول غير موجود";

                var allResults = await _context.StudentQuizResults
                    .Where(r => r.StudentId == dto.StudentId)
                    .ToListAsync();
                foreach (var r in allResults) r.TotalScore = 0;
                await _context.SaveChangesAsync();

                var yearRes = await _yearResultRepo.GetAsync(dto.StudentId, student.LevelId);
                if (yearRes != null)
                {
                    yearRes.Term1Score = 0;
                    yearRes.Term2Score = 0;
                    yearRes.FinalScore = 0;
                    yearRes.FinalDecision = "Repeated";
                    await _yearResultRepo.UpdateAsync(yearRes);
                }

                student.TermId = term1ForRepeat.Id;
                student.Status = "Repeated";
                await _studentRepo.UpdateAsync(student);
                return "تم إعادة الطالب لنفس المرحلة وتصفير درجاته";

            case "Failed":
                await _studentRepo.DeleteAsync(dto.StudentId);
                return "تم حذف الطالب نهائياً من قاعدة البيانات";

            default:
                return "قرار غير صحيح";
        }
    }

    public async Task<DashboardDto> GetDashboardAsync(List<int>? adminLevelIds = null)
    {
        var studentsQuery = _context.Students
            .Where(s => s.Status != "Pending")
            .AsQueryable();

        if (adminLevelIds != null && adminLevelIds.Any())
            studentsQuery = studentsQuery.Where(s => adminLevelIds.Contains(s.LevelId));

        var totalStudents = await studentsQuery.CountAsync();

        var quizzesQuery = _context.Quizzes.AsQueryable();
        if (adminLevelIds != null && adminLevelIds.Any())
            quizzesQuery = quizzesQuery.Where(q => adminLevelIds.Contains(q.LevelId));
        var totalQuizzes = await quizzesQuery.CountAsync();

        var graduatesQuery = _context.Graduates.Include(g => g.Student).AsQueryable();
        if (adminLevelIds != null && adminLevelIds.Any())
            graduatesQuery = graduatesQuery.Where(g => adminLevelIds.Contains(g.Student.LevelId));
        var totalGraduates = await graduatesQuery.CountAsync();

        var pendingUsers = await _context.Users.CountAsync(u => u.Role == "Pending");
        var totalAdmins = await _context.Users.CountAsync(u => u.Role == "Admin");

        var levels = await _levelRepo.GetAllAsync();
        var filteredLevels = adminLevelIds != null && adminLevelIds.Any()
            ? levels.Where(l => adminLevelIds.Contains(l.Id))
            : levels;

        var distribution = new List<LevelDistributionDto>();

        foreach (var level in filteredLevels)
        {
            var term1 = await _termRepo.GetByLevelAndNumberAsync(level.Id, 1);
            var term2 = await _termRepo.GetByLevelAndNumberAsync(level.Id, 2);

            int t1Count = term1 != null
                ? await _context.Students.CountAsync(
                    s => s.LevelId == level.Id && s.TermId == term1.Id && s.Status != "Pending")
                : 0;
            int t2Count = term2 != null
                ? await _context.Students.CountAsync(
                    s => s.LevelId == level.Id && s.TermId == term2.Id && s.Status != "Pending")
                : 0;

            distribution.Add(new LevelDistributionDto
            {
                LevelName = level.Name,
                Term1Count = t1Count,
                Term2Count = t2Count,
                TotalCount = t1Count + t2Count
            });
        }

        return new DashboardDto
        {
            TotalStudents = totalStudents,
            TotalQuizzes = totalQuizzes,
            TotalGraduates = totalGraduates,
            PendingUsers = pendingUsers,
            TotalAdmins = totalAdmins,
            LevelDistribution = distribution
        };
    }
}

// ─── Graduate Service ──────────────────────────────────────
public class GraduateService : IGraduateService
{
    private readonly KarozDbContext _context;

    public GraduateService(KarozDbContext context)
    {
        _context = context;
    }

    public async Task<IEnumerable<GraduateDto>> GetAllAsync(List<int>? adminLevelIds = null)
    {
        var query = _context.Graduates
            .Include(g => g.Student)
            .AsQueryable();

        if (adminLevelIds != null && adminLevelIds.Any())
            query = query.Where(g => adminLevelIds.Contains(g.Student.LevelId));

        var graduates = await query.OrderByDescending(g => g.GraduationDate).ToListAsync();

        return graduates.Select(g => new GraduateDto
        {
            Id = g.Id,
            StudentId = g.StudentId,
            StudentName = g.Student?.FullName ?? "",
            Phone = g.Student?.Phone ?? "",
            GraduationDate = g.GraduationDate,
            Notes = g.Notes
        });
    }
}
