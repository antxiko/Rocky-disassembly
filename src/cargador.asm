; ==========================================================================
; ROCKY (Dinamic, 1985, MSX) - el que carga los demas ficheros (ROCKY)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0d896


; ======================================================================
; CODIGO 0xd896..0xd908  (114 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL QUE CARGA LOS DEMAS FICHEROS =====
;
; El BASIC de la cinta es una sola linea, 10 BLOAD"cas:",R, que carga este fichero y salta aqui.
; ----------------------------------------------------------------------
carga:		; El arranque. El primer nop es luego la variable con las ranuras que tienen RAM
	nop			;d896
subranuras_con_ram:		; El segundo nop; despues, las subranuras que deja CONF para abre_ram
	nop			;d897
ranuras_del_principio:		; El tercero; despues, las ranuras que habia antes de CONF, para abre_rom
	nop			;d898
	ld hl,000c3h		;d899   ; 0xC3 y 0x00: el codigo de jp 0x0000
	ld (0ffb1h),hl		;d89c   ; en 0xFFB1, el gancho H.ERRO: un error de BASIC reinicia el ordenador
	xor a			;d89f
	ld (0ffb3h),a		;d8a0   ; el byte alto del salto
	ld a,001h		;d8a3   ; negro
	ld (0f3eah),a		;d8a5   ; BAKCLR, el fondo
	ld (0f3ebh),a		;d8a8   ; BDRCLR, el borde
	inc a			;d8ab   ; modo 2: el grafico de 256 x 192
	call 0005fh		;d8ac   ; BIOS CHGMOD - Switches to given screen mode
	ld hl,0d908h		;d8af   ; "CAS:CONF"
	call 06ec6h		;d8b2   ; la rutina de BLOAD del BASIC, con el nombre en HL, como si lo leyera de un programa
	call 09000h		;d8b5   ; busca la RAM de las paginas 0 y 1
	ld hl,0d913h		;d8b8   ; "CAS:DIBU"
	call 06ec6h		;d8bb
	call 08800h		;d8be   ; la pantalla de carga
	ld hl,0d91eh		;d8c1   ; "CAS:GRAF1"
	call 06ec6h		;d8c4
	call abre_ram		;d8c7   ; abre la RAM en las paginas 0 y 1
	call 0cd01h		;d8ca   ; baja los graficos a 0x0300
	call abre_rom		;d8cd   ; y vuelve la ROM, para seguir cargando
	ld hl,0d92ah		;d8d0   ; "CAS:GRAF2"
	call 06ec6h		;d8d3
	call abre_ram		;d8d6   ; abre la RAM otra vez
	call 0cd01h		;d8d9   ; baja los graficos a 0x497F
	call abre_rom		;d8dc   ; y vuelve la ROM
	ld hl,0d936h		;d8df   ; "CAS:ASSEM"
	call 06ec6h		;d8e2
	call abre_ram		;d8e5   ; abre la RAM, ya hasta el final
	call 0a1dah		;d8e8   ; baja las rutinas a 0x0100
	ld a,0c9h		;d8eb   ; el codigo de ret
	ld (00038h),a		;d8ed   ; la interrupcion no hace nada
	ei			;d8f0
	jp 0983ah		;d8f1   ; al juego
abre_ram:		; Pone RAM en las paginas 0 y 1
	di			;d8f4   ; las interrupciones, cortadas: la BIOS deja de estar
	ld a,(carga)		;d8f5   ; las ranuras que encontro CONF
	out (0a8h),a		;d8f8
	ld a,(subranuras_con_ram)		;d8fa   ; y las subranuras
	ld (0ffffh),a		;d8fd
	ret			;d900
abre_rom:		; Deja las ranuras como estaban al arrancar
	ld a,(ranuras_del_principio)		;d901   ; lo que habia antes de CONF
	out (0a8h),a		;d904
	ei			;d906
	ret			;d907

; ----------------------------------------------------------------------
; DATOS nombre_conf: "CAS:CONF":
;   0xd908..0xd913  (11 bytes)
DATA_nombre_conf:
	defb 022h,043h,041h,053h,03ah,043h,04fh,04eh,046h,022h,03ah	; d908  "CAS:CONF":

; ----------------------------------------------------------------------
; DATOS nombre_dibu: "CAS:DIBU":
;   0xd913..0xd91e  (11 bytes)
DATA_nombre_dibu:
	defb 022h,043h,041h,053h,03ah,044h,049h,042h,055h,022h,03ah	; d913  "CAS:DIBU":

; ----------------------------------------------------------------------
; DATOS nombre_graf1: "CAS:GRAF1":
;   0xd91e..0xd92a  (12 bytes)
DATA_nombre_graf1:
	defb 022h,043h,041h,053h,03ah,047h,052h,041h,046h,031h,022h,03ah	; d91e  "CAS:GRAF1":

; ----------------------------------------------------------------------
; DATOS nombre_graf2: "CAS:GRAF2":
;   0xd92a..0xd936  (12 bytes)
DATA_nombre_graf2:
	defb 022h,043h,041h,053h,03ah,047h,052h,041h,046h,032h,022h,03ah	; d92a  "CAS:GRAF2":

; ----------------------------------------------------------------------
; DATOS nombre_assem: "CAS:ASSEM": y dos ceros
;   0xd936..0xd944  (14 bytes)
DATA_nombre_assem:
	defb 022h,043h,041h,053h,03ah,041h,053h,053h,045h,04dh,022h,03ah,000h,000h	; d936  "CAS:ASSEM":..
