import SevenSegmentDisplay.InputAdaptor;
import SevenSegmentDisplay.SevenSegComponent;
import project.*;

import javax.swing.*;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.awt.event.KeyEvent;
import java.io.IOException;

public class CompGUI implements ActionListener{

    int tickCount = 0;

    boolean running=true;

    public static int ticksPerStep = 1000;
    public static int msPerTick = 20;

    JFrame frame;
    CPU cpu;
    SevenSegComponent[] sevens;
    JTextArea tCount;

    JTextArea textOutput;
    TextOutputAdaptor textOutputAdaptor;
    InputAdaptor textInputAdaptor = new InputAdaptor((short)0xD001);

    InputAdaptor kpInputAdaptor = new InputAdaptor((short)0xC001);
    int keyReleaseDelay = 0;              
    int sevenSegBaseAddr = 0xC100;

    public CompGUI() throws IOException {
        reset_computer();

        frame = new JFrame("6800 Simulator");
        frame.setLayout(null);

        JPanel keypad = new JPanel(new GridLayout(6, 3));
        for(char c: "DEFABC7894561230".toCharArray()){
            JButton b = new JButton(String.valueOf(c));
            b.setSize(50, 50);
            b.setActionCommand("K"+c);
            b.addActionListener(this);
            b.addChangeListener(e -> {
                boolean isPressed = b.getModel().isPressed();
                if (!isPressed) {
                    // Fires whenever the button is no longer in the pressed state
                    keyReleaseDelay = 5;
                }
            });

            keypad.add(b);
        }
        JButton b = new JButton("RES");
        b.setActionCommand("RESET");
        b.addActionListener(this);
        keypad.add(b);
        keypad.setBounds(450, 250, 200, 200);


        frame.add(keypad);

        sevens = new SevenSegComponent[]{
                new SevenSegComponent((short) (sevenSegBaseAddr+0),  80, 0),
                new SevenSegComponent((short) (sevenSegBaseAddr+1), 180, 0),
                new SevenSegComponent((short) (sevenSegBaseAddr+2), 280, 0),
                new SevenSegComponent((short) (sevenSegBaseAddr+3), 380, 0),
                new SevenSegComponent((short) (sevenSegBaseAddr+4), 480, 0),
                new SevenSegComponent((short) (sevenSegBaseAddr+5), 580, 0),
        };
        for(SevenSegComponent s: sevens){
            cpu.mem.attach(s);
            frame.add(s.p);
        }

        // load button
        JButton loadButton = new JButton("Load Program");
        loadButton.setBounds(450, 200, 200, 35);
        loadButton.setActionCommand("LOAD");
        loadButton.addActionListener(this);

        frame.add(loadButton);


        tCount = new JTextArea("DEBUG DATA:\n-1", 1, 80);
        tCount.setBounds(50, 300, 200, 70);
        tCount.setEditable(false);
        frame.add(tCount);

        // text output
        textOutput = new JTextArea("<placeholder>");
        textOutput.setBounds(50,150,300,50);
        textOutput.setFont(textOutput.getFont().deriveFont(30f));
        textOutput.setEditable(false);
        frame.add(textOutput);

        textOutputAdaptor = new TextOutputAdaptor((short)0xD100, textOutput);
        cpu.mem.attach(textOutputAdaptor);

        // stuff to get keyboard input
        KeyboardFocusManager.getCurrentKeyboardFocusManager()
                .addKeyEventDispatcher(new KeyEventDispatcher() {
                    @Override
                    public boolean dispatchKeyEvent(KeyEvent e) {
                        if (e.getID() == KeyEvent.KEY_TYPED && !(e.isControlDown() || e.isMetaDown() || e.isAltDown())) {
                            char c = e.getKeyChar();
                            if (isValidKey(c)) {
//                                System.out.println("lool: "+c);
                                textInputAdaptor.value = (byte)c;

                                if(!cpu.get_flag(CPU.F_I)) {
                                    cpu.interrupt(CPU.I_IRQ);
                                    running = true;
                                }

                            }
                        }
                        return false;
                    }

                    private boolean isValidKey(char c) {
                        // is it a normal typing key
                        return (c != KeyEvent.CHAR_UNDEFINED && !Character.isISOControl(c))
                                // or a newline
                                || c=='\n';
                    }
                });


        frame.setLocation(200,150);
        // 400 width and 500 height
        frame.setSize(700, 500);

        frame.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        // execution loop
        Timer timer = new Timer(msPerTick, e -> {
            if (keyReleaseDelay > 0) {
                keyReleaseDelay--;

                if (keyReleaseDelay == 0) {
                    kpInputAdaptor.value = (byte) 0xFF;
                }
            }
            if(!running) return;

            tickCount++;

            for(int i=0;i<ticksPerStep;i++){
                InstructionReturn ir = cpu.step();
                if(ir.shouldStop){
                    running = false;
                    break;
                }
            }
            updateUI();

        });
        timer.setCoalesce(true);
        timer.start();

        // making the frame visible
        frame.setVisible(true);
    }

    @Override
    public void actionPerformed(ActionEvent e) {
        String command = e.getActionCommand();

        if(command.charAt(0)=='K'){
            char c = command.charAt(1);
            String s = "0123456789ABCDEF";
            int i = s.indexOf(c);
            System.out.println(i);
            this.keypad_input(i);
            return;
        }
        if(command.equals("RESET")){
            try {
                this.reset_computer();
                this.running = true;
                this.tickCount = 0;
            } catch (IOException ex) {
                throw new RuntimeException(ex);
            }
            return;
        }
        if(command.equals("START")){
            running=true;
        }
        if(command.equals("LOAD")){
            loadProgram();
            return;
        }
    }

    public void updateUI(){
        tCount.setText("DEBUG DATA:" +
                "\ntick count: "+ String.valueOf(tickCount)+
                "\ncpu location: "+Util.short_as_hex(cpu.get_address())+
                "\ncpu status: "+(running?"RUNNING":"WAITING"));
    }

    public void reset_computer() throws IOException {
        this.cpu = new CPU();
        cpu.addISA(Instruction.M6800_ISA);

        // load monitor rom
        S19loader loader = S19loader.load("src/monitor_rom.s19", S19loader.TYPE_ROM);
        loader.apply(cpu);

        // load monitor ram
        loader = S19loader.load("src/monitor_ram.s19", S19loader.TYPE_RAM);
        loader.apply(cpu);

        cpu.mem.attach(kpInputAdaptor);
        cpu.mem.attach(textInputAdaptor);

        if(textOutputAdaptor!=null)
            cpu.mem.attach(textOutputAdaptor);
        if(sevens!=null){
            for(SevenSegComponent s: sevens){
                if(s!=null){
                    cpu.mem.attach(s);
                }
            }
        }


    }

    private void keypad_input(int i)  {
        kpInputAdaptor.value = (byte) i;
        if(!cpu.get_flag(CPU.F_I)) {
            cpu.interrupt(CPU.I_IRQ); // IRQ interrupt
            running = true;
        }
    }

    private void loadProgram() {
        JFileChooser chooser = new JFileChooser("src");

        chooser.setDialogTitle("Select S19 Program");

        int result = chooser.showOpenDialog(frame);

        if(result == JFileChooser.APPROVE_OPTION) {
            try {
                String filename = chooser.getSelectedFile().getAbsolutePath();

                S19loader loader = S19loader.load(
                        filename,
                        S19loader.TYPE_RAM
                );

                loader.apply(cpu);

            } catch(IOException ex) {
                JOptionPane.showMessageDialog(
                        frame,
                        "Error loading program: " + ex.getMessage()
                );
            }
        }
    }



    public static void main(String[] args) throws IOException {
        CompGUI gui = new CompGUI();
    }
}




/*
FORMAT:
- start/stop button/action
- change tick rate

- 7-segment display
- keypad





 */