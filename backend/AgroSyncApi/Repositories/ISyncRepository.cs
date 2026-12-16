using AgroSyncApi.DTOs;

namespace AgroSyncApi.Repositories;

public interface ISyncRepository
{
    Task<List<AnimalSyncDto>> ObtenerCambiosDesdeAsync(long sinceMs);

    Task<(int Insertados, int Actualizados, int RechazadosPorLww)> ProcesarLoteAsync(
        List<AnimalSyncDto> lote
    );
}
