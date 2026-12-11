package SevenSegmentDisplay;

import javax.swing.*;
import java.awt.*;

class SevenSegPointComponent extends JComponent {

    public Color color = Color.BLACK;

    public SevenSegPointComponent(){};
    public SevenSegPointComponent(int x, int y){
        this.setLocation(x, y);
        this.setSize(25, 25);
    }

    private static final int[] X_COORDS = new int[]{10, 20, 10, 0, 10 };
    private static final int[] Y_COORDS = new int[]{20, 10, 0, 10, 20};
//    Polygon p = new Polygon(PARALLEL_COORDS, PERPENDICULAR_COORDS, 7);

    @Override
    public void paintComponent(Graphics g){
        super.paintComponent(g);

        g.setColor(this.color);
        g.fillPolygon(new Polygon(X_COORDS, Y_COORDS, X_COORDS.length));
    }
}
