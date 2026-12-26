; ==========================================================================
; ROCKY (Dinamic, 1985, MSX) - las rutinas de 0x0100 (final de ASSEM)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00100


; ======================================================================
; CODIGO 0x0100..0x01b9  (185 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS TEXTOS =====
;
; Vienen al final de ASSEM (0xA1E6) y 0xA1DA las copia aqui, a la RAM de la pagina 0.
; Los codigos de control de los textos son los del Spectrum: 0x16 AT (fila y columna), 0x10 INK, 0x11 PAPER y 0x12, que en
; el Spectrum es FLASH y aqui es el video inverso.
; ----------------------------------------------------------------------
escribe:		; Escribe el texto de HL hasta el 0xFF
	ld a,(hl)			;0100
	cp 0ffh		;0101   ; fin del texto
	jr z,escribe_fin		;0103   ; vuelve
	cp 020h		;0105   ; por debajo de 0x20, un codigo de control
	call c,codigo_de_control		;0107   ; los que se tratan vuelven con acarreo y HL en su ultimo byte
	jr c,escribe_siguiente		;010a
	call escribe_letra		;010c   ; una letra
escribe_siguiente:
	inc hl			;010f
	jr escribe		;0110   ; siguiente byte
escribe_fin:
	xor a			;0112   ; quita el video inverso
	ld (inverso),a		;0113   ; el nop de 0x0147
	ret			;0116
codigo_de_control:
	inc hl			;0117   ; HL, en el argumento
	cp 016h		;0118   ; AT
	jr z,control_at		;011a
	cp 010h		;011c   ; INK
	jr z,control_ink		;011e
	cp 011h		;0120   ; PAPER
	jr z,control_paper		;0122
	cp 012h		;0124   ; video inverso
	jp z,control_inverso		;0126
	dec hl			;0129   ; otro cualquiera se salta
	scf			;012a
	ret			;012b
escribe_letra:		; Una letra de 8 x 8 en la casilla siguiente
	ld a,(hl)			;012c
	cp 020h		;012d
	ret c			;012f   ; si no es una letra, nada: es como se salta el argumento de 0x12
	push hl			;0130
	ld h,000h		;0131   ; HL = codigo
	ld l,a			;0133   ; L = codigo
	add hl,hl			;0134   ; codigo x 8
	add hl,hl			;0135
	add hl,hl			;0136
	ld de,(001b9h)		;0137   ; la fuente: 0x0600 las altas, 0x9F00 las pequenas
	add hl,de			;013b   ; la direccion de la letra
	ex de,hl			;013c
	ld hl,(001bbh)		;013d   ; la casilla donde toca
	push hl			;0140   ; hace falta para el color
	call apunta_vram		;0141   ; apunta la VRAM a la casilla
	ld b,008h		;0144   ; ocho lineas
letra_linea:
	ld a,(de)			;0146   ; una linea de la letra
inverso:
	nop			;0147   ; 0x01AF lo cambia por un cpl para el video inverso
	out (098h),a		;0148   ; al VDP, que avanza solo
	inc de			;014a
	djnz letra_linea		;014b
	ld hl,(001bbh)		;014d
	set 5,h		;0150   ; de los dibujos a los colores
	ld a,(001bdh)		;0152   ; tinta y papel de INK y PAPER
	call colorea_casilla		;0155   ; y su color
	pop hl			;0158   ; HL, la casilla de esta letra
	ld de,00008h		;0159   ; una casilla a la derecha
	add hl,de			;015c
	ld (001bbh),hl		;015d   ; para la letra siguiente
	pop hl			;0160
	ret			;0161
control_at:
	ld d,(hl)			;0162   ; fila: el byte alto
	inc hl			;0163   ; al segundo argumento
	ld e,(hl)			;0164   ; la columna
	sla e		;0165   ; columna x 8: el bajo
	sla e		;0167
	sla e		;0169
	ld (001bbh),de		;016b   ; donde ira la letra siguiente
	scf			;016f   ; tratado
	ret			;0170
control_ink:
	push ix		;0171
	ld ix,002c4h		;0173   ; la tabla de colores
	ld a,(hl)			;0177   ; el color, de 0 a 7
	ld (0017dh),a		;0178   ; cambia el desplazamiento de 0x017B
	ld a,(ix+000h)		;017b   ; su equivalente en el MSX
	sla a		;017e   ; la tinta va en los 4 bits altos
	sla a		;0180
	sla a		;0182
	sla a		;0184
	ld b,a			;0186
	ld a,(001bdh)		;0187   ; el color que haya
	and 00fh		;018a   ; el papel no se toca
	or b			;018c   ; papel de antes y tinta nueva
	ld (001bdh),a		;018d
	pop ix		;0190
	scf			;0192
	ret			;0193
control_paper:
	push ix		;0194
	ld ix,002c4h		;0196   ; la tabla de colores
	ld a,(hl)			;019a   ; el color, de 0 a 7
	ld (001a0h),a		;019b   ; cambia el desplazamiento de 0x019E
	ld a,(ix+000h)		;019e   ; su equivalente en el MSX
	ld b,a			;01a1
	ld a,(001bdh)		;01a2   ; el color que haya
	and 0f0h		;01a5   ; la tinta no se toca
	or b			;01a7   ; tinta de antes y papel nuevo
	ld (001bdh),a		;01a8
	pop ix		;01ab
	scf			;01ad
	ret			;01ae   ; HL se queda en el argumento
control_inverso:
	ld a,(hl)			;01af
	and a			;01b0   ; 0x12 y 0: normal
	jr z,control_inverso_fin		;01b1
	ld a,02fh		;01b3   ; el codigo de cpl
	ld (inverso),a		;01b5   ; donde el nop de 0x0147
control_inverso_fin:
	ret			;01b8

; ----------------------------------------------------------------------
; DATOS fuente_actual: La fuente menos 0x100: 0x0600 o 0x9F00
;   0x01b9..0x01bb  (2 bytes)
DATA_fuente_actual:
	defw 00000h	; 01b9

; ----------------------------------------------------------------------
; DATOS casilla: Donde ira la letra siguiente, en la VRAM
;   0x01bb..0x01bd  (2 bytes)
DATA_casilla:
	defw 00000h	; 01bb

; ----------------------------------------------------------------------
; DATOS color_actual: Tinta y papel en formato MSX
;   0x01bd..0x01be  (1 bytes)
DATA_color_actual:
	defb 000h	; 01bd

; ======================================================================
; CODIGO 0x01be..0x02b4  (246 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA VRAM =====
; ----------------------------------------------------------------------
apunta_vram:		; Prepara el VDP para escribir desde HL
	di			;01be   ; sin interrupciones entre los dos bytes de la direccion
	push af			;01bf   ; A es dato de quien llama
	ld a,l			;01c0
	out (099h),a		;01c1   ; el byte bajo
	ld a,h			;01c3
	and 03fh		;01c4   ; solo hay 16 KB
	or 040h		;01c6   ; el bit de escritura
	out (099h),a		;01c8   ; el alto
	pop af			;01ca
	ei			;01cb   ; ya pueden entrar interrupciones
	ret			;01cc
colorea_casilla:		; Las ocho lineas de la casilla HL con el color A
	call apunta_vram		;01cd   ; apunta la VRAM a la casilla
	push bc			;01d0
	ld b,008h		;01d1   ; ocho lineas
colorea_casilla_linea:
	out (098h),a		;01d3   ; la misma linea de color
	djnz colorea_casilla_linea		;01d5
	pop bc			;01d7
	ret			;01d8
rellena:		; BC bytes de la VRAM desde HL con A
	nop			;01d9
	ld (rellena_byte+1),a		;01da   ; se guarda dentro de su propio ld a
	call apunta_vram		;01dd   ; apunta la VRAM
rellena_byte:
	ld a,000h		;01e0   ; el valor que ha metido 0x01DA
	out (098h),a		;01e2
	dec bc			;01e4
	ld a,b			;01e5
	or c			;01e6
	jr nz,rellena_byte		;01e7   ; quedan bytes
	ret			;01e9

; ----------------------------------------------------------------------
; ===== EL PITIDO DEL SPECTRUM =====
; ----------------------------------------------------------------------
pitido:		; Pitido de un bit: HL el tono y DE las ondas. Calcada del BEEPER de la ROM del Spectrum (0x03B5)
	di			;01ea   ; sin interrupciones, o el tono baila
	ld a,l			;01eb   ; HL / 4 vueltas del bucle
	srl l		;01ec
	srl l		;01ee
	cpl			;01f0   ; y el resto, en nops
	and 003h		;01f1
	ld c,a			;01f3   ; de 0 a 3
	ld b,000h		;01f4
	ld ix,pitido_onda		;01f6   ; entra en uno de los tres nops, o detras: el ajuste fino
	add ix,bc		;01fa
	ld a,07ah		;01fc   ; el valor del puerto 0xAA
pitido_onda:
	nop			;01fe
pitido_onda_2_nops:
	nop			;01ff
pitido_onda_1_nop:
	nop			;0200
pitido_onda_sin_nops:
	inc b			;0201   ; los ajusta para el bucle
	inc c			;0202
pitido_espera:
	dec c			;0203
	jr nz,pitido_espera		;0204   ; aqui se va el tiempo
	ld c,03fh		;0206   ; 63 vueltas por cada unidad de B
	dec b			;0208
	jp nz,pitido_espera		;0209
	xor 080h		;020c   ; el clic del teclado, en lugar del altavoz del Spectrum
	out (0aah),a		;020e   ; suena
	ld b,h			;0210   ; recarga la cuenta larga
	ld c,a			;0211
	bit 7,a		;0212   ; media onda o entera
	jr nz,pitido_media		;0214   ; toca la otra mitad
	ld a,d			;0216   ; quedan ondas?
	or e			;0217
	jr z,pitido_fin		;0218   ; ninguna: fuera
	ld a,c			;021a
	ld c,l			;021b   ; recarga la cuenta corta
	dec de			;021c   ; una menos
	jp (ix)		;021d   ; otra vez al ajuste fino
pitido_media:
	ld c,l			;021f
	inc c			;0220   ; una vuelta mas en esta mitad
	jp (ix)		;0221
pitido_fin:
	ei			;0223
	ret			;0224

; ----------------------------------------------------------------------
; ===== LA ESPERA =====
; ----------------------------------------------------------------------
espera:		; Espera B x 256 + C vueltas; C es lo que traiga quien llama
	push bc			;0225
espera_vuelta:
	call nada		;0226   ; un ret, para gastar tiempo
	dec bc			;0229   ; una vuelta menos
	ld a,b			;022a
	or c			;022b
	jr nz,espera_vuelta		;022c   ; quedan vueltas
	pop bc			;022e
nada:		; Un ret
	ret			;022f

; ----------------------------------------------------------------------
; ===== LOS COLORES DEL SPECTRUM =====
; ----------------------------------------------------------------------
vuelca_colores:		; BC colores del Spectrum, de HL a las casillas desde DE
	ex de,hl			;0230   ; DE = de donde sale, HL = VRAM
vuelca_colores_uno:
	ld a,(de)			;0231   ; un atributo
	call color_spectrum_a_msx		;0232   ; al formato del MSX
	call colorea_casilla		;0235   ; ocho lineas iguales
	push de			;0238
	ld de,00008h		;0239   ; la casilla de al lado
	add hl,de			;023c
	pop de			;023d
	inc de			;023e   ; siguiente atributo
	dec bc			;023f
	ld a,b			;0240
	or c			;0241
	jr nz,vuelca_colores_uno		;0242   ; quedan casillas
	ex de,hl			;0244
	ret			;0245
color_spectrum_a_msx:		; Un atributo del Spectrum en A, a un color del MSX
	push ix		;0246
	push bc			;0248
	push af			;0249
	and 007h		;024a   ; la tinta: bits 0 a 2
	ld ix,002c4h		;024c   ; la tabla de equivalencias
	ld (00255h),a		;0250   ; cambia el desplazamiento de 0x0253
	ld a,(ix+000h)		;0253   ; la tinta en el MSX
	sla a		;0256   ; a los 4 bits altos
	sla a		;0258   ; por 16 en total
	sla a		;025a
	sla a		;025c
	ld b,a			;025e
	pop af			;025f
	srl a		;0260   ; el papel: bits 3 a 5
	srl a		;0262
	srl a		;0264
	and 007h		;0266   ; el brillo y el parpadeo se pierden
	ld (0026dh),a		;0268   ; cambia el desplazamiento de 0x026B
	ld a,(ix+000h)		;026b   ; el papel en el MSX
	or b			;026e   ; tinta arriba, papel abajo
	pop bc			;026f
	pop ix		;0270
	ret			;0272

; ----------------------------------------------------------------------
; ===== EL JOYSTICK =====
; ----------------------------------------------------------------------
lee_joysticks:		; El joystick del puerto 1 y, si esta quieto, el del 2, en el orden de bits del Kempston del Spectrum
	push bc			;0273
	push hl			;0274
	push de			;0275
	ld a,00fh		;0276   ; registro 15 del PSG
	out (0a0h),a		;0278
	in a,(0a2h)		;027a
	and 0bfh		;027c   ; el puerto 1
	or 00fh		;027e   ; las otras cuatro lineas, a uno
	out (0a1h),a		;0280
	ld a,00eh		;0282   ; registro 14: las lineas del joystick
	out (0a0h),a		;0284
	in a,(0a2h)		;0286   ; 0, apretado
	cpl			;0288   ; un 1, apretado
	and 01fh		;0289   ; cuatro direcciones y el boton
	jr nz,joystick_leido		;028b   ; algo pulsado: vale
	ld a,00fh		;028d
	out (0a0h),a		;028f   ; otra vez el registro 15
	in a,(0a2h)		;0291
	and 0bfh		;0293   ; lo mismo con el puerto 2
	or 04fh		;0295   ; el puerto 2
	out (0a1h),a		;0297
	ld a,00eh		;0299   ; y otra vez el 14
	out (0a0h),a		;029b
	in a,(0a2h)		;029d
	cpl			;029f
	and 01fh		;02a0
joystick_leido:
	ld c,a			;02a2   ; aparta el boton
	and 00fh		;02a3   ; las direcciones
	ld l,a			;02a5
	ld h,000h		;02a6
	ld de,002b4h		;02a8   ; las del MSX (arriba, abajo, izquierda, derecha) al reves: derecha en el bit 0, arriba en el 3
	add hl,de			;02ab   ; la fila de la tabla
	ld a,c			;02ac
	and 010h		;02ad   ; el boton, en el 4, como en el Kempston. El juego no lo mira
	or (hl)			;02af   ; direcciones y boton en un byte
	pop de			;02b0
	pop hl			;02b1
	pop bc			;02b2
	ret			;02b3

; ----------------------------------------------------------------------
; DATOS direcciones_del_reves: Los cuatro bits del joystick, en orden inverso
;   0x02b4..0x02c4  (16 bytes)
DATA_direcciones_del_reves:
	defb 000h,008h,004h,00ch,002h,00ah,006h,00eh,001h,009h,005h,00dh,003h,00bh,007h,00fh	; 02b4  ................

; ----------------------------------------------------------------------
; DATOS colores_del_spectrum: Los ocho colores del Spectrum en la paleta del
;   MSX: negro 1, azul 4, rojo 6, magenta 13, verde 12, cian 5, amarillo 10,
;   blanco 15
;   0x02c4..0x02cc  (8 bytes)
DATA_colores_del_spectrum:
	defb 001h,004h,006h,00dh,00ch,005h,00ah,00fh	; 02c4  ........

; ======================================================================
; CODIGO 0x02cc..0x02e6  (26 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL SONIDO DEL PSG =====
; ----------------------------------------------------------------------
psg:		; Escribe en el PSG la lista de HL: cuantas parejas y luego (registro, valor)
	ld b,(hl)			;02cc
psg_uno:
	inc hl			;02cd
	ld a,(hl)			;02ce   ; primero el registro
	out (0a0h),a		;02cf   ; el registro
	inc hl			;02d1
	ld a,(hl)			;02d2   ; y luego el valor
	out (0a1h),a		;02d3   ; su valor
	djnz psg_uno		;02d5
	ret			;02d7
murmullo:		; El publico durante el combate
	ld hl,002e6h		;02d8   ; cinco registros
	call psg		;02db
	ret			;02de
rugido:		; El publico cuando cae alguien
	ld hl,002f1h		;02df   ; seis registros
	call psg		;02e2
	ret			;02e5

; ----------------------------------------------------------------------
; DATOS sonido_murmullo: Ruido por el canal A, volumen 8 y sin final
;   0x02e6..0x02f1  (11 bytes)
DATA_sonido_murmullo:
	defb 005h	; 02e6
	defb 000h,001h	; 02e7
	defb 001h,021h	; 02e9
	defb 006h,014h	; 02eb
	defb 007h,081h	; 02ed
	defb 008h,008h	; 02ef

; ----------------------------------------------------------------------
; DATOS sonido_rugido: Ruido por el canal A con una envolvente que sube y se
;   queda arriba
;   0x02f1..0x02fe  (13 bytes)
DATA_sonido_rugido:
	defb 006h	; 02f1
	defb 006h,014h	; 02f2
	defb 007h,081h	; 02f4
	defb 008h,010h	; 02f6
	defb 00bh,0ffh	; 02f8
	defb 00ch,01eh	; 02fa
	defb 00dh,00dh	; 02fc

; ----------------------------------------------------------------------
; DATOS cola: Los dos ultimos bytes de ASSEM. La copia no los baja
;   0x02fe..0x0300  (2 bytes)
DATA_cola:
	defb 0ffh,0a1h	; 02fe
