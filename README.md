<p align="center">
  <img src="docs/hero.svg" alt="Motion Architect — motion graphics con Claude y Remotion, todo local" width="100%">
</p>

<p align="center">
  <b>Motion graphics con Claude, en tu compu.</b><br>
  Le das videos, imágenes y tu marca. Claude diseña, anima y renderiza con Remotion.
</p>

<p align="center">
  <a href="#instalación">Instalación</a> ·
  <a href="#cómo-se-usa">Cómo se usa</a> ·
  <a href="#formatos">Formatos</a> ·
  <a href="#cómo-funciona-por-dentro">Cómo funciona</a> ·
  <a href="README.en.md">English</a>
</p>

<p align="center">
  <img alt="Remotion" src="https://img.shields.io/badge/Remotion-4.0-FF5B3A?style=flat-square">
  <img alt="Claude Code" src="https://img.shields.io/badge/Claude_Code-plugin-0B0B0F?style=flat-square">
  <img alt="Plataformas" src="https://img.shields.io/badge/macOS_·_Linux_·_Windows-0B0B0F?style=flat-square">
  <img alt="Local" src="https://img.shields.io/badge/100%25-local-7CE0C3?style=flat-square">
  <img alt="MIT" src="https://img.shields.io/badge/license-MIT-F4F1EA?style=flat-square">
</p>

---

## Qué es

**Motion Architect** es un agente para Claude Code que hace motion graphics por ti. Le hablas como a un motion designer y te entrega el video renderizado.

| | |
|---|---|
| 👁 **Ve tus referencias** | Le pasas un video (link o archivo) o una imagen y entiende el ritmo, los cortes, la paleta y el tipo de movimiento |
| 🎨 **Diseña con tu marca** | Colores, tipografías y estilo visual, ya sea de tu marca o propuestos por él |
| 🎬 **Escribe el storyboard** | Hook, desarrollo y remate, con tiempos exactos. Tú lo apruebas antes de que se anime nada |
| ✨ **Anima con criterio** | Easing, timing y springs pensados para que se sienta profesional, no "hecho con IA" |
| 📐 **Renderiza en cualquier formato** | Vertical, horizontal, cuadrado o 4:5, con safe zones para Reels y TikTok |
| 🔊 **Pone sonido** | Librería de efectos incluida, sincronizados con la animación |

## La misión

Que cualquiera pueda hacer motion graphics de calidad hablando con Claude, como si tuviera un motion designer al lado. Sin After Effects y sin pelearse con keyframes. Le muestras un video que te gusta, le pasas tu logo y le dices *"algo así, pero para mi lanzamiento, en vertical"*.

Todo corre **en tu computadora**: el render, el análisis de videos y el preview. Nada se sube a ningún lado.

<p align="center">
  <img src="docs/demo.gif" alt="Demo renderizada con Motion Architect" width="80%"><br>
  <sub>Este demo salió del estudio incluido: <code>npx remotion render src/index.ts Demo-landscape</code></sub>
</p>

## Instalación

**Requisitos:** macOS, Linux o Windows 10/11, [Claude Code](https://claude.com/claude-code), Node 18+, ffmpeg, yt-dlp y Python 3. El instalador revisa todo y ofrece instalar lo que falte (Homebrew en macOS, winget en Windows).

> Este repo es un fork de [soyenriquerocha/motion-architect](https://github.com/soyenriquerocha/motion-architect) que agrega soporte para Windows nativo. En macOS y Linux funciona igual que el original.

### macOS y Linux

```bash
git clone https://github.com/yairoman/motion-architect.git
cd motion-architect
./install.sh
```

Puedes correrlo varias veces sin problema, y con `./install.sh --yes` no te pregunta nada.

### Windows

En PowerShell (Windows PowerShell 5.1 o PowerShell 7), sin permisos de administrador:

```powershell
git clone https://github.com/yairoman/motion-architect.git
cd motion-architect
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`-ExecutionPolicy Bypass` aplica solo a esa ejecución; no cambia la política del equipo. Igual que en macOS, puedes correrlo varias veces.

| Parámetro | Qué hace |
|---|---|
| `-Yes` | No pregunta antes de instalar con winget |
| `-NoSkills` | Solo dependencias y estudio de Remotion, sin registrar el agente |

Qué hace el instalador en Windows:

1. Revisa Node 18+, ffmpeg, yt-dlp y Python 3, y ofrece instalar lo que falte con winget (`OpenJS.NodeJS.LTS`, `Gyan.FFmpeg`, `yt-dlp.yt-dlp`, `Python.Python.3.12`).
2. Prepara el estudio (`npm install`) y verifica que TypeScript compile.
3. Registra el agente en Claude Code (`/motion` y `/motion-render`).
4. Si clonaste fuera de `%USERPROFILE%\motion-architect`, guarda la ruta en la variable de usuario `MOTION_ARCHITECT_HOME` para que el agente encuentre el estudio desde cualquier carpeta.

Al terminar, **cierra la terminal y reinicia Claude Code** para que tomen el PATH y el plugin nuevos.

<details>
<summary><b>Diferencias y problemas comunes en Windows</b></summary>

- **Python:** el comando es `python` (o `py -3`), no `python3`. Si `python` abre Microsoft Store, es el alias vacío de Windows: instala Python con winget o desactívalo en *Configuración → Aplicaciones → Alias de ejecución de aplicaciones*.
- **"winget no encontrado":** instala *App Installer* desde Microsoft Store, o instala las dependencias a mano y vuelve a correr el instalador.
- **Dependencias recién instaladas que "no aparecen":** abre una terminal nueva; el PATH solo se actualiza en sesiones nuevas.
- **Rutas:** donde este README dice `~`, en Windows es `%USERPROFILE%` (por ejemplo `C:\Users\tu-usuario`). La llave de transcripción va en `%USERPROFILE%\.config\motion-architect\.env`.
- **Comandos encadenados:** en Windows PowerShell 5.1 usa `;` en lugar de `&&` (`cd studio; npm run studio`).
- **Mover la carpeta del repo:** vuelve a correr `.\install.ps1` desde la nueva ubicación para actualizar `MOTION_ARCHITECT_HOME`.
- **WSL:** si prefieres Linux dentro de Windows, usa `./install.sh` con Claude Code instalado dentro de WSL y clona en el home de Linux, no en `/mnt/c`.
</details>

<details>
<summary><b>Opcional: transcripción de videos sin subtítulos</b></summary>

Motion Architect usa los subtítulos del video cuando existen. Para los que no tienen, puede transcribir el audio si agregas **una** de estas líneas en `~/.config/motion-architect/.env` (en Windows, `%USERPROFILE%\.config\motion-architect\.env`):

```
GROQ_API_KEY=...
OPENAI_API_KEY=...
```

Sin llave, igual ve los frames del video, que es lo que importa para analizar movimiento.
</details>

## Cómo se usa

Abre Claude Code en la carpeta del repo (o en cualquier otra; el agente encuentra el estudio) y pide:

```
/motion un reel vertical de 15 s anunciando mi app de finanzas, estilo cinematic
```

Claude va a:

1. **Preguntarte lo que falte, todo en un mensaje:** formato, duración, tono, marca y música.
2. **Ver tus referencias:** videos (URL o archivo), imágenes y capturas.
3. **Armar tu marca:** colores, fuentes y estilo en `studio/brand.json`.
4. **Escribir el storyboard** y esperar a que lo apruebes.
5. **Construir la animación** y revisarla cuadro por cuadro antes de mostrártela.
6. **Abrir Remotion Studio** en `localhost:3000` para que veas el preview y lo ajustes.
7. **Renderizar** el mp4 en los formatos que pediste, con poster.

### Ejemplos de prompts

```
/motion anima mi logo (está en ~/Desktop/logo.svg), 5 segundos, 16:9 y 9:16
```
```
/motion anima mi logo (está en C:\Users\yo\Desktop\logo.svg), 5 segundos, 16:9 y 9:16
```
```
Mira este video https://www.instagram.com/reel/... y hazme algo con ese ritmo
pero con mi marca. Vertical, 12 s.
```
```
/motion intro para mi canal de YouTube, estilo editorial, colores de esta imagen: ./captura.png
```
```
/motion un dato animado: "pasamos de 0 a 10,000 usuarios en 30 días", 4:5 para el feed
```
```
/motion-render MiVideo all
```

### Preview en vivo

```bash
cd studio && npm run studio     # → http://localhost:3000
```

En Windows PowerShell: `cd studio; npm run studio`.

Ahí ves cada composición en cada formato, puedes scrubbear el timeline y los cambios que hace Claude aparecen al instante.

## Formatos

| Formato | Tamaño | Para |
|---|---|---|
| **Vertical** 9:16 | 1080×1920 | Reels, TikTok, Shorts, Stories |
| **Horizontal** 16:9 | 1920×1080 | YouTube, web, presentaciones |
| **Cuadrado** 1:1 | 1080×1080 | Feed, LinkedIn |
| **Feed** 4:5 | 1080×1350 | Feed de Instagram |

Todo se diseña con unidades relativas, así que una misma animación se adapta a los cuatro. Las safe zones de Reels y TikTok ya vienen respetadas.

## Cómo funciona por dentro

```mermaid
flowchart LR
  A[Tu idea + referencias] --> B{/motion}
  B --> C[Análisis<br/>de referencias]
  B --> D[Marca<br/>y estilo]
  C --> E[Storyboard]
  D --> E
  E -->|apruebas| F[Animación]
  F --> G[Revisión<br/>de calidad]
  G --> H[Preview en vivo]
  H --> I[mp4 en 9:16 · 16:9 · 1:1 · 4:5]
```

```
motion-architect/
├─ install.sh                    instalador de un comando (macOS/Linux)
├─ install.ps1                   instalador de un comando (Windows)
├─ .claude-plugin/               plugin de Claude Code
├─ skills/motion-architect/      el agente: método, motores de visión y diseño, criterio de animación
├─ agents/reference-analyst.md   subagente que analiza videos de referencia
├─ commands/                     /motion y /motion-render
└─ studio/                       proyecto Remotion
   ├─ brand.json                 tu marca: colores, fuentes, estilo
   ├─ src/components/            KineticTitle, LogoReveal, Counter, CardStack, Caption, ImagePan…
   ├─ src/lib/motion.ts          curvas de easing y springs
   ├─ src/compositions/          tus videos (Demo incluido)
   └─ public/                    referencias, música, SFX, logos
```

## Licencia

Motion Architect es **MIT**. Los componentes open source incluidos están listados en [third_party/NOTICES.md](third_party/NOTICES.md).

**Ojo:** el motor de video es [Remotion](https://www.remotion.dev), que es gratis para personas, organizaciones sin fines de lucro y empresas de hasta 3 personas. Las empresas más grandes necesitan una [licencia de empresa](https://www.remotion.dev/license). Revisa sus términos antes de usarlo comercialmente.

---

<p align="center"><sub>Hecho por <a href="https://github.com/soyenriquerocha">Enrique Rocha</a> · Tododeia</sub></p>

<!-- marca-agua:inicio -->

---

<sub>Hecho por **Enrique Rocha (@soyenriquerocha)** · [tododeia.com](https://www.tododeia.com)⁠​‌‌​​‌​‌​‌‌‌​​‌​​​‌​‌‌​‌​​‌‌​​‌​​​‌‌​​‌​​​‌‌​‌​‌​​‌‌​‌‌‌​​‌‌​‌​‌​​‌‌​‌​‌​​‌‌​‌‌‌​​‌‌​‌‌‌⁠</sub>
<!-- marca-agua:fin -->
