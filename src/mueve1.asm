; ==========================================================================
; ROCKY (Dinamic, 1985, MSX) - la copia de GRAF1 a su sitio (GRAF1)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0ccfe


; ----------------------------------------------------------------------
; DATOS cola: Tres bytes entre el final de los graficos y la rutina
;   0xccfe..0xcd01  (3 bytes)
DATA_cola:
	defb 0ffh,0abh,001h	; ccfe

; ======================================================================
; CODIGO 0xcd01..0xcd1c  (27 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA COPIA DE GRAF1 =====
; ----------------------------------------------------------------------
baja_graf1:		; Baja los graficos de 0x867F a su sitio
	di			;cd01   ; en la pagina 0 ya no esta la BIOS
	nop			;cd02   ; nueve nops
	nop			;cd03
	nop			;cd04
	nop			;cd05
	nop			;cd06
	nop			;cd07
	nop			;cd08
	nop			;cd09
	nop			;cd0a
	ld hl,0867fh		;cd0b   ; donde los ha dejado el BLOAD
	ld de,00300h		;cd0e   ; la RAM de las paginas 0 y 1
	ld bc,0467fh		;cd11   ; 0x0300 a 0x497E
	ldir		;cd14   ; la copia
	nop			;cd16   ; cinco nops mas
	nop			;cd17
	nop			;cd18
	nop			;cd19
	nop			;cd1a
	ret			;cd1b   ; vuelve a 0xD8CD
