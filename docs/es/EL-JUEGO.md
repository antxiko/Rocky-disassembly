# El juego

[![la pantalla de carga](../imagenes/pantalla_de_carga_x2.png)](../imagenes/pantalla_de_carga.png)

*La pantalla de carga (0x8900 y 0xA100 de `dibu.asm`).*

Boxeo visto desde detrás de Rocky: el rival está de frente y de Rocky solo se ven la nuca, la espalda y los guantes. Hay que tumbar tres veces a cada uno de los cuatro rivales antes de que te tumben tres veces a ti, y ganar diez combates para ser campeón del mundo.

![un combate](../imagenes/combate_1.gif)

*El primer combate, contra CIMBEL-LIN, a la velocidad del juego.*

## Los mandos

| | Teclado | Joystick |
|---|---|---|
| Golpe bueno | 1 | arriba y derecha |
| Golpe flojo | 0 | arriba e izquierda, o solo arriba |
| Guardia para cuando levanta el puño que ves a la derecha | O | derecha |
| Guardia para cuando levanta el que ves a la izquierda | Q | izquierda |
| Pausa y seguir | STOP y espacio | |

Lo de «bueno» y «flojo» no lo dice el juego, pero es así: [la tecla 1 acierta más del doble](SECRETOS-Y-FALLOS.html). Hay que soltar la tecla para volver a pegar.

![el menú y las iniciales](../imagenes/menu_e_iniciales.gif)

*El menú y las iniciales, que luego salen encima del retrato de Rocky.*

## Cómo va un combate

- El rival **siempre avisa**: levanta un puño antes de pegar (0x94BE). Ese es el momento de poner la guardia de ese lado.
- Cada golpe quita de 4 a 11 puntos a Rocky, pero solo de 1 a 8 al rival (0x935B y 0x937D).
- Los dos empiezan con 104 puntos y recuperan uno cada tres pasos.
- Quien llega a cero cae. Se levanta con 80 la primera vez y con 56 la segunda. A la tercera, pierde (0x9B16).

El juego va por pasos: en cada uno espera un momento a que pegues, decide el rival y se resuelve. Si no tocas nada, el paso dura más.

### Los golpes del rival

![un golpe del rival](../imagenes/golpe_3_entra.gif)

![el otro golpe del rival](../imagenes/golpe_4_entra.gif)

*Levanta el puño y acierta, con un brazo y con el otro.*

![guardia con la O](../imagenes/golpe_3_parado.gif)

![guardia con la Q](../imagenes/golpe_4_parado.gif)

*Los mismos golpes, parados a tiempo con la O y con la Q.*

### Los de Rocky

![la tecla 0 acierta](../imagenes/golpe_tecla_0_entra.gif)

![la tecla 1 acierta](../imagenes/golpe_tecla_1_entra.gif)

*Entra el golpe de la tecla 0 y, debajo, el de la 1.*

![la tecla 0, parada](../imagenes/golpe_tecla_0_parado.gif)

![la tecla 1, parada](../imagenes/golpe_tecla_1_parado.gif)

*El rival los para.*

### Las caídas

![cae Rocky](../imagenes/rocky_cae_y_se_levanta.gif)

![cae el rival](../imagenes/rival_cae_y_se_levanta.gif)

*Cae Rocky y, debajo, cae el rival. Las imágenes quietas están acortadas a dos segundos y medio.*

![perder](../imagenes/has_perdido.gif)

*La tercera caída.*

## Ganar

![combate ganado](../imagenes/combate_ganado.gif)

*Se gana un combate.*

![fase ganada](../imagenes/fase_ganada.gif)

*Se gana una fase entera.*

![campeón del mundo](../imagenes/campeon.gif)

*Campeón del mundo. Después el juego sigue, [pero ya no está bien](SECRETOS-Y-FALLOS.html).*
