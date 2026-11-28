# 🏔️ EL CAMINO DEL LIBERTADOR — Game Design Document

| Ficha | |
|---|---|
| **Estudio** | Vela Studios |
| **Género** | Educativo / casual (2D) |
| **Plataforma** | Windows (PC) |
| **Motor** | Godot 4.7 — Forward Plus (D3D12) |
| **Resolución** | 1280 × 720 |
| **Idioma** | Español |
| **Versión del documento** | 1.0 — acompaña la Demo v0.1.0 |
| **Distribución** | GitHub Releases — [el-camino-del-libertador](https://github.com/maxi2809/el-camino-del-libertador) |

---

## 1. Visión general

*El Camino del Libertador* es un juego educativo que revive la gesta del
**Ejército de los Andes (1817)**. El jugador encarna a un joven granadero que,
bajo el mando del **General José de San Martín**, se prepara en el campamento
de El Plumerillo para el cruce de la cordillera: explora, supera retos,
recibe medallas y asciende de rango hasta ser reconocido en el **Museo del
Libertador**.

### Fantasy del jugador
> *"Soy un granadero del Ejército de los Andes: cada suministro que atrapo,
> cada pregunta que respondo y cada carta que emparejo me acerca a la
> honra de Granadero Honorario."*

### Pilares de diseño
1. **Educativo con corazón** — la historia enseña; el juego motiva.
2. **Siempre hacia adelante** — no hay castigo que frene: los fallos invitan a reintentar.
3. **Identidad histórica respetada** — paleta, arte y tono del GDD original.
4. **Progresión visible** — rangos, medallas y ceremonias celebran cada logro.

## 2. Contexto histórico

- **El Plumerillo (Mendoza, 1816–1817)**: campamento donde San Martín entrenó al Ejército de los Andes.
- **Enero de 1817**: inicio del cruce de la cordillera por los pasos de Uspallata y Los Patos, con miles de mulas y caballos.
- **12 de febrero de 1817**: Batalla de Chacabuco, primera gran victoria en Chile.
- **Plan continental**: liberar Chile y llegar por mar al Perú.
- **Proclama**: *"Los hombres libres de América empiezan hoy una nueva carrera…"* (usada en el cierre del GDD).

## 3. Core loop

```
        ┌──────────────────────────────────────────────┐
        ▼                                              │
   EXPLORAR ──► RETOS ──► RECOMPENSAS ──► AVANZAR ─────┘
  (moverse,     (nivel o   (puntos,      (ascenso de
   conocer)      minijuego) medallas)     rango y nueva misión)
```

El loop se cierra en la **meta final del GDD**: el Museo del Libertador,
donde la campaña completa se convierte en recorrido, rango y ceremonia.

## 4. Progresión y rangos

Cada reto completado incrementa `completed_minigames` (GameManager) y dispara
`check_promotion()`:

| Retos completados | Rango | Medallas |
|:---:|---|:---:|
| Inicio | RECLUTA | ⭐ |
| 1 | SOLDADO | ⭐⭐ |
| 2 | CABO | ⭐⭐⭐ |
| 3 | SARGENTO | ⭐⭐⭐⭐ |
| 4 | GRANADERO HONORARIO DEL EJÉRCITO DE LOS ANDES | ⭐⭐⭐⭐⭐ |

Cada ascenso muestra la **pantalla de promoción**: nombre del jugador, título
de rango, estrellas, retrato oficial y **medalla de reconocimiento**.

## 5. Flujo de campaña

```
Splash (sting sincronizado) → Login → Creación de avatar
  → Diálogo con San Martín
  → N1 Campamento del Plumerillo ──► ⭐ SOLDADO
  → N2 Consejo del Saber ──────────► ⭐⭐ CABO
  → N3 Desafío de memoria ─────────► ⭐⭐⭐ SARGENTO
  → N4 Travesía de la Cordillera ──► ⭐⭐⭐⭐⭐ GRANADERO HONORARIO
  → N5 El cañón de Chacabuco (asalto al campamento realista)
  → MUSEO DEL LIBERTADOR (meta final) → "Volver al inicio" reinicia
```

> **Controles de partida**: todos los niveles incluyen **«Guardar partida»**
> (progreso, rango, avatar y puntaje en `user://partida_guardada.json`) y
> **«Menú principal»** (guarda y vuelve al Login). El Login ofrece
> **«Continuar partida guardada»** para retomar desde la misión pendiente.

## 6. Misiones

### 🏕️ Nivel 1 — Campamento del Plumerillo *(implementado)*
- **Mecánica**: atrapar suministros que caen desde la parte superior en
  posiciones X aleatorias, moviendo al granadero con **← → / A–D**.
- **Consigna**: 5 de cada suministro — *Poncho Cordillerano, Pólvora Seca,
  Charqui* (15 en total) en **90 segundos**.
- **Arte**: fondo de la **cordillera** (`img/cordillera.jpg`) a pantalla
  completa, con los suministros en fotos recortadas sin fondo.
- **Reglas**:
  - El ítem que toca el suelo **no se pierde**: vuelve a la lista y cae de nuevo.
  - El tiempo restante se pone **rojo** en los últimos 15 s.
  - Victoria: video del **logro obtenido** en bucle + «Continuar».
  - Derrota (tiempo agotado): **mensaje flotante motivador** («El granadero
    no se rinde…») + botón **«Jugar nuevamente»**.
- **Feedback**: contador por ítem (badges dorados), texto flotante «+1 …»,
  salto de celebración del avatar.
- **Parámetros exportables**: `required_per_item` (5), `game_time` (90),
  `fall_speed_min/max` (200–330 px/s).

### 📜 Nivel 2 — Consejo del Saber *(implementado)*
- **Mecánica**: trivia histórica, 6 preguntas con 4 opciones (A–D).
- **Puntaje**: 10 por acierto; la correcta se pinta **verde**, la elegida
  errónea **roja**, y se revela un **dato histórico**.
- **Contenidos**: liderazgo de San Martín · año del cruce (1817) · El
  Plumerillo/Mendoza · mulas y caballos · Batalla de Chacabuco (12/02/1817) ·
  plan continental (liberar Chile y llegar a Perú).
- **Cierre**: video del logro + «Recibir mi ascenso».

### 🃏 Nivel 3 — Desafío de memoria histórica *(implementado)*
- **Mecánica**: memorama **6×3 (18 cartas / 9 parejas)** con **80 segundos**
  para completarlo y la nueva carta del **General**. Los reversos son **18 teselas únicas** recortadas del logo
  oficial en alta resolución: al acomodar el tablero se reconstruye la imagen
  **completa y sin distorsión**. Las cartas son verticales (150×200) para
  conservar la proporción 3:2 del logo.
- **HUD**: puntaje animado y tiempo (rojo en los últimos 10 s), grilla centrada.
- **Fondo**: **azul militar** (`#1F3A5F`) liso, para que el mosaico de los
  reversos sea el protagonista.

### 🗺️ Nivel 4 — La Travesía de la Cordillera *(implementado)*
- **Mecánica**: el granadero escala hacia la cima de los Andes (2.800 m →
  5.000 m en 60 segundos), moviéndose con **← → / A–D**.
- **Arte**: fondo de la **cordillera** (`img/cordillera.jpg`) a pantalla
  completa, con suministros en fotos recortadas (sin fondo), igual que en el
  Nivel 1.
- **Riesgos con identidad propia**: cada uno tiene textura, color y partículas
  distintas — *Derrumbe* (rocas y polvo ámbar), *Ventisca* (remolino de nieve
  azulada) y *Abismo* (grieta violeta con chispas). Todos llevan un resplandor
  pulsante y una explosión de partículas al impactar.
- **Alimento energizante «Frutas Secas Energéticas»**: medalla dorada con
  frutas, resplandor verde pulsante y chispas ascendentes; al recogerlo
  estalla en partículas verdes y el avatar celebra.
- **Riesgos que caen desde arriba**: *Derrumbe*, *Ventisca* y *Abismo* — cada
  vez más frecuentes a medida que se sube (intervalo 2,4 s → 1,0 s). Si
  alcanzan al avatar, se resta **energía (−30)** (destello rojo).
- **Suministros**: Poncho, Pólvora y Charqui siguen apareciendo; cada uno
  rescatado suma **10 puntos**.
- **Energía**: se inicia con **100** y se ve como una barra dorada en el HUD
  (roja cuando queda menos del 35 %). Al azar (cada 7–12 s) aparece el
  alimento energizante **«Frutas Secas Energéticas»** que recupera **+25**.
- **Victoria**: sobrevivir la travesía → video del logro en pantalla
  completa (una sola vez, banda sonora silenciada) + **«Recibir mi
  ascenso»** → rango **GRANADERO HONORARIO DEL EJÉRCITO DE LOS ANDES**.
  Bonus final: **1 punto por cada punto de energía** restante.
- **Derrota** (energía en cero): mensaje motivador + **«Jugar nuevamente»**.
- **Parámetros exportables**: `traverse_time` (60), `start_altitude` (2800),
  `summit_altitude` (5000), `max_energia` (100).

### 💥 Nivel 5 — El cañón de Chacabuco *(implementado)*
- **Mecánica**: el granadero **carga un cañón** y derriba el campamento
  realista. **↑/↓** ajustan el ángulo (12°–78°) y mantener **ESPACIO** (o clic
  izquierdo) llena la barra de carga; al soltar se dispara. Una línea guía
  muestra la trayectoria estimada.
- **Consigna**: derribar **8 estructuras** antes de que el **contador llegue a
  100** (sube de a 1 por segundo) — tiendas, barricadas, carretas, polvorines
  y la bandera realista (objetivo de mayor puntaje). Cada estructura se
  desploma con partículas y suma 80–200 puntos.
- **Arte**: fondo del **campamento realista al atardecer** a pantalla completa,
  sprites propios del cañón, la bala y cada estructura destructible, y el
  **granadero operando el cañón** (respira suavemente y retrocede al disparar).
- **HUD**: contador **0 → 100**, estructuras derribadas, ángulo, barra de carga
  e instrucciones.
- **Victoria**: video del logro en pantalla completa (una sola vez, música
  silenciada) + **«Ver mi ascenso»** → pantalla de rango → Museo.
- **Derrota** (tiempo agotado): mensaje motivador + **«Jugar nuevamente»**.
- **Parámetros**: `COUNT_LIMIT` (100), `CHARGE_TIME` (1,3 s para carga máxima),
  velocidad de salida 380–900 px/s, gravedad 720 px/s².

### 🏛️ Meta final — Museo del Libertador *(implementado)*
- **Video de la ceremonia de entrega del diploma** como pieza central (640×360, en bucle).
- **Logo del juego de fondo** (atenuado al 15 %), sin recuadros con bordes.
- Debajo del video: **TU RECORRIDO** (✔ por misión), **TU RANGO**
  (nombre, título, estrellas) y **ESTADÍSTICAS** (puntaje total, misiones).
- **«Volver al inicio»** reinicia la campaña (UserData + GameManager).

## 7. Personalización del avatar

- **5 granaderos** con uniforme de gala completo: *Castaño clásico, Rizos del
  ejército, Rubio cordillerano, Pelirrojo valiente, Granadero audaz*.
- La elección (`UserData.avatar_skin`) se refleja en el diálogo introductorio
  y en el token del Nivel 1.
- El **nombre del jugador** se ingresa en el login (Enter incluido) y aparece
  en ascensos y museo.

## 8. UI / UX

- **Tema global** (`theme/main_theme.tres`): labels marfil 22 px con sombra
  suave, botones dorados redondeados, campos de texto con foco dorado.
- **Textos grandes y legibles** (títulos 30–40 px).
- **Consignas explícitas** al iniciar cada nivel, que se desvanecen solas.
- **Mensajes motivadores** en la derrota; reintentos ilimitados; sin game over punitivo.

## 9. Arte e identidad visual

| Elemento | Definición |
|---|---|
| Azul Noche | `#111931` — fondos, cielo |
| Azul Militar | `#1F3A5F` — fondo del desafío de memoria |
| Oro Libertador | `#D9A441` — títulos, bordes, botones, medallas |
| Marfil Histórico | `#F2E8D5` — textos sobre azul |
| Tipografías | Cinzel (títulos), Montserrat (UI), Nunito (cuerpo) — pendiente de instalación |

- Arte oficial extraído de la guía de marca del GDD (diploma, medalla,
  retratos de rango, tarjetas).
- **Badges de coleccionables** con íconos propios (poncho, barril de pólvora,
  charqui) en azules y borde dorado.
- Animaciones: trote del avatar, saltos de celebración, tweens de UI.

## 10. Audio

- **Splash**: sting sincronizado a su duración (~9,6 s) con fade-out al salir.
- **Banda sonora global**: autoload `MusicPlayer` arranca al finalizar el splash y continúa en bucle en todas las escenas.
- Proyecto musical editable en `song/` (REAPER).

## 11. Arquitectura técnica

- **Autoloads**: `UserData` (nombre, avatar), `GameManager` (rango, retos,
  puntaje, ascensos, `reset()`), `MusicPlayer` (música global).
- **Escenas clave**: `Splash`, `LoginUI`, `AvatarCreation`,
  `IntroSanMartinDialogue`, `Level1_Plumerillo` (+`PlayerToken`,
  `Collectible`, `Level1Manager`), `Level2_Consejo` (+`Level2Manager`),
  `minigames/memory_challenge/Main`, `LevelCompleteScreen`,
  `MuseoDelLibertador`.
- **Patrones**: señales con `CONNECT_DEFERRED` para colecciones físicas,
  `call_deferred` fuera del flush de input, tweens con guardas de solapamiento.
- **Video**: OGV/Theora (formato nativo de Godot) — `logro_obtenido.ogv`,
  `entrega_diploma.ogv`.
- **Export**: Windows Desktop, PCK embebido, compartido vía GitHub Releases
  (los `.exe`/`.pck` no se versionan).

## 12. Roadmap

| Prioridad | Ítem |
|:---:|---|
| Alta | Persistencia de progreso en `user://` (JSON) |
| Media | Tipografías Cinzel/Montserrat/Nunito como tema global |
| Media | Capturas reales de gameplay en el README |
| Baja | Ajuste de dificultad por selectividad (tiempo/velocidad) |
| Baja | Versión para más plataformas (Linux/macOS) |

## 13. Referencias

- Game Design Document original de **Vela Studios** — *El Camino del Libertador* (PDF).
- Historia: Ejército de los Andes, El Plumerillo, cruce de la cordillera
  (1817), Batalla de Chacabuco.
- Repositorio: <https://github.com/maxi2809/el-camino-del-libertador>
