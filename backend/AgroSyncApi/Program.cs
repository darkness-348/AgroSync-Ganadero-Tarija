using AgroSyncApi.Data;
using AgroSyncApi.Repositories;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.WebHost.UseUrls("http://0.0.0.0:5050");

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new()
    {
        Title = "AgroSync Ganadero Tarija – Sync Web API",
        Version = "v1",
        Description = "API intermediaria Offline-First (PUSH/PULL idempotente con UUID, Epoch UTC LWW y Soft Delete)."
    });
});

builder.Services.AddCors(options =>
{
    options.AddPolicy("AgroSyncClientPolicy", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyHeader()
              .AllowAnyMethod();
    });
});

var connectionString = builder.Configuration.GetConnectionString("DefaultConnection")
    ?? "Server=localhost;Database=AgroSyncTarijaDb;Trusted_Connection=True;TrustServerCertificate=True;";

builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseSqlServer(connectionString));

builder.Services.AddScoped<ISyncRepository, SyncRepository>();

var app = builder.Build();

// Crea automáticamente AgroSyncTarijaDb y la tabla Animales en SQL Server si aún no existen
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
    db.Database.EnsureCreated();
}

app.UseSwagger();
app.UseSwaggerUI(options =>
{
    options.SwaggerEndpoint("/swagger/v1/swagger.json", "AgroSync Sync API v1");
});

app.UseCors("AgroSyncClientPolicy");
app.MapControllers();

app.Run();
