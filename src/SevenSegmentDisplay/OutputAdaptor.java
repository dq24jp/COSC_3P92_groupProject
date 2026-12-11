package SevenSegmentDisplay;

import project.Util;
import project.mem.MemorySet;

public class OutputAdaptor implements MemorySet {

    public short address;

    public byte value = -1;

    public OutputAdaptor(short address){
        this.address = address;
    }
    @Override
    public boolean isMe(int address) {
        return address==this.address;
    }

    @Override
    public boolean write(int address, byte data) {
        this.value = data;
        return true;
    }

    @Override
    public Byte read(int address) {
        return null;
    }
}
