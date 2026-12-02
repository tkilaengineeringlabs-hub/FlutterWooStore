# CANNALAND APP — Reglas de trabajo

## Alcance por fases

- Consultar `PROGRESS.md` y `references/home.png` antes de implementar cada fase.
- Implementar exclusivamente la fase autorizada; conservar las secciones aprobadas.
- Mantener Flutter/Dart, Clean Architecture, BLoC, GoRouter y la licencia MIT.
- Usar productos ficticios no regulados y recursos locales. No conectar servicios comerciales reales ni introducir credenciales.
- Actualizar `PROGRESS.md` con cambios, archivos, validación y pendientes. Detenerse al terminar la fase.

## Validación y artefactos — reglas permanentes desde la Fase 07

- NO generar APK durante las fases.
- NO ejecutar `flutter build apk`.
- NO copiar archivos a Downloads.
- NO ejecutar compilaciones innecesarias.
- Ejecutar únicamente análisis de los archivos modificados y pruebas específicas relevantes al cambio. No ejecutar suites globales por rutina.
- Se generará un único APK cuando todo el Home esté terminado y el usuario lo solicite expresamente. Solo esa solicitud explícita autoriza la excepción de compilación y entrega correspondiente.

## Cierre de Home y respaldo (fases 08–10)

- No ejecutar `flutter build` ni actualizar dependencias. No repetir validaciones exitosas.
- Analizar una sola vez los archivos modificados y ejecutar las pruebas específicas necesarias.
- No modificar módulos ajenos al Home salvo integración de navegación y protección del respaldo solicitadas.
- No incluir en Git archivos `.env`, credenciales, claves privadas, APK ni directorios de compilación. La configuración pública ficticia está en `assets/config/demo_config.txt`.
- Antes de publicar, revisar el contenido preparado, `git diff --check`, rama y remoto autorizado; nunca usar `git push --force`.
- Conservar los componentes aprobados y registrar cualquier deuda o bloqueo en `PROGRESS.md`.
- Las fases 08, 09 y 10 cierran el alcance autorizado. No iniciar fases nuevas.
