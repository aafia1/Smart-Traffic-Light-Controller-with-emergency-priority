`timescale 1ns / 1ps

module tb_traffic;

    // Inputs
    reg clk;
    reg rstn;
    reg [3:0] ambulance; // [3]=West, [2]=South, [1]=East, [0]=North

    // Outputs
    wire [3:0] green;
    wire [3:0] yellow;
    wire [3:0] red;
    wire [3:0] blue;

    // Device Under Test (DUT) Connect karna
    traffic_fsm uut (
        .clk(clk),
        .rstn(rstn),
        .ambulance(ambulance),
        .green(green),
        .yellow(yellow),
        .red(red),
        .blue(blue)
    );

    // Clock Generation (Har 10ns baad tick karega)
    always begin
        clk = 0; #5;
        clk = 1; #5;
    end

    initial begin
        // -------------------------------------------------------
        // 1. SHURUAT (Initialization)
        // -------------------------------------------------------
        $display("========================================");
        $display("      TRAFFIC CONTROLLER TEST START      ");
        $display("========================================");
        
        rstn = 0;             // Reset dabaya
        ambulance = 4'b0000;  // Koi emergency nahi
        #20;                  // Thora wait kiya
        
        rstn = 1;             // Reset chhor diya
        $display("Status: Normal Cycle Started...");

        // -------------------------------------------------------
        // 2. NORMAL CYCLE CHECK (Wait for Green->Yellow->Red)
        // -------------------------------------------------------
        #300; // 300ns wait karein taake lights change hoti nazar aayein

        // -------------------------------------------------------
        // 3. CASE A: NORTH EMERGENCY (SW0)
        // -------------------------------------------------------
        $display("Test Case: NORTH Emergency Triggered");
        ambulance = 4'b0001;     // SW0 ON kar diya
        #100;                    // 100ns tak ON rakha
        
        // Is waqt Waveform mein North Green+Blue hona chahiye
        
        ambulance = 4'b0000;     // Switch OFF kiya
        $display("-> North Emergency Cleared.");
        #150;                    // Recovery time diya

        // -------------------------------------------------------
        // 4. CASE B: EAST EMERGENCY (SW1)
        // -------------------------------------------------------
        $display("Test Case: EAST Emergency Triggered");
        ambulance = 4'b0010;     // SW1 ON kar diya
        #100;

        // Is waqt Waveform mein East Green+Blue hona chahiye

        ambulance = 4'b0000;
        $display("-> East Emergency Cleared.");
        #150;

        // -------------------------------------------------------
        // 5. CASE C: SOUTH EMERGENCY (SW2)
        // -------------------------------------------------------
        $display("Test Case: SOUTH Emergency Triggered");
        ambulance = 4'b0100;     // SW2 ON kar diya
        #100;

        // Is waqt Waveform mein South Green+Blue hona chahiye

        ambulance = 4'b0000;
        $display("-> South Emergency Cleared.");
        #150;

        // -------------------------------------------------------
        // 6. CASE D: WEST EMERGENCY (SW3)
        // -------------------------------------------------------
        $display("Test Case: WEST Emergency Triggered");
        ambulance = 4'b1000;     // SW3 ON kar diya
        #100;

        // Is waqt Waveform mein West Green+Blue hona chahiye

        ambulance = 4'b0000;
        $display("-> West Emergency Cleared.");
        #150;

        // -------------------------------------------------------
        // 7. CASE E: CRASH TEST (PRIORITY CHECK)
        // -------------------------------------------------------
        $display("Test Case: COLLISION TEST (North + East ON)");
        
        // Yahan hum North aur East dono switches ek sath ON karenge
        ambulance = 4'b0011;     
        #100;
        
        // RESULT CHECK: Waveform mein dekhein ke sirf NORTH Green hai.
        // Kyunke North ki priority East se zyada hai.
        
        $display("-> Releasing North, Keeping East ON...");
        ambulance = 4'b0010;     // North band kiya, East abhi bhi ON hai
        #100;
        
        // RESULT CHECK: Ab East Green ho jana chahiye.

        ambulance = 4'b0000;     // Sab band
        $display("-> All Clear.");
        #200;

        $display("========================================");
        $display("           TEST COMPLETED               ");
        $display("========================================");
        $stop;
    end

endmodule