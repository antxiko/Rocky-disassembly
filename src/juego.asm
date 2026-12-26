; ==========================================================================
; ROCKY (Dinamic, 1985, MSX) - el juego (ASSEM)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09001


; ======================================================================
; CODIGO 0x9001..0x9165  (356 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PINTAR EL COMBATE =====
;
; El codigo va de 0x9001 a 0xA1E5 y los graficos quedan debajo, de 0x0300 a 0x9000 (GRAF1 y GRAF2).
; Pantalla: modo grafico 2, dibujos en 0x0000, colores en 0x2000, casillas en 0x1800 (numeradas de 0 a 255 en cada tercio).
; Los dibujos van linea a linea, como un mapa de bits: 10 o 12 bytes por linea, sin partir en casillas.
; ----------------------------------------------------------------------
pinta_publico_izq:		; La esquina izquierda del ring y el publico, 10 casillas x 12 (dibujo 0 o 1)
	ld a,(09172h)		;9001   ; el numero de dibujo llega en 0x9172
	call dir_publico		;9004   ; de donde se copia
	ex de,hl			;9007   ; DE = de donde sale
	ld hl,00000h		;9008   ; arriba a la izquierda
	ld b,008h		;900b   ; 8 filas en el primer tercio
publico_izq_tercio1:
	push bc			;900d
	push hl			;900e
	call fila_de_10		;900f   ; ocho lineas de la fila
	pop hl			;9012   ; el principio de esta fila
	ld bc,00100h		;9013   ; la fila siguiente esta 256 bytes despues
	add hl,bc			;9016
	pop bc			;9017
	djnz publico_izq_tercio1		;9018   ; siguiente fila
	ld b,004h		;901a   ; y 4 filas en el segundo tercio
	ld hl,00800h		;901c   ; fila 8, columna 0
publico_izq_tercio2:
	push bc			;901f
	push hl			;9020
	call fila_de_10		;9021   ; las mismas ocho lineas
	pop hl			;9024
	ld bc,00100h		;9025   ; otra fila mas abajo
	add hl,bc			;9028
	pop bc			;9029
	djnz publico_izq_tercio2		;902a
	ret			;902c
fila_de_10:		; Una fila de casillas: 8 lineas de 10 bytes
	push hl			;902d
	ld b,008h		;902e   ; ocho lineas por casilla
fila_de_10_linea:
	push bc			;9030
	push hl			;9031
	call linea_de_10		;9032
	pop hl			;9035
	inc hl			;9036   ; una linea de pixeles mas abajo
	pop bc			;9037
	djnz fila_de_10_linea		;9038
	pop hl			;903a   ; HL vuelve a la primera linea
	ret			;903b
linea_de_10:		; Una linea de 10 bytes: DE = dibujo, HL = VRAM
	ex de,hl			;903c
	ld bc,0000ah		;903d   ; diez casillas de ancho
	call vuelca_linea		;9040   ; y a la VRAM
	ex de,hl			;9043   ; deja DE en el byte siguiente del dibujo
	ret			;9044
dir_publico:		; HL = 0x1401 + A x 0x400, el dibujo A del publico
	ld l,a			;9045
	ld h,000h		;9046
	ld b,00ah		;9048   ; diez veces por dos: x 1024
dir_publico_por_2:
	add hl,hl			;904a
	djnz dir_publico_por_2		;904b
	ld de,01401h		;904d   ; el primer dibujo del publico
	add hl,de			;9050
	ret			;9051
vuelca_linea:		; BC bytes de HL a la VRAM desde DE, saltando de casilla en casilla (+8)
	ex de,hl			;9052
vuelca_byte:
	call 001beh		;9053   ; BIOS apunta_vram | apunta la VRAM para cada byte
	ld a,(de)			;9056   ; un byte del dibujo
	out (098h),a		;9057
	push de			;9059
	ld de,00008h		;905a   ; la casilla de al lado, misma linea
	add hl,de			;905d   ; HL, en la casilla de al lado
	pop de			;905e
	inc de			;905f   ; sigue por el dibujo
	dec bc			;9060
	ld a,b			;9061
	or c			;9062
	jr nz,vuelca_byte		;9063   ; faltan bytes en la linea
	ex de,hl			;9065   ; HL = dibujo y DE = VRAM, como a la entrada
	ret			;9066
pinta_publico_der:		; La esquina derecha y su publico (dibujo 2 o 3)
	ld a,(09172h)		;9067   ; 2 o 3
	call dir_publico		;906a   ; la misma tabla de dibujos que la izquierda
	ex de,hl			;906d   ; DE = de donde sale
	ld hl,000b0h		;906e   ; columna 22 de la fila 0
	ld b,008h		;9071   ; ocho filas y luego cuatro, como en la izquierda
publico_der_tercio1:
	push bc			;9073
	push hl			;9074
	call fila_de_10		;9075   ; ocho lineas de la fila
	pop hl			;9078
	ld bc,00100h		;9079   ; 256 bytes por fila de casillas
	add hl,bc			;907c
	pop bc			;907d
	djnz publico_der_tercio1		;907e
	ld b,004h		;9080
	ld hl,008b0h		;9082   ; columna 22 de la fila 8
publico_der_tercio2:
	push bc			;9085
	push hl			;9086
	call fila_de_10		;9087   ; las mismas ocho lineas
	pop hl			;908a
	ld bc,00100h		;908b   ; otra fila mas abajo
	add hl,bc			;908e
	pop bc			;908f
	djnz publico_der_tercio2		;9090
	ret			;9092
pinta_retrato_jugador:		; El retrato de Rocky, abajo a la derecha: 10 x 8 casillas
	nop			;9093
	ld hl,08d81h		;9094   ; el dibujo acaba en 0x9000, un byte mas alla de lo que baja GRAF2: ese byte es el que dejo alli su propio BLOAD, el mismo que acaba en 0x5300
	ld de,010b0h		;9097   ; fila 16, columna 22
	ld b,008h		;909a   ; ocho filas
	ld c,00ah		;909c   ; de diez bytes por linea
retrato_jugador_fila:
	push bc			;909e
	ld b,008h		;909f   ; ocho lineas por fila
retrato_jugador_linea:
	push bc			;90a1
	ld b,000h		;90a2   ; BC = 10
	call vuelca_linea		;90a4   ; una linea; HL se queda en el byte siguiente del dibujo
	ex de,hl			;90a7
	ld bc,0ffb0h		;90a8   ; vuelve al principio de la linea (-80)
	add hl,bc			;90ab
	ex de,hl			;90ac   ; DE, otra vez la VRAM
	inc de			;90ad   ; y baja un pixel
	pop bc			;90ae
	djnz retrato_jugador_linea		;90af   ; siguiente linea
	pop bc			;90b1
	dec de			;90b2   ; deshace el ultimo pixel
	push hl			;90b3
	ld hl,000f9h		;90b4   ; 249 mas: la primera linea de la fila siguiente
	add hl,de			;90b7
	ex de,hl			;90b8
	pop hl			;90b9
	djnz retrato_jugador_fila		;90ba   ; siguiente fila
	ret			;90bc
pinta_retrato_rival:		; El retrato del rival (0x9172 = 0 a 3), abajo a la izquierda
	nop			;90bd
	ld a,(09172h)		;90be   ; que rival toca
	call dir_retrato		;90c1
	ex de,hl			;90c4   ; DE = de donde sale
	ld hl,010b0h		;90c5   ; 0x10B0 en la cinta, pero 0x91A7 pone a cero el byte bajo: 0x1000, columna 0
	ld b,008h		;90c8   ; ocho filas
retrato_rival_fila:
	push bc			;90ca
	push hl			;90cb
	call fila_de_retrato		;90cc
	pop hl			;90cf
	ld bc,00100h		;90d0   ; otra fila mas abajo
	add hl,bc			;90d3
	pop bc			;90d4
	djnz retrato_rival_fila		;90d5
	ret			;90d7
fila_de_retrato:		; Ocho lineas de 10 bytes: lo mismo que 0x902D
	push hl			;90d8
	ld b,008h		;90d9   ; ocho lineas por casilla
fila_de_retrato_linea:
	push bc			;90db
	push hl			;90dc
	call linea_de_retrato		;90dd
	pop hl			;90e0
	inc hl			;90e1   ; una linea de pixeles mas abajo
	pop bc			;90e2
	djnz fila_de_retrato_linea		;90e3
	pop hl			;90e5
	ret			;90e6
linea_de_retrato:		; Lo mismo que 0x903C
	ex de,hl			;90e7
	ld bc,0000ah		;90e8   ; diez casillas de ancho
	call vuelca_linea		;90eb
	ex de,hl			;90ee
	ret			;90ef
dir_retrato:		; HL = 0x2401 + A x 0x280, el retrato del rival A
	ld l,a			;90f0
	ld h,000h		;90f1
	ld b,009h		;90f3   ; A x 512
dir_retrato_por_2:
	add hl,hl			;90f5
	djnz dir_retrato_por_2		;90f6
	ex de,hl			;90f8   ; aparta A x 512
	ld l,a			;90f9
	ld h,000h		;90fa
	add hl,hl			;90fc   ; y A x 128
	add hl,hl			;90fd
	add hl,hl			;90fe
	add hl,hl			;90ff
	add hl,hl			;9100
	add hl,hl			;9101
	add hl,hl			;9102
	add hl,de			;9103   ; en total, A x 640: 80 x 64 pixeles
	ld de,02401h		;9104   ; el primer retrato
	add hl,de			;9107   ; la direccion del retrato pedido
	ret			;9108
pinta_centro:		; El centro de la pantalla, 12 x 12 casillas: los boxeadores, la campana o el rotulo (dibujo 0 a 20)
	nop			;9109
	ld a,(09172h)		;910a   ; el numero de dibujo llega en 0x9172
	call dir_centro		;910d
	ex de,hl			;9110   ; DE = de donde sale
	ld hl,00050h		;9111   ; fila 0, columna 10
	ld b,008h		;9114   ; ocho filas del primer tercio
centro_tercio1:
	push bc			;9116
	push hl			;9117
	call fila_de_12		;9118   ; ocho lineas de 12 bytes
	pop hl			;911b
	ld bc,00100h		;911c   ; otra fila mas abajo
	add hl,bc			;911f
	pop bc			;9120
	djnz centro_tercio1		;9121
	ld b,004h		;9123   ; cuatro del segundo
	ld hl,00850h		;9125   ; fila 8, columna 10
centro_tercio2:
	push bc			;9128
	push hl			;9129
	call fila_de_12		;912a   ; las mismas ocho lineas
	pop hl			;912d
	ld bc,00100h		;912e   ; otra fila mas abajo
	add hl,bc			;9131
	pop bc			;9132
	djnz centro_tercio2		;9133
	ret			;9135
fila_de_12:		; Una fila de casillas: 8 lineas de 12 bytes
	push hl			;9136
	ld b,008h		;9137   ; ocho lineas por casilla
fila_de_12_linea:
	push bc			;9139
	push hl			;913a
	call linea_de_12		;913b
	pop hl			;913e
	inc hl			;913f   ; una linea de pixeles mas abajo
	pop bc			;9140
	djnz fila_de_12_linea		;9141
	pop hl			;9143
	ret			;9144
linea_de_12:		; Una linea de 12 bytes: DE = dibujo, HL = VRAM
	ex de,hl			;9145
	ld bc,0000ch		;9146   ; doce casillas de ancho
	call vuelca_linea		;9149
	ex de,hl			;914c
	ret			;914d
dir_centro:		; HL = 0x2F01 + A x 0x480, el dibujo A del centro
	ld l,a			;914e
	ld h,000h		;914f
	ld b,00ah		;9151   ; A x 1024
dir_centro_por_2:
	add hl,hl			;9153
	djnz dir_centro_por_2		;9154
	ex de,hl			;9156   ; aparta A x 1024
	ld l,a			;9157
	ld h,000h		;9158
	ld b,007h		;915a   ; y A x 128
dir_centro_por_2_bis:
	add hl,hl			;915c
	djnz dir_centro_por_2_bis		;915d
	add hl,de			;915f   ; en total, A x 1152: 96 x 96 pixeles
	ld de,02f01h		;9160   ; el dibujo 0
	add hl,de			;9163   ; la direccion del dibujo pedido
	ret			;9164

; ----------------------------------------------------------------------
; DATOS resto_de_dir_centro: Restos: el final de una copia de dir_centro,
;   corrida 13 bytes. Ningun salto del programa cae aqui
;   0x9165..0x9172  (13 bytes)
DATA_resto_de_dir_centro:
	defb 026h,000h,006h,007h,029h,010h,0fdh,019h,011h,001h,02fh,019h,0c9h	; 9165  &...)...../..

; ----------------------------------------------------------------------
; DATOS dibujo: El numero de dibujo que piden pinta_centro, pinta_publico y
;   los retratos
;   0x9172..0x9173  (1 bytes)
DATA_dibujo:
	defb 000h	; 9172

; ======================================================================
; CODIGO 0x9173..0x9486  (787 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL COMBATE =====
;
; IX apunta a la ficha del combate (0x9CE4): mando, energias, rival, listones de ataque y defensa e iniciales.
; ----------------------------------------------------------------------
combate:		; Un asalto: hasta que uno de los dos se queda sin energia. Vuelve con C = 1 si cae el jugador y 2 si cae el rival
	ld hl,02000h		;9173   ; los colores del primer tercio
	ld bc,00800h		;9176   ; 8 filas x 256 bytes
	ld a,01fh		;9179   ; negro sobre blanco
	call 001d9h		;917b   ; BIOS rellena
	ld de,02800h		;917e   ; los del segundo tercio, casilla a casilla
	ld hl,01201h		;9181   ; en formato Spectrum: un byte por casilla
	ld bc,00100h		;9184   ; 8 filas de 32 casillas
	call 00230h		;9187   ; BIOS vuelca_colores
	ld de,03000h		;918a   ; y los del tercero
	ld b,008h		;918d   ; ocho filas iguales
combate_colorea_fila:
	push bc			;918f
	ld hl,01301h		;9190   ; la misma fila de 32 colores cada vez
	ld bc,00020h		;9193   ; una fila de casillas
	call 00230h		;9196   ; BIOS vuelca_colores
	pop bc			;9199
	djnz combate_colorea_fila		;919a
	xor a			;919c
	ld (0962fh),a		;919d   ; 0x962F = 0: todavia no ha caido nadie
	ld a,(ix+003h)		;91a0   ; el rival: 0 a 3
	ld (09172h),a		;91a3
	xor a			;91a6
	ld (090c6h),a		;91a7   ; el retrato del rival, en la columna 0 (cambia el ld hl de 0x90C5)
	call pinta_retrato_rival		;91aa   ; y se pinta
	ld a,(ix+004h)		;91ad   ; (ix+4) vale 1 siempre, pero pinta_retrato_jugador no lo mira: solo hay un Rocky
	ld (09172h),a		;91b0
	call pinta_retrato_jugador		;91b3   ; el unico retrato de Rocky, a la derecha
	ld a,(ix+002h)		;91b6   ; la energia del jugador
	ld (09630h),a		;91b9
	call barra_jugador		;91bc   ; dibuja la barra
	ld a,(ix+001h)		;91bf   ; la energia del rival
	ld (09631h),a		;91c2
	call barra_rival		;91c5   ; la suya
	ld a,(ix+005h)		;91c8   ; el liston de ataque: cuanto mas bajo, mas ataca
	ld (0962eh),a		;91cb   ; al sitio donde lo mira accion_rival
	ld a,(ix+006h)		;91ce   ; el liston de defensa
	ld (09637h),a		;91d1
	ld a,(ix+007h)		;91d4   ; los pasos que avisa antes de pegar
	ld (09638h),a		;91d7   ; donde lo mira prepara_golpe_3
	ld hl,09648h		;91da   ; las tres iniciales, al hueco del texto
	ld a,(ix+008h)		;91dd   ; la primera letra
	ld (hl),a			;91e0
	inc hl			;91e1
	ld a,(ix+009h)		;91e2   ; la segunda
	ld (hl),a			;91e5
	inc hl			;91e6
	ld a,(ix+00ah)		;91e7   ; la tercera
	ld (hl),a			;91ea
	ld a,(ix+000h)		;91eb   ; teclado o joystick
	and a			;91ee
	jr nz,combate_teclado		;91ef
	ld hl,095d9h		;91f1   ; 0: el joystick
	ld (0963dh),hl		;91f4   ; la rutina que llamara lee_mando
	jr combate_mando_puesto		;91f7
combate_teclado:
	ld hl,095f2h		;91f9   ; 1: las teclas
	ld (0963dh),hl		;91fc   ; la rutina que llamara lee_mando
combate_mando_puesto:
	ld hl,0963fh		;91ff   ; las iniciales sobre el retrato de Rocky
	call 00100h		;9202   ; BIOS escribe
	ld hl,00080h		;9205   ; monta en 0x0080 una lista para el PSG: 13 registros a cero, el silencio
	ld (hl),00dh		;9208   ; cuantas parejas
	inc hl			;920a
	ld b,00dh		;920b   ; registros 0 a 12
	xor a			;920d
combate_lista_silencio:
	ld (hl),a			;920e
	inc hl			;920f   ; primero el numero de registro y luego su valor, 0
	ld (hl),000h		;9210
	inc hl			;9212
	inc a			;9213
	djnz combate_lista_silencio		;9214
	call 002d8h		;9216   ; BIOS murmullo | el murmullo del publico, que sigue durante todo el combate
vuelta:		; Cada tres pasos se recupera un punto de energia
	nop			;9219
	ld a,(09630h)		;921a
	cp 06eh		;921d   ; hasta 110
	jr nc,vuelta_rival		;921f   ; lleno: no sube mas
	inc a			;9221
	ld (09630h),a		;9222
	call barra_jugador		;9225   ; repinta la barra del jugador
vuelta_rival:
	nop			;9228
	ld a,(09631h)		;9229
	cp 06eh		;922c   ; el rival, igual
	jr nc,vuelta_pasos		;922e   ; lleno: no sube mas
	inc a			;9230
	ld (09631h),a		;9231
	call barra_rival		;9234   ; repinta su barra
vuelta_pasos:
	ld b,003h		;9237   ; tres pasos por vuelta
paso:		; Un paso del combate: se mueve el publico, se lee el mando, decide el rival y se resuelve
	push bc			;9239
	call azar		;923a
	and 001h		;923d   ; uno de los dos dibujos de cada lado, al azar
	ld (09172h),a		;923f
	call pinta_publico_izq		;9242   ; la esquina izquierda, redibujada
	call azar		;9245
	and 001h		;9248
	inc a			;924a   ; los de la derecha son el 2 y el 3
	inc a			;924b
	ld (09172h),a		;924c
	call pinta_publico_der		;924f   ; y la derecha
	xor a			;9252
	ld (09634h),a		;9253   ; 0x9634 no lo lee nadie
	ld (09636h),a		;9256   ; sin nada pulsado
	call espera_golpe		;9259   ; aqui se espera a que se suelte y se pulse un golpe
	call lee_guardia		;925c   ; y se mira la guardia
	call accion_jugador		;925f   ; E = lo que hace el jugador
	ld e,a			;9262
	push de			;9263   ; aparta lo del jugador
	call accion_rival		;9264   ; D = lo que hace el rival
	pop de			;9267
	ld d,a			;9268   ; D = lo del rival
	call resuelve		;9269   ; A = el dibujo de lo que ha pasado
	push af			;926c   ; hace falta para restar la energia
	ld (09639h),a		;926d   ; 0x9639 no lo lee nadie
	call muestra_golpe		;9270   ; se ve y se oye
	ld b,019h		;9273   ; un respiro con el golpe en pantalla
	call 00225h		;9275   ; BIOS espera
	call muestra_amago		;9278   ; vuelve la guardia, o el amago del rival
	pop af			;927b
	call aplica_golpe		;927c   ; se resta la energia
	pop bc			;927f
	ld a,(0962fh)		;9280   ; ha caido alguien?
	and a			;9283
	jr nz,acaba_asalto		;9284   ; si: se acabo el asalto
	djnz paso		;9286   ; siguiente paso
	jp vuelta		;9288   ; y a recuperar un punto
acaba_asalto:
	cp 001h		;928b   ; 1: el jugador; 2: el rival
	ld a,001h		;928d
	jr z,cae_jugador		;928f   ; 0x962F era 1
	call barra_rival		;9291   ; deja la barra del rival a 1
	ld a,013h		;9294   ; el rival se hunde detras de Rocky
	ld (09172h),a		;9296   ; el dibujo 19
	call pinta_centro		;9299
	ld b,050h		;929c   ; cada espera de estas son unas B x 256 vueltas de 0x0226
	call 00225h		;929e   ; BIOS espera
	ld a,014h		;92a1   ; y desaparece: Rocky levanta el brazo
	ld (09172h),a		;92a3   ; el dibujo 20
	call pinta_centro		;92a6
	ld b,050h		;92a9
	call 00225h		;92ab   ; BIOS espera
	call 002dfh		;92ae   ; BIOS rugido | el publico ruge
	ld b,0ffh		;92b1   ; tres esperas largas
	call 00225h		;92b3   ; BIOS espera
	call 00225h		;92b6   ; BIOS espera
	call 00225h		;92b9   ; BIOS espera
	ld hl,00080h		;92bc   ; silencio: la lista de 0x0080
	call 002cch		;92bf   ; BIOS psg
	ld bc,00002h		;92c2   ; C = 2: ha caido el rival
	ret			;92c5
cae_jugador:
	call barra_jugador		;92c6   ; deja la barra del jugador a 1
	ld a,010h		;92c9   ; Rocky se va hundiendo delante del rival: dibujos 16, 17 y 18
	ld (09172h),a		;92cb   ; el dibujo 16: la cabeza, por el pecho del rival
	call pinta_centro		;92ce
	ld b,050h		;92d1
	call 00225h		;92d3   ; BIOS espera
	ld a,011h		;92d6   ; el 17: por la cintura
	ld (09172h),a		;92d8
	call pinta_centro		;92db
	ld b,050h		;92de
	call 00225h		;92e0   ; BIOS espera
	ld a,012h		;92e3   ; el 18: Rocky ya no se ve y el rival levanta el brazo
	ld (09172h),a		;92e5
	call pinta_centro		;92e8
	ld b,060h		;92eb
	call 00225h		;92ed   ; BIOS espera
	call 002dfh		;92f0   ; BIOS rugido | el publico ruge
	ld b,0ffh		;92f3   ; tres esperas largas
	call 00225h		;92f5   ; BIOS espera
	call 00225h		;92f8   ; BIOS espera
	call 00225h		;92fb   ; BIOS espera
	ld hl,00080h		;92fe   ; silencio
	call 002cch		;9301   ; BIOS psg
	ld bc,00001h		;9304   ; C = 1: ha caido el jugador
	ret			;9307

; ----------------------------------------------------------------------
; ===== EL MANDO DURANTE EL COMBATE =====
; ----------------------------------------------------------------------
lee_guardia:		; Suma a lo pulsado la direccion que se este apretando en este momento
	push bc			;9308
	call lee_mando		;9309   ; una lectura mas, despues de la espera
	and 007h		;930c   ; solo derecha, izquierda y abajo: el golpe ya se ha leido
	ld c,a			;930e
	ld a,(09636h)		;930f   ; se junta con el golpe
	or c			;9312
	ld (09636h),a		;9313   ; lo mirara accion_jugador
	pop bc			;9316
	ret			;9317
espera_golpe:		; Espera a que se suelte el golpe anterior y a que llegue otro. Con el mando quieto se acaba sola: eso marca el paso del juego
	push bc			;9318
	ld hl,0963ah		;9319   ; bit 0 a 1: el golpe del paso anterior sigue contando
	bit 0,(hl)		;931c   ; sigue apretado?
	ld c,010h		;931e   ; 16 x 256 lecturas como mucho
espera_soltar_256:
	ld b,000h		;9320
espera_soltar:
	push bc			;9322
	jr z,espera_pulsar		;9323   ; nada que soltar
	call lee_mando		;9325
	bit 3,a		;9328   ; el bit 3 es el golpe
	pop bc			;932a
	djnz espera_soltar		;932b   ; otra lectura
	dec c			;932d   ; sin soltarlo se pierde el paso
	jr nz,espera_soltar_256		;932e   ; otras 256
	pop bc			;9330
	ret			;9331
espera_pulsar:
	pop bc			;9332
	res 0,(hl)		;9333   ; ya esta suelto
	ld c,010h		;9335   ; otras 16 x 256 lecturas
espera_pulsar_256:
	ld b,000h		;9337
espera_pulsar_una:
	push bc			;9339
	call lee_mando		;933a
	bit 3,a		;933d   ; el golpe
	jr nz,golpe_leido		;933f   ; golpe
	pop bc			;9341
	djnz espera_pulsar_una		;9342   ; otra lectura
	dec c			;9344
	jr nz,espera_pulsar_256		;9345   ; otras 256
	pop bc			;9347
	ret			;9348   ; se acabo el tiempo: 0x9636 sigue a 0
golpe_leido:
	pop bc			;9349
	set 0,(hl)		;934a   ; hay que soltarlo antes del siguiente
	ld (09636h),a		;934c   ; el golpe y su direccion
	pop bc			;934f
	ret			;9350

; ----------------------------------------------------------------------
; ===== LOS GOLPES Y LAS BARRAS DE ENERGIA =====
; ----------------------------------------------------------------------
aplica_golpe:		; A = el dibujo del paso: 3 y 4 restan energia al jugador; 5 y 6, al rival
	cp 003h		;9351
	ret c			;9353   ; 0 a 2: nada
	cp 007h		;9354   ; los dibujos de golpe que entra son del 3 al 6
	ret nc			;9356   ; 7 o mas: ha parado la guardia
	cp 005h		;9357
	jr nc,golpe_al_rival		;9359   ; 5 o 6: lo recibe el rival
	ld a,r		;935b   ; entre 4 y 11 puntos
	and 007h		;935d   ; los tres bits bajos de R
	add a,004h		;935f   ; 4 a 11
	ld b,a			;9361
	ld a,(09630h)		;9362
resta_jugador:
	dec a			;9365   ; de uno en uno, para que la barra se vea bajar
	and a			;9366
	jr z,jugador_a_cero		;9367   ; a cero: ha caido
	push bc			;9369
	push af			;936a
	call barra_jugador		;936b   ; se redibuja entera en cada punto
	pop af			;936e
	pop bc			;936f
	ld l,l			;9370   ; `ld l,l` no hace nada
	djnz resta_jugador		;9371   ; siguiente punto
	ld (09630h),a		;9373   ; la energia que queda
	ret			;9376
jugador_a_cero:
	ld a,001h		;9377   ; 0x962F = 1: pierde el jugador
	ld (0962fh),a		;9379   ; lo mira el bucle del combate
	ret			;937c
golpe_al_rival:
	ld a,r		;937d   ; al rival solo entre 1 y 8 puntos
	and 007h		;937f
	inc a			;9381   ; 1 a 8
	ld b,a			;9382
	ld a,(09631h)		;9383
resta_rival:
	dec a			;9386
	and a			;9387
	jr z,rival_a_cero		;9388
	cp 06fh		;938a   ; mas de 110 tambien contaria como caida
	jr nc,rival_a_cero		;938c
	push bc			;938e
	push af			;938f
	call barra_rival		;9390   ; se redibuja entera en cada punto
	pop af			;9393
	pop bc			;9394
	ld l,l			;9395   ; `ld l,l`, como en 0x9370
	djnz resta_rival		;9396   ; siguiente punto
	ld (09631h),a		;9398   ; la energia que queda
	ret			;939b
rival_a_cero:
	ld a,002h		;939c   ; 0x962F = 2: pierde el rival
	ld (0962fh),a		;939e   ; lo mira el bucle del combate
	ret			;93a1
barra_jugador:		; La barra de energia del jugador: A puntos, de la columna 18 a la derecha en la fila 13
	ld c,a			;93a2   ; guarda los puntos
	sra a		;93a3   ; ocho puntos por casilla
	sra a		;93a5
	sra a		;93a7
	and a			;93a9
	ld hl,00d90h		;93aa   ; fila 13, columna 18
	jr z,barra_jugador_resto		;93ad   ; menos de una casilla llena
	ld b,a			;93af   ; tantas casillas llenas
barra_jugador_llena:
	ld a,0ffh		;93b0   ; casilla entera
	call pinta_casilla		;93b2   ; las ocho lineas a 1
	push de			;93b5
	ld de,00008h		;93b6   ; a la derecha
	add hl,de			;93b9
	pop de			;93ba
	djnz barra_jugador_llena		;93bb   ; siguiente casilla
barra_jugador_resto:
	push hl			;93bd   ; aqui ira la punta
barra_jugador_borra:
	ld a,l			;93be   ; hasta pasar la columna 31
	cp 008h		;93bf
	jr z,barra_jugador_punta		;93c1   ; ya esta en la columna 0 de la fila siguiente
	xor a			;93c3   ; borra de ahi al final
	push de			;93c4
	ld de,00008h		;93c5
	add hl,de			;93c8
	pop de			;93c9
	call pinta_casilla		;93ca   ; vacia
	jr barra_jugador_borra		;93cd
barra_jugador_punta:
	pop hl			;93cf
	ld a,c			;93d0
	and 007h		;93d1   ; los puntos sueltos de la ultima casilla
	ret z			;93d3   ; justo una casilla: no hay punta
	ld b,a			;93d4
	xor a			;93d5
barra_jugador_punto:
	scf			;93d6   ; mete pixeles por la izquierda
	rra			;93d7
	djnz barra_jugador_punto		;93d8
	call pinta_casilla		;93da   ; la punta
	ret			;93dd
barra_rival:		; La del rival, de la columna 13 a la izquierda
	ld c,a			;93de
	sra a		;93df   ; ocho puntos por casilla
	sra a		;93e1
	sra a		;93e3
	and a			;93e5
	ld hl,00d68h		;93e6   ; fila 13, columna 13
	jr z,barra_rival_resto		;93e9   ; menos de una casilla llena
	ld b,a			;93eb   ; tantas casillas llenas
barra_rival_llena:
	ld a,0ffh		;93ec   ; casilla entera
	call pinta_casilla		;93ee
	push de			;93f1
	ld de,00008h		;93f2   ; a la izquierda
	sbc hl,de		;93f5
	pop de			;93f7
	djnz barra_rival_llena		;93f8
barra_rival_resto:
	push hl			;93fa   ; aqui ira la punta
barra_rival_borra:
	ld a,l			;93fb   ; hasta pasar la columna 0
	cp 0f8h		;93fc
	jr z,barra_rival_punta		;93fe   ; se ha salido por la izquierda
	xor a			;9400   ; borra de ahi al final
	call pinta_casilla		;9401   ; vacia
	push de			;9404
	ld de,00008h		;9405
	sbc hl,de		;9408
	pop de			;940a
	jr barra_rival_borra		;940b
barra_rival_punta:
	pop hl			;940d
	ld a,c			;940e
	and 007h		;940f   ; los puntos sueltos
	ret z			;9411   ; justo una casilla: no hay punta
	ld b,a			;9412
	xor a			;9413
barra_rival_punto:
	scf			;9414   ; mete pixeles por la derecha
	rla			;9415
	djnz barra_rival_punto		;9416
	call pinta_casilla		;9418   ; la punta
	ret			;941b
pinta_casilla:		; Las 8 lineas de la casilla HL, todas con el dibujo A. HL vuelve igual
	push bc			;941c
	ld b,008h		;941d   ; ocho lineas
	call 001beh		;941f   ; BIOS apunta_vram | apunta la VRAM a la casilla
pinta_casilla_linea:
	out (098h),a		;9422   ; la misma linea ocho veces
	inc hl			;9424
	djnz pinta_casilla_linea		;9425
	push de			;9427
	ld de,00008h		;9428   ; HL otra vez al principio de la casilla
	sbc hl,de		;942b
	pop de			;942d
	pop bc			;942e
	ret			;942f
muestra_golpe:		; Pinta el dibujo A si no es la guardia (0)
	and a			;9430
	ret z			;9431   ; 0: no ha pasado nada
	call muestra_y_suena		;9432
	ret			;9435
muestra_y_suena:		; Pinta el dibujo A y, si es un golpe que entra (3 a 6), lo hace sonar
	nop			;9436
	ld (09172h),a		;9437   ; se pinta como dibujo del centro
	push af			;943a
	call pinta_centro		;943b   ; el dibujo, antes que el sonido
	pop af			;943e
	cp 003h		;943f   ; los golpes que entran son del 3 al 6
	ret c			;9441   ; del 0 al 2 no suenan
	cp 007h		;9442
	ret nc			;9444   ; los parados tampoco, ni los amagos
	cp 005h		;9445   ; 3 y 4 son golpes al jugador; 5 y 6, al rival
	jr c,golpe_al_jugador		;9447   ; le ha tocado al jugador
	ld ix,0949ah		;9449   ; el del rival
	ld b,00ah		;944d   ; diez tramos
	jr suena_golpe		;944f
golpe_al_jugador:
	ld ix,09486h		;9451   ; el del jugador
	ld b,00ah		;9455   ; diez tramos
suena_golpe:
	di			;9457   ; el altavoz de un bit no admite interrupciones
	ld a,0fah		;9458   ; bit 7 del puerto 0xAA: el clic del teclado
golpe_tramo:
	push bc			;945a
	ld b,010h		;945b   ; 16 repeticiones por tramo
golpe_onda:
	push bc			;945d
	ld b,002h		;945e   ; dos semiondas
golpe_semionda1:
	out (0aah),a		;9460   ; el clic
	xor 080h		;9462   ; sube o baja la membrana
	ld c,(ix+000h)		;9464   ; lo que dura la primera
golpe_espera1:
	dec c			;9467
	jr nz,golpe_espera1		;9468   ; aqui se va el tiempo de la semionda
	djnz golpe_semionda1		;946a
	ld b,002h		;946c   ; y dos con la otra duracion
golpe_semionda2:
	out (0aah),a		;946e
	xor 080h		;9470   ; sube o baja la membrana
	ld c,(ix+001h)		;9472   ; lo que dura la segunda
golpe_espera2:
	dec c			;9475
	jr nz,golpe_espera2		;9476   ; lo mismo con la segunda
	djnz golpe_semionda2		;9478
	pop bc			;947a
	djnz golpe_onda		;947b   ; otra vez el mismo tramo
	inc ix		;947d   ; el par siguiente
	inc ix		;947f
	pop bc			;9481
	djnz golpe_tramo		;9482   ; siguiente par
	ei			;9484   ; ya puede haber interrupciones
	ret			;9485

; ----------------------------------------------------------------------
; DATOS sonido_golpe_jugador: Sonido del golpe al jugador: diez pares de
;   duraciones
;   0x9486..0x949a  (20 bytes)
DATA_sonido_golpe_jugador:
	defb 038h,080h	; 9486
	defb 030h,040h	; 9488
	defb 028h,001h	; 948a
	defb 020h,020h	; 948c
	defb 018h,040h	; 948e
	defb 010h,060h	; 9490
	defb 008h,080h	; 9492
	defb 001h,0a0h	; 9494
	defb 040h,090h	; 9496
	defb 080h,070h	; 9498

; ----------------------------------------------------------------------
; DATOS sonido_golpe_rival: Sonido del golpe al rival: diez pares, los ocho
;   primeros los del otro leidos al reves
;   0x949a..0x94ae  (20 bytes)
DATA_sonido_golpe_rival:
	defb 001h,0a0h	; 949a
	defb 008h,080h	; 949c
	defb 010h,060h	; 949e
	defb 018h,040h	; 94a0
	defb 020h,020h	; 94a2
	defb 028h,001h	; 94a4
	defb 030h,040h	; 94a6
	defb 038h,080h	; 94a8
	defb 020h,020h	; 94aa
	defb 010h,010h	; 94ac

; ----------------------------------------------------------------------
; DATOS sonido_sin_usar: Ocho pares mas que nadie lee: cada sonido usa solo
;   diez y ninguna direccion del programa apunta aqui
;   0x94ae..0x94be  (16 bytes)
DATA_sonido_sin_usar:
	defb 020h,080h	; 94ae
	defb 040h,010h	; 94b0
	defb 001h,0f0h	; 94b2
	defb 010h,020h	; 94b4
	defb 030h,011h	; 94b6
	defb 020h,030h	; 94b8
	defb 037h,055h	; 94ba
	defb 099h,080h	; 94bc

; ======================================================================
; CODIGO 0x94be..0x9549  (139 bytes)
; ======================================================================


muestra_amago:		; Deja en el centro al rival quieto o, si va a pegar, levantando el puno
	nop			;94be
	ld a,(09632h)		;94bf   ; prepara el golpe 3
	and a			;94c2
	jr z,amago_otro		;94c3   ; no
	ld a,00dh		;94c5   ; el puno a la derecha de la imagen
	call muestra_y_suena		;94c7   ; 0x0D: sin sonido
	ret			;94ca
amago_otro:
	nop			;94cb
	ld a,(09633h)		;94cc   ; prepara el golpe 4
	and a			;94cf
	jr z,sin_amago		;94d0   ; tampoco
	ld a,00eh		;94d2   ; el puno a la izquierda
	call muestra_y_suena		;94d4   ; 0x0E: sin sonido
	ret			;94d7
sin_amago:
	xor a			;94d8   ; en guardia
	call muestra_y_suena		;94d9   ; el dibujo 0
	ret			;94dc

; ----------------------------------------------------------------------
; ===== QUE HACE CADA UNO =====
; ----------------------------------------------------------------------
accion_jugador:		; De lo pulsado a la accion: 5 y 6 golpes, 11 y 12 guardias, 0 nada
	nop			;94dd
	ld a,(09636h)		;94de   ; golpe y direccion juntos
	bit 3,a		;94e1
	jr nz,golpea		;94e3   ; el golpe manda sobre la guardia
	bit 0,a		;94e5   ; derecha
	jr nz,guardia_derecha		;94e7
	bit 1,a		;94e9   ; izquierda
	jr nz,guardia_izquierda		;94eb
	xor a			;94ed   ; nada
	ret			;94ee
guardia_derecha:
	ld a,00bh		;94ef   ; para el golpe 3
	ret			;94f1
guardia_izquierda:
	ld a,00ch		;94f2   ; para el golpe 4
	ret			;94f4
golpea:
	bit 0,a		;94f5   ; con que brazo
	jr nz,golpea_derecha		;94f7
	ld a,005h		;94f9   ; golpe sin derecha: la tecla 0, o arriba e izquierda
	ret			;94fb
golpea_derecha:
	ld a,006h		;94fc   ; golpe con derecha: la tecla 1, o arriba y derecha
	ret			;94fe
accion_rival:		; Lo que hace el rival en este paso: 3 o 4 si pega, 0 si no. Avisa antes de pegar
	nop			;94ff
	ld a,(09632h)		;9500   ; esta preparando el 3?
	and a			;9503
	jr z,rival_otro_brazo		;9504   ; no
	dec a			;9506   ; un paso menos
	ld (09632h),a		;9507
	and a			;950a
	ld a,000h		;950b
	ret nz			;950d   ; todavia no llega
	ld a,003h		;950e   ; llega el golpe
	ret			;9510
rival_otro_brazo:
	nop			;9511
	ld a,(09633h)		;9512   ; esta preparando el 4?
	and a			;9515
	jr z,rival_decide		;9516   ; tampoco: a pensar
	dec a			;9518
	ld (09633h),a		;9519
	and a			;951c
	ld a,000h		;951d
	ret nz			;951f   ; todavia no llega
	ld a,004h		;9520   ; llega
	ret			;9522
rival_decide:
	call azar		;9523   ; un numero al azar
	ld hl,0962eh		;9526   ; contra el liston de ataque (ix+5)
	cp (hl)			;9529   ; 0x962E: el liston de ataque
	jr c,rival_espera		;952a   ; por debajo no ataca
	bit 0,a		;952c   ; el bit 0 elige el brazo
	jr nz,prepara_golpe_3		;952e   ; impar: el golpe 3
	jr $+26		;9530   ; salta a 0x954A
rival_espera:
	xor a			;9532
	ld (09635h),a		;9533   ; 0x9635 no lo lee nadie
	ret			;9536
prepara_golpe_3:
	nop			;9537
	ld a,(09638h)		;9538   ; 2, o 1 con el cuarto rival
	ld c,a			;953b
	ld a,r		;953c   ; un paso mas o no, al azar
	and 001h		;953e
	add a,c			;9540
	ld (09632h),a		;9541   ; los pasos que faltan
	ld a,00dh		;9544
	jp rival_prepara		;9546

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un ret detras de un jp: no se llega
;   0x9549..0x954a  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; 9549

; ======================================================================
; CODIGO 0x954a..0x9559  (15 bytes)
; ======================================================================


prepara_golpe_4:
	nop			;954a
	ld a,(09638h)		;954b   ; este siempre tarda lo mismo
	ld (09633h),a		;954e   ; sin el paso extra
	ld a,00eh		;9551
rival_prepara:
	nop			;9553
	ld (09635h),a		;9554   ; el dibujo del amago, que nadie lee
	xor a			;9557   ; en este paso todavia no pega
	ret			;9558

; ----------------------------------------------------------------------
; DATOS devuelve_1_o_2: Dos trocitos sin uso: ld a,1 / ret y ld a,2 / ret.
;   Ningun salto ni palabra del programa apunta aqui
;   0x9559..0x955f  (6 bytes)
DATA_devuelve_1_o_2:
	defb 03eh,001h,0c9h	; 9559
	defb 03eh,002h,0c9h	; 955c

; ======================================================================
; CODIGO 0x955f..0x962e  (207 bytes)
; ======================================================================


azar:		; Un byte al azar: uno de los 256 que hay de 0x9000 a 0x90FF, o sea del propio codigo
	nop			;955f
	ld hl,(0963bh)		;9560   ; H vale siempre 0x90
	ld a,r		;9563   ; el registro de refresco del Z80
	ld c,a			;9565
	ld a,l			;9566   ; donde se quedo
	add a,c			;9567   ; avanza ese salto dentro de la pagina
	ld l,a			;9568
	ld (0963bh),hl		;9569   ; desde ahi seguira la proxima vez
	ld a,(hl)			;956c   ; el byte que toque
	ret			;956d
resuelve:		; D = lo del rival, E = lo del jugador; A = el dibujo de lo que pasa
	ld a,d			;956e
	and a			;956f   ; el rival no pega
	ld a,e			;9570
	jr z,resuelve_ataque		;9571   ; no pega: a ver que hace el jugador
	and a			;9573
	ld a,d			;9574   ; pega y el jugador no hace nada: entra
	ret z			;9575   ; A = el golpe del rival, tal cual
	cp 003h		;9576   ; golpe 3
	jr z,resuelve_golpe_3		;9578   ; el 3
	cp 004h		;957a   ; golpe 4
	jr z,resuelve_golpe_4		;957c   ; el 4
	ld a,e			;957e   ; el jugador pega y el rival no
resuelve_ataque:
	cp 005h		;957f   ; el jugador pega con un brazo
	jr z,golpe_izquierdo		;9581   ; el 5
	cp 006h		;9583   ; o con el otro
	jr z,golpe_derecho		;9585   ; el 6
	ret			;9587   ; guardia sin ataque: se ve la guardia
resuelve_golpe_3:
	ld a,e			;9588
	cp 00bh		;9589   ; solo lo para la guardia de su lado
	jr z,parado_3		;958b   ; la guardia buena: dibujo 9
	ld a,003h		;958d   ; entra
	ret			;958f
parado_3:
	ld a,009h		;9590   ; no resta energia
	ret			;9592
resuelve_golpe_4:
	ld a,e			;9593
	cp 00ch		;9594   ; solo lo para la otra guardia
	jr z,parado_4		;9596   ; la guardia buena: dibujo 10
	ld a,004h		;9598   ; entra
	ret			;959a
parado_4:
	ld a,00ah		;959b   ; no resta energia
	ret			;959d
golpe_izquierdo:
	ld a,d			;959e
	cp 001h		;959f   ; D vale aqui siempre 0: los golpes del rival son 3 y 4
	jr z,rival_para_izquierdo		;95a1
	call azar		;95a3   ; un numero al azar
	ld hl,09637h		;95a6   ; contra el liston de defensa (ix+6)
	cp (hl)			;95a9   ; 0x9637: el liston de defensa
	jr c,rival_para_izquierdo		;95aa   ; por debajo lo para
	push hl			;95ac
	call azar		;95ad   ; y otro mas, solo con este brazo
	pop hl			;95b0   ; si no comparte ningun bit con el liston, tambien lo para
	and (hl)			;95b1
	jr z,rival_para_izquierdo		;95b2   ; no comparte bits: parado
	ld a,005h		;95b4   ; entra
	ret			;95b6
rival_para_izquierdo:
	ld a,007h		;95b7   ; el dibujo de la guardia del rival, por un lado
	ret			;95b9
golpe_derecho:
	ld a,d			;95ba
	cp 002h		;95bb   ; lo mismo que en 0x959F: nunca pasa
	jr z,rival_para_derecho		;95bd
	call azar		;95bf   ; un solo numero al azar: este brazo entra mas
	ld hl,09637h		;95c2   ; el liston de defensa
	cp (hl)			;95c5   ; por debajo lo para
	jr c,rival_para_derecho		;95c6
	ld a,006h		;95c8   ; entra
	ret			;95ca
rival_para_derecho:
	ld a,008h		;95cb   ; y por el otro
	ret			;95cd
lee_mando:		; Teclado o joystick, segun 0x963D. A: bit 0 derecha, 1 izquierda, 2 abajo, 3 arriba, 4 boton
	push hl			;95ce
	ld hl,(0963dh)		;95cf   ; la rutina que puso el combate
	ld bc,lee_mando_fin		;95d2   ; un call indirecto: la vuelta, a mano en la pila
	push bc			;95d5
	jp (hl)			;95d6   ; al teclado o al joystick
lee_mando_fin:
	pop hl			;95d7   ; devuelve el HL de quien llamo
	ret			;95d8
lee_joystick:		; El joystick, con la pausa delante
	call pausa		;95d9   ; STOP tambien vale con el joystick
	call 00273h		;95dc   ; BIOS lee_joysticks | los dos puertos
	ret			;95df
pausa:		; STOP para el juego hasta que se pulsa el espacio
	ld a,007h		;95e0   ; fila 7 del teclado
	call lee_fila		;95e2
	bit 4,a		;95e5   ; STOP
	ret nz			;95e7   ; no esta pulsada: sigue el juego
pausa_espera:
	ld a,008h		;95e8   ; fila 8
	call lee_fila		;95ea
	bit 0,a		;95ed   ; espacio
	ret z			;95ef   ; espacio: sigue el juego
	jr pausa_espera		;95f0   ; si no, a esperar
lee_teclas:		; 1 y 0 golpean, Q y O cubren. Solo cuenta la primera que encuentre
	call pausa		;95f2   ; primero, la pausa
	ld a,000h		;95f5   ; fila 0
	call lee_fila		;95f7
	bit 1,a		;95fa   ; la tecla 1
	ld a,009h		;95fc   ; arriba y derecha
	ret z			;95fe   ; pulsada: no se mira nada mas
	ld a,000h		;95ff
	call lee_fila		;9601   ; otra vez la fila 0
	bit 0,a		;9604   ; la tecla 0
	ld a,00ah		;9606   ; arriba e izquierda
	ret z			;9608
	ld a,004h		;9609   ; fila 4
	call lee_fila		;960b   ; fila 4: K L M N O P Q R
	bit 6,a		;960e   ; la Q
	ld a,002h		;9610   ; izquierda
	ret z			;9612
	ld a,004h		;9613
	call lee_fila		;9615   ; otra vez la fila 4
	bit 4,a		;9618   ; la O
	ld a,001h		;961a   ; derecha
	ret z			;961c
	xor a			;961d   ; nada
	ret			;961e
lee_fila:		; Lee la fila A del teclado: un 0 es una tecla pulsada
	push bc			;961f
	ld c,a			;9620
	di			;9621
	in a,(0aah)		;9622   ; respeta el motor, la luz de mayusculas y el clic
	and 0f0h		;9624   ; los cuatro bits de arriba, como estaban
	add a,c			;9626
	out (0aah),a		;9627   ; elige la fila
	ei			;9629
	in a,(0a9h)		;962a   ; las ocho teclas de la fila
	pop bc			;962c
	ret			;962d

; ----------------------------------------------------------------------
; DATOS liston_ataque: El rival ataca si el azar llega a este numero (ix+5)
;   0x962e..0x962f  (1 bytes)
DATA_liston_ataque:
	defb 005h	; 962e

; ----------------------------------------------------------------------
; DATOS caido: 0 nadie, 1 el jugador, 2 el rival
;   0x962f..0x9630  (1 bytes)
DATA_caido:
	defb 001h	; 962f

; ----------------------------------------------------------------------
; DATOS energia_jugador: De 1 a 110
;   0x9630..0x9631  (1 bytes)
DATA_energia_jugador:
	defb 003h	; 9630

; ----------------------------------------------------------------------
; DATOS energia_rival: De 1 a 110
;   0x9631..0x9632  (1 bytes)
DATA_energia_rival:
	defb 006h	; 9631

; ----------------------------------------------------------------------
; DATOS pasos_para_golpe_3: Los pasos que faltan para el golpe 3
;   0x9632..0x9633  (1 bytes)
DATA_pasos_para_golpe_3:
	defb 000h	; 9632

; ----------------------------------------------------------------------
; DATOS pasos_para_golpe_4: Los pasos que faltan para el golpe 4
;   0x9633..0x9634  (1 bytes)
DATA_pasos_para_golpe_4:
	defb 000h	; 9633

; ----------------------------------------------------------------------
; DATOS sin_lector: 0x9634 y 0x9635: se escriben y no las lee nadie
;   0x9634..0x9636  (2 bytes)
DATA_sin_lector:
	defb 000h,00dh	; 9634

; ----------------------------------------------------------------------
; DATOS pulsado: Lo que ha pulsado el jugador en este paso
;   0x9636..0x9637  (1 bytes)
DATA_pulsado:
	defb 009h	; 9636

; ----------------------------------------------------------------------
; DATOS liston_defensa: El rival para el golpe si el azar no llega a este
;   numero (ix+6)
;   0x9637..0x9638  (1 bytes)
DATA_liston_defensa:
	defb 005h	; 9637

; ----------------------------------------------------------------------
; DATOS pasos_de_amago: Los pasos que avisa antes de pegar (ix+7)
;   0x9638..0x9639  (1 bytes)
DATA_pasos_de_amago:
	defb 005h	; 9638

; ----------------------------------------------------------------------
; DATOS resultado: El dibujo del paso; no lo lee nadie
;   0x9639..0x963a  (1 bytes)
DATA_resultado:
	defb 003h	; 9639

; ----------------------------------------------------------------------
; DATOS golpe_sin_soltar: Bit 0: el golpe anterior sigue apretado
;   0x963a..0x963b  (1 bytes)
DATA_golpe_sin_soltar:
	defb 001h	; 963a

; ----------------------------------------------------------------------
; DATOS puntero_azar: Donde va leyendo el azar: 0x90xx
;   0x963b..0x963d  (2 bytes)
DATA_puntero_azar:
	defw 09000h	; 963b

; ----------------------------------------------------------------------
; DATOS rutina_del_mando: 0x95D9 joystick o 0x95F2 teclado
;   0x963d..0x963f  (2 bytes)
DATA_rutina_del_mando:
	defw 00000h	; 963d

; ----------------------------------------------------------------------
; DATOS texto_iniciales: Fila 17, columna 23, amarillo sobre negro: dos
;   espacios, las tres iniciales (0x9648) y tres espacios
;   0x963f..0x964f  (16 bytes)
DATA_texto_iniciales:
	defb 016h,011h,017h,010h,006h,011h,000h	; 963f
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 9646          
	defb 0ffh	; 964e

; ======================================================================
; CODIGO 0x964f..0x968c  (61 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS CREDITOS =====
; ----------------------------------------------------------------------
pinta_creditos:		; CREADO POR ARMID SOFT, con las firmas AMH y DMG: las filas 20 a 23
	ld hl,00300h		;964f   ; el dibujo, 32 x 4 casillas
	ex de,hl			;9652
	ld hl,01400h		;9653   ; fila 20, columna 0
	ld b,004h		;9656   ; cuatro filas
creditos_fila:
	push bc			;9658
	push hl			;9659
	call fila_de_32		;965a   ; ocho lineas de lado a lado
	pop hl			;965d
	ld bc,00100h		;965e   ; otra fila mas abajo
	add hl,bc			;9661
	pop bc			;9662
	djnz creditos_fila		;9663
	jr colorea_creditos		;9665   ; y los colores
fila_de_32:		; Ocho lineas de 32 bytes
	push hl			;9667
	ld b,008h		;9668   ; ocho lineas por casilla
fila_de_32_linea:
	push bc			;966a
	push hl			;966b
	call linea_de_32		;966c
	pop hl			;966f
	inc hl			;9670
	pop bc			;9671   ; una linea de pixeles mas abajo
	djnz fila_de_32_linea		;9672
	pop hl			;9674
	ret			;9675
linea_de_32:		; Una linea de lado a lado de la pantalla
	ex de,hl			;9676
	ld bc,00020h		;9677   ; las 32 casillas de ancho
	call vuelca_linea		;967a
	ex de,hl			;967d
	ret			;967e
colorea_creditos:
	ld de,03400h		;967f   ; los colores de la fila 20
	ld hl,0968ch		;9682   ; en formato Spectrum
	ld bc,00080h		;9685   ; 4 x 32 casillas
	call 00230h		;9688   ; BIOS vuelca_colores
	ret			;968b

; ----------------------------------------------------------------------
; DATOS colores_creditos: Los colores del rotulo ARMID SOFT, 32 x 4, en
;   formato Spectrum: tinta en los bits 0-2
;   0x968c..0x970c  (128 bytes)
DATA_colores_creditos:
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 968c  ................................
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,004h,004h,004h,004h,004h,004h,004h,004h	; 96ac  ................................
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,004h,004h,004h,004h,004h,004h,004h,004h	; 96cc  ................................
	defb 003h,003h,003h,003h,003h,003h,003h,003h,003h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,004h,004h,004h,004h,004h,004h,004h,000h	; 96ec  ................................

; ----------------------------------------------------------------------
; DATOS firma_armidsoftware: ARMIDSOFTWARE en ASCII, con un 0 delante. Ninguna
;   rutina la lee
;   0x970c..0x9719  (13 bytes)
DATA_firma_armidsoftware:
	defb 041h,052h,04dh,049h,044h,053h,04fh,046h,054h,057h,041h,052h,045h	; 970c  ARMIDSOFTWARE

; ======================================================================
; CODIGO 0x9719..0x9720  (7 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL FINAL Y LAS MELODIAS =====
; ----------------------------------------------------------------------
final_del_campeon:		; YA ERES EL CAMPEON MUNDIAL: la pantalla cambia de color cada vez mas deprisa y ruge el publico
	ld a,025h		;9719   ; 37 cambios de color
	ld (09720h),a		;971b   ; el contador
	jr $+3		;971e

; ----------------------------------------------------------------------
; DATOS cambios_que_quedan: Los cambios de color que faltan
;   0x9720..0x9721  (1 bytes)
DATA_cambios_que_quedan:
	defb 000h	; 9720

; ======================================================================
; CODIGO 0x9721..0x976a  (73 bytes)
; ======================================================================


final_empieza:
	nop			;9721
	ld ix,09720h		;9722   ; IX se queda aqui, y 0x9A98 vuelve a 0x996C sin reponerlo
	ld c,003h		;9726   ; el primer color
final_color:
	ld a,c			;9728
	inc a			;9729   ; el color siguiente
	push af			;972a
	ld b,015h		;972b   ; lo que se ve cada uno
	call 00225h		;972d   ; BIOS espera
	pop af			;9730
	and 007h		;9731   ; solo 8 colores
	ld c,a			;9733
	inc a			;9734
	inc a			;9735   ; del 2 al 9: el color de fondo del VDP, que se ve en toda la pantalla porque los colores son transparentes
	out (099h),a		;9736   ; el valor
	ld a,087h		;9738   ; bit 7 y registro 7
	out (099h),a		;973a
	ld e,(ix+000h)		;973c   ; cuanto menos falta, menos se espera
	dec (ix+000h)		;973f   ; un cambio menos
	jr z,final_texto		;9742   ; el ultimo
final_espera:
	add hl,hl			;9744   ; `add hl,hl` solo gasta tiempo
	ld b,010h		;9745
final_espera_corta:
	djnz final_espera_corta		;9747
	dec e			;9749
	jr nz,final_espera		;974a   ; E veces la espera corta
	call colorea_todo		;974c   ; toda la pantalla, transparente
	jr final_color		;974f   ; otra vuelta de color
final_texto:
	ld a,011h		;9751   ; el fondo, negro
	out (099h),a		;9753   ; el valor, tinta y fondo negros
	ld a,087h		;9755
	out (099h),a		;9757
	ld c,0f1h		;9759   ; blanco sobre negro, pero colorea_todo lo ignora
	call colorea_todo		;975b   ; todo transparente
	call 002dfh		;975e   ; BIOS rugido | el rugido
	ld hl,0976ah		;9761   ; YA ERES EL CAMPEON MUNDIAL
	call 00100h		;9764   ; BIOS escribe
	jp espera_y_calla		;9767

; ----------------------------------------------------------------------
; DATOS texto_campeon: YA ERES EL CAMPEON MUNDIAL, dos veces: las mayusculas
;   son la mitad de arriba de las letras y las minusculas, la de abajo
;   0x976a..0x97a9  (63 bytes)
DATA_texto_campeon:
	defb 010h,007h,016h,009h,003h	; 976a
	defb 059h,041h,020h,045h,052h,045h,053h,020h,045h,04ch,020h,043h,041h,04dh,050h,045h,04fh,04eh,020h,04dh,055h,04eh,044h,049h,041h,04ch	; 976f  YA ERES EL CAMPEON MUNDIAL
	defb 010h,004h,016h,00ah,003h	; 9789
	defb 079h,061h,020h,065h,072h,065h,073h,020h,065h,06ch,020h,063h,061h,06dh,070h,065h,06fh,06eh,020h,06dh,075h,06eh,064h,069h,061h,06ch	; 978e  ya eres el campeon mundial
	defb 0ffh	; 97a8

; ======================================================================
; CODIGO 0x97a9..0x97ca  (33 bytes)
; ======================================================================


colorea_todo:		; Rellena los 6 KB de colores. Quiere usar el valor de C, pero el ld bc de 0x97AE lo pisa antes: siempre 0, transparente
	push bc			;97a9
	push de			;97aa
	ld hl,02000h		;97ab
	ld bc,01800h		;97ae   ; y deja C a 0
	ld a,c			;97b1   ; C ya vale 0: el byte bajo de 0x1800
	call 001d9h		;97b2   ; BIOS rellena
	pop de			;97b5
	pop bc			;97b6
	ret			;97b7
espera_y_calla:		; Deja oir el rugido un rato y lo corta
	ld b,008h		;97b8   ; ocho esperas largas
espera_larga:
	push bc			;97ba
	ld b,0a0h		;97bb   ; 0xA0 x 256 vueltas cada una
	call 00225h		;97bd   ; BIOS espera
	pop bc			;97c0
	djnz espera_larga		;97c1
	ld hl,00080h		;97c3   ; silencio
	call 002cch		;97c6   ; BIOS psg | los trece registros a cero
	ret			;97c9

; ----------------------------------------------------------------------
; DATOS melodia_sin_uso: Codigo sin uso: ld l,0x40 / ld ix,0x97E7 / call
;   0x97F7 / ret. Ningun salto ni palabra del programa apunta aqui: la melodia
;   de 0x97E7 no suena
;   0x97ca..0x97d4  (10 bytes)
DATA_melodia_sin_uso:
	defb 02eh,040h,0ddh,021h,0e7h,097h,0cdh,0f7h,097h,0c9h	; 97ca  .@.!......

; ======================================================================
; CODIGO 0x97d4..0x97df  (11 bytes)
; ======================================================================


melodia_del_rotulo:		; La que suena tras el rotulo que crece, al ganar una fase o perder
	nop			;97d4
	ld l,000h		;97d5   ; 256 vueltas
	ld ix,097efh		;97d7   ; la tercera de las tres
	call toca_melodia		;97db
	ret			;97de

; ----------------------------------------------------------------------
; DATOS melodia_0: Cuatro parejas (semiondas, duracion). Ninguna rutina la
;   nombra
;   0x97df..0x97e7  (8 bytes)
DATA_melodia_0:
	defb 008h,010h	; 97df
	defb 005h,070h	; 97e1
	defb 004h,0d0h	; 97e3
	defb 002h,0e0h	; 97e5

; ----------------------------------------------------------------------
; DATOS melodia_1: Cuatro parejas. Solo la nombra el codigo sin uso de 0x97CA
;   0x97e7..0x97ef  (8 bytes)
DATA_melodia_1:
	defb 008h,010h	; 97e7
	defb 004h,0d0h	; 97e9
	defb 005h,070h	; 97eb
	defb 002h,0f0h	; 97ed

; ----------------------------------------------------------------------
; DATOS melodia_2: Cuatro parejas: la que suena
;   0x97ef..0x97f7  (8 bytes)
DATA_melodia_2:
	defb 008h,010h	; 97ef
	defb 004h,070h	; 97f1
	defb 005h,0c0h	; 97f3
	defb 002h,0e0h	; 97f5

; ======================================================================
; CODIGO 0x97f7..0x986d  (118 bytes)
; ======================================================================


toca_melodia:		; L vueltas a cuatro notas de IX: (cuantas semiondas, cuanto dura cada una)
	nop			;97f7
	ld c,(ix+000h)		;97f8   ; cuantas semiondas tiene la primera nota
	ld a,0fah		;97fb   ; bit 7 del puerto 0xAA: el clic del teclado
nota_1:
	out (0aah),a		;97fd
	xor 080h		;97ff   ; sube o baja la membrana
	ld b,(ix+001h)		;9801   ; el tono
nota_1_espera:
	djnz nota_1_espera		;9804
	dec c			;9806
	jr nz,nota_1		;9807   ; siguiente semionda
	ld c,(ix+002h)		;9809   ; la segunda nota
nota_2:
	out (0aah),a		;980c
	xor 080h		;980e
	ld b,(ix+003h)		;9810   ; su tono
nota_2_espera:
	djnz nota_2_espera		;9813
	dec c			;9815
	jr nz,nota_2		;9816   ; siguiente semionda
	ld c,(ix+004h)		;9818   ; la tercera
nota_3:
	out (0aah),a		;981b
	xor 080h		;981d
	ld b,(ix+005h)		;981f   ; su tono
nota_3_espera:
	djnz nota_3_espera		;9822
	dec c			;9824
	jr nz,nota_3		;9825   ; siguiente semionda
	ld c,(ix+006h)		;9827   ; la cuarta
nota_4:
	out (0aah),a		;982a
	xor 080h		;982c
	ld b,(ix+007h)		;982e   ; su tono
nota_4_espera:
	djnz nota_4_espera		;9831
	dec c			;9833
	jr nz,nota_4		;9834   ; siguiente semionda
	dec l			;9836   ; otra vuelta a las cuatro
	jr nz,toca_melodia		;9837
	ret			;9839

; ----------------------------------------------------------------------
; ===== EL ARRANQUE, EL MENU Y EL ORDEN DE LOS COMBATES =====
; ----------------------------------------------------------------------
arranque:		; Aqui salta el cargador (0xD8F1)
	jr titulo		;983a
titulo:		; Titulo y menu
	call borra_pantalla		;983c   ; dibujos a cero
	ld hl,00600h		;983f   ; las letras altas: 0x0600 + 8 x codigo
	ld (001b9h),hl		;9842   ; las usa todo menos las iniciales del combate
	ld a,00fh		;9845   ; el dibujo 15: el logotipo de Dinamic, PRESENTA y ROCKY
	ld (09172h),a		;9847
	call pinta_centro		;984a   ; arriba en el centro
	xor a			;984d
	ld (09895h),a		;984e   ; de entrada, teclado
	inc a			;9851
	ld (0986eh),a		;9852   ; la opcion encendida
pinta_menu:
	ld hl,0986dh		;9855   ; 1 TECLADO
	call 00100h		;9858   ; BIOS escribe
	ld hl,09894h		;985b   ; 2 JOYSTICK
	call 00100h		;985e   ; BIOS escribe
	ld hl,098bdh		;9861   ; 0 JUGAR y la firma de la adaptacion
	call 00100h		;9864   ; BIOS escribe
	call pinta_creditos		;9867   ; y debajo, los creditos
	jp menu		;986a   ; a esperar una tecla

; ----------------------------------------------------------------------
; DATOS texto_teclado: 1 TECLADO. El segundo byte (0x986E) es a la vez el
;   video inverso y la opcion elegida
;   0x986d..0x9894  (39 bytes)
DATA_texto_teclado:
	defb 012h,000h,010h,003h,011h,000h,016h,00bh,00ah	; 986d  .........
	defb 020h,031h,020h,020h,054h,045h,043h,04ch,041h,044h,04fh,020h	; 9876   1  TECLADO 
	defb 016h,00ch,00ah,010h,003h	; 9882
	defb 020h,026h,020h,020h,074h,065h,063h,06ch,061h,064h,06fh,020h	; 9887   &  teclado 
	defb 0ffh	; 9893

; ----------------------------------------------------------------------
; DATOS texto_joystick: 2 JOYSTICK; 0x9895, su video inverso
;   0x9894..0x98bd  (41 bytes)
DATA_texto_joystick:
	defb 012h,000h,010h,004h,011h,000h,016h,00dh,00ah	; 9894  .........
	defb 020h,032h,020h,020h,04ah,04fh,059h,053h,054h,049h,043h,04bh,020h	; 989d   2  JOYSTICK 
	defb 016h,00eh,00ah,010h,004h	; 98aa
	defb 020h,027h,020h,020h,06ah,06fh,079h,073h,074h,069h,063h,06bh,020h	; 98af   '  joystick 
	defb 0ffh	; 98bc

; ----------------------------------------------------------------------
; DATOS texto_jugar: 0 JUGAR y ADAPTACION MJB  GRAFICOS DINAMIC
;   0x98bd..0x992a  (109 bytes)
DATA_texto_jugar:
	defb 012h,000h,010h,007h,011h,000h,016h,00fh,00ah	; 98bd  .........
	defb 020h,030h,020h,020h,04ah,055h,047h,041h,052h,020h	; 98c6   0  JUGAR 
	defb 016h,010h,00ah,010h,006h	; 98d0
	defb 020h,02fh,020h,020h,06ah,075h,067h,061h,072h,020h	; 98d5   /  jugar 
	defb 016h,012h,000h,010h,007h	; 98df
	defb 041h,044h,041h,050h,054h,041h,043h,049h,04fh,04eh,020h,04dh,04ah,042h,020h,020h,047h,052h,041h,046h,049h,043h,04fh,053h,020h,044h,049h,04eh,041h,04dh,049h,043h	; 98e4  ADAPTACION MJB  GRAFICOS DINAMIC
	defb 016h,013h,000h,010h,004h	; 9904
	defb 061h,064h,061h,070h,074h,061h,063h,069h,06fh,06eh,020h,06dh,06ah,062h,020h,020h,067h,072h,061h,066h,069h,063h,06fh,073h,020h,064h,069h,06eh,061h,06dh,069h,063h	; 9909  adaptacion mjb  graficos dinamic
	defb 0ffh	; 9929

; ======================================================================
; CODIGO 0x992a..0x9aba  (400 bytes)
; ======================================================================


menu:		; Espera el 1, el 2 o el 0
	ld a,000h		;992a   ; fila 0 del teclado: los numeros
	call lee_fila		;992c   ; 0: pulsada
	bit 1,a		;992f   ; la tecla 1
	jr z,elige_teclado		;9931
	bit 2,a		;9933   ; la tecla 2
	jr z,elige_joystick		;9935
	bit 0,a		;9937   ; la tecla 0
	jr z,empieza_partida		;9939
	jr menu		;993b   ; ninguna: otra vez
elige_teclado:
	xor a			;993d   ; apaga JOYSTICK
	ld (09895h),a		;993e
	inc a			;9941   ; y enciende TECLADO
	ld (0986eh),a		;9942
	jp pinta_menu		;9945   ; y se repinta
elige_joystick:
	xor a			;9948   ; apaga TECLADO
	ld (0986eh),a		;9949
	inc a			;994c   ; y enciende JOYSTICK
	ld (09895h),a		;994d
	jp pinta_menu		;9950   ; y se repinta
empieza_partida:
	nop			;9953
	call pide_iniciales		;9954   ; las tres iniciales
	call borra_pantalla		;9957   ; fuera las iniciales
	ld ix,09ce4h		;995a   ; la ficha del combate
	ld a,(0986eh)		;995e   ; teclado (1) o joystick (0)
	ld (ix+000h),a		;9961
	ld (ix+005h),081h		;9964   ; el liston de ataque del primer rival
	ld (ix+004h),001h		;9968   ; el numero del retrato de Rocky, que nadie mira

; ----------------------------------------------------------------------
; Fallo: aqui se vuelve tras ser campeon con IX = 0x9720, que lo deja asi 0x9722, y no con IX = 0x9CE4. ficha_del_rival escribe
; entonces en 0x9723, 0x9726 y 0x9727: el rival no cambia (sigue FIGHTER BULL) y se estropea final_del_campeon. La segunda vez
; que se es campeon, el ld ix de 0x9722 ya no existe, y el contador del final es el mando (ix+0): el teclado pasa a joystick.
; ----------------------------------------------------------------------
nueva_vuelta:		; Los cuatro rivales desde el primero. Aqui se vuelve tras ser campeon, sin tocar el liston de ataque
	nop			;996c
	ld hl,fase_2		;996d   ; la fase 2 empezara por el segundo rival
	ld (09cf4h),hl		;9970   ; lo leera 0x9A7D
	ld hl,fase_ganada		;9973   ; lo que pasa al ganar al cuarto
	ld (09cf6h),hl		;9976   ; lo leera 0x9A5E
	jr rival_1		;9979
ficha_del_rival:		; A = rival, D = liston de defensa, E = pasos de amago
	ld (ix+003h),a		;997b   ; el retrato. Tras ser campeon, IX no es la ficha: ver 0x996C
	ld (ix+006h),d		;997e   ; a cuantos golpes se cubre
	ld (ix+007h),e		;9981   ; cuanto avisa
	xor a			;9984   ; estas dos energias las pone luego 0x9ADD
	ld (09cf8h),a		;9985
	ld (09cf9h),a		;9988
	ret			;998b
rival_1:
	xor a			;998c   ; CIMBEL-LIN
	ld d,040h		;998d   ; defensa 0x40
	ld e,002h		;998f   ; avisa con 2 pasos o 3
	call ficha_del_rival		;9991
	call pelea		;9994   ; a pelear
	ld a,c			;9997   ; C = 1: ha ganado el rival
	dec a			;9998
	jp z,has_perdido		;9999   ; HAS PERDIDO
	call borra_pantalla		;999c
	ld hl,09cfah		;999f   ; PREPARATE PARA LA SIGUIENTE
	call 00100h		;99a2   ; BIOS escribe
	ld b,0fah		;99a5   ; la espera para leerlo
	call 00225h		;99a7   ; BIOS espera
	call borra_pantalla		;99aa
	call campana		;99ad   ; la campana
	jr rival_2		;99b0   ; el segundo rival
fase_2:		; La entrada de la segunda fase: pone el destino de la tercera
	nop			;99b2
	ld hl,fase_3		;99b3   ; la tercera empezara por el tercer rival
	ld (09cf4h),hl		;99b6
	ld hl,fase_ganada		;99b9   ; lo que pasa al ganar al cuarto
	ld (09cf6h),hl		;99bc
rival_2:
	nop			;99bf
	ld ix,09ce4h		;99c0
	ld a,(ix+005h)		;99c4   ; el liston de ataque baja 0x20 en cada combate, sin tope: del 0x01 pasa a 0xE1
	sub 020h		;99c7   ; un rival mas agresivo
	ld (ix+005h),a		;99c9
	ld a,001h		;99cc   ; TED MATARE
	ld d,060h		;99ce   ; defensa 0x60
	ld e,002h		;99d0   ; avisa con 2 pasos o 3
	call ficha_del_rival		;99d2
	call pelea		;99d5   ; a pelear
	dec c			;99d8
	jp z,has_perdido		;99d9   ; ha ganado el rival
	call borra_pantalla		;99dc
	ld hl,09d3bh		;99df   ; HAS VUELTO A VENCER, PREPARATE
	call 00100h		;99e2   ; BIOS escribe
	ld b,0fah		;99e5   ; la espera para leerlo
	call 00225h		;99e7   ; BIOS espera
	call borra_pantalla		;99ea
	call campana		;99ed   ; la campana
	jr rival_3		;99f0
fase_3:		; La entrada de la tercera fase
	nop			;99f2
	ld hl,fase_4		;99f3   ; la cuarta empezara por el cuarto rival
	ld (09cf4h),hl		;99f6
	ld hl,fase_ganada		;99f9   ; lo que pasa al ganar al cuarto
	ld (09cf6h),hl		;99fc
rival_3:
	nop			;99ff
	ld ix,09ce4h		;9a00
	ld a,(ix+005h)		;9a04   ; el del combate anterior
	sub 020h		;9a07   ; otra vez 0x20 menos
	ld (ix+005h),a		;9a09
	ld a,002h		;9a0c   ; JANSEN SINO
	ld d,080h		;9a0e   ; defensa 0x80
	ld e,002h		;9a10   ; avisa con 2 pasos o 3
	call ficha_del_rival		;9a12
	call pelea		;9a15   ; a pelear
	dec c			;9a18
	jp z,has_perdido		;9a19   ; ha ganado el rival
	call borra_pantalla		;9a1c
	ld hl,09d86h		;9a1f   ; ENHORABUENA, LO CONSEGUISTE
	call 00100h		;9a22   ; BIOS escribe
	ld b,0fah		;9a25   ; la espera para leerlo
	call 00225h		;9a27   ; BIOS espera
	call borra_pantalla		;9a2a
	call campana		;9a2d   ; la campana
	jr rival_4		;9a30
fase_4:		; La entrada de la cuarta fase, un solo combate
	nop			;9a32
	ld hl,campeon		;9a33   ; al ganarlo, el final
	ld (09cf6h),hl		;9a36
	ld hl,a_la_fase_siguiente		;9a39   ; no se llega a usar: 0x996D lo vuelve a poner
	ld (09cf4h),hl		;9a3c
rival_4:
	nop			;9a3f
	ld ix,09ce4h		;9a40
	ld a,(ix+005h)		;9a44   ; el del combate anterior
	sub 020h		;9a47   ; y 0x20 menos
	ld (ix+005h),a		;9a49
	ld a,003h		;9a4c   ; FIGHTER BULL
	ld d,050h		;9a4e   ; defensa 0x50
	ld e,001h		;9a50   ; avisa con un paso o dos
	call ficha_del_rival		;9a52
	call pelea		;9a55   ; a pelear
	dec c			;9a58
	jr z,has_perdido		;9a59   ; ha ganado el rival
	call borra_pantalla		;9a5b
	ld hl,(09cf6h)		;9a5e   ; 0x9A62, o 0x9A81 en la ultima fase
	jp (hl)			;9a61
fase_ganada:
	call rotulo_que_crece		;9a62   ; el rotulo que crece
	call melodia_del_rotulo		;9a65   ; y su melodia
	call borra_pantalla		;9a68
	ld hl,09dcbh		;9a6b   ; SIGUIENTE FASE
	call 00100h		;9a6e   ; BIOS escribe
	ld b,0fah		;9a71   ; la espera para leerlo
	call 00225h		;9a73   ; BIOS espera
	call borra_pantalla		;9a76
	call campana		;9a79   ; la campana
a_la_fase_siguiente:
	nop			;9a7c
	ld hl,(09cf4h)		;9a7d   ; 0x99B2, 0x99F2 o 0x9A32
	jp (hl)			;9a80   ; al combate que toque
campeon:		; Se acabo la cuarta fase
	call final_del_campeon		;9a81   ; YA ERES EL CAMPEON MUNDIAL
	call borra_pantalla		;9a84
	call rotulo_que_crece		;9a87   ; el rotulo que crece
	ld b,0c8h		;9a8a   ; un rato con el rotulo puesto
	call 00225h		;9a8c   ; BIOS espera
	call borra_pantalla		;9a8f
	call campana		;9a92   ; la campana, y vuelta a empezar
	call borra_pantalla		;9a95
	jp nueva_vuelta		;9a98   ; tendria que ser CIMBEL-LIN, pero IX se ha quedado en 0x9720
has_perdido:
	call borra_pantalla		;9a9b
	ld hl,09abah		;9a9e   ; HAS PERDIDO
	call 00100h		;9aa1   ; BIOS escribe
	ld b,096h		;9aa4   ; la espera para leerlo
	call 00225h		;9aa6   ; BIOS espera
	call borra_pantalla		;9aa9
	call rotulo_que_crece		;9aac   ; el rotulo que crece
	call melodia_del_rotulo		;9aaf   ; y la melodia
	ld b,096h		;9ab2   ; otra espera
	call 00225h		;9ab4   ; BIOS espera
	jp titulo		;9ab7   ; al menu

; ----------------------------------------------------------------------
; DATOS texto_perdido: HAS PERDIDO
;   0x9aba..0x9add  (35 bytes)
DATA_texto_perdido:
	defb 016h,00ah,009h,010h,007h	; 9aba
	defb 020h,048h,041h,053h,020h,050h,045h,052h,044h,049h,044h,04fh	; 9abf   HAS PERDIDO
	defb 016h,00bh,009h,010h,004h	; 9acb
	defb 020h,068h,061h,073h,020h,070h,065h,072h,064h,069h,064h,06fh	; 9ad0   has perdido
	defb 0ffh	; 9adc

; ======================================================================
; CODIGO 0x9add..0x9bfb  (286 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== UN COMBATE, A TRES CAIDAS =====
; ----------------------------------------------------------------------
pelea:		; Un combate completo: a la tercera caida de cualquiera de los dos se acaba. C = 1 pierde el jugador, 2 el rival
	nop			;9add
	ld ix,09ce4h		;9ade
	ld hl,09cf8h		;9ae2   ; 104 de energia para cada uno
	ld (hl),068h		;9ae5   ; la del jugador, al levantarse
	inc hl			;9ae7
	ld (hl),068h		;9ae8   ; y la del rival
	ld (ix+001h),068h		;9aea   ; la energia con la que entran al asalto
	ld (ix+002h),068h		;9aee   ; y la del jugador
asalto:
	push ix		;9af2
	xor a			;9af4   ; los dos en guardia
	ld (09172h),a		;9af5
	call pinta_centro		;9af8   ; el dibujo 0
	ld hl,09f00h		;9afb   ; las letras pequenas, para las iniciales
	ld (001b9h),hl		;9afe   ; la fuente de la BIOS, copiada en 0xA000
	call combate		;9b01   ; a pelear
	ld hl,00600h		;9b04   ; y otra vez las grandes
	ld (001b9h),hl		;9b07
	pop ix		;9b0a
	ld a,c			;9b0c   ; quien ha caido
	dec a			;9b0d
	jr nz,ha_caido_el_rival		;9b0e   ; 2: el rival
	call cuenta_de_la_caida		;9b10   ; la cuenta
	ld a,(09cf8h)		;9b13   ; la energia con la que se levanto la ultima vez
	cp 039h		;9b16   ; 104, 80, 56: con 56 ya no se levanta
	ret c			;9b18   ; vuelve con C = 1
	sub 018h		;9b19   ; se levanta con 24 puntos menos
	ld (09cf8h),a		;9b1b   ; la guarda para la proxima caida
	ld (ix+002h),a		;9b1e   ; y entra con ella al asalto que viene
	ld a,(09631h)		;9b21   ; el rival sigue con la que tenia
	ld (ix+001h),a		;9b24
	ld b,003h		;9b27   ; las tres posturas de la caida, al reves
	ld hl,09172h		;9b29
	ld (hl),012h		;9b2c   ; el dibujo 18
se_levanta:
	push bc			;9b2e
	push hl			;9b2f
	call pinta_centro		;9b30
	pop hl			;9b33
	dec (hl)			;9b34   ; 18, 17, 16
	ld b,060h		;9b35   ; un rato cada una
	call 00225h		;9b37   ; BIOS espera
	pop bc			;9b3a
	djnz se_levanta		;9b3b
	jr asalto		;9b3d   ; otra vez a pelear
ha_caido_el_rival:
	call cuenta_de_la_caida		;9b3f   ; la cuenta
	ld a,(09cf9h)		;9b42   ; la energia con la que se levanto la ultima vez
	cp 039h		;9b45   ; las mismas dos caidas
	ret c			;9b47   ; vuelve con C = 2
	sub 018h		;9b48   ; y los mismos 24 puntos
	ld (09cf9h),a		;9b4a   ; la guarda para la proxima caida
	ld (ix+001h),a		;9b4d   ; y entra con ella al asalto que viene
	ld a,(09630h)		;9b50   ; el jugador sigue con la que tenia
	ld (ix+002h),a		;9b53
	ld a,014h		;9b56   ; el rival vuelve a levantarse: dibujos 20 y 19
	ld (09172h),a		;9b58
	call pinta_centro		;9b5b   ; todavia no se le ve
	ld b,050h		;9b5e
	call 00225h		;9b60   ; BIOS espera
	ld a,013h		;9b63
	ld (09172h),a		;9b65
	call pinta_centro		;9b68   ; ya asoma
	ld b,050h		;9b6b
	call 00225h		;9b6d   ; BIOS espera
	jr asalto		;9b70   ; otra vez a pelear
cuenta_de_la_caida:		; Dieciseis vueltas del publico agitandose, con el rugido puesto
	call 002dfh		;9b72   ; BIOS rugido | el rugido
	ld b,010h		;9b75   ; dieciseis veces
cuenta_vuelta:
	push bc			;9b77
	ld b,00ah		;9b78
	call 00225h		;9b7a   ; BIOS espera
	call 00225h		;9b7d   ; BIOS espera
	xor a			;9b80   ; publico izquierdo, dibujo 0
	ld (09172h),a		;9b81
	call pinta_publico_izq		;9b84   ; la esquina izquierda
	ld b,00ah		;9b87
	call 00225h		;9b89   ; BIOS espera
	call 00225h		;9b8c   ; BIOS espera
	ld a,002h		;9b8f   ; publico derecho, dibujo 2
	ld (09172h),a		;9b91
	call pinta_publico_der		;9b94   ; la derecha
	ld b,00ah		;9b97
	call 00225h		;9b99   ; BIOS espera
	call 00225h		;9b9c   ; BIOS espera
	ld a,001h		;9b9f   ; izquierdo, dibujo 1
	ld (09172h),a		;9ba1
	call pinta_publico_izq		;9ba4   ; la izquierda, cambiada
	ld b,00ah		;9ba7
	call 00225h		;9ba9   ; BIOS espera
	call 00225h		;9bac   ; BIOS espera
	ld a,003h		;9baf   ; derecho, dibujo 3
	ld (09172h),a		;9bb1
	call pinta_publico_der		;9bb4   ; la derecha, cambiada
	pop bc			;9bb7
	djnz cuenta_vuelta		;9bb8
	ld hl,00080h		;9bba   ; silencio
	call 002cch		;9bbd   ; BIOS psg
	ret			;9bc0
borra_pantalla:		; Dibujos a cero y colores blanco sobre negro
	nop			;9bc1
	ld hl,00000h		;9bc2   ; los 6 KB de dibujos
	ld bc,01800h		;9bc5
	xor a			;9bc8
	call 001d9h		;9bc9   ; BIOS rellena
	ld hl,02000h		;9bcc   ; los 6 KB de colores
	ld bc,01800h		;9bcf
	ld a,0f1h		;9bd2   ; blanco sobre negro
	call 001d9h		;9bd4   ; BIOS rellena
	ret			;9bd7
campana:		; La campana en el centro, vibrando 16 veces
	ld b,010h		;9bd8   ; dieciseis veces
campanada:
	push bc			;9bda
	ld a,001h		;9bdb   ; la campana quieta
	ld (09172h),a		;9bdd   ; el dibujo 1
	call pinta_centro		;9be0
	ld hl,09bfbh		;9be3   ; un tono
	call 002cch		;9be6   ; BIOS psg
	ld a,002h		;9be9   ; la campana vibrando
	ld (09172h),a		;9beb   ; el dibujo 2
	call pinta_centro		;9bee
	ld hl,09c0ah		;9bf1   ; y otro un poco mas grave
	call 002cch		;9bf4   ; BIOS psg
	pop bc			;9bf7
	djnz campanada		;9bf8
	ret			;9bfa

; ----------------------------------------------------------------------
; DATOS sonido_campana_1: Siete registros del PSG: canal A con periodo 0x113
;   (407 Hz) y envolvente que se apaga
;   0x9bfb..0x9c0a  (15 bytes)
DATA_sonido_campana_1:
	defb 007h	; 9bfb
	defb 000h,013h	; 9bfc
	defb 001h,001h	; 9bfe
	defb 007h,038h	; 9c00
	defb 008h,017h	; 9c02
	defb 00bh,005h	; 9c04
	defb 00ch,00ah	; 9c06
	defb 00dh,001h	; 9c08

; ----------------------------------------------------------------------
; DATOS sonido_campana_2: Lo mismo con periodo 0x114
;   0x9c0a..0x9c19  (15 bytes)
DATA_sonido_campana_2:
	defb 007h	; 9c0a
	defb 000h,014h	; 9c0b
	defb 001h,001h	; 9c0d
	defb 007h,038h	; 9c0f
	defb 008h,017h	; 9c11
	defb 00bh,005h	; 9c13
	defb 00ch,00ah	; 9c15
	defb 00dh,001h	; 9c17

; ======================================================================
; CODIGO 0x9c19..0x9c9f  (134 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS INICIALES =====
; ----------------------------------------------------------------------
pide_iniciales:		; INTRODUCE TUS INICIALES: tres letras; RETURN acaba
	nop			;9c19
	call borra_pantalla		;9c1a   ; fuera el menu
	ld hl,09c9fh		;9c1d   ; el rotulo
	call 00100h		;9c20   ; BIOS escribe
	ld hl,09cech		;9c23   ; empiezan en AAA
	ld a,041h		;9c26
	ld (hl),a			;9c28
	inc hl			;9c29
	ld (hl),a			;9c2a
	inc hl			;9c2b
	ld (hl),a			;9c2c   ; la tercera
	ld hl,09cf0h		;9c2d   ; y sus mitades de abajo, aaa
	ld a,061h		;9c30
	ld (hl),a			;9c32
	inc hl			;9c33
	ld (hl),a			;9c34
	inc hl			;9c35
	ld (hl),a			;9c36
	call pinta_iniciales		;9c37   ; AAA, dos filas
pide_letra:
	call lee_letra		;9c3a   ; una tecla: letra, espacio o RETURN
	push af			;9c3d
	ld b,010h		;9c3e   ; una pausa, para que una pulsacion no cuente muchas veces
	call 00225h		;9c40   ; BIOS espera
	pop af			;9c43
	cp 00dh		;9c44   ; RETURN: listo
	ret z			;9c46
	cp 020h		;9c47   ; el espacio vale
	jr z,mete_letra		;9c49
	cp 041h		;9c4b   ; y de la A a la Z
	jr c,pide_letra		;9c4d   ; ni cifras ni codigos raros
	cp 05bh		;9c4f
	jr nc,pide_letra		;9c51   ; mas alla de la Z tampoco
mete_letra:
	push af			;9c53
	ld l,a			;9c54   ; un pitido con el tono sacado de la letra
	and 003h		;9c55   ; dos bits de la letra, al byte alto
	ld h,a			;9c57
	add hl,hl			;9c58
	ld de,00010h		;9c59   ; lo que dura
	call 001eah		;9c5c   ; BIOS pitido
	ld a,(09cedh)		;9c5f   ; las otras dos se corren a la izquierda
	ld (09cech),a		;9c62   ; la segunda pasa a ser la primera
	ld a,(09ceeh)		;9c65
	ld (09cedh),a		;9c68   ; y la tercera, la segunda
	ld a,(09cf1h)		;9c6b   ; y tambien sus mitades de abajo
	ld (09cf0h),a		;9c6e
	ld a,(09cf2h)		;9c71
	ld (09cf1h),a		;9c74
	pop af			;9c77
	ld (09ceeh),a		;9c78   ; la nueva, a la derecha
	add a,020h		;9c7b   ; la minuscula es la mitad de abajo; con el espacio, el codigo 0x40
	ld (09cf2h),a		;9c7d
	call pinta_iniciales		;9c80   ; y se repintan
	jr pide_letra		;9c83
pinta_iniciales:		; Las dos mitades de las tres letras
	nop			;9c85
	ld hl,09cd8h		;9c86   ; fila 12, columna 14
	call 00100h		;9c89   ; BIOS escribe
	ld hl,09cech		;9c8c   ; las letras
	call 00100h		;9c8f   ; BIOS escribe
	ld hl,09cdeh		;9c92   ; fila 13, la mitad de abajo
	call 00100h		;9c95   ; BIOS escribe
	ld hl,09cf0h		;9c98   ; sus mitades de abajo
	call 00100h		;9c9b   ; BIOS escribe
	ret			;9c9e

; ----------------------------------------------------------------------
; DATOS texto_iniciales_pide: INTRODUCE TUS INICIALES
;   0x9c9f..0x9cd8  (57 bytes)
DATA_texto_iniciales_pide:
	defb 016h,009h,004h,010h,007h	; 9c9f
	defb 049h,04eh,054h,052h,04fh,044h,055h,043h,045h,020h,054h,055h,053h,020h,049h,04eh,049h,043h,049h,041h,04ch,045h,053h	; 9ca4  INTRODUCE TUS INICIALES
	defb 016h,00ah,004h,010h,003h	; 9cbb
	defb 069h,06eh,074h,072h,06fh,064h,075h,063h,065h,020h,074h,075h,073h,020h,069h,06eh,069h,063h,069h,061h,06ch,065h,073h	; 9cc0  introduce tus iniciales
	defb 0ffh	; 9cd7

; ----------------------------------------------------------------------
; DATOS texto_sitio_arriba: Fila 12, columna 14, blanco
;   0x9cd8..0x9cde  (6 bytes)
DATA_texto_sitio_arriba:
	defb 016h,00ch,00eh,010h,007h,0ffh	; 9cd8

; ----------------------------------------------------------------------
; DATOS texto_sitio_abajo: Fila 13, columna 14, verde
;   0x9cde..0x9ce4  (6 bytes)
DATA_texto_sitio_abajo:
	defb 016h,00dh,00eh,010h,004h,0ffh	; 9cde

; ----------------------------------------------------------------------
; DATOS ficha: La ficha del combate: mando, energia del rival, del jugador,
;   rival, un 1 sin uso, liston de ataque, de defensa y pasos de amago
;   0x9ce4..0x9cec  (8 bytes)
DATA_ficha:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9ce4  ........

; ----------------------------------------------------------------------
; DATOS iniciales: Las tres iniciales y el 0xFF de fin de texto
;   0x9cec..0x9cf0  (4 bytes)
DATA_iniciales:
	defb 041h,041h,041h,0ffh	; 9cec

; ----------------------------------------------------------------------
; DATOS iniciales_abajo: Sus mitades de abajo
;   0x9cf0..0x9cf4  (4 bytes)
DATA_iniciales_abajo:
	defb 061h,061h,061h,0ffh	; 9cf0

; ----------------------------------------------------------------------
; DATOS destinos: 0x9CF4: donde empieza la fase siguiente. 0x9CF6: que pasa al
;   ganar al cuarto rival
;   0x9cf4..0x9cf8  (4 bytes)
DATA_destinos:
	defw 07207h	; 9cf4
	defw 07000h	; 9cf6

; ----------------------------------------------------------------------
; DATOS energia_al_levantarse: La del jugador (0x9CF8) y la del rival (0x9CF9)
;   0x9cf8..0x9cfa  (2 bytes)
DATA_energia_al_levantarse:
	defb 000h,000h	; 9cf8

; ----------------------------------------------------------------------
; DATOS texto_preparate: PREPARATE PARA LA SIGUIENTE
;   0x9cfa..0x9d3b  (65 bytes)
DATA_texto_preparate:
	defb 016h,009h,003h,010h,007h	; 9cfa
	defb 050h,052h,045h,050h,041h,052h,041h,054h,045h,020h,050h,041h,052h,041h,020h,04ch,041h,020h,053h,049h,047h,055h,049h,045h,04eh,054h,045h	; 9cff  PREPARATE PARA LA SIGUIENTE
	defb 016h,00ah,003h,010h,006h	; 9d1a
	defb 070h,072h,065h,070h,061h,072h,061h,074h,065h,020h,070h,061h,072h,061h,020h,06ch,061h,020h,073h,069h,067h,075h,069h,065h,06eh,074h,065h	; 9d1f  preparate para la siguiente
	defb 0ffh	; 9d3a

; ----------------------------------------------------------------------
; DATOS texto_vuelto_a_vencer: HAS VUELTO A VENCER   PREPARATE!
;   0x9d3b..0x9d86  (75 bytes)
DATA_texto_vuelto_a_vencer:
	defb 016h,009h,000h,010h,007h	; 9d3b
	defb 048h,041h,053h,020h,056h,055h,045h,04ch,054h,04fh,020h,041h,020h,056h,045h,04eh,043h,045h,052h,020h,020h,020h,050h,052h,045h,050h,041h,052h,041h,054h,045h,021h	; 9d40  HAS VUELTO A VENCER   PREPARATE!
	defb 016h,00ah,000h,010h,005h	; 9d60
	defb 068h,061h,073h,020h,076h,075h,065h,06ch,074h,06fh,020h,061h,020h,076h,065h,06eh,063h,065h,072h,020h,020h,020h,070h,072h,065h,070h,061h,072h,061h,074h,065h,022h	; 9d65  has vuelto a vencer   preparate"
	defb 0ffh	; 9d85

; ----------------------------------------------------------------------
; DATOS texto_enhorabuena: ENHORABUENA!!! LO CONSEGUISTE
;   0x9d86..0x9dcb  (69 bytes)
DATA_texto_enhorabuena:
	defb 016h,00ah,002h,010h,006h	; 9d86
	defb 045h,04eh,048h,04fh,052h,041h,042h,055h,045h,04eh,041h,021h,021h,021h,020h,04ch,04fh,020h,043h,04fh,04eh,053h,045h,047h,055h,049h,053h,054h,045h	; 9d8b  ENHORABUENA!!! LO CONSEGUISTE
	defb 016h,00bh,002h,010h,004h	; 9da8
	defb 065h,06eh,068h,06fh,072h,061h,062h,075h,065h,06eh,061h,022h,022h,022h,020h,06ch,06fh,020h,063h,06fh,06eh,073h,065h,067h,075h,069h,073h,074h,065h	; 9dad  enhorabuena""" lo conseguiste
	defb 0ffh	; 9dca

; ----------------------------------------------------------------------
; DATOS texto_siguiente_fase: SIGUIENTE FASE
;   0x9dcb..0x9df2  (39 bytes)
DATA_texto_siguiente_fase:
	defb 016h,00ah,008h,010h,006h	; 9dcb
	defb 053h,049h,047h,055h,049h,045h,04eh,054h,045h,020h,046h,041h,053h,045h	; 9dd0  SIGUIENTE FASE
	defb 016h,00bh,008h,010h,003h	; 9dde
	defb 073h,069h,067h,075h,069h,065h,06eh,074h,065h,020h,066h,061h,073h,065h	; 9de3  siguiente fase
	defb 0ffh	; 9df1

; ======================================================================
; CODIGO 0x9df2..0x9ef2  (256 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ROTULO QUE CRECE =====
; ----------------------------------------------------------------------
rotulo_que_crece:		; ROCKY en tres tamanos, cada uno encima del anterior
	call espera_rotulo		;9df2   ; un respiro
	ld de,00968h		;9df5   ; fila 9, columna 13
	ld hl,00ad1h		;9df8   ; los colores del pequeno
	ld b,020h		;9dfb   ; 32 lineas
	ld c,006h		;9dfd   ; por 6 bytes
	push bc			;9dff
	push de			;9e00
	call colorea_rotulo		;9e01   ; primero los colores
	pop de			;9e04
	pop bc			;9e05
	ld hl,01111h		;9e06   ; y el dibujo
	call vuelca_rotulo		;9e09   ; y encima, el dibujo
	call espera_rotulo		;9e0c
	ld de,00858h		;9e0f   ; fila 8, columna 11
	ld hl,00a81h		;9e12   ; el mediano: 48 lineas por 11 bytes
	ld b,030h		;9e15
	ld c,00bh		;9e17
	push de			;9e19
	push bc			;9e1a
	call colorea_rotulo		;9e1b
	pop bc			;9e1e
	pop de			;9e1f
	ld hl,00f01h		;9e20   ; su dibujo
	call vuelca_rotulo		;9e23
	call espera_rotulo		;9e26
	ld de,00740h		;9e29   ; fila 7, columna 8
	ld hl,00a01h		;9e2c   ; el grande: 64 lineas por 16 bytes
	ld b,040h		;9e2f   ; 64 lineas
	ld c,010h		;9e31   ; 16 bytes de ancho
	push de			;9e33
	push bc			;9e34
	call colorea_rotulo		;9e35
	pop bc			;9e38
	pop de			;9e39
	ld hl,00b01h		;9e3a   ; su dibujo
	call vuelca_rotulo		;9e3d
	ret			;9e40
espera_rotulo:		; Tres esperas entre tamano y tamano
	xor a			;9e41
	ld b,003h		;9e42
espera_rotulo_una:
	push bc			;9e44
	ld b,010h		;9e45   ; 0x10 x 256 vueltas
	call 00225h		;9e47   ; BIOS espera
	pop bc			;9e4a
	djnz espera_rotulo_una		;9e4b
	ret			;9e4d
vuelca_rotulo:		; B lineas de C bytes, de HL a la VRAM DE
	push bc			;9e4e
	ld b,000h		;9e4f
	call vuelca_linea		;9e51   ; una linea
	pop bc			;9e54
	push bc			;9e55
	ex de,hl			;9e56
	ld b,000h		;9e57
	sla c		;9e59   ; C x 8: lo que ha avanzado por la VRAM
	sla c		;9e5b
	sla c		;9e5d
	and a			;9e5f
	sbc hl,bc		;9e60   ; vuelve al principio de la linea
	ex de,hl			;9e62
	call baja_linea		;9e63   ; y baja una
	pop bc			;9e66
	djnz vuelca_rotulo		;9e67   ; siguiente linea
	ret			;9e69
baja_linea:		; DE pasa a la linea de pixeles de debajo
	ld a,e			;9e6a
	and 007h		;9e6b
	cp 007h		;9e6d   ; la ultima de la casilla?
	jr nz,baja_linea_dentro		;9e6f   ; no
	push hl			;9e71
	ld hl,000f9h		;9e72   ; a la primera de la fila siguiente
	add hl,de			;9e75   ; +249
	ex de,hl			;9e76
	pop hl			;9e77
	ret			;9e78
baja_linea_dentro:
	inc de			;9e79
	ret			;9e7a
colorea_rotulo:		; Los colores de un rotulo: B/8 filas de C casillas
	ex de,hl			;9e7b
	ld a,h			;9e7c
	set 5,a		;9e7d   ; de los dibujos a los colores: 0x2000 mas arriba
	ld h,a			;9e7f
	ex de,hl			;9e80
	sra b		;9e81   ; de lineas a casillas
	sra b		;9e83
	sra b		;9e85
colorea_rotulo_fila:
	push bc			;9e87
	ld b,000h		;9e88
	call 00230h		;9e8a   ; BIOS vuelca_colores | colores en formato Spectrum
	pop bc			;9e8d
	push bc			;9e8e
	ld a,e			;9e8f
	sla c		;9e90   ; vuelve a la primera columna
	sla c		;9e92
	sla c		;9e94
	sub c			;9e96   ; E menos el ancho
	ld e,a			;9e97
	pop bc			;9e98
	push bc			;9e99
	ld bc,00100h		;9e9a   ; la fila de abajo
	ex de,hl			;9e9d
	add hl,bc			;9e9e
	ex de,hl			;9e9f
	pop bc			;9ea0
	djnz colorea_rotulo_fila		;9ea1
	ret			;9ea3

; ----------------------------------------------------------------------
; ===== EL TECLADO =====
; ----------------------------------------------------------------------
lee_letra:		; Espera una tecla y devuelve su letra, 0x20 con el espacio, 0x0D con RETURN y 0 con otra
	xor a			;9ea4   ; desde la fila 0
lee_letra_fila:
	push af			;9ea5
	call lee_fila		;9ea6   ; 0xFF si no hay ninguna pulsada
	cp 0ffh		;9ea9   ; 0xFF: ninguna pulsada
	jr nz,lee_letra_hay		;9eab
	pop af			;9ead
	inc a			;9eae
	cp 009h		;9eaf   ; las filas 0 a 8, y vuelta a empezar
	jr nz,lee_letra_fila		;9eb1
	jr lee_letra		;9eb3
lee_letra_hay:
	cpl			;9eb5   ; un 1, tecla pulsada
	ld c,000h		;9eb6
	scf			;9eb8
	ccf			;9eb9
lee_letra_bit:
	srl a		;9eba   ; busca la de menor bit
	jr c,lee_letra_codigo		;9ebc   ; era este
	inc c			;9ebe
	jr lee_letra_bit		;9ebf
lee_letra_codigo:
	pop af			;9ec1
	sla a		;9ec2   ; fila x 8 + bit
	sla a		;9ec4
	sla a		;9ec6
	add a,c			;9ec8
	cp 040h		;9ec9   ; fila 8, bit 0: espacio
	jr z,es_espacio		;9ecb
	cp 03fh		;9ecd   ; fila 7, bit 7: RETURN
	jr z,es_return		;9ecf
	cp 016h		;9ed1   ; las letras van seguidas: de la fila 2, bit 6, a la fila 5, bit 7
	jr c,no_es_letra		;9ed3   ; cifras y signos: no
	cp 030h		;9ed5
	jr nc,no_es_letra		;9ed7   ; mas alla de la Z: tampoco
	push ix		;9ed9
	sub 016h		;9edb
	ld ix,09ef2h		;9edd   ; la tabla de letras
	ld (09ee6h),a		;9ee1   ; cambia el desplazamiento del ld de 0x9EE4
	ld a,(ix+000h)		;9ee4   ; la letra
	pop ix		;9ee7
	ret			;9ee9
no_es_letra:
	xor a			;9eea
	ret			;9eeb
es_espacio:
	ld a,020h		;9eec
	ret			;9eee
es_return:
	ld a,00dh		;9eef
	ret			;9ef1

; ----------------------------------------------------------------------
; DATOS letras_del_teclado: De la A a la Z, en el orden de la matriz del MSX
;   0x9ef2..0x9f0c  (26 bytes)
DATA_letras_del_teclado:
	defb 041h,042h,043h,044h,045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h,052h,053h,054h,055h,056h,057h,058h,059h,05ah	; 9ef2  ABCDEFGHIJKLMNOPQRSTUVWXYZ

; ----------------------------------------------------------------------
; DATOS resto_de_dibujo: Restos: los mismos 244 bytes que hay en 0x620C, un
;   trozo del dibujo 11 del centro. Las letras pequenas empiezan en 0xA000
;   0x9f0c..0xa000  (244 bytes)
DATA_resto_de_dibujo:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ceh,0b1h,0c1h,05ch,0ffh,0ffh,0ffh	; 9f0c  ........\...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0b5h,010h,002h,0abh,07fh,0ffh,0ffh	; 9f18  ............
	defb 0ffh,0ffh,0ffh,0ffh,0feh,068h,008h,005h,015h,09fh,0ffh,0ffh	; 9f24  .....h......
	defb 0ffh,0ffh,0ffh,0ffh,081h,0c0h,00ch,04bh,08ah,0e0h,07fh,0ffh	; 9f30  .......K....
	defb 0ffh,0ffh,0ffh,0feh,07fh,080h,00eh,003h,045h,07fh,09fh,0ffh	; 9f3c  ........E...
	defb 0ffh,0ffh,0ffh,0f9h,0d6h,000h,003h,0feh,000h,0bah,0e7h,0ffh	; 9f48  ............
	defb 0ffh,008h,008h,006h,082h,000h,000h,000h,000h,075h,058h,008h	; 9f54  .........uX.
	defb 008h,070h,070h,05dh,000h,000h,000h,0fch,000h,02ah,0aeh,070h	; 9f60  .pp].....*.p
	defb 070h,0ffh,0ffh,0b8h,000h,00fh,0f3h,0ffh,0fch,015h,057h,07fh	; 9f6c  p.........W.
	defb 0ffh,0ffh,0ffh,0b0h,000h,0f0h,003h,0ffh,083h,0c2h,0abh,07fh	; 9f78  ............
	defb 0ffh,0ffh,0ffh,068h,000h,000h,007h,0ffh,080h,001h,055h,0bfh	; 9f84  ...h......U.
	defb 0ffh,0ffh,0ffh,050h,000h,000h,00fh,0ffh,070h,000h,02ah,0bfh	; 9f90  ...P....p.*.
	defb 0ffh,0ffh,0ffh,060h,008h,000h,00fh,0ffh,078h,004h,015h,0bfh	; 9f9c  ...`....x...
	defb 0ffh,0ffh,0ffh,050h,010h,000h,00fh,0ffh,078h,002h,00ah,0bfh	; 9fa8  ...P....x...
	defb 0ffh,0ffh,0ffh,060h,008h,000h,06fh,0ffh,07ch,004h,015h,0bfh	; 9fb4  ...`..o.|...
	defb 0ffh,0ffh,0ffh,054h,010h,003h,0f7h,0ffh,07ch,002h,00ah,0bfh	; 9fc0  ...T....|...
	defb 0ffh,0ffh,0ffh,0aah,0a0h,003h,0f0h,007h,0fch,001h,045h,07fh	; 9fcc  ..........E.
	defb 0ffh,0ffh,0ffh,0b0h,040h,077h,0cfh,0fbh,0fch,040h,0abh,07fh	; 9fd8  ....@w...@..
	defb 0ffh,0ffh,0ffh,060h,000h,0e7h,0bfh,0fch,0fch,020h,005h,0bfh	; 9fe4  ...`..... ..
	defb 0ffh,0ffh,0ffh,050h,001h,0efh,07fh,0ffh,07ch,040h,002h,0bfh	; 9ff0  ...P....|@..
	defb 0ffh,0ffh,0ffh,060h	; 9ffc

; ----------------------------------------------------------------------
; DATOS letras_pequenas: Las letras del MSX, del espacio a la Z: los mismos
;   474 bytes que en la BIOS. Las usan las iniciales sobre el retrato
;   0xa000..0xa1da  (474 bytes)
DATA_letras_pequenas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a000  ........
	defb 020h,020h,020h,020h,000h,000h,020h,000h	; a008      .. .
	defb 050h,050h,050h,000h,000h,000h,000h,000h	; a010  PPP.....
	defb 050h,050h,0f8h,050h,0f8h,050h,050h,000h	; a018  PP.P.PP.
	defb 020h,078h,0a0h,070h,028h,0f0h,020h,000h	; a020   x.p(. .
	defb 0c0h,0c8h,010h,020h,040h,098h,018h,000h	; a028  ... @...
	defb 040h,0a0h,040h,0a8h,090h,098h,060h,000h	; a030  @.@...`.
	defb 010h,020h,040h,000h,000h,000h,000h,000h	; a038  . @.....
	defb 010h,020h,040h,040h,040h,020h,010h,000h	; a040  . @@@ ..
	defb 040h,020h,010h,010h,010h,020h,040h,000h	; a048  @ ... @.
	defb 020h,0a8h,070h,020h,070h,0a8h,020h,000h	; a050   .p p. .
	defb 000h,020h,020h,0f8h,020h,020h,000h,000h	; a058  .  .  ..
	defb 000h,000h,000h,000h,000h,020h,020h,040h	; a060  .....  @
	defb 000h,000h,000h,078h,000h,000h,000h,000h	; a068  ...x....
	defb 000h,000h,000h,000h,000h,060h,060h,000h	; a070  .....``.
	defb 000h,000h,008h,010h,020h,040h,080h,000h	; a078  .... @..
	defb 070h,088h,098h,0a8h,0c8h,088h,070h,000h	; a080  p.....p.
	defb 020h,060h,0a0h,020h,020h,020h,0f8h,000h	; a088   `.   ..
	defb 070h,088h,008h,010h,060h,080h,0f8h,000h	; a090  p...`...
	defb 070h,088h,008h,030h,008h,088h,070h,000h	; a098  p..0..p.
	defb 010h,030h,050h,090h,0f8h,010h,010h,000h	; a0a0  .0P.....
	defb 0f8h,080h,0e0h,010h,008h,010h,0e0h,000h	; a0a8  ........
	defb 030h,040h,080h,0f0h,088h,088h,070h,000h	; a0b0  0@....p.
	defb 0f8h,088h,010h,020h,020h,020h,020h,000h	; a0b8  ...    .
	defb 070h,088h,088h,070h,088h,088h,070h,000h	; a0c0  p..p..p.
	defb 070h,088h,088h,078h,008h,010h,060h,000h	; a0c8  p..x..`.
	defb 000h,000h,020h,000h,000h,020h,000h,000h	; a0d0  .. .. ..
	defb 000h,000h,020h,000h,000h,020h,020h,040h	; a0d8  .. ..  @
	defb 018h,030h,060h,0c0h,060h,030h,018h,000h	; a0e0  .0`.`0..
	defb 000h,000h,0f8h,000h,0f8h,000h,000h,000h	; a0e8  ........
	defb 0c0h,060h,030h,018h,030h,060h,0c0h,000h	; a0f0  .`0.0`..
	defb 070h,088h,008h,010h,020h,000h,020h,000h	; a0f8  p... . .
	defb 070h,088h,008h,068h,0a8h,0a8h,070h,000h	; a100  p..h..p.
	defb 020h,050h,088h,088h,0f8h,088h,088h,000h	; a108   P......
	defb 0f0h,048h,048h,070h,048h,048h,0f0h,000h	; a110  .HHpHH..
	defb 030h,048h,080h,080h,080h,048h,030h,000h	; a118  0H...H0.
	defb 0e0h,050h,048h,048h,048h,050h,0e0h,000h	; a120  .PHHHP..
	defb 0f8h,080h,080h,0f0h,080h,080h,0f8h,000h	; a128  ........
	defb 0f8h,080h,080h,0f0h,080h,080h,080h,000h	; a130  ........
	defb 070h,088h,080h,0b8h,088h,088h,070h,000h	; a138  p.....p.
	defb 088h,088h,088h,0f8h,088h,088h,088h,000h	; a140  ........
	defb 070h,020h,020h,020h,020h,020h,070h,000h	; a148  p     p.
	defb 038h,010h,010h,010h,090h,090h,060h,000h	; a150  8.....`.
	defb 088h,090h,0a0h,0c0h,0a0h,090h,088h,000h	; a158  ........
	defb 080h,080h,080h,080h,080h,080h,0f8h,000h	; a160  ........
	defb 088h,0d8h,0a8h,0a8h,088h,088h,088h,000h	; a168  ........
	defb 088h,0c8h,0c8h,0a8h,098h,098h,088h,000h	; a170  ........
	defb 070h,088h,088h,088h,088h,088h,070h,000h	; a178  p.....p.
	defb 0f0h,088h,088h,0f0h,080h,080h,080h,000h	; a180  ........
	defb 070h,088h,088h,088h,0a8h,090h,068h,000h	; a188  p.....h.
	defb 0f0h,088h,088h,0f0h,0a0h,090h,088h,000h	; a190  ........
	defb 070h,088h,080h,070h,008h,088h,070h,000h	; a198  p..p..p.
	defb 0f8h,020h,020h,020h,020h,020h,020h,000h	; a1a0  .      .
	defb 088h,088h,088h,088h,088h,088h,070h,000h	; a1a8  ......p.
	defb 088h,088h,088h,088h,050h,050h,020h,000h	; a1b0  ....PP .
	defb 088h,088h,088h,0a8h,0a8h,0d8h,088h,000h	; a1b8  ........
	defb 088h,088h,050h,020h,050h,088h,088h,000h	; a1c0  ..P P...
	defb 088h,088h,088h,070h,020h,020h,020h,000h	; a1c8  ...p   .
	defb 0f8h,008h,010h,020h,040h,080h,0f8h,000h	; a1d0  ... @...
	defb 070h,040h	; a1d8

; ======================================================================
; CODIGO 0xa1da..0xa1e6  (12 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA COPIA DE LAS RUTINAS =====
; ----------------------------------------------------------------------
baja_rutinas:		; Copia el final de ASSEM a 0x0100, donde estan preparadas para ejecutarse
	ld hl,0a1e6h		;a1da   ; el final de ASSEM: el modulo `rutinas`
	ld de,00100h		;a1dd   ; la pagina 0, ya RAM desde CONF
	ld bc,001feh		;a1e0   ; 510 bytes: 0x0100 a 0x02FD
	ldir		;a1e3
	ret			;a1e5
