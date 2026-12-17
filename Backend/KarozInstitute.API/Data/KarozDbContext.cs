using Microsoft.EntityFrameworkCore;
using KarozInstitute.API.Models;

namespace KarozInstitute.API.Data;

/// <summary>
/// DbContext الرئيسي لمعهد الكاروز
/// يحتوي على جميع الجداول وإعداداتها
/// </summary>
public class KarozDbContext : DbContext
{
    public KarozDbContext(DbContextOptions<KarozDbContext> options) : base(options) { }

    // ─── DbSets (الجداول) ──────────────────────────────────
    public DbSet<User> Users { get; set; }
    public DbSet<Student> Students { get; set; }
    public DbSet<AdminLevel> AdminLevels { get; set; }
    public DbSet<Level> Levels { get; set; }
    public DbSet<Term> Terms { get; set; }
    public DbSet<Subject> Subjects { get; set; }
    public DbSet<Quiz> Quizzes { get; set; }
    public DbSet<Question> Questions { get; set; }
    public DbSet<QuestionOption> QuestionOptions { get; set; }
    public DbSet<StudentQuizResult> StudentQuizResults { get; set; }
    public DbSet<StudentAnswer> StudentAnswers { get; set; }
    public DbSet<TermResult> TermResults { get; set; }
    public DbSet<YearResult> YearResults { get; set; }
    public DbSet<Graduate> Graduates { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // ─── User Configuration ────────────────────────────
        modelBuilder.Entity<User>(entity =>
        {
            entity.HasKey(u => u.Id);
            entity.HasIndex(u => u.Email).IsUnique();
            entity.Property(u => u.Email).IsRequired().HasMaxLength(256);
            entity.Property(u => u.FullName).IsRequired().HasMaxLength(200);
            entity.Property(u => u.Role).IsRequired().HasDefaultValue("Pending");
            entity.Property(u => u.Phone).IsRequired().HasMaxLength(20);
        });


        // AdminLevel Configuration
        modelBuilder.Entity<AdminLevel>(entity =>
        {
            entity.HasKey(al => al.Id);
            entity.HasOne(al => al.User)
                  .WithMany(u => u.AdminLevels)
                  .HasForeignKey(al => al.UserId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(al => al.Level)
                  .WithMany(l => l.AdminLevels)
                  .HasForeignKey(al => al.LevelId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        // Student Configuration────────
        modelBuilder.Entity<Student>(entity =>
        {
            entity.HasKey(s => s.Id);
            entity.HasOne(s => s.User)
                  .WithOne(u => u.Student)
                  .HasForeignKey<Student>(s => s.UserId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(s => s.Level)
                  .WithMany(l => l.Students)
                  .HasForeignKey(s => s.LevelId)
                  .OnDelete(DeleteBehavior.Restrict);
            entity.HasOne(s => s.Term)
                  .WithMany(t => t.Students)
                  .HasForeignKey(s => s.TermId)
                  .OnDelete(DeleteBehavior.Restrict);
        });

        // ─── Level Configuration ───────────────────────────
        modelBuilder.Entity<Level>(entity =>
        {
            entity.HasKey(l => l.Id);
            entity.Property(l => l.Name).IsRequired().HasMaxLength(100);
        });

        // ─── Term Configuration ────────────────────────────
        modelBuilder.Entity<Term>(entity =>
        {
            entity.HasKey(t => t.Id);
            entity.HasOne(t => t.Level)
                  .WithMany(l => l.Terms)
                  .HasForeignKey(t => t.LevelId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        // ─── Subject Configuration ─────────────────────────
        modelBuilder.Entity<Subject>(entity =>
        {
            entity.HasKey(s => s.Id);
            entity.Property(s => s.Name).IsRequired().HasMaxLength(200);
            entity.HasOne(s => s.Term)
                  .WithMany(t => t.Subjects)
                  .HasForeignKey(s => s.TermId)
                  .OnDelete(DeleteBehavior.Restrict);
            entity.HasOne(s => s.Level)
                  .WithMany(l => l.Subjects)
                  .HasForeignKey(s => s.LevelId)
                  .OnDelete(DeleteBehavior.Restrict);
        });

        // ─── Quiz Configuration ────────────────────────────
        modelBuilder.Entity<Quiz>(entity =>
        {
            entity.HasKey(q => q.Id);
            entity.Property(q => q.TotalMark).HasColumnType("decimal(10,2)");
            entity.HasOne(q => q.Subject)
                  .WithMany(s => s.Quizzes)
                  .HasForeignKey(q => q.SubjectId)
                  .OnDelete(DeleteBehavior.Restrict);
            entity.HasOne(q => q.Term)
                  .WithMany(t => t.Quizzes)
                  .HasForeignKey(q => q.TermId)
                  .OnDelete(DeleteBehavior.Restrict);
            entity.HasOne(q => q.Level)
                  .WithMany()
                  .HasForeignKey(q => q.LevelId)
                  .OnDelete(DeleteBehavior.Restrict);
        });

        // ─── Question Configuration ────────────────────────
        modelBuilder.Entity<Question>(entity =>
        {
            entity.HasKey(q => q.Id);
            entity.Property(q => q.Marks).HasColumnType("decimal(10,2)");
            entity.Property(q => q.QuestionType).IsRequired().HasMaxLength(50);
            entity.HasOne(q => q.Quiz)
                  .WithMany(qz => qz.Questions)
                  .HasForeignKey(q => q.QuizId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        // ─── QuestionOption Configuration ─────────────────
        modelBuilder.Entity<QuestionOption>(entity =>
        {
            entity.HasKey(o => o.Id);
            entity.HasOne(o => o.Question)
                  .WithMany(q => q.Options)
                  .HasForeignKey(o => o.QuestionId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        // ─── StudentQuizResult Configuration ──────────────
        modelBuilder.Entity<StudentQuizResult>(entity =>
        {
            entity.HasKey(r => r.Id);
            entity.Property(r => r.TotalScore).HasColumnType("decimal(10,2)");
            entity.HasOne(r => r.Student)
                  .WithMany(s => s.QuizResults)
                  .HasForeignKey(r => r.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(r => r.Quiz)
                  .WithMany(q => q.StudentResults)
                  .HasForeignKey(r => r.QuizId)
                  .OnDelete(DeleteBehavior.Restrict);
        });

        // ─── StudentAnswer Configuration ───────────────────
        modelBuilder.Entity<StudentAnswer>(entity =>
        {
            entity.HasKey(a => a.Id);
            entity.Property(a => a.MarksObtained).HasColumnType("decimal(10,2)");
            entity.HasOne(a => a.Student)
                  .WithMany(s => s.Answers)
                  .HasForeignKey(a => a.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(a => a.Question)
                  .WithMany(q => q.StudentAnswers)
                  .HasForeignKey(a => a.QuestionId)
                  .OnDelete(DeleteBehavior.Restrict);
        });

        // ─── TermResult Configuration ──────────────────────
        modelBuilder.Entity<TermResult>(entity =>
        {
            entity.HasKey(r => r.Id);
            entity.Property(r => r.TotalScore).HasColumnType("decimal(10,2)");
            entity.HasOne(r => r.Student)
                  .WithMany(s => s.TermResults)
                  .HasForeignKey(r => r.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(r => r.Term)
                  .WithMany()
                  .HasForeignKey(r => r.TermId)
                  .OnDelete(DeleteBehavior.Restrict);
        });

        // ─── YearResult Configuration ──────────────────────
        modelBuilder.Entity<YearResult>(entity =>
        {
            entity.HasKey(r => r.Id);
            entity.Property(r => r.Term1Score).HasColumnType("decimal(10,2)");
            entity.Property(r => r.Term2Score).HasColumnType("decimal(10,2)");
            entity.Property(r => r.FinalScore).HasColumnType("decimal(10,2)");
            entity.HasOne(r => r.Student)
                  .WithMany(s => s.YearResults)
                  .HasForeignKey(r => r.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(r => r.Level)
                  .WithMany()
                  .HasForeignKey(r => r.LevelId)
                  .OnDelete(DeleteBehavior.Restrict);
        });

        // ─── Graduate Configuration ────────────────────────
        modelBuilder.Entity<Graduate>(entity =>
        {
            entity.HasKey(g => g.Id);
            entity.HasOne(g => g.Student)
                  .WithOne(s => s.Graduate)
                  .HasForeignKey<Graduate>(g => g.StudentId)
                  .OnDelete(DeleteBehavior.Cascade);
        });

        // ─── Seed Data - المراحل الدراسية ─────────────────
        SeedData(modelBuilder);
    }

    /// <summary>بيانات أولية للمراحل والترمين والمواد</summary>
    private static void SeedData(ModelBuilder modelBuilder)
    {
        // المراحل الدراسية
        modelBuilder.Entity<Level>().HasData(
            new Level { Id = 1, Name = "سنة أولى كاروز", OrderNumber = 1 },
            new Level { Id = 2, Name = "سنة ثانية كاروز", OrderNumber = 2 },
            new Level { Id = 3, Name = "سنة ثالثة كاروز", OrderNumber = 3 },
            new Level { Id = 4, Name = "سنة رابعة كاروز", OrderNumber = 4 },
            new Level { Id = 5, Name = "سنة خامسة كاروز", OrderNumber = 5 }
        );

        // الترمين لكل مرحلة
        modelBuilder.Entity<Term>().HasData(
            // سنة أولى
            new Term { Id = 1, LevelId = 1, TermNumber = 1 },
            new Term { Id = 2, LevelId = 1, TermNumber = 2 },
            // سنة ثانية
            new Term { Id = 3, LevelId = 2, TermNumber = 1 },
            new Term { Id = 4, LevelId = 2, TermNumber = 2 },
            // سنة ثالثة
            new Term { Id = 5, LevelId = 3, TermNumber = 1 },
            new Term { Id = 6, LevelId = 3, TermNumber = 2 },
            // سنة رابعة
            new Term { Id = 7, LevelId = 4, TermNumber = 1 },
            new Term { Id = 8, LevelId = 4, TermNumber = 2 },
            // سنة خامسة
            new Term { Id = 9, LevelId = 5, TermNumber = 1 },
            new Term { Id = 10, LevelId = 5, TermNumber = 2 }
        );

        // المواد - سنة أولى ترم 1
        var subjects = new List<Subject>
        {
            // ─── سنة أولى - ترم 1 ───
            new Subject { Id = 1,  LevelId = 1, TermId = 1, Name = "بانوراما العهد القديم" },
            new Subject { Id = 2,  LevelId = 1, TermId = 1, Name = "بانوراما العهد الجديد" },
            new Subject { Id = 3,  LevelId = 1, TermId = 1, Name = "كيف وصل الكتاب المقدس" },
            new Subject { Id = 4,  LevelId = 1, TermId = 1, Name = "استحالة تحريف الكتاب المقدس" },
            new Subject { Id = 5,  LevelId = 1, TermId = 1, Name = "معجزة الأصم" },
            new Subject { Id = 6,  LevelId = 1, TermId = 1, Name = "معجزة المفلوج" },
            new Subject { Id = 7,  LevelId = 1, TermId = 1, Name = "الوحدانية والثالوث" },
            new Subject { Id = 8,  LevelId = 1, TermId = 1, Name = "جغرافيا 1" },
            // ─── سنة أولى - ترم 2 ───
            new Subject { Id = 9,  LevelId = 1, TermId = 2, Name = "تاريخ 1" },
            new Subject { Id = 10, LevelId = 1, TermId = 2, Name = "راعوث" },
            new Subject { Id = 11, LevelId = 1, TermId = 2, Name = "مار مرقس" },
            new Subject { Id = 12, LevelId = 1, TermId = 2, Name = "خروف الفصح" },
            new Subject { Id = 13, LevelId = 1, TermId = 2, Name = "الحية النحاسية" },
            new Subject { Id = 14, LevelId = 1, TermId = 2, Name = "عيد الفصح والفطير" },
            // ─── سنة ثانية - ترم 1 ───
            new Subject { Id = 15, LevelId = 2, TermId = 3, Name = "شخصيات تشابهت مع يوسف" },
            new Subject { Id = 16, LevelId = 2, TermId = 3, Name = "شخصيات تشابهت مع اسحاق" },
            new Subject { Id = 17, LevelId = 2, TermId = 3, Name = "سر المعمودية" },
            new Subject { Id = 18, LevelId = 2, TermId = 3, Name = "استير" },
            new Subject { Id = 19, LevelId = 2, TermId = 3, Name = "استفانوس" },
            new Subject { Id = 20, LevelId = 2, TermId = 3, Name = "مثل الفريسي والعشار" },
            new Subject { Id = 21, LevelId = 2, TermId = 3, Name = "مثل الوزنات" },
            new Subject { Id = 22, LevelId = 2, TermId = 3, Name = "تاريخ 2" },
            // ─── سنة ثانية - ترم 2 ───
            new Subject { Id = 23, LevelId = 2, TermId = 4, Name = "جغرافيا 2" },
            new Subject { Id = 24, LevelId = 2, TermId = 4, Name = "تاريخ 2" },
            new Subject { Id = 25, LevelId = 2, TermId = 4, Name = "مفهوم الايمان" },
            new Subject { Id = 26, LevelId = 2, TermId = 4, Name = "مفهوم الرجاء" },
            new Subject { Id = 27, LevelId = 2, TermId = 4, Name = "النباتات" },
            new Subject { Id = 28, LevelId = 2, TermId = 4, Name = "عيد الباكورات" },
            // ─── سنة ثالثة - ترم 1 ───
            new Subject { Id = 29, LevelId = 3, TermId = 5, Name = "جغرافيا 3" },
            new Subject { Id = 30, LevelId = 3, TermId = 5, Name = "بانوراما الذبائح" },
            new Subject { Id = 31, LevelId = 3, TermId = 5, Name = "مفهوم المحبة" },
            new Subject { Id = 32, LevelId = 3, TermId = 5, Name = "مفهوم القداسة" },
            new Subject { Id = 33, LevelId = 3, TermId = 5, Name = "بطرس" },
            new Subject { Id = 34, LevelId = 3, TermId = 5, Name = "يوحنا الحبيب" },
            new Subject { Id = 35, LevelId = 3, TermId = 5, Name = "الأيقونات" },
            new Subject { Id = 36, LevelId = 3, TermId = 5, Name = "الأمراض في الكتاب" },
            // ─── سنة ثالثة - ترم 2 ───
            new Subject { Id = 37, LevelId = 3, TermId = 6, Name = "تاريخ 3" },
            new Subject { Id = 38, LevelId = 3, TermId = 6, Name = "سر المرضى" },
            new Subject { Id = 39, LevelId = 3, TermId = 6, Name = "سر الميرون" },
            new Subject { Id = 40, LevelId = 3, TermId = 6, Name = "النبوات" },
            new Subject { Id = 41, LevelId = 3, TermId = 6, Name = "عيد الاسابيع" },
            new Subject { Id = 42, LevelId = 3, TermId = 6, Name = "عيد الابواق" },
            new Subject { Id = 43, LevelId = 3, TermId = 6, Name = "قانون الايمان في أفسس" },
            // ─── سنة رابعة - ترم 1 ───
            new Subject { Id = 44, LevelId = 4, TermId = 7, Name = "الموسيقى" },
            new Subject { Id = 45, LevelId = 4, TermId = 7, Name = "مفهوم القداسة" },
            new Subject { Id = 46, LevelId = 4, TermId = 7, Name = "مفهوم الايمان" },
            new Subject { Id = 47, LevelId = 4, TermId = 7, Name = "الوحي" },
            new Subject { Id = 48, LevelId = 4, TermId = 7, Name = "يوحنا المعمدان" },
            new Subject { Id = 49, LevelId = 4, TermId = 7, Name = "ارميا النبي" },
            new Subject { Id = 50, LevelId = 4, TermId = 7, Name = "تاريخ 4" },
            new Subject { Id = 51, LevelId = 4, TermId = 7, Name = "اعياد 4" },
            // ─── سنة رابعة - ترم 2 ───
            new Subject { Id = 52, LevelId = 4, TermId = 8, Name = "جغرافيا 4" },
            new Subject { Id = 53, LevelId = 4, TermId = 8, Name = "سر التوبة والاعتراف" },
            new Subject { Id = 54, LevelId = 4, TermId = 8, Name = "سر الافخارستيا" },
            new Subject { Id = 55, LevelId = 4, TermId = 8, Name = "السيد المسيح في الاناجيل" },
            new Subject { Id = 56, LevelId = 4, TermId = 8, Name = "السيد المسيح في الاعمال" },
            new Subject { Id = 57, LevelId = 4, TermId = 8, Name = "الموازيين" },
            new Subject { Id = 58, LevelId = 4, TermId = 8, Name = "قانون الاعمال في نيقية" },
            // ─── سنة خامسة - ترم 1 ───
            new Subject { Id = 59, LevelId = 5, TermId = 9, Name = "سر الزيجة" },
            new Subject { Id = 60, LevelId = 5, TermId = 9, Name = "سر الكهنوت" },
            new Subject { Id = 61, LevelId = 5, TermId = 9, Name = "اعياد سيدية كبرى" },
            new Subject { Id = 62, LevelId = 5, TermId = 9, Name = "ترجمات" },
            new Subject { Id = 63, LevelId = 5, TermId = 9, Name = "مفهوم التبرير والنعمة" },
            new Subject { Id = 64, LevelId = 5, TermId = 9, Name = "مفهوم الجهاد" },
            new Subject { Id = 65, LevelId = 5, TermId = 9, Name = "جغرافيا 5" },
            new Subject { Id = 66, LevelId = 5, TermId = 9, Name = "قانون الايمان في مجمع القسطنطينية" },
            // ─── سنة خامسة - ترم 2 ───
            new Subject { Id = 67, LevelId = 5, TermId = 10, Name = "السيد المسيح في الرسايل" },
            new Subject { Id = 68, LevelId = 5, TermId = 10, Name = "السيد المسيح في رؤيا" },
            new Subject { Id = 69, LevelId = 5, TermId = 10, Name = "الاسفار القانونية الثانية" },
            new Subject { Id = 70, LevelId = 5, TermId = 10, Name = "عيد المظال" },
            new Subject { Id = 71, LevelId = 5, TermId = 10, Name = "عيد الكفارة" },
            new Subject { Id = 72, LevelId = 5, TermId = 10, Name = "تاريخ 5" },
            new Subject { Id = 73, LevelId = 5, TermId = 10, Name = "السنة اليهودية" },
        };
        modelBuilder.Entity<Subject>().HasData(subjects);

        // Admin user seed
        // SuperAdmin الافتراضي - يسجل الدخول برقم: 01000000000
        modelBuilder.Entity<User>().HasData(
            new User
            {
                Id = 1,
                FullName = "مدير النظام",
                Phone = "01000000000",
                Email = "01000000000@karoz.app",
                PasswordHash = BCrypt.Net.BCrypt.HashPassword("Admin@123456"),
                Role = "SuperAdmin",
                CreatedAt = new DateTime(2024, 1, 1)
            }
        );
    }
}
