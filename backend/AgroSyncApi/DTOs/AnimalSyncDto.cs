namespace AgroSyncApi.DTOs;

public record AnimalSyncDto(
    Guid Id,
    string IdHatoFk,
    string NumeroCaravana,
    string Raza,
    string Sexo,
    string FechaNacimientoIso,
    decimal PesoActualKg,
    string Estado,
    long UpdatedAtMs,
    bool IsDeleted
);

public record PushSyncResultDto(
    int Insertados,
    int Actualizados,
    int ConflictosServidorGana,
    long ServerTimeMs
);
