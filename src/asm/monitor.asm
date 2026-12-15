*
*  SUBROUTINES FOR USER PROGRAMS: call with JSR
*    $F800 OUTCH     A = segment pattern, put on the digit the pointer is on (A and X unchanged)
*    $F803 REDIS     digit pointer back to the leftmost digit
*    $F806 DIGADD    move the digit pointer one digit to the right
*    $F809 HEXSEG    A = 0-F in, A = its 7-segment pattern out (X unchanged)
*    $F80C SHOWBYTE  A shown as two hex digits at the pointer, pointer moves on by two
*    $F80F CLRDISP   blank all six digits and put the pointer back at the left
*    $F812 GETKEY    wait for a keypad press, A = key 0-F (waits for the previous key to be released)
*    $F815 SHOWDEC   A = 0-99 shown as two DECIMAL digits at the pointer, pointer moves on by two
*    $F818 DELAY     2 instructions per count
*
* 00C4 is the mode like if we are entering data or the buttons have functionality
* 00C5 how many digits so far
* 00C6 is the current digit typed
* 00CB is BUSY so if a program is running
* 00CA is if a program wants to run
* 00CD is the keypad buffer
* 00CE is the keyboard buffer
* 00CF is the keyboard flag
*
        JMP  OUTCH         * $F800  put A on the current digit
        JMP  REDIS         * $F803  pointer to the first digit
        JMP  DIGADD        * $F806  pointer to the next digit
        JMP  HEXSEG        * $F809  A = 0-F -> A = segment pattern
        JMP  SHOWBYTE      * $F80C  A as two hex digits
        JMP  CLRDISP       * $F80F  blank the display
        JMP  GETKEY        * $F812  wait for a keypad key
        JMP  SHOWDEC       * $F815  A = 0-99 as two decimal digits
        JMP  DELAY         * $F818  waste time

* THIS IS THE RESET 

RESET   LDS  #$00FF        * loads pointer
        CLRA               
        STAA $00CA         * no program has been asked for
        STAA $00CB         * BUSY = 0
        STAA $00D0         * flag = 0
        STAA $00D1         * irq high
        STAA $00D2         * irq low
        STAA $00CF         
        STAA $00CE         
        STAA $00C5         * NIBCNT = 0: no digits typed yet
        STAA $00C3         * low byte of the examined address = 0
        LDAA #$01
        STAA $00C2         * high byte = $01, so we start by examining $0100 (where programs load)
        LDAA #1
        STAA $00C4         * mode = 1: examine mode
        JSR  REFRESH       

* MAIN

MAIN    CLI                * clear interrupt
        WAI                
        LDAA $00CA         
        BEQ  MAIN          * RUNREQ = 0 -> no, go back to sleep
        CLRA
        STAA $00CA         * clears 00CA
        LDAA #1
        STAA $00CB         * set busy to 1
        JSR  CLRDISP       
        LDX  $00C2         * load x with the high byte of the address
        JSR  0,X           * jump and then return when the program is done
        CLRA
        STAA $00CB         * busy = 0
        STAA $00D0         * flag = 0
        LDAA #1
        STAA $00C4         * sets mode to 1
        JSR  REFRESH       
        BRA  MAIN          

*INTURRUPTS

IRQ     LDAA $00D0         * check if a program or the monitor
        BEQ  MONIRQ        * if 0 branch monitor
        LDX  $00D1         * program deals with it 
        JMP  0,X           * 
MONIRQ  LDAA $00CB         * check busy
        BNE  IRQEXIT       * if 1 leave
        LDAA $C001         * else listen to the keypad
        CMPA #$FF          * $FF is no keypad
        BEQ  TEXTKEY       
        BSR  KEYPROC       * hande keypad
IRQEXIT RTI                * return
TEXTKEY LDAA $D001         * read the character the keyboard sent
        STAA $00CE         * save it in 00CE
        LDAA #1
        STAA $00CF         * keyboard flag resets
        RTI

* KEYSTUFF

KEYPROC STAA $00CD         * keypad buffer
        LDAA $00C4         * mode
        CMPA #1
        BEQ  KFUNC         * i mode is 1 then its a unction key

* IF MODE IS 2 OR 3 THEN IT IS A DIGIT

        LDX  #$00C6        * first digit spot
        LDAB $00C5         * how many digits
        BEQ  KD2           * if 0 x points at the right spot
KD1     INX                * move x one over
        DECB
        BNE  KD1           * until we find the open spot
KD2     LDAA $00CD         * A = the key
        STAA 0,X           * store it in the slot
        LDAA $00C5
        INCA               * one more digit typed
        STAA $00C5
        LDAB $00C4         * mode 2 IS FOR ADDRESS 3 IS FOR DATA
        CMPB #2
        BNE  KDDATA        * checking mode 2 or 3, if 3 branch to kddata
        CMPA #4            * mode 2 check to see if 4 addresses have been typed
        BNE  KDREF         
        LDAA $00C6         * first address digit
        ASLA               * shifted left 4 times = moved into the high half of the byte
        ASLA
        ASLA
        ASLA
        ADDA $00C7         * add the second digit: A = the high byte of the address
        STAA $00C2         
        LDAA $00C8         * third digit, same again
        ASLA
        ASLA
        ASLA
        ASLA
        ADDA $00C9         * add the fourth digit: A = the low byte
        STAA $00C3         
        BRA  KEXAM         * back to examine
KDDATA  CMPA #2            * check if 2 digits have been inputted
        BNE  KDREF         * wait for the next one
        LDAA $00C6         
        ASLA
        ASLA
        ASLA
        ASLA
        ADDA $00C7         * plus the second digit = the data byte
        LDX  $00C2         * X = the address being examined
        STAA 0,X           * write the byte into memory (ROM and empty addresses ignore this)
KEXAM   LDAA #1
        STAA $00C4         * mode 1
KDREF   JMP  REFRESH       * redraw the display

* MODE 1 FUNCTION KEYS

KFUNC   LDAA $00CD         * A = the key
        CMPA #$0E          * is it E
        BEQ  FEXAM
        CMPA #$0C          * is it C
        BEQ  FCHG
        CMPA #$0F          * is it F
        BEQ  FFWD
        CMPA #$0B          * is it B
        BEQ  FBACK
        CMPA #$0D          * is it D
        BEQ  FDO
        CMPA #$0A          * is it A
        BEQ  FAUTO
        RTS                * 0-9 do nothing in mode 1
FEXAM   LDAA #2            * E: mode 2, typing an address
        BRA  FSET
FCHG    LDAA #3            * C: mode 3, typing data
FSET    STAA $00C4         * set the mode
        CLRA
        STAA $00C5         * no digits typed yet
        JMP  REFRESH
FFWD    LDX  $00C2         * F: load the address
        INX                * address + 1
        BRA  FPUT
FBACK   LDX  $00C2         * B: load the address
        DEX                * address - 1
FPUT    STX  $00C2         * save the new address
        JMP  REFRESH
FAUTO   LDX  #$0100        * A: the address to run is $0100
        STX  $00C2         * make that the address, then fall into FDO
FDO     LDAA #1            * D: run the program
        STAA $00CA         * 00CA = 1, main loop starts it after the interrupt
        JMP  REFRESH

* REDRAWS THE DISPLAY

REFRESH JSR  REDIS         * pointer to the first digit
        LDAA $00C4         * A = mode
        CMPA #2
        BEQ  RFADDR        * mode 2, draw the typed address digits
        LDAA $00C2         * modes 1 and 3, show the address on digits 0-3
        JSR  SHOWBYTE      * high byte
        LDAA $00C3
        JSR  SHOWBYTE      * low byte
        LDAA $00C4
        CMPA #3
        BEQ  RFDATA        * mode 3, draw the typed data digits
        LDX  $00C2         * mode 1, read the byte at the address
        LDAA 0,X
        JMP  SHOWBYTE      * show it on digits 4-5
RFDATA  LDAB #2            * 2 digits to draw
        JMP  SHOWENT
RFADDR  LDAB #4            * 4 digits to draw
        JSR  SHOWENT       * typed digits, then blanks
        CLRA               * blank
        JSR  OUTCH         * data digits stay blank while typing an address
        JSR  DIGADD
        JSR  OUTCH
        RTS

* SHOWENT DRAWS THE TYPED DIGITS (B = how many positions to fill)

SHOWENT LDAA $00C5         * how many digits typed
        STAA $00CC         * 00CC = typed digits left to draw
        LDX  #$00C6        * X = first typed digit spot
SE1     TSTB               * any positions left
        BEQ  SE9           * no, done
        LDAA $00CC
        BEQ  SEBLK         * no typed digits left, draw a blank
        DECA
        STAA $00CC         * one less typed digit left
        LDAA 0,X           * A = the typed digit
        JSR  HEXSEG        * A = its segment pattern
        INX                * next spot
        BRA  SEOUT
SEBLK   CLRA               
SEOUT   JSR  OUTCH         * draw it
        JSR  DIGADD        * next digit
        DECB               * one less position left
        BRA  SE1
SE9     RTS

* GETKEY  A = key 0-F

GETKEY  LDAA $C001         * read the keypad
        CMPA #$FF
        BNE  GETKEY        * key still held, wait for release
GK2     LDAA $C001
        CMPA #$FF
        BEQ  GK2           * no key yet, keep waiting
        RTS                * A = the key

* SHOWDEC  A = 0-99 shown as two decimal digits

SHOWDEC LDAB #0            * B = tens
SD1     SUBA #10           * take 10 off
        BMI  SD2           * went negative, done counting tens
        INCB               * one more ten
        BRA  SD1
SD2     ADDA #10           * undo the last subtract, A = ones, B = tens
        PSHA               * save the ones on the stack
        TBA                * A = tens
        JSR  HEXSEG        * A = its segment pattern
        JSR  OUTCH         * draw the tens
        JSR  DIGADD
        PULA               * get the ones back
        JSR  HEXSEG
        JSR  OUTCH         * draw the ones
        JSR  DIGADD
        RTS

* DELAY X = count

DELAY   DEX                * count - 1
        BNE  DELAY         * not 0 yet, go again
        RTS

* DISPLAY SUBROUTINES (digit pointer is at 00C0, digits are $C100 left to $C105 right)
* X is saved in 00D3

OUTCH   STX  $00D3         * save X
        LDX  $00C0         * X = address of the current digit
        STAA 0,X           * put the segment pattern on it
        LDX  $00D3         * restore X
        RTS
REDIS   STX  $00D3         * save X
        LDX  #$C100        * X = leftmost digit
        STX  $00C0         * pointer = leftmost digit
        LDX  $00D3         * restore X
        RTS
DIGADD  STX  $00D3         * save X
        LDX  $00C0         * X = pointer
        INX                * one digit to the right
        STX  $00C0         * save the pointer
        LDX  $00D3         * restore X
        RTS
HEXSEG  ANDA #$0F          * keep the low 4 bits, A = 0-15
        STX  $00D3         * save X
        LDX  #SEGTAB       * X = start of the pattern table
HS1     TSTA               * at the right entry yet
        BEQ  HS2           * yes
        INX                * no, next entry
        DECA               * count down
        BRA  HS1
HS2     LDAA 0,X           * A = the pattern from the table
        LDX  $00D3         * restore X
        RTS
SHOWBYTE PSHA              * save the whole byte on the stack
        LSRA               * shift right 4 times, A = the high digit
        LSRA
        LSRA
        LSRA
        JSR  HEXSEG        * pattern of the high digit
        JSR  OUTCH         * draw it
        JSR  DIGADD
        PULA               * get the byte back
        JSR  HEXSEG        * only keeps the low digit
        JSR  OUTCH         * draw it
        JSR  DIGADD
        RTS
CLRDISP JSR  REDIS         * start at the leftmost digit
        LDAB #6            * 6 digits to blank
CD1     CLRA               * all segments off cd1 is cleardisp helper 1
        JSR  OUTCH
        JSR  DIGADD
        DECB
        BNE  CD1           * repeat for all 6
        JSR  REDIS         * pointer back to the left
        RTS

* SEGMENT PATTERNS FOR 0-F
* bit 0 = a (top), 1 = b, 2 = c, 3 = d (bottom), 4 = e, 5 = f, 6 = g (middle), 7 = decimal point
* a 1 lights the segment

SEGTAB  .DATA $3F,$06,$5B,$4F,$66,$6D,$7D,$07   * 0 1 2 3 4 5 6 7
        .DATA $7F,$6F,$77,$7C,$39,$5E,$79,$71   * 8 9 A b C d E F

* VECTORS (where the CPU looks for the routine to run honestly this notation kind of confuses me still)

        *=$FFF8
        .DATA IRQ          * $FFF8  IRQ (keypad / keyboard)
        .DATA RESET        * $FFFA  SWI, a program ending with SWI goes back to the monitor
        .DATA RESET        * $FFFC  NMI, not used so restart the monitor
        .DATA RESET        * $FFFE  RESET