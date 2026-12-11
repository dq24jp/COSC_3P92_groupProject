package project;

import project.mem.MemorySet;

import javax.swing.*;

public class TextOutputAdaptor implements MemorySet {

    JTextArea text_out;
    private StringBuilder buffer = new StringBuilder();

    public TextOutputAdaptor(short address, JTextArea text_out) {
        this.address = address;
        this.text_out = text_out;
    }
    public short address;

    public byte value = -1;

    @Override
    public boolean isMe(int address) {
        return address==this.address || address==this.address+1;
    }

    @Override
    public Byte read(int address) {
        return null;
    }

    public boolean write(int address, byte data) {
//        System.out.println(Util.short_as_hex((short)address)+": "+Util.byte_as_hex(data));
        if(address==this.address) // add to buffer
            buffer.append((char)data);
        if(address==this.address+1) { // flush & reset
            text_out.setText(buffer.toString());
            buffer = new StringBuilder();
        }
        return true;
    }
}
