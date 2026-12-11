package SevenSegmentDisplay;

import javax.swing.*;
import java.awt.*;

public class SevenSegComponent extends OutputAdaptor{

    static final Color C_ENABLED = new Color(0xFF0000);
    static final Color C_DISABLED = new Color(0xCCCCCC);


    byte values;

    final SevenSegSingleComponent[] dwhibgfi = new SevenSegSingleComponent[]{
            new SevenSegSingleComponent(20, 10),
            new SevenSegSingleComponent(10, 20, true),
            new SevenSegSingleComponent(80, 20, true),
            new SevenSegSingleComponent(20, 60),
            new SevenSegSingleComponent(10, 70, true),
            new SevenSegSingleComponent(80, 70, true),
            new SevenSegSingleComponent(20, 110),
    };
    final SevenSegSingleComponent[] segments = new SevenSegSingleComponent[]{
            new SevenSegSingleComponent(10,  0),
            new SevenSegSingleComponent(50, 10, true),
            new SevenSegSingleComponent(50, 60, true),
            new SevenSegSingleComponent(10, 100),
            new SevenSegSingleComponent( 0, 60, true),
            new SevenSegSingleComponent( 0, 10, true),
            new SevenSegSingleComponent(10, 50),
    };

    public JPanel p = new JPanel();

    private final SevenSegPointComponent pointSegment = new SevenSegPointComponent(70, 100);

    public SevenSegComponent(short address){
        super(address);
        p.setLayout(null);
        p.setSize(90, 120);
        for(SevenSegSingleComponent seg: segments){
            p.add(seg);
        }
        p.add(this.pointSegment);
        this.update((byte)0);
    }
    public SevenSegComponent(short address, int x, int y) {
        this(address);
        p.setLocation(x, y);
    }

    public void setBit(int bitNum, boolean value){
        this.values = (byte)(((~(1<<bitNum))&this.values) | (byte)(value?(1<<bitNum):0));
        this.update(this.values);
    }

    public void update(byte b){
        this.values = (byte)(b&0xff);

        for(int i=0;i<7;i++){ // main segments
            if((this.values&1<<i)>0){
                this.segments[i].color = C_ENABLED;
            }else{
                this.segments[i].color = C_DISABLED;
            }
        }
        this.pointSegment.color = (this.values&0x80)>0?C_ENABLED:C_DISABLED;

        p.repaint();
    }

    @Override
    public boolean write(int address, byte data){
        boolean rtrn = super.write(address, data);
        this.update(this.value);
        return rtrn;
    }
}
