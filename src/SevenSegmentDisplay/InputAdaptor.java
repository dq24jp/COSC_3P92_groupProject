package SevenSegmentDisplay;

import project.Util;
import project.mem.MemorySet;

public class InputAdaptor implements MemorySet {

    short address;

    public byte value = (byte)0xFF;

    public InputAdaptor(short address){
        this.address = address;
    }
    @Override
    public boolean isMe(int address) {
        return address==this.address;
    }

    @Override
    public boolean write(int address, byte data) {
        return false;
    }

    @Override
    public Byte read(int address) {
//        System.out.println("hey im read: "+ Util.byte_as_hex((byte)value));
        return value;
    }
}
