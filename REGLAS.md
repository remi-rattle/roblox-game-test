# Reglas del proyecto Roblox

Este archivo es la única fuente de reglas. `CLAUDE.md` (Claude Code) y `AGENTS.md` (Antigravity) solo remiten aquí y dicen qué compu le toca a cada agente.

## Juego

- Nombre provisional: Obby de prueba
- Idea: carrera de obstáculos corta en la que juntas monedas y compras velocidad.
- Objetivo real: aprender el flujo de trabajo entre dos personas y dos agentes.
- Incluye: 5 tramos con checkpoints, monedas con contador y una tienda con un artículo.
- No incluye: guardar progreso, Robux, más artículos ni publicación abierta.
- Terminado cuando: Santi y Jose Luis lo juegan completo y compran la velocidad sin errores en la consola.

## Equipos

| | Compu 1 | Compu 2 |
|---|---|---|
| Persona | Jose Luis | Santi |
| Agentes | Antigravity | Claude Code (principal), Antigravity (apoyo) |
| Responsable de | Interfaz y efectos | Lógica, datos, módulos compartidos y revisión |

- Santi es el dueño del juego en Roblox y del repositorio en GitHub. Él administra permisos y publica.
- Rafael coordina: decide el alcance, prueba los avances y da las aprobaciones. No sincroniza carpetas ni edita scripts.

## Dueño de cada carpeta

| Carpeta en Studio | Carpeta en el repositorio | Dueño |
|---|---|---|
| StarterPlayer/StarterPlayerScripts/Interfaz | src/Interfaz | Compu 1 |
| StarterPlayer/StarterPlayerScripts/Efectos | src/Efectos | Compu 1 |
| ServerScriptService/Juego | src/Juego | Compu 2 |
| ReplicatedStorage/Compartido | src/Compartido | Compu 2 |

- Script Sync se activa solo en la compu dueña de la carpeta.
- Al activar Script Sync se elige siempre la carpeta `src` del repositorio. Studio crea adentro la subcarpeta con el nombre de la carpeta sincronizada.
- Nadie edita carpetas ajenas. Si hace falta un cambio, se pide en una tarea.
- Los scripts se editan en los archivos, nunca directamente en Studio ni por MCP.
- MCP se usa para objetos, interfaz visual, playtests, consola y capturas.
- El mapa se reparte por zonas. Avisar antes de mover o borrar algo del otro.

## Contrato entre servidor y cliente

Nadie cambia estos nombres sin avisar al otro.

| Qué | Dónde | Detalle |
|---|---|---|
| Saldo | `player.leaderstats.Monedas` | IntValue. Solo lo cambia el servidor |
| Tramo | `player.leaderstats.Tramo` | IntValue, de 0 a 5. Solo lo cambia el servidor |
| Velocidad comprada | Atributo `TieneVelocidad` del Player | Booleano. Solo lo cambia el servidor |
| Comprar | `ReplicatedStorage.Remotos.ComprarVelocidad` | RemoteFunction, sin argumentos. Responde `{ ok = boolean, motivo = string }` |
| Efectos | `ReplicatedStorage.Remotos.Efecto` | RemoteEvent del servidor al cliente: `(tipo, posicion)` |
| Valores | `ReplicatedStorage.Compartido.Config` | ModuleScript con precio, velocidades y tiempos |

- `motivo`: `"comprado"`, `"sin_monedas"`, `"ya_comprado"` o `"no_disponible"`.
- `tipo`: `"moneda"`, `"checkpoint"`, `"compra"` o `"meta"`. `posicion` es Vector3 o nil.
- El servidor crea `Remotos` y su contenido al iniciar. El cliente los espera con `WaitForChild`.

## Mapa

Todo vive en `Workspace.Obby`:

- `Checkpoints`: Parts ancladas llamadas `0` a `5`. `0` es el inicio y `5` es la meta.
- `Monedas`: Parts ancladas llamadas `Moneda`, con CanCollide apagado. Al menos 15.
- `Peligros`: Parts ancladas que eliminan al tocarlas.
- `Plataformas`: el resto del recorrido.

Tramos 1 a 3: Santi (compu 2). Tramos 4 y 5: Jose Luis (compu 1). Todo salto debe poder pasarse sin comprar velocidad.

## Flujo de una tarea

Cada persona dirige a su propio agente desde la app. Los agentes no se llaman entre sí.

1. Las tareas iniciales están en `TAREAS.md`. Las nuevas se anotan en GitHub Issues, una función por issue.
2. Cada quien toma una tarea de su área.
3. La persona pega la tarea en su agente. El agente propone un plan y, aprobado, implementa solo eso.
4. Playtest. Si funciona, commit y push directo a `main`, solo de las carpetas propias.
5. Avisar al otro para que haga `git pull`, con un resumen de qué se probó.

Si una tarea conecta partes de los dos (por ejemplo, un botón y su lógica), la tarea define antes el nombre del RemoteEvent o RemoteFunction, qué datos manda y qué responde.

Un solo agente escribe a la vez en cada compu.

## Git

- `git pull` antes de empezar y antes de subir.
- Commit solo de las carpetas propias.
- Un commit por cada paso que funcione, con el número de tarea en el mensaje.
- Prohibido `git push --force`.
- Team Create muestra los cambios al otro de inmediato, sin commit. Git es el historial y respaldo del código.
- Por ahora no se usan ramas ni pull requests. Se agregarán cuando el juego crezca.
- Git guarda scripts. El mapa y los objetos viven en Roblox, con su propio historial de versiones.

## Código

- Luau. Nombres de archivo: `.server.luau` (servidor), `.local.luau` (LocalScript) y `.luau` (módulo).
- No usar `.client.luau` en StarterPlayerScripts: crea un Script con RunContext Client, que ahí puede ejecutarse dos veces.
- Script Sync solo guarda scripts y carpetas. La interfaz y los RemoteEvents se crean por código.
- No poner atributos ni tags en scripts sincronizados, porque se pueden perder.
- El servidor decide monedas, compras, daño y progreso. Nunca confiar en valores enviados por el cliente.
- Validar en el servidor todo lo que llegue por RemoteEvent o RemoteFunction.
- No insertar modelos con scripts del Creator Store sin revisar su código.
- No escribir contraseñas, llaves ni tokens en el repositorio.

## Pruebas

- Después de cada cambio: playtest, leer la consola y reportar errores textuales.
- No decir que algo funciona si no se probó. Escribir "no probado".
- No usar datos reales de jugadores en pruebas. Para eso, usar una copia del juego.

## Requiere aprobación de Rafael

- Publicar el juego o abrirlo al público. Lo hace Santi desde su cuenta.
- Borrar objetos, scripts o datos.
- Revertir una versión en Studio. Antes, todos deben salir de la sesión.
- Cambiar permisos, monetización o este archivo.
