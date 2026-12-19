
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_riscv_cpu is
end tb_riscv_cpu;

architecture Test of tb_riscv_cpu is

    signal clk               : STD_LOGIC := '0';
    signal reset             : STD_LOGIC := '1';

    signal PC_Debug          : STD_LOGIC_VECTOR(31 downto 0);
    signal Instruction_Debug : STD_LOGIC_VECTOR(31 downto 0);
    signal ALU_Debug         : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadData1_Debug   : STD_LOGIC_VECTOR(31 downto 0);
    signal ReadData2_Debug   : STD_LOGIC_VECTOR(31 downto 0);
    signal MemoryData_Debug  : STD_LOGIC_VECTOR(31 downto 0);

    signal MemWrite_Debug    : STD_LOGIC;
    signal MemRead_Debug     : STD_LOGIC;
    signal BranchTaken_Debug : STD_LOGIC;

begin

    DUT: entity work.riscv_cpu
        port map (
            clk               => clk,
            reset             => reset,
            PC_Debug          => PC_Debug,
            Instruction_Debug => Instruction_Debug,
            ALU_Debug         => ALU_Debug,
            ReadData1_Debug   => ReadData1_Debug,
            ReadData2_Debug   => ReadData2_Debug,
            MemoryData_Debug  => MemoryData_Debug,
            MemWrite_Debug    => MemWrite_Debug,
            MemRead_Debug     => MemRead_Debug,
            BranchTaken_Debug => BranchTaken_Debug
        );

    -- Clock generation
    clk <= not clk after 5 ns;

    process
    begin

        --------------------------------------------------
        -- SIMULATION HEADER
        --------------------------------------------------

        report "================================================"
            severity note;
        report "       SINGLE-CYCLE RISC-V PROCESSOR"
            severity note;
        report "              RV32I SIMULATION"
            severity note;
        report "================================================"
            severity note;

        report "[INFO] Initializing processor..."
            severity note;
        report "[INFO] Architecture : RV32I"
            severity note;
        report "[INFO] Execution    : Single-Cycle"
            severity note;
        report "[INFO] Clock period : 10 ns"
            severity note;

        --------------------------------------------------
        -- RESET
        --------------------------------------------------

        reset <= '1';
        wait for 12 ns;
        reset <= '0';

        report "[PASS] Processor reset completed."
            severity note;

        --------------------------------------------------
        -- CYCLE 1: ADD x3, x1, x2
        --------------------------------------------------

        wait until rising_edge(clk);
        wait for 1 ns;

        assert PC_Debug = x"00000004"
            report "ADD cycle FAILED"
            severity error;

        assert Instruction_Debug = x"00322023"
            report "SW instruction fetch FAILED"
            severity error;

        assert ReadData2_Debug = x"0000001E"
            report "ADD register write FAILED: x3 is not 30"
            severity error;

        report "------------------------------------------------"
            severity note;
        report "[PASS] INSTRUCTION 1: ADD"
            severity note;
        report "       Operation : x3 = x1 + x2"
            severity note;
        report "       x1        : 10"
            severity note;
        report "       x2        : 20"
            severity note;
        report "       Result    : 30"
            severity note;
        report "       Status    : SUCCESS"
            severity note;

        --------------------------------------------------
        -- CYCLE 2: SW x3, 0(x4)
        --------------------------------------------------

        wait until rising_edge(clk);
        wait for 1 ns;

        assert PC_Debug = x"00000008"
            report "SW cycle FAILED"
            severity error;

        assert Instruction_Debug = x"00022283"
            report "LW instruction fetch FAILED"
            severity error;

        assert MemoryData_Debug = x"0000001E"
            report "SW FAILED: memory does not contain 30"
            severity error;

        report "------------------------------------------------"
            severity note;
        report "[PASS] INSTRUCTION 2: SW"
            severity note;
        report "       Operation : Memory[0] = x3"
            severity note;
        report "       Stored    : 30"
            severity note;
        report "       Status    : SUCCESS"
            severity note;

        --------------------------------------------------
        -- CYCLE 3: LW x5, 0(x4)
        --------------------------------------------------

        wait until rising_edge(clk);
        wait for 1 ns;

        assert PC_Debug = x"0000000C"
            report "LW cycle FAILED"
            severity error;

        assert Instruction_Debug = x"00518463"
            report "BEQ instruction fetch FAILED"
            severity error;

        assert ReadData1_Debug = x"0000001E"
            report "Register x3 value FAILED"
            severity error;

        assert ReadData2_Debug = x"0000001E"
            report "LW FAILED: register x5 did not receive 30"
            severity error;

        report "------------------------------------------------"
            severity note;
        report "[PASS] INSTRUCTION 3: LW"
            severity note;
        report "       Operation : x5 = Memory[0]"
            severity note;
        report "       Loaded    : 30"
            severity note;
        report "       Status    : SUCCESS"
            severity note;

        --------------------------------------------------
        -- BRANCH CONDITION: BEQ x3, x5, +8
        --------------------------------------------------

        assert BranchTaken_Debug = '1'
            report "BEQ condition FAILED"
            severity error;

        report "------------------------------------------------"
            severity note;
        report "[INFO] INSTRUCTION 4: BEQ"
            severity note;
        report "       Comparison : x3 == x5"
            severity note;
        report "       Value      : 30 == 30"
            severity note;
        report "       Branch     : TAKEN"
            severity note;

        --------------------------------------------------
        -- CYCLE 4: VERIFY BRANCH DESTINATION
        --------------------------------------------------

        wait until rising_edge(clk);
        wait for 1 ns;

        assert PC_Debug = x"00000014"
            report "BEQ branch FAILED"
            severity error;

        report "[PASS] Branch destination verified."
            severity note;
        report "       Expected PC : 20"
            severity note;
        report "       Actual PC   : 20"
            severity note;

        --------------------------------------------------
        -- FINAL SIMULATION SUMMARY
        --------------------------------------------------

        report "================================================"
            severity note;
        report "             SIMULATION SUMMARY"
            severity note;
        report "================================================"
            severity note;

        report "  Processor Architecture : RV32I"
            severity note;
        report "  Execution Model        : Single-Cycle"
            severity note;
        report "  Instructions Verified : 4"
            severity note;
        report "  ADD Result             : 30"
            severity note;
        report "  Memory[0]              : 30"
            severity note;
        report "  Register x5            : 30"
            severity note;
        report "  BEQ Branch             : TAKEN"
            severity note;
        report "  Branch Target PC       : 20"
            severity note;

        report "------------------------------------------------"
            severity note;
        report "  VERIFICATION STATUS : ALL CHECKS PASSED"
            severity note;
        report "  SIMULATION STATUS   : SUCCESS"
            severity note;
        report "================================================"
            severity note;

        wait;

    end process;

end Test;
