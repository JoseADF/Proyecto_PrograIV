using Microsoft.AspNetCore.Mvc.Rendering;
using Proyecto_Final.Models.Entities;
namespace Proyecto_Final.ViewModels;

// Filtros seleccionados + opciones de cada lista desplegable del catálogo.
public sealed class CatalogoBusquedaVM
{
    // Valores elegidos
    public int? MarcaId { get; set; }
    public string? Modelo { get; set; }
    public int? TipoId { get; set; }
    public int? TransmisionId { get; set; }
    public int? CombustibleId { get; set; }
    public int? AnioDesde { get; set; }
    public int? AnioHasta { get; set; }
    public decimal? PrecioMin { get; set; }
    public decimal? PrecioMax { get; set; }
    public int? KmMax { get; set; }
    public string? Ubicacion { get; set; }

    // Opciones de los combos
    public List<SelectListItem> Marcas { get; set; } = [];
    public List<SelectListItem> Modelos { get; set; } = [];
    public List<SelectListItem> Tipos { get; set; } = [];
    public List<SelectListItem> Transmisiones { get; set; } = [];
    public List<SelectListItem> Combustibles { get; set; } = [];
    public List<SelectListItem> Anios { get; set; } = [];
    public List<SelectListItem> Ubicaciones { get; set; } = [];
    public List<SelectListItem> Kilometrajes { get; set; } = [];
    public List<SelectListItem> Precios { get; set; } = [];

    public List<Publicacion> Resultados { get; set; } = [];
}
