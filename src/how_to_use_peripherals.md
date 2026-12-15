# How to use peripherals in code



- Keypad:
  - slightly different from et3400 in implementation (returns key value when read)
  - triggers an IRQ interrupt on each button press (NOT reset)
  - button id available in address 0xC001
    - 0-F -> 0x00 - 0x0F
    - 0xFF when no button pressed
    - id is cleared when button is released
- 7-Segment display
  - slightly different from et3400 in implementation (write whole digit at a time not 1 segment)
  - takes up 0xC100 (right) to 0xC105 (left)
  - write a byte to set the activated segments
    - bits go clockwise from top, then middle, then decimal point
    - i.e. 0x06="1", 0x07="7", 0xFF = "8."


- character input
  - triggers IRQ interrupt on key press
  - ASCII value available in 0xD000
- character output
  - write ascii value to 0xD100 to add character to internal buffer
  - write anything to 0xD101 to flush buffer (replace current output with buffer & empty buffer)

## Example code in (old) monitor_rom.s19
- sets IRQ to be at the start
- reads value from character input
- writes that character to char output buffer
- flushes buffer
- does NOT do anything with keypad
- prints an invalid 0xFF character if triggered without a keypress (from reset or keypad)