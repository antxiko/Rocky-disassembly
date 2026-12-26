# The game

[![the loading screen](imagenes/pantalla_de_carga_x2.png)](imagenes/pantalla_de_carga.png)

*The loading screen (0x8900 and 0xA100 in `dibu.asm`).*

Boxing seen from behind Rocky: the opponent faces you, and all you see of Rocky is the back of his head, his back and his gloves. You have to knock each of the four opponents down three times before they do it to you, and win ten bouts to become world champion.

![a bout](imagenes/combate_1.gif)

*The first bout, against CIMBEL-LIN, at game speed.*

## The controls

| | Keyboard | Joystick |
|---|---|---|
| Good punch | 1 | up and right |
| Weak punch | 0 | up and left, or just up |
| Guard for when he raises the fist you see on the right | O | right |
| Guard for when he raises the one you see on the left | Q | left |
| Pause and resume | STOP and space | |

The game does not say which is "good" and which is "weak", but so it is: [key 1 lands more than twice as often](SECRETS-AND-BUGS.html). You have to release the key before punching again.

![the menu and the initials](imagenes/menu_e_iniciales.gif)

*The menu and the initials, which later appear above Rocky's portrait.*

## How a bout works

- The opponent **always gives a warning**: he raises a fist before punching (0x94BE). That is the moment to put up the guard on that side.
- Each punch takes 4 to 11 points off Rocky, but only 1 to 8 off the opponent (0x935B and 0x937D).
- Both start with 104 points and get one back every three steps.
- Whoever reaches zero goes down. He gets up with 80 the first time and 56 the second. The third time, he loses (0x9B16).

The game works in steps: in each one it waits a moment for your punch, the opponent decides and it is settled. If you touch nothing, the step takes longer.

### The opponent's punches

![a punch from the opponent](imagenes/golpe_3_entra.gif)

![the other punch from the opponent](imagenes/golpe_4_entra.gif)

*He raises his fist and lands it, with one arm and then the other.*

![guard with O](imagenes/golpe_3_parado.gif)

![guard with Q](imagenes/golpe_4_parado.gif)

*The same punches, blocked in time with O and with Q.*

### Rocky's

![key 0 lands](imagenes/golpe_tecla_0_entra.gif)

![key 1 lands](imagenes/golpe_tecla_1_entra.gif)

*The punch of key 0 lands and, below, that of key 1.*

![key 0, blocked](imagenes/golpe_tecla_0_parado.gif)

![key 1, blocked](imagenes/golpe_tecla_1_parado.gif)

*The opponent blocks them.*

### The knockdowns

![Rocky goes down](imagenes/rocky_cae_y_se_levanta.gif)

![the opponent goes down](imagenes/rival_cae_y_se_levanta.gif)

*Rocky goes down and, below, the opponent does. Still pictures are cut to two and a half seconds.*

![losing](imagenes/has_perdido.gif)

*The third knockdown.*

## Winning

![bout won](imagenes/combate_ganado.gif)

*A bout is won.*

![stage won](imagenes/fase_ganada.gif)

*A whole stage is won.*

![world champion](imagenes/campeon.gif)

*World champion. The game goes on afterwards, [but it is no longer right](SECRETS-AND-BUGS.html).*
