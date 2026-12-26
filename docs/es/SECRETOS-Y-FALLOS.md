# Secretos y fallos

Encontrados leyendo el listado y comprobados ejecutando el juego.

## Ser campeón estropea el juego

Al ganar el último combate, el programa se deja un puntero donde no toca (0x9722) y vuelve al principio sin arreglarlo (0x9A98). Cuando va a apuntar los datos del primer rival, los escribe **encima de su propio código**.

La primera consecuencia se ve enseguida: en vez de volver a CIMBEL-LIN, sale otra vez FIGHTER BULL.

La segunda llega si eres campeón **por segunda vez**. El código estropeado confunde el mando con un contador de colores: si juegas con teclado, el juego se pasa solo a joystick y **las teclas dejan de responder**. Con joystick, el destello del final dura 52 segundos en vez de 12.

La primera vez está jugada entera, los diez combates. La segunda la hemos puesto a mano, con la memoria tal como queda tras la primera.

## El sexto combate es el más fácil

Las ganas de pegar del rival dependen de un número que baja en cada combate: cuanto más bajo, más pega. Nadie le puso tope (0x9A07). En el quinto combate llega a 1, casi el mínimo, y en el siguiente da la vuelta y se va a 225.

El resultado: el quinto rival quiere pegar el 92 % de las veces y el sexto, el 19 %. Jugando, el quinto pegó 228 veces en 17 minutos; el sexto, 37 en cinco.

## La tecla 1 es mejor que la 0

Los dos golpes hacen el mismo daño, pero para el de la 0 el rival tiene dos oportunidades de pararlo (0x95A3 y 0x95AD) y para el de la 1, una (0x95BF). Contra CIMBEL-LIN, con la 1 entraron 67 golpes de 126; con la 0, 25 de 113.

## El azar es el propio programa

Para decidir al azar, el juego lee uno de los 256 primeros bytes de su código (0x955F). Esos bytes no están repartidos por igual, y se nota: los altos son casi todos impares, y con un impar el rival pega siempre con el mismo brazo (0x952C). En el primer combate, unas cuatro de cada cinco veces hay que cubrirse con la O.

## El botón del joystick no sirve

El juego lo lee, pero nadie mira si está apretado (0x94DD). Se pega con la palanca hacia arriba.

## La guardia escondida en el golpe

Si se deja apretado el 1 después de pegar, el juego lo toma por la guardia de la O (0x9318).

## Ocho puntos que no son de Rocky

La esquina de abajo a la derecha del retrato de Rocky no está en su sitio: el dibujo acaba un byte después de lo que se carga, y ahí queda un resto de la carga (0x9000).

## Lo que se quedó por la cinta

- Dos melodías que no suenan, y ocho pares de números de otros sonidos (0x94AE).
- El texto ARMIDSOFTWARE (0x970D).
- 244 bytes de un dibujo repetidos (0x9F0C).
- Un trozo de otro programa, cortado por los dos lados, dentro del fichero de la pantalla de carga (0x88BC de `dibu.asm`). De cuál, no lo sabemos.

## La otra versión de la cinta

Circula otro volcado que cambia 44 bytes (`tools/compara_a.py`). En su menú pone KEMPSTON, el nombre de un mando de Spectrum, donde aquí pone JOYSTICK. Y al cargar da por hecho que la memoria está en una ranura concreta, la 3-2; en la nuestra ese trozo está tapado y se usa la que haya encontrado el programa. Parece que la otra es anterior y que esta la corrige, pero es una suposición.
