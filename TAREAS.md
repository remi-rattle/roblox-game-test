# Tareas del obby de prueba

Copia una tarea completa y pégala en tu agente. Haz una a la vez y en orden.

| Tarea | Responsable | Necesita |
|---|---|---|
| T0 Mapa | Santi y Jose Luis | Setup terminado |
| T1 Checkpoints | Santi (Claude Code) | T0 |
| T2 Monedas | Santi (Claude Code) | T1 |
| T3 Contador | Jose Luis (Antigravity) | T2 |
| T4 Compra | Santi (Claude Code) | T2 |
| T5 Tienda | Jose Luis (Antigravity) | T4 |
| T6 Efectos | Jose Luis (Antigravity) | T4 |
| T7 Prueba final | Santi y Jose Luis | Todas |

## T0 Mapa (Santi y Jose Luis)

```
Lee REGLAS.md, sección Mapa. Por MCP, arma en Workspace.Obby los tramos [1 a 3 / 4 y 5].
Primero revisa qué existe para no duplicar carpetas ni mover lo del otro.
Usa piezas simples y colores distintos por tramo. No escribas scripts.
Antes de construir, dime en qué coordenadas empieza y termina cada tramo.
Listo cuando: existen los checkpoints y monedas de esos tramos y mandas una captura.
```

Santi hace primero los tramos 1 a 3, porque el 4 empieza donde termina el 3.

## T1 Checkpoints (Santi, Claude Code)

```
Lee REGLAS.md. Implementa T1 en src/servidor y src/compartido. Dame un plan corto antes de editar.
- Crea Config.luau: precio 10, velocidad normal 16, velocidad comprada 24, reaparición de moneda 10 segundos.
- Crea al iniciar la carpeta Remotos con ComprarVelocidad y Efecto. Por ahora ComprarVelocidad responde { ok = false, motivo = "no_disponible" }.
- Crea leaderstats con Monedas y Tramo en 0 para cada jugador, incluidos los que ya estaban conectados.
- Al tocar un checkpoint, Tramo sube solo si es el siguiente. No se pueden saltar.
- Al reaparecer, el jugador vuelve a su último checkpoint.
- Las piezas de Peligros eliminan al tocarlas.
- Manda Efecto "checkpoint", o "meta" al llegar al 5.
Listo cuando, en playtest: avanzar suma tramo, caer regresa al último, saltarse uno no cuenta y la consola no tiene errores.
```

## T2 Monedas (Santi, Claude Code)

```
Lee REGLAS.md. Implementa T2 en src/servidor. Dame un plan corto antes de editar.
- Tocar una moneda suma 1 a Monedas, una sola vez aunque la toquen varias partes del cuerpo.
- La moneda desaparece para todos y vuelve según el tiempo de Config.
- Manda Efecto "moneda" con la posición, solo a quien la tomó.
Listo cuando, en playtest: cada toque suma exactamente 1, la moneda reaparece y la consola no tiene errores.
```

## T3 Contador (Jose Luis, Antigravity)

```
Lee REGLAS.md. Implementa T3 en src/cliente/interfaz con un LocalScript (.local.luau). Dame un plan corto antes de editar.
- Crea por código un ScreenGui con ResetOnSpawn apagado que muestre Monedas y Tramo (por ejemplo, 2/5).
- Lee player.leaderstats y se actualiza cuando cambian los valores. No calcula ni modifica nada.
- Se lee bien en celular y no tapa los controles ni el menú de Roblox.
Listo cuando, en playtest: cambia al tomar una moneda, sigue ahí después de morir y no se duplica.
```

## T4 Compra (Santi, Claude Code)

```
Lee REGLAS.md. Implementa T4 en src/servidor. Dame un plan corto antes de editar.
- ComprarVelocidad ignora cualquier dato que mande el cliente y usa el precio de Config.
- Revisa si ya la tiene y si le alcanza. Descuenta, pone TieneVelocidad en true y cambia la velocidad.
- La velocidad se mantiene al reaparecer.
- Llamadas repetidas muy rápido no cobran dos veces.
- Si se compra, manda Efecto "compra".
Listo cuando pruebes los tres casos: sin monedas, compra correcta y ya comprado, con el saldo exacto en cada uno.
```

## T5 Tienda (Jose Luis, Antigravity)

```
Lee REGLAS.md. Implementa T5 en src/cliente/interfaz con un LocalScript (.local.luau). Dame un plan corto antes de editar.
- Botón que abre y cierra una ventana con el artículo Velocidad y su precio, leído de Config.
- El botón Comprar llama a ComprarVelocidad sin argumentos y se bloquea mientras espera respuesta.
- Muestra un mensaje claro para cada motivo del contrato. Si la llamada falla, avisa y desbloquea el botón.
- Si TieneVelocidad es true, muestra "Comprado".
Listo cuando, en playtest: funcionan los casos sin monedas, comprado y ya comprado, y se puede usar con el dedo.
```

## T6 Efectos (Jose Luis, Antigravity)

```
Lee REGLAS.md. Implementa T6 en src/cliente/efectos con un LocalScript (.local.luau). Dame un plan corto antes de editar.
- Escucha Efecto y reproduce un sonido corto y un efecto visual simple para moneda, checkpoint, compra y meta.
- En meta, muestra un mensaje de felicitación por unos segundos.
- Los efectos se limpian solos. No insertes modelos que traigan scripts.
Listo cuando, en playtest: los cuatro tipos funcionan y no quedan objetos acumulados.
```

## T7 Prueba final (Santi y Jose Luis)

- [ ] Los dos juegan al mismo tiempo de principio a fin.
- [ ] Las monedas y el tramo de uno no cambian los del otro.
- [ ] Los dos compran la velocidad y la conservan al morir.
- [ ] La consola del cliente y la del servidor no tienen errores.
- [ ] Rafael lo juega completo y da el visto bueno.
- [ ] Todo está en GitHub y los dos hicieron pull.
- [ ] Anotan qué hizo bien y mal cada agente, y ajustan REGLAS.md.
