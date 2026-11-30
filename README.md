# ALLIN KAWSAY

<p align="center"><img src="https://raw.githubusercontent.com/VkYakee/AllinKawsay/main/assets/logo.png" alt="Logotipo de Allin Kawsay" width="180" /></p>
<p align="center"><strong>Herramienta digital independiente para acompañar la práctica, organización y difusión de la música sikuri.</strong></p>
<p align="center"><a href="https://github.com/VkYakee/AllinKawsay">Repositorio oficial</a> · <a href="https://github.com/VkYakee/AllinKawsay/issues">Contacto y sugerencias</a></p>

---

## Sobre el proyecto

**Allin Kawsay** es una aplicación móvil en desarrollo, creada para reunir en un solo espacio recursos musicales y herramientas de consulta y práctica vinculadas al universo de la zampoña y la música sikuri.

El proyecto busca facilitar el acceso a canciones, letras, numerofonías y audios, además de ofrecer herramientas que acompañen el aprendizaje y los ensayos. Su desarrollo es independiente y está abierto al diálogo respetuoso con músicos, agrupaciones, investigadores y personas comprometidas con la continuidad de esta tradición musical.

Allin Kawsay no representa oficialmente a una federación, asociación ni agrupación externa. Cualquier colaboración o respaldo institucional se anunciará únicamente cuando exista autorización expresa de la organización correspondiente.

## Funcionalidades presentes en el código

Las siguientes funciones cuentan con implementación en el repositorio. Su disponibilidad puede variar según la versión instalada y la configuración de los servicios:

- **Cancionero:** consulta, búsqueda, clasificación y organización de canciones.
- **Numerofonía:** visualización estructurada de partituras numéricas para zampoña.
- **Letras:** almacenamiento y presentación de letras, incluidas letras organizadas por secciones.
- **Recursos de audio y video:** campos y reproducción de material asociado a las canciones.
- **Modo Ensayo:** reproducción de audio, control de velocidad, seguimiento de bloques y sincronización de referencias visuales y letras cuando existen datos de temporización.
- **Zampoña virtual:** reproducción de notas mediante recursos sonoros incluidos en la aplicación.
- **Aportes de la comunidad:** estructura para enviar propuestas de canciones, audios y correcciones, sujetas a revisión.
- **Cuentas de usuario:** autenticación y almacenamiento de datos mediante servicios Firebase.

> El proyecto continúa evolucionando. La presencia de una función en el código no implica que todas sus partes estén finalizadas o disponibles en cada compilación.

## Identidad visual y material cultural

El logotipo mostrado en esta página corresponde al recurso incluido en el propio repositorio:

![Logotipo de Allin Kawsay](https://raw.githubusercontent.com/VkYakee/AllinKawsay/main/assets/logo.png)

Las fotografías de agrupaciones, músicos, presentaciones, insignias y logotipos de terceros se incorporarán únicamente cuando se pueda identificar su procedencia y se cuente con la autorización o licencia correspondiente. No se atribuye a ninguna agrupación un respaldo que no haya sido concedido formalmente.

## Tecnología

- **Flutter / Dart:** aplicación móvil y componentes de interfaz.
- **Firebase Authentication:** autenticación de usuarios.
- **Cloud Firestore:** almacenamiento de canciones, perfiles y propuestas.
- **just_audio / audioplayers:** reproducción de audio.
- **OneSignal:** infraestructura de notificaciones.
- **GitHub:** repositorio y distribución del código y de las compilaciones publicadas.

La configuración de servicios externos y credenciales puede ser necesaria para ejecutar determinadas funciones. No publiques claves privadas, tokens, archivos de firma ni secretos de servicios en el repositorio.

## Participación y colaboración cultural

El proyecto reconoce que los conocimientos musicales y culturales pertenecen a las personas y comunidades que los mantienen vivos. Por ello, se busca establecer colaboraciones transparentes con músicos y agrupaciones sikuri para:

- Revisar la precisión de las numerofonías y los materiales musicales.
- Recibir observaciones sobre repertorios, denominaciones y variantes interpretativas.
- Solicitar autorización para difundir fotografías, grabaciones, logotipos y otros materiales.
- Reconocer de forma clara a quienes contribuyan, según el alcance y las condiciones acordadas.
- Explorar cartas de colaboración o respaldo institucional, siempre emitidas voluntariamente por las organizaciones.

Toda colaboración será identificada de acuerdo con lo efectivamente autorizado. La inclusión de un nombre, imagen o logotipo no debe interpretarse por sí sola como patrocinio, afiliación ni aval institucional.

## Instalación y desarrollo

Este repositorio contiene el código fuente de la aplicación Flutter.

Para preparar un entorno de desarrollo:

1. Instala Flutter y el SDK de Android compatibles con el proyecto.
2. Clona el repositorio.
3. Ejecuta `flutter pub get`.
4. Configura los servicios Firebase necesarios para tu entorno.
5. Revisa la configuración de Android y los recursos locales antes de compilar.

```bash
git clone https://github.com/VkYakee/AllinKawsay.git
cd AllinKawsay
flutter pub get
flutter analyze
flutter build apk
```

Estos comandos describen un flujo general; una compilación correcta depende de las versiones de SDK, la configuración de Firebase y los demás requisitos del entorno.

## Derechos de autor y uso de materiales

El código original y los materiales propios de Allin Kawsay están reservados conforme al aviso de derechos de autor incluido en el archivo [LICENSE](LICENSE). Este repositorio es público, pero su visibilidad no concede una licencia general para reutilizar, modificar o distribuir los materiales originales.

Las bibliotecas, herramientas, fotografías, grabaciones, logotipos y demás materiales de terceros conservan sus respectivas licencias y derechos. Antes de reutilizarlos se debe obtener la autorización correspondiente.

Para solicitar permiso, proponer una colaboración o comunicar una corrección, utiliza los canales publicados en el repositorio.

---

<p align="center"><strong>ALLIN KAWSAY</strong><br />Tecnología al servicio de la memoria musical y la práctica sikuri.</p>