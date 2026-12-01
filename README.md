# VITRA

Visor y editor ligero de PDF para escritorio con estética de **vidrio ahumado
translúcido** estilo Apple. Windows 11 (principal) y macOS.

- Motor de visualización: **pdfrx** (PDFium nativo), scroll continuo
  virtualizado, selección de texto, enlaces, búsqueda.
- Motor de edición/guardado real: **pdf_document** (Dart puro) ejecutado
  siempre en `Isolate.run` — resaltados, subrayados, tachados, texto libre,
  tinta, notas, firmas, formularios AcroForm y operaciones de página.
- Almacenamiento dual: **Instalado** (`%APPDATA%` vía `path_provider`) o
  **Portable** (todo junto al `.exe`, cero escrituras en `%APPDATA%`/Registro).
- i18n completa **Español/Inglés** con generación oficial `.arb`
  (`flutter_localizations` + `intl`).

## Requisitos

- Flutter 3.50+ (Dart 3.14+)
- Visual Studio Build Tools con workload *Desktop development with C++*
- **Modo Desarrollador de Windows activado** (pdfrx usa symlinks en build)
- Para el instalador: [Inno Setup 6](https://jrsoftware.org/isdl.php)

## Desarrollo

```powershell
flutter pub get
flutter run -d windows
```

## Distribución

### Portable (.zip)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build_portable.ps1
# -> dist\vitra-portable-v1.0.0.zip
```

Genera una carpeta con `vitra.exe`, `portable.flag`, `data\` y las DLLs de
VC++. Descomprimir y ejecutar desde cualquier ruta o USB.

### Instalador (.exe)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build_installer.ps1
# -> dist\installer\vitra-setup-1.0.0.exe
```

- Español/Inglés, instalación por usuario o para todo el equipo.
- Asociación opcional de `.pdf` (ProgID por usuario, sin admin).
- Comprueba/instala VC++ Redistributable, accesos directos, desinstalación
  limpia con opción de conservar o borrar los datos del usuario.

## Arquitectura

```
lib/
  main.dart            pdfrxFlutterInitialize + ventana + instancia única
  app.dart             tema/idioma vivos, cierre con confirmación
  core/                tokens de vidrio + primitivos de UI
  storage/             AppStorage (dual portable/instalado, JSON atómico)
  platform/            ventana nativa (Acrylic/Mica), proveedor de contraseñas
  engine/              coordenadas PDF↔Flutter, ops de edición en Isolate,
                       guardado atómico, impresión, firmas
  state/               AppState (ajustes/recientes), TabsState, EditorState
  ui/
    shell/             title bar con pestañas, rail, panel lateral
    viewer/            visor pdfrx, búsqueda, píldoras flotantes
    panels/            miniaturas (reorder), índice
    markup/            overlay de marcas, formularios, firma
    presentation/      modo presentación F11
    home/              inicio con arrastrar/soltar y recientes
  l10n/                app_en.arb / app_es.arb
```

## Atajos de teclado

Ver `SHORTCUTS.md`.
