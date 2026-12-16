using AgroSyncApi.Models;
using Microsoft.EntityFrameworkCore;

namespace AgroSyncApi.Data;

public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    public DbSet<AnimalSync> Animales => Set<AnimalSync>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<AnimalSync>(entity =>
        {
            entity.ToTable("Animales");
            entity.HasKey(a => a.Id);
            entity.Property(a => a.IdHatoFk).HasMaxLength(80).IsRequired();
            entity.Property(a => a.NumeroCaravana).HasMaxLength(40).IsRequired();
            entity.Property(a => a.Raza).HasMaxLength(80).IsRequired();
            entity.Property(a => a.Sexo).HasMaxLength(20).IsRequired();
            entity.Property(a => a.FechaNacimientoIso).HasMaxLength(40).IsRequired();
            entity.Property(a => a.PesoActualKg).HasPrecision(10, 2);
            entity.Property(a => a.Estado).HasMaxLength(30).IsRequired();
            entity.HasIndex(a => a.UpdatedAtMs);
        });
    }
}
