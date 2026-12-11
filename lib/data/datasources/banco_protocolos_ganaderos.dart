import '../../domain/entities/protocolo_recall.dart';

/// Banco local de protocolos de campo (Sanidad SENASAG, Manejo Ganadero y Sinergia Vitivinícola – Tarija).
const List<ProtocoloRecall> bancoProtocolosGanaderos = [
  ProtocoloRecall(
    id: 'proto-1',
    categoria: 'Cadena de Frío – Vacunación',
    pregunta:
        '¿En qué rango de temperatura debe conservarse la vacuna contra Fiebre Aftosa durante el traslado a potreros del Chaco tarijeño?',
    parametroClave: '2 °C a 8 °C (sin congelar)',
    respuestaOficial:
        'Debe mantenerse estrictamente entre 2 °C y 8 °C en conservadora con geles refrigerantes, evitando la congelación directa y la exposición solar.',
    fuenteNormativa: 'Manual de Vacunación SENASAG Bolivia',
  ),
  ProtocoloRecall(
    id: 'proto-2',
    categoria: 'Bioseguridad y Alerta Sanitaria',
    pregunta:
        'Ante un bovino con salivación excesiva y vesículas en boca o pezuñas en campo, ¿cuál es la primera acción obligatoria antes de mover el hato?',
    parametroClave:
        'Aislamiento inmediato + inmovilización + aviso a SENASAG/veterinario',
    respuestaOficial:
        'Aislar inmediatamente al animal sospechoso, suspender todo traslado de animales del predio, registrar síntomas/fotografía en AgroSync y notificar al médico veterinario y al SENASAG.',
    fuenteNormativa: 'Protocolo de Vigilancia Epidemiológica SENASAG',
  ),
  ProtocoloRecall(
    id: 'proto-3',
    categoria: 'Trazabilidad y Registro RF-02',
    pregunta:
        '¿Qué datos mínimos obligatorios exige la ficha individual de cada bovino para garantizar trazabilidad sanitaria en AgroSync?',
    parametroClave:
        'Caravana única, raza, sexo, fecha nacimiento, peso (kg) y hato',
    respuestaOficial:
        'Número de caravana único, hato/potrero asignado, raza, sexo (Macho/Hembra), fecha de nacimiento, peso actual en kilogramos y estado (Activo/Vendido/Fallecido) con estadoSync = PENDIENTE.',
    fuenteNormativa: 'Especificación AgroSync Ganadero Tarija (RF-02)',
  ),
  ProtocoloRecall(
    id: 'proto-4',
    categoria: 'Sinergia Vitivinícola – Valle Central',
    pregunta:
        'En el Valle Central de Tarija (Uriondo), ¿qué dos subproductos se intercambian en economía circular entre predios ganaderos y bodegas vitivinícolas?',
    parametroClave: 'Estiércol (abono orgánico) y orujo de uva (suplemento)',
    respuestaOficial:
        'Los predios ganaderos entregan estiércol compostado como abono orgánico para viñedos y reciben orujo de uva como suplemento alimenticio para el ganado (RF-09).',
    fuenteNormativa: 'Modelo de Sinergia Vitivinícola – AgroSync Tarija',
  ),
  ProtocoloRecall(
    id: 'proto-5',
    categoria: 'Ética y Apoyo IA On-Device',
    pregunta:
        '¿Cuál es la regla ética obligatoria al obtener una preclasificación de enfermedad mediante la IA local de AgroSync?',
    parametroClave:
        'Resultado estrictamente orientativo; valida el médico veterinario',
    respuestaOficial:
        'Todo resultado de preclasificación IA es estrictamente orientativo y nunca sustituye el diagnóstico clínico ni la prescripción de un médico veterinario (RNF-10).',
    fuenteNormativa: 'Requisito Ético RNF-10 – AgroSync Tarija',
  ),
  ProtocoloRecall(
    id: 'proto-6',
    categoria: 'Resiliencia Offline-First',
    pregunta:
        'Cuando el vaquero registra un pesaje o una nueva cabeza de ganado en un potrero sin señal 4G, ¿con qué estado de sincronización se guarda en SQLite?',
    parametroClave: 'estadoSync = "PENDIENTE" con marca ISO 8601',
    respuestaOficial:
        'Se persiste inmediatamente en la base de datos local SQLite con estadoSync = "PENDIENTE" y fechaActualizacion en formato ISO 8601 para sincronizarse al recuperar cobertura.',
    fuenteNormativa: 'Arquitectura Offline-First (RF-10 / RNF-08)',
  ),
];
