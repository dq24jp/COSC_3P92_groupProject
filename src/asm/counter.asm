* setup 

START   JSR  $F80F         * reset display
        CLRA               * A = 0
        STAA $0010         * store them all in 0
        STAA $0011         
        STAA $0032         
        STAA $0033
        STAA $0034
        STAA $0035

* counting

MAIN    LDAA $0010         * A = the number to show
        LDX  #$0030        * X = start of the buffer
        BSR  PUT2          * put the two digit patterns in buffer slots 0 and 1
        BSR  FLUSH         * copy the buffer to the display
        LDX  #10           * how long to pause between steps
        JSR  $F818         * DELAY: waste time so the number can be read

        LDAA $0011         * which way are we counting?
        BNE  GODOWN        * 1 -> down 0 -> up

* counting up
        LDAA $0010
        INCA               * increment
        STAA $0010
        CMPA #20           * compare with 20
        BNE  MAIN          * branch main
        LDAA #1            
        STAA $0011         *  store 1
        BRA  MAIN          * branch main

* counting down
GODOWN  LDAA $0010
        DECA               * decrament
        STAA $0010
        BNE  MAIN          * branch main
        CLRA               
        STAA $0011         * store 0
        BRA  MAIN

* Making the digits

PUT2    LDAB #0            * B = tens digit, counted by repeated subtraction
P1      SUBA #10           * take 10 off the number
        BMI  P2            * branch if minus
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

* Flush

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