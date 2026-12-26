; ==========================================================================
; ROCKY (Dinamic, 1985, MSX) - busca la RAM de las paginas 0 y 1 (CONF)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09000


; ======================================================================
; CODIGO 0x9000..0x9092  (146 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== BUSCAR LA RAM DE LAS PAGINAS 0 Y 1 =====
;
; Prueba cada ranura (y cada subranura) dando la vuelta a un byte de 0x0000 y luego a uno de 0x4000: si cambia, es RAM.
; Deja en 0xD896 las ranuras con RAM, en 0xD897 las subranuras y en 0xD898 las que habia.
; ----------------------------------------------------------------------
busca_ram:
	di			;9000   ; va a quitar la BIOS de en medio
	in a,(0a8h)		;9001   ; las ranuras de ahora
	ld b,a			;9003
	ex af,af'			;9004   ; en A' hasta el final
	ld a,b			;9005
	and 030h		;9006   ; la de la pagina 2
	ld b,a			;9008   ; guardada en B
	in a,(0a8h)		;9009
	and 0f0h		;900b   ; paginas 0 y 1, a la ranura 0
	dec a			;900d   ; el primer inc la deja como estaba
	ld hl,00000h		;900e   ; la primera direccion de la pagina 0
pagina0_ranura:		; Prueba una ranura en la pagina 0
	inc a			;9011   ; la siguiente
	out (0a8h),a		;9012   ; se pone en la pagina 0
	ld c,a			;9014   ; la que se prueba
	ld a,(hl)			;9015   ; da la vuelta a un byte
	cpl			;9016
	ld (hl),a			;9017
	cp (hl)			;9018   ; ha cambiado?
	ld a,c			;9019
	jr z,pagina0_lista		;901a   ; es RAM
	ld e,000h		;901c   ; si no, por subranuras: de la 0
pagina0_subranura:
	ld a,c			;901e   ; la misma ranura, en la pagina 3
	rrca			;901f
	rrca			;9020
	and 0c0h		;9021   ; para llegar a su registro de subranuras
	or b			;9023   ; con la pagina 2 intacta
	out (0a8h),a		;9024
	ld a,(0ffffh)		;9026   ; 0xFFFF se lee invertido
	cpl			;9029
	and 0f0h		;902a   ; paginas 2 y 3 como estaban
	or e			;902c   ; y en la 0, la subranura que toca
	ld (0ffffh),a		;902d
	ld a,c			;9030   ; vuelve a la ranura que se prueba
	out (0a8h),a		;9031
	ld a,(hl)			;9033   ; da la vuelta a un byte
	cpl			;9034
	ld (hl),a			;9035
	cp (hl)			;9036
	ld a,c			;9037
	jr z,pagina0_lista		;9038   ; es RAM
	inc e			;903a   ; la subranura siguiente
	ld a,e			;903b
	cp 004h		;903c
	jr nz,pagina0_subranura		;903e   ; quedan
	ld a,c			;9040
	jr pagina0_ranura		;9041   ; a otra ranura
pagina0_lista:
	sub 004h		;9043   ; lo suma otra vez el bucle
	ld hl,04000h		;9045   ; la primera de la pagina 1
pagina1_ranura:		; Lo mismo para la pagina 1
	add a,004h		;9048   ; la ranura siguiente
	out (0a8h),a		;904a
	ld c,a			;904c
	ld a,(hl)			;904d   ; da la vuelta a un byte
	cpl			;904e
	ld (hl),a			;904f
	cp (hl)			;9050
	ld a,c			;9051
	jr z,ram_encontrada		;9052   ; es RAM
	ld e,000h		;9054   ; por subranuras
pagina1_subranura:
	ld a,c			;9056
	rrca			;9057   ; de los bits 2 y 3 a los 6 y 7
	rrca			;9058
	rrca			;9059
	rrca			;905a
	and 0c0h		;905b   ; la misma ranura, en la pagina 3
	or b			;905d
	out (0a8h),a		;905e
	ld a,(0ffffh)		;9060   ; invertido
	cpl			;9063
	and 0f3h		;9064   ; las paginas 0, 2 y 3 como estaban
	or e			;9066   ; y en la 1, la subranura que toca
	ld (0ffffh),a		;9067
	ld a,c			;906a   ; vuelve a la ranura que se prueba
	out (0a8h),a		;906b
	ld a,(hl)			;906d   ; da la vuelta a un byte
	cpl			;906e
	ld (hl),a			;906f
	cp (hl)			;9070
	ld a,c			;9071
	jr z,ram_encontrada		;9072   ; es RAM
	ld a,e			;9074
	add a,004h		;9075   ; la subranura siguiente, en los bits 2 y 3
	ld e,a			;9077
	cp 010h		;9078
	jr nz,pagina1_subranura		;907a   ; quedan
	ld a,c			;907c
	jr pagina1_ranura		;907d   ; a otra ranura
ram_encontrada:
	ex af,af'			;907f   ; A = las ranuras del principio; A', las nuevas
	out (0a8h),a		;9080   ; vuelve la BIOS
	ld (0d898h),a		;9082   ; para abre_rom
	ld a,(0ffffh)		;9085   ; las subranuras que han quedado
	cpl			;9088
	ld (0d897h),a		;9089   ; para abre_ram
	ex af,af'			;908c
	ld (0d896h),a		;908d   ; las ranuras con RAM, para abre_ram
	ei			;9090
	ret			;9091
