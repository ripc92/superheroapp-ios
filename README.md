# Superhero App iOS

Una aplicación nativa para iOS que permite explorar el universo de los superhéroes, construida con SwiftUI, Swift Concurrency y una estética **Premium Dark "Emerald Hero"**.

## Visión General
Este proyecto utiliza la [SuperHero API](https://superheroapi.com/) para mostrar información detallada sobre héroes y villanos. Está diseñado siguiendo los principios de **Clean Architecture**, **MVVM** y una separación estricta entre dominio, datos y presentación.

## Características Principales
- **Búsqueda de superhéroes:** Consulta personajes por nombre y muestra resultados en una lista nativa con SwiftUI.
- **Detalle de personaje:** Visualización de biografía, apariencia, trabajo, conexiones y estadísticas de poder.
- **Soporte Offline:** Cache local con SwiftData para consultar héroes previamente almacenados.
- **Interfaz Premium:** Diseño minimalista con temática "Emerald Hero" (verde esmeralda, petróleo y acentos dorados).
- **Navegación Nativa:** `NavigationStack` con transición entre listado y detalle, conservando comportamientos propios de iOS.
- **Launch Screen y App Icon:** Assets configurados para una presentación visual consistente desde el arranque.

## Tech Stack
- **Lenguaje:** Swift.
- **UI:** SwiftUI.
- **Concurrencia:** Swift Concurrency (`async/await`, `actor`).
- **Persistencia:** SwiftData.
- **Networking:** URLSession + Codable.
- **Arquitectura:** Clean Architecture (Domain, Data, Presentation) + MVVM.
- **Testing:** Swift Testing + XCTest UI Tests.

## Arquitectura
La app está dividida en tres capas principales:

1. **Domain:** Contiene los modelos de negocio, contratos de repositorio y casos de uso puros.
2. **Data:** Implementa el acceso a datos remoto/local, DTOs, entidades SwiftData y repositorios.
3. **Presentation:** Pantallas SwiftUI, ViewModels, navegación, componentes y tema visual.

### Estructura Principal
```text
Superhero App/
├── Core/
│   ├── Config/
│   ├── DI/
│   └── Testing/
├── Data/
│   ├── Local/
│   ├── Remote/
│   └── Repository/
├── Domain/
│   ├── Model/
│   ├── Repository/
│   └── UseCase/
└── Presentation/
    ├── Components/
    ├── Navigation/
    ├── Screens/
    └── Theme/
```

## Identidad Visual: "Emerald Hero"
La app utiliza una paleta dark minimalista definida en `Presentation/Theme/EmeraldHeroTheme.swift`:

- **Fondo Global:** `#031F1D` (`backgroundMain`)
- **Contenedores/Cards:** `#073B37` (`backgroundCard`)
- **Primario/Acciones:** `#059669` (`emeraldPrimary`)
- **Acentos/Iconos:** `#14B8A6` (`tealSecondary`)
- **Impacto/Poder:** `#FCD34D` (`goldImpact`)
- **Texto Principal:** `#ECFDF5` (`textPrimary`)

## Configuración del Proyecto
Para ejecutar este proyecto, necesitas obtener una API Key gratuita de [superheroapi.com](https://superheroapi.com/).

1. Clona el repositorio.
2. Localiza el archivo `Config/Secrets.xcconfig.example`.
3. Cópialo como `Config/Secrets.xcconfig`.
4. Añade tu token en la variable:
   ```properties
   SUPERHERO_API_TOKEN = TU_TOKEN_AQUI
   ```
5. Abre `Superhero App.xcodeproj` en Xcode.
6. Selecciona el scheme `Superhero App` y ejecuta la aplicación.

También puedes generar el archivo de secretos con:
```bash
./Scripts/generate-secrets-xcconfig.sh
```

## Testing
El proyecto incluye:

- **Unit Tests:** Pruebas de casos de uso y repositorio usando Swift Testing.
- **UI Tests:** Pruebas de navegación, estados de listado, detalle, errores y launch con XCTest.
- **Escenarios de UI Test:** Repositorio fake activado mediante variables de entorno para escenarios `populated`, `empty` y `error`.

Comando recomendado:
```bash
xcodebuild test \
  -project "Superhero App.xcodeproj" \
  -scheme "Superhero App" \
  -destination "platform=iOS Simulator,name=iPhone 17"
```

---
Desarrollado como una experiencia nativa iOS, cuidando la arquitectura, la mantenibilidad y las convenciones de Apple.
