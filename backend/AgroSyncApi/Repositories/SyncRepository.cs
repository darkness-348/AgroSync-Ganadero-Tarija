using AgroSyncApi.Data;
using AgroSyncApi.DTOs;
using AgroSyncApi.Models;
using Microsoft.EntityFrameworkCore;

namespace AgroSyncApi.Repositories;

/// <summary>
/// Repositorio de sincronización con transacciones atómicas, idempotencia por UUID
/// y resolución de conflictos Last-Write-Wins (LWW) mediante Epoch UTC en milisegundos.
/// </summary>
public class SyncRepository : ISyncRepository
{
    private readonly ApplicationDbContext _context;

    public SyncRepository(ApplicationDbContext context) => _context = context;

    public async Task<List<AnimalSyncDto>> ObtenerCambiosDesdeAsync(long sinceMs)
    {
        return await _context.Animales
            .AsNoTracking()
            .Where(a => a.UpdatedAtMs > sinceMs)
            .OrderBy(a => a.UpdatedAtMs)
            .Select(a => new AnimalSyncDto(
                a.Id,
                a.IdHatoFk,
                a.NumeroCaravana,
                a.Raza,
                a.Sexo,
                a.FechaNacimientoIso,
                a.PesoActualKg,
                a.Estado,
                a.UpdatedAtMs,
                a.IsDeleted
            ))
            .ToListAsync();
    }

    public async Task<(int Insertados, int Actualizados, int RechazadosPorLww)> ProcesarLoteAsync(
        List<AnimalSyncDto> lote)
    {
        int ins = 0, act = 0, lwwRechazados = 0;

        await using var tx = await _context.Database.BeginTransactionAsync();
        try
        {
            foreach (var dto in lote)
            {
                var existente = await _context.Animales
                    .FirstOrDefaultAsync(a => a.Id == dto.Id);

                if (existente == null)
                {
                    if (dto.IsDeleted)
                    {
                        continue;
                    }

                    _context.Animales.Add(new AnimalSync
                    {
                        Id = dto.Id,
                        IdHatoFk = dto.IdHatoFk,
                        NumeroCaravana = dto.NumeroCaravana.Trim().ToUpperInvariant(),
                        Raza = dto.Raza.Trim(),
                        Sexo = dto.Sexo,
                        FechaNacimientoIso = dto.FechaNacimientoIso,
                        PesoActualKg = dto.PesoActualKg,
                        Estado = dto.Estado,
                        UpdatedAtMs = dto.UpdatedAtMs,
                        IsDeleted = false
                    });
                    ins++;
                }
                else
                {
                    if (dto.UpdatedAtMs > existente.UpdatedAtMs)
                    {
                        existente.IdHatoFk = dto.IdHatoFk;
                        existente.NumeroCaravana = dto.NumeroCaravana.Trim().ToUpperInvariant();
                        existente.Raza = dto.Raza.Trim();
                        existente.Sexo = dto.Sexo;
                        existente.FechaNacimientoIso = dto.FechaNacimientoIso;
                        existente.PesoActualKg = dto.PesoActualKg;
                        existente.Estado = dto.Estado;
                        existente.UpdatedAtMs = dto.UpdatedAtMs;
                        existente.IsDeleted = dto.IsDeleted;
                        act++;
                    }
                    else
                    {
                        lwwRechazados++;
                    }
                }
            }

            await _context.SaveChangesAsync();
            await tx.CommitAsync();
            return (ins, act, lwwRechazados);
        }
        catch
        {
            await tx.RollbackAsync();
            throw;
        }
    }
}
