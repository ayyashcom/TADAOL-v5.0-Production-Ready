using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Tadaol.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class FixUserIdAndTenantIdTypes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_AiActions_Users_UserId",
                table: "AiActions");

            migrationBuilder.DropColumn(
                name: "ConfidenceScore",
                table: "AiActions");

            migrationBuilder.DropColumn(
                name: "SymbolId",
                table: "AiActions");

            migrationBuilder.DropColumn(
                name: "Type",
                table: "AiActions");

            migrationBuilder.AlterColumn<string>(
                name: "UserId",
                table: "AiActions",
                type: "nvarchar(450)",
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(450)");

            migrationBuilder.AddForeignKey(
                name: "FK_AiActions_Users_UserId",
                table: "AiActions",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.SetNull);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_AiActions_Users_UserId",
                table: "AiActions");

            migrationBuilder.AlterColumn<string>(
                name: "UserId",
                table: "AiActions",
                type: "nvarchar(450)",
                nullable: false,
                defaultValue: "",
                oldClrType: typeof(string),
                oldType: "nvarchar(450)",
                oldNullable: true);

            migrationBuilder.AddColumn<double>(
                name: "ConfidenceScore",
                table: "AiActions",
                type: "float(5)",
                precision: 5,
                scale: 4,
                nullable: false,
                defaultValue: 0.0);

            migrationBuilder.AddColumn<Guid>(
                name: "SymbolId",
                table: "AiActions",
                type: "uniqueidentifier",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"));

            migrationBuilder.AddColumn<string>(
                name: "Type",
                table: "AiActions",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddForeignKey(
                name: "FK_AiActions_Users_UserId",
                table: "AiActions",
                column: "UserId",
                principalTable: "Users",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }
    }
}
