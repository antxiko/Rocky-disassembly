# Secrets and bugs

Found by reading the listing and checked by running the game.

## Becoming champion breaks the game

After the last bout is won, the program leaves a pointer where it should not be (0x9722) and goes back to the beginning without fixing it (0x9A98). When it goes to note down the first opponent's data, it writes it **on top of its own code**.

The first consequence shows at once: instead of going back to CIMBEL-LIN, FIGHTER BULL comes out again.

The second arrives if you become champion **a second time**. The damaged code mistakes the controls for a counter of colours: if you play with the keyboard, the game switches to joystick by itself and **the keys stop responding**. With a joystick, the flash of the ending lasts 52 seconds instead of 12.

The first time was played in full, all ten bouts. The second was set up by hand, with the memory just as the first one leaves it.

## The sixth bout is the easiest

The opponent's urge to punch depends on a number that goes down with each bout: the lower, the more he punches. Nobody gave it a limit (0x9A07). In the fifth bout it reaches 1, almost the minimum, and in the next it wraps round to 225.

The result: the fifth opponent wants to punch 92% of the time and the sixth, 19%. In play, the fifth punched 228 times in 17 minutes; the sixth, 37 in five.

## Key 1 is better than key 0

Both punches do the same damage, but the opponent gets two chances to block the one on 0 (0x95A3 and 0x95AD) and only one for the one on 1 (0x95BF). Against CIMBEL-LIN, 67 punches out of 126 landed with 1; with 0, 25 out of 113.

## Chance is the program itself

To decide at random, the game reads one of the first 256 bytes of its own code (0x955F). Those bytes are not evenly spread, and it shows: the high ones are almost all odd, and on an odd one the opponent always uses the same arm (0x952C). In the first bout, about four times out of five the guard you need is O.

## The joystick button does nothing

The game reads it, but nobody looks at whether it is pressed (0x94DD). You punch by pushing the stick up.

## The guard hidden in the punch

If 1 is kept pressed after punching, the game takes it for the O guard (0x9318).

## Eight dots that are not Rocky's

The bottom right corner of Rocky's portrait is wrong: the drawing ends one byte after what is loaded, and a leftover from the loading stays there (0x9000).

## Left behind on the tape

- Two tunes that never sound, and eight pairs of numbers from other sounds (0x94AE).
- The text ARMIDSOFTWARE (0x970D).
- 244 bytes of a drawing, repeated (0x9F0C).
- A piece of another program, cut at both ends, inside the loading screen file (0x88BC in `dibu.asm`). Which one, we do not know.

## The other version of the tape

There is another dump that changes 44 bytes (`tools/compara_a.py`). Its menu says KEMPSTON, the name of a Spectrum joystick interface, where this one says JOYSTICK. And on loading it takes for granted that the memory is in one particular slot, 3-2; in ours that piece is blanked out and whatever the program has found is used. It looks as though the other is earlier and this one corrects it, but that is a guess.
