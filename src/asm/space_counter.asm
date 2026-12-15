START   JSR  $F80F         * clear the display
        CLRA               * A = 0
        STAA $0010         * count low pair = 0
        STAA $0011         * count high pair = 0
        STAA $0012         * no reset asked for
        STAA $0030         * buffer digits 0-1 = blank, they stay that way
        STAA $0031
        LDX  #HANDLER      * X = address of the interrupt handler
        STX  $00D1         * tell the monitor where to send IRQs
        LDAA #1
        STAA $00D0         * monitor now passes every IRQ to HANDLER
        CLI                * make sure interrupts are allowed

* LOOP, SHOWS THE COUNT, WAITS, THEN ADDS ONE

LOOP    LDAA $0012         * did the handler ask for a reset
        BEQ  COUNT         * no, carry on counting
        CLRA               * yes
        STAA $0012         * clear the request
        STAA $0010         * count low pair = 0
        STAA $0011         * count high pair = 0

COUNT   BSR  SHOWCNT       * show the count
        LDX  #5            * wait between counts
        JSR  $F818         * delay so the count can be read

        LDAA $0010         * low pair + 1
        INCA
        STAA $0010
        CMPA #100          * did it reach 100
        BNE  LOOP          * no, go round again
        CLRA               * yes, low pair = 0 and carry into the high pair
        STAA $0010
        LDAA $0011
        INCA               * high pair + 1
        STAA $0011
        CMPA #100          * did it reach 100
        BNE  LOOP          * no, go round again
        CLRA               * yes, wrap round to 0000
        STAA $0011
        BRA  LOOP

* HANDLER, THE MONITOR JUMPS HERE ON EVERY IRQ

HANDLER LDAA $C001         * read the keypad
        CMPA #$FF          * $FF = no keypad key down
        BNE  DONE          * a keypad key, not for us so ignore it
        LDAA $D001         * it was the keyboard, A = the character
        CMPA #$20          * is it a space
        BNE  DONE          * no, ignore it
        LDAA #1            * yes, ask the main loop for a reset
        STAA $0012
DONE    RTI                * restore the registers, main program carries on

* SHOWCNT, WORKS OUT THE FOUR COUNT DIGITS INTO THE BUFFER THEN SHOWS THEM

SHOWCNT LDX  #$0032        * X = buffer spot for the high pair (digits 2-3)
        LDAA $0011
        BSR  PUT2          * buffer digits 2-3 = high pair
        LDX  #$0034        * X = buffer spot for the low pair (digits 4-5)
        LDAA $0010
        BSR  PUT2          * buffer digits 4-5 = low pair
        BRA  FLUSH         * jump not call, FLUSH's RTS returns for us

* PUT2, turns a number into 2 digit patterns

PUT2    LDAB #0            * B = tens
P1      SUBA #10           * take 10 off
        BMI  P2            * went negative, done counting tens
        INCB               * one more ten
        BRA  P1
P2      ADDA #10           * undo the last subtract, A = ones, B = tens
        PSHA               * save the ones on the stack
        TBA                * A = tens
        JSR  $F809         * A = pattern of the tens digit
        STAA 0,X           * store it in the first buffer spot
        PULA               * get the ones back
        JSR  $F809         * A = pattern of the ones digit
        STAA 1,X           * store it in the second buffer spot
        RTS

* flush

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