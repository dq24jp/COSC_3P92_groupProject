package SevenSegmentDisplay;

import javax.swing.*;
import java.awt.*;

class SevenSegSingleComponent extends JComponent {

    public boolean vertical = false;
    public Color color = Color.RED;

    private static final int[] HORIZ_X = {8, 42, 48, 42, 8, 2};
    private static final int[] HORIZ_Y = {4, 4, 10, 16, 16, 10};

    private static final int[] VERT_X  = {10, 16, 16, 10, 4, 4};
    private static final int[] VERT_Y  = {2, 8, 42, 48, 42, 8};

    public SevenSegSingleComponent() {
        setSize(50, 50);
    }

    public SevenSegSingleComponent(int x, int y) {
        setBounds(x, y, 52, 22);
        this.vertical = false;
    }

    public SevenSegSingleComponent(int x, int y, boolean vertical) {
        this.vertical = vertical;
        if (vertical) {
            setBounds(x, y, 22, 52);
        } else {
            setBounds(x, y, 52, 22);
        }
    }

    @Override
    protected void paintComponent(Graphics g) {
        super.paintComponent(g);

        int[] xs = this.vertical ? VERT_X : HORIZ_X;
        int[] ys = this.vertical ? VERT_Y : HORIZ_Y;

        g.setColor(this.color != null ? this.color : Color.RED);
        g.fillPolygon(xs, ys, Math.min(xs.length, ys.length));
    }
}