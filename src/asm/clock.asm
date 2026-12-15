START   JSR  $F80F         * CLRDISP: blank all six digits
        CLRA           * starting hours
        STAA $0010
        CLRA          * starting minutes
        STAA $0011
        CLRA         * starting seconds
        STAA $0012


TICK    BSR  SHOWTIME      * show the current time
        LDX  #1000       
        JSR  $F818         * DELAY

        LDAA $0012         * seconds = seconds + 1
        INCA
        STAA $0012
        CMPA #60           * did the seconds reach 60?
        BNE  TICK          * no next time 
        CLRA               * yes -> seconds = 0
        STAA $0012
        LDAA $0011         * and minutes = minutes + 1
        INCA
        STAA $0011
        CMPA #60           * did the minutes reach 60?
        BNE  TICK          * no next time
        CLRA               * yes -> minutes = 0 ...
        STAA $0011
        LDAA $0010         * and hours = hours + 1
        INCA
        STAA $0010
        CMPA #24           * did the hours reach 24?
        BNE  TICK          * no next time
        CLRA               * yes reset
        STAA $0010
        BRA  TICK


SHOWTIME LDX #$0030        * X = buffer slot for the hours digits
        LDAA $0010
        BSR  PUT2          * buffer digits 0-1 = hours
        LDAA $0031         * add the decimal point to the second hours digit
        ADDA #$80          * segment bit 7 is the decimal point (digit patterns never use bit 7)
        STAA $0031
        LDX  #$0032        * X = buffer slot for the minutes digits
        LDAA $0011
        BSR  PUT2          * buffer digits 2-3 = minutes
        LDAA $0033         * add the decimal point to the second minutes digit
        ADDA #$80
        STAA $0033
        LDX  #$0034        * X = buffer slot for the seconds digits
        LDAA $0012
        BSR  PUT2          * buffer digits 4-5 = seconds (no decimal point)
        BRA  FLUSH         * show the buffer. (A jump, not a call: FLUSH's RTS returns for us)


PUT2    LDAB #0            * B = tens digit, counted by repeated subtraction
P1      SUBA #10           * take 10 off the number
        BMI  P2            * went negative -> finished counting tens
        INCB               * one more ten
        BRA  P1
P2      ADDA #10           * undo the last subtraction: A = ones digit, B = tens digit
        PSHA               * keep the ones digit on the stack
        TBA                * A = tens digit
        JSR  $F809         * HEXSEG: A = segment pattern of the tens digit
        STAA 0,X           * store it in the first buffer slot
        PULA               * get the ones digit back
        JSR  $F809         * HEXSEG: A = segment pattern of the ones digit
        STAA 1,X           * store it in the second buffer slot
        RTS

FLUSH   LDAA $0030        
        STAA $C100
        LDAA $0031       
        STAA $C101
        LDAA $0032       
        STAA $C102
        LDAA $0033      
        STAA $C103
        LDAA $0034      
        STAA $C104
        LDAA $0035         
        STAA $C105
        RTS
