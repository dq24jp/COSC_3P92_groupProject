START   JSR  $F80F         * clear the display
        CLRA               * A = 0
        STAA $0012         * counter = 0
        STAA $0013         * last value typed = 0
        STAA $0011         * SUM = 0

* ASK FOR N, ONLY KEYS 1-9 ARE ACCEPTED

GETN    JSR  $F812         * wait for a key, A = key 0-F
        TAB                * copy the key to B so it survives the maths
        SUBA #1            * A = key - 1
        BMI  GETN          * negative, key was 0, ask again
        SUBA #9            * A = key - 10
        BPL  GETN          * 0 or more, key was A-F, ask again
        STAB $0010         * key was 1-9, store it as N
        BSR  SHOWST        * draw the display for the first time

* READ N VALUES AND STORE THEM FROM $0020

        LDX  #$0020        * X = address of the first value
READV   JSR  $F812         * wait for a key, A = key 0-F
        TAB                * copy the key to B
        SUBA #10           * A = key - 10
        BPL  READV         * A-F is not a digit, ignore it and ask again
        STAB 0,X           * store the value where X points
        STAB $0013         * remember it as the last value typed
        INX                * X = next free spot
        LDAA $0012         * counter + 1
        INCA
        STAA $0012
        BSR  SHOWST        * redraw [N] [counter] [last value]
        LDAA $0012         * have all N values been entered
        CMPA $0010         * counter against N
        BNE  READV         * no, read another one

* ADD THE STORED VALUES WITH A LOOP

        LDX  #$0020        * X = address of the first stored value
        CLRA
        STAA $0011         * SUM = 0
        LDAA $0010
        STAA $0012         * reuse the counter, it now counts down from N to 0
ADDLP   LDAA $0011         * A = SUM so far
        ADDA 0,X           * add the value X points at
        STAA $0011         * SUM = new total
        INX                * X = next value
        LDAA $0012         * counter - 1
        DECA
        STAA $0012
        BNE  ADDLP         * not 0 yet, add the next one

* SHOW THE RESULT AS [N] [BLANK] [SUM] AND WAIT FOR A KEY

        JSR  $F803         * pointer to the leftmost digit
        LDAA $0010
        JSR  $F815         * N on digits 0-1
        CLRA               * all segments off
        JSR  $F800         * blank digit 2
        JSR  $F806         * next digit
        JSR  $F800         * blank digit 3
        JSR  $F806         * next digit
        LDAA $0011
        JSR  $F815         * SUM on digits 4-5
        JSR  $F812         * wait for a key so the result stays up
        CMPA #$0F          * was it F
        BEQ  EXIT          * yes, leave the program
        JMP  START         * any other key, start again
EXIT    RTS                * back to the monitor

* SHOWST, DRAWS [N] [COUNTER] [LAST VALUE] AS THREE DECIMAL PAIRS

SHOWST  JSR  $F803         * pointer to the leftmost digit
        LDAA $0010
        JSR  $F815         * N on digits 0-1
        LDAA $0012
        JSR  $F815         * counter on digits 2-3
        LDAA $0013
        JSR  $F815         * last value on digits 4-5
        RTS