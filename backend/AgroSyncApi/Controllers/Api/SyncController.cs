using AgroSyncApi.DTOs;
using AgroSyncApi.Repositories;
using Microsoft.AspNetCore.Mvc;

namespace AgroSyncApi.Controllers.Api;

/// <summary>
/// Controlador delgado de sincronización (sin DbContext directo; usa exclusivamente ISyncRepository y DTOs).
/// </summary>
[ApiController]
[Route("api/sync")]
public class SyncController : ControllerBase
{
    private readonly ISyncRepository _syncRepo;

    public SyncController(ISyncRepository syncRepo) => _syncRepo = syncRepo;

    [HttpGet("health")]
    public IActionResult Health() =>
        Ok(new
        {
            status = "online",
            service = "AgroSyncApi",
            serverTimeMs = DateTimeOffset.UtcNow.ToUnixTimeMilliseconds()
        });

    [HttpGet("pull")]
    public async Task<ActionResult<List<AnimalSyncDto>>> Pull([FromQuery] long since = 0)
    {
        var cambios = await _syncRepo.ObtenerCambiosDesdeAsync(since);
        return Ok(cambios);
    }

    [HttpPost("push")]
    public async Task<ActionResult<PushSyncResultDto>> Push([FromBody] List<AnimalSyncDto> lote)
    {
        if (lote == null)
        {
            return BadRequest(new { error = "El lote de sincronización no puede ser nulo." });
        }

        var (ins, act, lww) = await _syncRepo.ProcesarLoteAsync(lote);
        return Ok(new PushSyncResultDto(
            Insertados: ins,
            Actualizados: act,
            ConflictosServidorGana: lww,
            ServerTimeMs: DateTimeOffset.UtcNow.ToUnixTimeMilliseconds()
        ));
    }
}
