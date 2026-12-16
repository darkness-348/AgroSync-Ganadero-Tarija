using Microsoft.EntityFrameworkCore;

namespace AgroSyncApi.Models;

/// <summary>
/// Entidad de dominio adaptada a AgroSync Ganadero Tarija (ficha bovina sincronizable).
/// Cumple identidad global UUID, marca de tiempo Epoch UTC (LWW) y borrado lógico (Soft Delete).
/// </summary>
public class AnimalSync
{
    public Guid Id { get; set; }
    public string IdHatoFk { get; set; } = string.Empty;
    public string NumeroCaravana { get; set; } = string.Empty;
    public string Raza { get; set; } = string.Empty;
    public string Sexo { get; set; } = "Macho";
    public string FechaNacimientoIso { get; set; } = string.Empty;

    [Precision(10, 2)]
    public decimal PesoActualKg { get; set; }

    public string Estado { get; set; } = "Activo";

    // Metadatos de resiliencia Offline-First
    public long UpdatedAtMs { get; set; }
    public bool IsDeleted { get; set; }
}
