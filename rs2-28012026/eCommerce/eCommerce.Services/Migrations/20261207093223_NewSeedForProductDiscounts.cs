using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace eCommerce.Services.Migrations
{
    /// <inheritdoc />
    public partial class NewSeedForProductDiscounts : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.InsertData(
                table: "ProductDiscounts",
                columns: new[] { "Id", "Discount", "FromDate", "ProductId", "ToDate" },
                values: new object[,]
                {
                    { 6, 15m, new DateTime(2026, 3, 9, 0, 0, 0, 0, DateTimeKind.Utc), 1, new DateTime(2030, 3, 9, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { 7, 20m, new DateTime(2026, 3, 9, 0, 0, 0, 0, DateTimeKind.Utc), 4, new DateTime(2030, 3, 9, 0, 0, 0, 0, DateTimeKind.Utc) }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "ProductDiscounts",
                keyColumn: "Id",
                keyValue: 6);

            migrationBuilder.DeleteData(
                table: "ProductDiscounts",
                keyColumn: "Id",
                keyValue: 7);
        }
    }
}
