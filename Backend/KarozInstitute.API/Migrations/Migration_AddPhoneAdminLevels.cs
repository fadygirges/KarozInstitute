using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace KarozInstitute.API.Migrations
{
    /// <inheritdoc />
    public partial class AddPhoneAdminLevels : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // ─── إضافة عمود Phone لجدول Users ────────────────
            migrationBuilder.AddColumn<string>(
                name: "Phone",
                table: "Users",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: false,
                defaultValue: "");

            // ─── تغيير Role الافتراضي ─────────────────────────
            migrationBuilder.AlterColumn<string>(
                name: "Role",
                table: "Users",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "Pending",
                oldClrType: typeof(string),
                oldType: "nvarchar(max)",
                oldDefaultValue: "Student");

            // ─── إضافة عمود StudentCode لجدول Students ────────
            migrationBuilder.AddColumn<string>(
                name: "StudentCode",
                table: "Students",
                type: "nvarchar(max)",
                nullable: true);

            // ─── إضافة عمود Phone لجدول Students ────────────
            migrationBuilder.AddColumn<string>(
                name: "Phone",
                table: "Students",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: false,
                defaultValue: "");

            // ─── إنشاء جدول AdminLevels ───────────────────────
            migrationBuilder.CreateTable(
                name: "AdminLevels",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    UserId = table.Column<int>(type: "int", nullable: false),
                    LevelId = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AdminLevels", x => x.Id);
                    table.ForeignKey(
                        name: "FK_AdminLevels_Levels_LevelId",
                        column: x => x.LevelId,
                        principalTable: "Levels",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_AdminLevels_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_AdminLevels_LevelId",
                table: "AdminLevels",
                column: "LevelId");

            migrationBuilder.CreateIndex(
                name: "IX_AdminLevels_UserId",
                table: "AdminLevels",
                column: "UserId");

            // ─── تحديث بيانات الأدمن الافتراضي ───────────────
            migrationBuilder.Sql(
                "UPDATE Users SET Phone = '01000000000', Email = '01000000000@karoz.app', Role = 'SuperAdmin' WHERE Id = 1");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(name: "AdminLevels");

            migrationBuilder.DropColumn(name: "Phone", table: "Users");
            migrationBuilder.DropColumn(name: "Phone", table: "Students");
            migrationBuilder.DropColumn(name: "StudentCode", table: "Students");
        }
    }
}
