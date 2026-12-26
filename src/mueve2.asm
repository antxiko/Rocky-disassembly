; ==========================================================================
; ROCKY (Dinamic, 1985, MSX) - la copia de GRAF2 a su sitio (GRAF2)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0cd00


; ----------------------------------------------------------------------
; DATOS cola: Un byte entre el final de los graficos y la rutina
;   0xcd00..0xcd01  (1 bytes)
DATA_cola:
	defb 001h	; cd00

; ======================================================================
; CODIGO 0xcd01..0xcd1c  (27 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA COPIA DE GRAF2 =====
; ----------------------------------------------------------------------
baja_graf2:		; Baja los graficos de 0x867F a su sitio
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
	ld de,0497fh		;cd0e   ; donde acabo GRAF1
	ld bc,04681h		;cd11   ; 0x497F a 0x8FFF: pisa la zona de carga por debajo, asi que copia hacia delante
	ldir		;cd14   ; la copia
	nop			;cd16   ; cinco nops mas
	nop			;cd17
	nop			;cd18
	nop			;cd19
	nop			;cd1a
	ret			;cd1b   ; vuelve a 0xD8DC
