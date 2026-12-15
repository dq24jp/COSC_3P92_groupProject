package project;

import project.mem.MemoryManager;

import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

public class CPU extends Hookable<String, CPU>{
    // ////////// //
    // INTERRUPTS //
    // ////////// //
    /// IRQ vector address
    public static final short I_IRQ = (short) 0xFFF8;
    /// SWI vector address
    public static final short I_SWI = (short) 0xFFFA;
    /// NMI vector address
    public static final short I_NMI = (short) 0xFFFC;
    /// RESET vector address
    public static final short I_RES = (short) 0xFFFE;

    // ///////// //
    // REGISTERS //
    // ///////// //
    /// accumulator A register
    byte R_A;
    /// accumulator B register
    byte R_B;
    /// index register
    short R_IDX;
    /// stack pointer register
    short R_SP;
    /// program counter register
    short R_PC;
    /// status register
    byte R_S = (byte)0b1100_0000;

    // ///////// //
    //   FLAGS   //
    // ///////// //
    /// Carry flag
    public static final byte F_C = 0x01;
    /// Overflow flag
    public static final byte F_O = 0x02;
    /// Zero flag
    public static final byte F_Z = 0x04;
    /// Sign flag (1=negative, 0=positive)
    public static final byte F_S = 0x08;
    /// Interrupt flag
    public static final byte F_I = 0x10;
    /// Adjacent carry flag
    public static final byte F_A = 0x20;

    /// list of instructions
    public List<Instruction> instructions = new ArrayList<>();


    public final MemoryManager mem = new MemoryManager();
    /// value to be returned when no memory exists at an address
    private static final byte OOB_MEM_VALUE = 0x00;

    public CPU(){

    }

    /// executes next instruction
    public InstructionReturn step(){
        byte opcode = this.fetchNext();
        this.run_hooks("pre_step", this);
//        System.out.println("executing "+Util.byte_as_hex(opcode)+" at "+Util.short_as_hex(this.R_PC));


        try {
            for (Instruction i : instructions) {
                if (i.opcode() == opcode) {
                    this.run_hooks("PRE_INSTRUCTION", this);
                    InstructionReturn instr_return = i.execfunction().apply(this);
                    this.run_hooks("POST_INSTRUCTION", this);
                    if (instr_return == null)
                        return new InstructionReturn();
                    return instr_return;
                }
            }
        } catch (Exception e) {
            System.out.println("AAAHHH error in instruction!!!! 0x"+Util.byte_as_hex(opcode));
            throw new RuntimeException(e);
        }
//        System.out.println("AAAHHH unknown instruction: 0x"+Util.byte_as_hex(opcode)+" at memory address 0x"+Integer.toString(R_PC-1, 16));
        return new InstructionReturn(true);
    }

    /// executes instructions until one stops the cpu
    public void stepUntilStop(){
        while(true){
            if(step().shouldStop){ // stop if should stop
                return;
            }
        }
    }

    public void addInstruction(Instruction i){
        this.instructions.addFirst(i);
    }

    public void addISA(Instruction[] isa){
        for(Instruction i: isa) {
            this.instructions.addFirst(i);
        }
    }
    public void addISA(Collection<Instruction> isa){
        this.instructions.addAll(isa);
    }





    byte fetch(short address){
        Byte b = mem.read(address);
        if(b==null){
            return OOB_MEM_VALUE;
        }
        return b;
    }

    void writeMem(short address, byte data){
        this.run_hooks("on_write", this);
//        System.out.println("writing '"+Util.byte_as_hex(data)+"' to address 0x"+Util.short_as_hex(address));
        mem.write(address, data);
    }

    /// fetch next byte and increment program counter
    byte fetchNext(){
        return this.fetch(R_PC++);
    }

    void push_to_stack(byte b){
        this.mem.write(this.R_SP--, b); // stack grows downwards
    }
    byte pop_from_stack(){
        return this.fetch(++this.R_SP);
    }

    /// gets the flag from status register
    public boolean get_flag(byte flag){
        return (this.R_S & flag)!=0;
    }


    /// sets the relevant flag bit to value
    void set_flag(byte flag, boolean value){
        this.R_S = (byte)((this.R_S & ~flag) | (value?flag:0));
    }
    /// sets flag bit to true
    void set_flag(byte flag){
        this.set_flag(flag, true);
    }

    /// automatically updates S, Z, C flags from output value
    void update_ZS_flags_from_output(int output){
        this.set_flag(F_C, output<-128 || output>127);
        this.set_flag(F_S, output<0);
        this.set_flag(F_Z, output==0);
    }


    public void interrupt(short vector_address){
        push_to_stack((byte) (R_PC & 0xFF));
        push_to_stack((byte) ((R_PC >> 8) & 0xFF));
        push_to_stack((byte) (R_IDX & 0xFF));
        push_to_stack((byte) ((R_IDX >> 8) & 0xFF));
        push_to_stack(R_A);
        push_to_stack(R_B);
        push_to_stack(R_S);
        set_flag(CPU.F_I, true);
        R_PC = Util.b2s(fetch(vector_address), fetch((short)(vector_address+1)));

    }

    public short get_address(){
        return R_PC;
    }

}
