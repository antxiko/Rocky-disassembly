#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Rocky'
EDITOR = 'Dinamic'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/Rocky-disassembly'
SHA1 = 'dc9d653b5628fe36600fcdb0e662f5e47bc372d9'
TAM = 48737
CODIGO = 3838
DATOS = 44899
RUTINAS = 248
INSTRUCCIONES = 2017
COMENTARIOS = 1050


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Rocky</em> es un juego de Dinamic de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Rocky</em> is a 1985 Dinamic game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Rocky - desensamblado comentado',
        'claim': 'Boxeo en primera persona contra cuatro rivales. Aqu&iacute; est&aacute; entero y comentado, con todos los '
                 'golpes, los diez combates jugados y cu&aacute;ndo hay que pegar. Y sus secretos: <b>ser campe&oacute;n del '
                 'mundo estropea el juego</b>, el sexto combate es el m&aacute;s f&aacute;cil por un despiste y <b>un golpe '
                 'acierta m&aacute;s del doble que el otro</b>.',
        'ficha': ['Dinamic - <b>1985</b>',
                  'creado por <b>Armid Soft</b>, adaptaci&oacute;n de <b>MJB</b>',
                  'cinta de <b>49.574 bytes</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>dc9d653b...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un Z80 escrito en Python, y los combates est&aacute;n jugados con las teclas.'},
 'en': {'titulo': 'Rocky - commented disassembly',
        'claim': 'First-person boxing against four opponents. Here it is whole and commented, with every punch, the ten bouts '
                 'played and when to strike. And its secrets: <b>becoming world champion breaks the game</b>, the sixth bout is '
                 'the easiest because of a slip and <b>one punch lands more than twice as often as the other</b>.',
        'ficha': ['Dinamic - <b>1985</b>',
                  'created by <b>Armid Soft</b>, conversion by <b>MJB</b>',
                  '<b>49,574-byte</b> tape',
                  '<b>MSX</b>, 64 KB',
                  'Dump <b>dc9d653b...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on a Z80 written in Python, and the bouts are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the controls, the punches, the guard and the knockdowns',
   'los mandos, los golpes, la guardia y las ca&iacute;das'),
  ('THE-OPPONENTS.html',
   'LOS-RIVALES.html',
   'The opponents',
   'Los rivales',
   'the four of them and the ten bouts, played',
   'los cuatro y los diez combates, jugados'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the 21 drawings of the boxers, the crowd, the screens and the letters',
   'los 21 dibujos de los boxeadores, el p&uacute;blico, las pantallas y las letras'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'the punches, the bell and the crowd, in MP3',
   'los golpes, la campana y el p&uacute;blico, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it writes, translated, and who signs it',
   'todo lo que escribe, traducido, y qui&eacute;n lo firma')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the champion who breaks the game, the easy sixth bout and the better key',
   'el campe&oacute;n que estropea el juego, el sexto combate y la tecla buena')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the tape, the memory, the routines and the traces of the Spectrum',
   'la cinta, la memoria, las rutinas y los restos del Spectrum')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_de_carga_x2.png'
