# Los dibujos

Dibujados con los bytes de la cinta (`tools/pantallas.py`). Lo que sale es igual, byte a byte, a lo que el juego escribe en la pantalla. Las imágenes ampliadas llevan al tamaño real al pinchar.

## Los boxeadores

![los 21 dibujos](../imagenes/centro_21_dibujos.png)

*Los 21 dibujos del centro (0x2F01), de 96 x 96 puntos cada uno.*

De izquierda a derecha y de arriba abajo:

- **Primera fila**: en guardia; la campana quieta y sonando; el rival acierta con un brazo y con el otro; Rocky acierta con la 0 y con la 1.
- **Segunda fila**: el rival para los dos golpes; Rocky para los dos del rival; las guardias O y Q; el rival levanta un puño.
- **Tercera fila**: levanta el otro; el título; tres de Rocky cayendo y dos del rival.

Cada dibujo lleva a los dos boxeadores juntos, con las cuerdas detrás. No hay animación entre uno y otro.

![la campana](../imagenes/campana.gif)

*La campana antes de cada combate.*

## El público

[![el público](../imagenes/publico_x2.png)](../imagenes/publico.png)

*Las dos posturas del público, a cada lado (0x1401).*

## El rótulo

![el rótulo que crece](../imagenes/rotulo_que_crece.gif)

[![el rótulo grande](../imagenes/rotulo_grande_x2.png)](../imagenes/rotulo_grande.png)

*Son tres dibujos de distinto tamaño (0x0B01, 0x0F01 y 0x1111).*

## Las pantallas

[![el menú con teclado](../imagenes/menu_teclado_x2.png)](../imagenes/menu_teclado.png)

[![el menú con joystick](../imagenes/menu_joystick_x2.png)](../imagenes/menu_joystick.png)

*El menú, con cada opción elegida.*

[![las iniciales](../imagenes/iniciales_x2.png)](../imagenes/iniciales.png)

*Las iniciales.*

## Las letras

[![las letras altas](../imagenes/letras_altas_x4.png)](../imagenes/letras_altas.png)

*Las letras altas (0x0700).* Cada una está partida en dos mitades: la de arriba se escribe con la mayúscula y la de abajo con la minúscula. Por eso cada texto está escrito dos veces en la cinta, y por eso puede llevar un color arriba y otro abajo.

[![las letras pequeñas](../imagenes/letras_pequenas_x4.png)](../imagenes/letras_pequenas.png)

*Las letras pequeñas (0xA000)*, que son las del propio MSX. Solo escriben las tres iniciales durante el combate.
