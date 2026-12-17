using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace KarozInstitute.API.Migrations
{
    /// <inheritdoc />
    public partial class AddQuizTimingWindow : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.UpdateData(
                table: "Users",
                keyColumn: "Id",
                keyValue: 1,
                column: "PasswordHash",
                value: "$2a$11$x1oLFJ1YmkrJIpZ3fWAt4..qIraKT.fD59d0Rki3yBLL/kGnqGj6m");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.UpdateData(
                table: "Users",
                keyColumn: "Id",
                keyValue: 1,
                column: "PasswordHash",
                value: "$2a$11$LFdG4.fjhbvPSmu7.BwnJuPimguKza/TLkbiviwR4E8VmL4PnoYre");
        }
    }
}
