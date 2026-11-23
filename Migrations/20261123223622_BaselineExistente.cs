using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Proyecto_Final.Migrations;

/// <summary>
/// Baseline para la base BDVehiculo que ya existe desde el script SQL.
/// Intencionalmente no crea ni elimina objetos: solo permite registrar este modelo en __EFMigrationsHistory.
/// </summary>
public partial class BaselineExistente : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        // La estructura ya fue creada por BaseDeDatos/01_CrearBaseDeDatos.sql.
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        // No eliminar tablas/datos existentes al revertir el baseline.
    }
}
