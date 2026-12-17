// ============================================================
// Services/Implementations/ExcelExportService.cs
// تصدير تقرير شامل لكل الطلاب في ملف Excel واحد
// الأدمن: مرحلته فقط (sheet واحد)
// السوبر أدمن: كل المراحل الخمس معاً (sheet لكل مرحلة في نفس الملف)
// ============================================================

using ClosedXML.Excel;
using KarozInstitute.API.DTOs;
using KarozInstitute.API.Services.Interfaces;

namespace KarozInstitute.API.Services.Implementations;

public class ExcelExportService : IExcelExportService
{
    // ─── الألوان (طابع كنسي: ذهبي وأزرق غامق) ────────────────
    private static readonly XLColor DarkBlue = XLColor.FromArgb(13, 27, 62);
    private static readonly XLColor Gold = XLColor.FromArgb(212, 175, 55);
    private static readonly XLColor LightGold = XLColor.FromArgb(232, 200, 74);
    private static readonly XLColor OffWhite = XLColor.FromArgb(245, 240, 232);
    private static readonly XLColor LightGreen = XLColor.FromArgb(232, 245, 233);
    private static readonly XLColor LightRed = XLColor.FromArgb(255, 235, 235);
    private static readonly XLColor LightYellow = XLColor.FromArgb(255, 248, 220);

    /// <summary>تقرير مرحلة واحدة - ملف فيه sheet واحد بكل طلاب المرحلة - يُستخدم من الأدمن</summary>
    public byte[] GenerateLevelReportExcel(LevelResultsReportDto report)
    {
        using var workbook = new XLWorkbook();
        AddLevelSheet(workbook, report);

        using var stream = new MemoryStream();
        workbook.SaveAs(stream);
        return stream.ToArray();
    }

    /// <summary>تقرير كل المراحل معاً - sheet مستقل لكل مرحلة في نفس الملف - للسوبر أدمن فقط</summary>
    public byte[] GenerateFullInstituteReportExcel(FullInstituteReportDto report)
    {
        using var workbook = new XLWorkbook();

        foreach (var levelReport in report.Levels)
        {
            AddLevelSheet(workbook, levelReport);
        }

        // sheet إضافي يلخّص كل المراحل في صفحة واحدة (نظرة عامة)
        AddSummarySheet(workbook, report);

        using var stream = new MemoryStream();
        workbook.SaveAs(stream);
        return stream.ToArray();
    }

    /// <summary>
    /// يبني sheet لمرحلة واحدة: صف لكل طالب يعرض مجموع الترم الأول والثاني والنهائي
    /// مع تلوين حسب النجاح/الرسوب (50% فما فوق = أخضر)
    /// </summary>
    private void AddLevelSheet(XLWorkbook workbook, LevelResultsReportDto report)
    {
        // اسم الـ Sheet لا يقبل بعض الرموز ولا يتجاوز 31 حرف
        var sheetName = SanitizeSheetName(report.LevelName);
        var sheet = workbook.Worksheets.Add(sheetName);
        sheet.RightToLeft = true;

        int row = 1;

        // ─── رأس التقرير ──────────────────────────────────────
        sheet.Range(row, 1, row, 7).Merge();
        var title = sheet.Cell(row, 1);
        title.Value = "معهد الكاروز للدراسات الكتابية";
        title.Style.Font.Bold = true;
        title.Style.Font.FontSize = 16;
        title.Style.Font.FontColor = Gold;
        title.Style.Fill.BackgroundColor = DarkBlue;
        title.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
        sheet.Row(row).Height = 28;
        row++;

        sheet.Range(row, 1, row, 7).Merge();
        var subtitle = sheet.Cell(row, 1);
        subtitle.Value = $"تقرير النتيجة النهائية - {report.LevelName}";
        subtitle.Style.Font.Bold = true;
        subtitle.Style.Font.FontSize = 13;
        subtitle.Style.Fill.BackgroundColor = OffWhite;
        subtitle.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
        row++;

        sheet.Range(row, 1, row, 7).Merge();
        var dateCell = sheet.Cell(row, 1);
        dateCell.Value = $"تاريخ التقرير: {DateTime.Now:yyyy/MM/dd  hh:mm tt}";
        dateCell.Style.Font.FontSize = 10;
        dateCell.Style.Font.FontColor = XLColor.Gray;
        dateCell.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
        row += 2;

        if (report.Students.Count == 0)
        {
            sheet.Range(row, 1, row, 7).Merge();
            var empty = sheet.Cell(row, 1);
            empty.Value = "لا يوجد طلاب مسجَّلون في هذه المرحلة";
            empty.Style.Font.FontColor = XLColor.Gray;
            empty.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
            FormatColumns(sheet);
            return;
        }

        // ─── رأس الجدول ───────────────────────────────────────
        var headers = new[]
        {
            "م", "اسم الطالب", "كود الطالب", "رقم الهاتف",
            "إجمالي الترم الأول", "إجمالي الترم الثاني", "المجموع النهائي", "القرار الحالي"
        };
        for (int i = 0; i < headers.Length; i++)
        {
            var c = sheet.Cell(row, i + 1);
            c.Value = headers[i];
            c.Style.Font.Bold = true;
            c.Style.Font.FontColor = DarkBlue;
            c.Style.Fill.BackgroundColor = LightGold;
            c.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
            c.Style.Border.OutsideBorder = XLBorderStyleValues.Thin;
        }
        sheet.Row(row).Height = 22;
        row++;

        int index = 1;
        decimal sumTerm1 = 0, sumTerm2 = 0, sumFinal = 0;

        foreach (var s in report.Students)
        {
            var decisionAr = s.FinalDecision switch
            {
                "Passed" => "ناجح",
                "Repeated" => "إعادة",
                "Failed" => "راسب",
                _ => "قيد المراجعة"
            };

            sheet.Cell(row, 1).Value = index++;
            sheet.Cell(row, 2).Value = s.StudentName;
            sheet.Cell(row, 3).Value = s.StudentCode ?? "—";
            sheet.Cell(row, 4).Value = s.Phone;
            sheet.Cell(row, 5).Value = s.Term1Score;
            sheet.Cell(row, 6).Value = s.Term2Score;
            sheet.Cell(row, 7).Value = s.FinalScore;
            sheet.Cell(row, 8).Value = decisionAr;

            sumTerm1 += s.Term1Score;
            sumTerm2 += s.Term2Score;
            sumFinal += s.FinalScore;

            var rowColor = s.FinalDecision switch
            {
                "Passed" => LightGreen,
                "Failed" => LightRed,
                "Repeated" => LightYellow,
                _ => XLColor.White
            };

            for (int c = 1; c <= 8; c++)
            {
                var cell = sheet.Cell(row, c);
                cell.Style.Border.OutsideBorder = XLBorderStyleValues.Thin;
                cell.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
                cell.Style.Fill.BackgroundColor = rowColor;
            }
            // اسم الطالب يبقى محاذى لليمين لقراءة أوضح
            sheet.Cell(row, 2).Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Right;
            row++;
        }

        // ─── صف الإجمالي العام للمرحلة ────────────────────────
        sheet.Range(row, 1, row, 4).Merge();
        var totalLabel = sheet.Cell(row, 1);
        totalLabel.Value = $"إجمالي عدد الطلاب: {report.Students.Count}";
        totalLabel.Style.Font.Bold = true;
        totalLabel.Style.Fill.BackgroundColor = DarkBlue;
        totalLabel.Style.Font.FontColor = Gold;
        totalLabel.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;

        sheet.Cell(row, 5).Value = sumTerm1;
        sheet.Cell(row, 6).Value = sumTerm2;
        sheet.Cell(row, 7).Value = sumFinal;
        for (int c = 5; c <= 7; c++)
        {
            sheet.Cell(row, c).Style.Font.Bold = true;
            sheet.Cell(row, c).Style.Fill.BackgroundColor = Gold;
            sheet.Cell(row, c).Style.Font.FontColor = DarkBlue;
            sheet.Cell(row, c).Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
        }
        sheet.Cell(row, 8).Style.Fill.BackgroundColor = DarkBlue;
        sheet.Row(row).Height = 22;
        row += 2;

        // ─── دليل الألوان ─────────────────────────────────────
        AddLegend(sheet, row);

        FormatColumns(sheet);
        sheet.SheetView.FreezeRows(5); // تثبيت الرأس عند التمرير
    }

    /// <summary>صفحة ملخّص عامة تجمع كل المراحل في نظرة واحدة - للسوبر أدمن</summary>
    private void AddSummarySheet(XLWorkbook workbook, FullInstituteReportDto report)
    {
        var sheet = workbook.Worksheets.Add("نظرة عامة");
        sheet.SetTabActive();
        sheet.RightToLeft = true;

        // يجعل صفحة "نظرة عامة" أول صفحة تظهر للمستخدم
        sheet.Position = 1;

        int row = 1;

        sheet.Range(row, 1, row, 5).Merge();
        var title = sheet.Cell(row, 1);
        title.Value = "معهد الكاروز - نظرة عامة على كل المراحل";
        title.Style.Font.Bold = true;
        title.Style.Font.FontSize = 16;
        title.Style.Font.FontColor = Gold;
        title.Style.Fill.BackgroundColor = DarkBlue;
        title.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
        sheet.Row(row).Height = 28;
        row++;

        sheet.Range(row, 1, row, 5).Merge();
        sheet.Cell(row, 1).Value = $"تاريخ التقرير: {DateTime.Now:yyyy/MM/dd  hh:mm tt}";
        sheet.Cell(row, 1).Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
        sheet.Cell(row, 1).Style.Font.FontColor = XLColor.Gray;
        row += 2;

        var headers = new[] { "المرحلة", "عدد الطلاب", "ناجحون", "إعادة", "راسبون / قيد المراجعة" };
        for (int i = 0; i < headers.Length; i++)
        {
            var c = sheet.Cell(row, i + 1);
            c.Value = headers[i];
            c.Style.Font.Bold = true;
            c.Style.Fill.BackgroundColor = LightGold;
            c.Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
            c.Style.Border.OutsideBorder = XLBorderStyleValues.Thin;
        }
        row++;

        foreach (var level in report.Levels)
        {
            var passed = level.Students.Count(s => s.FinalDecision == "Passed");
            var repeated = level.Students.Count(s => s.FinalDecision == "Repeated");
            var other = level.Students.Count - passed - repeated;

            sheet.Cell(row, 1).Value = level.LevelName;
            sheet.Cell(row, 2).Value = level.Students.Count;
            sheet.Cell(row, 3).Value = passed;
            sheet.Cell(row, 4).Value = repeated;
            sheet.Cell(row, 5).Value = other;

            for (int c = 1; c <= 5; c++)
            {
                sheet.Cell(row, c).Style.Border.OutsideBorder = XLBorderStyleValues.Thin;
                sheet.Cell(row, c).Style.Alignment.Horizontal = XLAlignmentHorizontalValues.Center;
            }
            row++;
        }

        sheet.Column(1).Width = 22;
        sheet.Column(2).Width = 14;
        sheet.Column(3).Width = 14;
        sheet.Column(4).Width = 14;
        sheet.Column(5).Width = 22;
    }

    /// <summary>دليل ألوان توضيحي تحت كل جدول مرحلة</summary>
    private void AddLegend(IXLWorksheet sheet, int row)
    {
        sheet.Cell(row, 1).Value = "دليل الألوان:";
        sheet.Cell(row, 1).Style.Font.Bold = true;
        row++;

        AddLegendItem(sheet, row, LightGreen, "ناجح"); row++;
        AddLegendItem(sheet, row, LightYellow, "إعادة"); row++;
        AddLegendItem(sheet, row, LightRed, "راسب"); row++;
        AddLegendItem(sheet, row, XLColor.White, "قيد المراجعة (لم يُحدَّد القرار بعد)");
    }

    private void AddLegendItem(IXLWorksheet sheet, int row, XLColor color, string label)
    {
        sheet.Cell(row, 1).Style.Fill.BackgroundColor = color;
        sheet.Cell(row, 1).Style.Border.OutsideBorder = XLBorderStyleValues.Thin;
        sheet.Range(row, 2, row, 4).Merge();
        sheet.Cell(row, 2).Value = label;
        sheet.Cell(row, 2).Style.Font.FontSize = 10;
    }

    private void FormatColumns(IXLWorksheet sheet)
    {
        sheet.Column(1).Width = 6;
        sheet.Column(2).Width = 24;
        sheet.Column(3).Width = 14;
        sheet.Column(4).Width = 16;
        sheet.Column(5).Width = 16;
        sheet.Column(6).Width = 16;
        sheet.Column(7).Width = 16;
        sheet.Column(8).Width = 16;
    }

    /// <summary>اسم الـ Sheet في إكسيل: لا يتجاوز 31 حرف ولا يحتوي رموزاً محظورة</summary>
    private static string SanitizeSheetName(string name)
    {
        var invalidChars = new[] { '\\', '/', '?', '*', '[', ']', ':' };
        var clean = name;
        foreach (var ch in invalidChars)
            clean = clean.Replace(ch.ToString(), "");

        return clean.Length > 31 ? clean.Substring(0, 31) : clean;
    }
}
