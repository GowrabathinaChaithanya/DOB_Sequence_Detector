module dob_mealy_detector (
    input  wire clk,
    input  wire rst_n,      
    input  wire din,        // Serial input bitstream
    output reg  detected    
);

    // State encoding 
    localparam [4:0] S0  = 5'd0,  S1  = 5'd1,  S2  = 5'd2,  S3  = 5'd3,  S4  = 5'd4,
                     S5  = 5'd5,  S6  = 5'd6,  S7  = 5'd7,  S8  = 5'd8,  S9  = 5'd9,
                     S10 = 5'd10, S11 = 5'd11, S12 = 5'd12, S13 = 5'd13, S14 = 5'd14,
                     S15 = 5'd15, S16 = 5'd16, S17 = 5'd17, S18 = 5'd18, S19 = 5'd19;

    reg [4:0] state, next_state;

    // Sequential state register
    always @(posedge clk) begin
        if (!rst_n)
            state <= S0;
        else
            state <= next_state;
    end

    // Next-state and Mealy output combinational logic for 0111_10010_11111010110
    always @(*) begin
        detected = 1'b0; // Default output

        case (state)
            // Month: 0111
            S0:  next_state = (din == 1'b0) ? S1  : S0;
            S1:  next_state = (din == 1'b1) ? S2  : S1;
            S2:  next_state = (din == 1'b1) ? S3  : S1;
            S3:  next_state = (din == 1'b1) ? S4  : S1;

            // Day: 10010
            S4:  next_state = (din == 1'b1) ? S5  : S1;
            S5:  next_state = (din == 1'b0) ? S6  : S0;
            S6:  next_state = (din == 1'b0) ? S7  : S2;
            S7:  next_state = (din == 1'b1) ? S8  : S1;
            S8:  next_state = (din == 1'b0) ? S9  : S3;

            // Year: 11111010110
            S9:  next_state = (din == 1'b1) ? S10 : S1;
            S10: next_state = (din == 1'b1) ? S11 : S1;
            S11: next_state = (din == 1'b1) ? S12 : S1;
            S12: next_state = (din == 1'b1) ? S13 : S1;
            S13: next_state = (din == 1'b1) ? S14 : S1;
            S14: next_state = (din == 1'b0) ? S15 : S0;
            S15: next_state = (din == 1'b1) ? S16 : S1;
            S16: next_state = (din == 1'b0) ? S17 : S3;
            S17: next_state = (din == 1'b1) ? S18 : S1;
            S18: next_state = (din == 1'b1) ? S19 : S1;

            // Final bit (0) check + overlapping transition
            S19: begin
                if (din == 1'b0) begin
                    detected   = 1'b1; // Sequence matched!
                    next_state = S1;   // Overlapping: trailing '0' starts a new sequence
                end else begin
                    next_state = S4;   // '0111' is still matched at the tail
                end
            end

            default: next_state = S0;
        endcase
    end

endmodule
