//////////////////////////////////////////////////////////////////////////////////
// Author:			Genevieve Kuhn and Sarah Ratkevic
// Create Date:   11/15/2025
// File Name:		ee354_connect_four_top.v
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

// Simple button debouncer:
// - synchronizes button to clk
// - waits until input is stable for 2^N cycles
// - then updates the debounced output

module debounce #(
    parameter integer N = 18       // ~10ms at 25MHz (2^18 ≈ 2.6e5)
)(
    input  wire clk,
    input  wire btn_in,
    output reg  btn_out
);
    reg btn_sync0 = 1'b0;
    reg btn_sync1 = 1'b0;
    reg [N-1:0] cnt = {N{1'b0}};

    always @(posedge clk) begin
        // 2FF synchronizer
        btn_sync0 <= btn_in;
        btn_sync1 <= btn_sync0;

        if (btn_sync1 == btn_out) begin
            // reset counter
            cnt <= {N{1'b0}};
        end else begin
            cnt <= cnt + 1'b1;
            if (&cnt) begin
                btn_out <= btn_sync1;
                cnt     <= {N{1'b0}};
            end
        end
    end
endmodule


// Tiny 5x7 font for uppercase letters and space
module font5x7 (
    input  wire [7:0] char,   // ASCII
    input  wire [2:0] row,    // 0..6
    output reg  [4:0] bits
);
    always @* begin
        bits = 5'b00000;
        case (char)
            "R": case (row)
                    0: bits = 5'b11110;
                    1: bits = 5'b10001;
                    2: bits = 5'b10001;
                    3: bits = 5'b11110;
                    4: bits = 5'b10100;
                    5: bits = 5'b10010;
                    6: bits = 5'b10001;
                 endcase
            "E": case (row)
                    0: bits = 5'b11111;
                    1: bits = 5'b10000;
                    2: bits = 5'b11110;
                    3: bits = 5'b10000;
                    4: bits = 5'b10000;
                    5: bits = 5'b10000;
                    6: bits = 5'b11111;
                 endcase
            "D": case (row)
                    0: bits = 5'b11110;
                    1: bits = 5'b10001;
                    2: bits = 5'b10001;
                    3: bits = 5'b10001;
                    4: bits = 5'b10001;
                    5: bits = 5'b10001;
                    6: bits = 5'b11110;
                 endcase
            "Y": case (row)
                    0: bits = 5'b10001;
                    1: bits = 5'b10001;
                    2: bits = 5'b01010;
                    3: bits = 5'b00100;
                    4: bits = 5'b00100;
                    5: bits = 5'b00100;
                    6: bits = 5'b00100;
                 endcase
            "L": case (row)
                    0: bits = 5'b10000;
                    1: bits = 5'b10000;
                    2: bits = 5'b10000;
                    3: bits = 5'b10000;
                    4: bits = 5'b10000;
                    5: bits = 5'b10000;
                    6: bits = 5'b11111;
                 endcase
            "O": case (row)
                    0: bits = 5'b01110;
                    1: bits = 5'b10001;
                    2: bits = 5'b10001;
                    3: bits = 5'b10001;
                    4: bits = 5'b10001;
                    5: bits = 5'b10001;
                    6: bits = 5'b01110;
                 endcase
            "W": case (row)
                    0: bits = 5'b10001;
                    1: bits = 5'b10001;
                    2: bits = 5'b10101;
                    3: bits = 5'b10101;
                    4: bits = 5'b10101;
                    5: bits = 5'b01010;
                    6: bits = 5'b01010;
                 endcase
            "I": case (row)
                    0: bits = 5'b01110;
                    1: bits = 5'b00100;
                    2: bits = 5'b00100;
                    3: bits = 5'b00100;
                    4: bits = 5'b00100;
                    5: bits = 5'b00100;
                    6: bits = 5'b01110;
                 endcase
            "N": case (row)
                    0: bits = 5'b10001;
                    1: bits = 5'b11001;
                    2: bits = 5'b10101;
                    3: bits = 5'b10011;
                    4: bits = 5'b10001;
                    5: bits = 5'b10001;
                    6: bits = 5'b10001;
                 endcase
            "S": case (row)
                    0: bits = 5'b01111;
                    1: bits = 5'b10000;
                    2: bits = 5'b10000;
                    3: bits = 5'b01110;
                    4: bits = 5'b00001;
                    5: bits = 5'b00001;
                    6: bits = 5'b11110;
                 endcase
            "T": case (row)
                    0: bits = 5'b11111;
                    1: bits = 5'b00100;
                    2: bits = 5'b00100;
                    3: bits = 5'b00100;
                    4: bits = 5'b00100;
                    5: bits = 5'b00100;
                    6: bits = 5'b00100;
                 endcase
            "G": case (row)
                    0: bits = 5'b01110;
                    1: bits = 5'b10001;
                    2: bits = 5'b10000;
                    3: bits = 5'b10111;
                    4: bits = 5'b10001;
                    5: bits = 5'b10001;
                    6: bits = 5'b01110;
                 endcase
            "A": case (row)
                    0: bits = 5'b01110;
                    1: bits = 5'b10001;
                    2: bits = 5'b10001;
                    3: bits = 5'b11111;
                    4: bits = 5'b10001;
                    5: bits = 5'b10001;
                    6: bits = 5'b10001;
                 endcase
            "M": case (row)
                    0: bits = 5'b10001;
                    1: bits = 5'b11011;
                    2: bits = 5'b10101;
                    3: bits = 5'b10101;
                    4: bits = 5'b10001;
                    5: bits = 5'b10001;
                    6: bits = 5'b10001;
                 endcase
            " ": bits = 5'b00000;
            default: bits = 5'b00000;
        endcase
    end
endmodule



module connect4_top(
    input  wire        CLK100MHZ,
    input  wire        btnU,    // reset / start
    input  wire        btnC,    // ack / submit / place chip
    input  wire        btnD,    // start game 
    input  wire [6:0]  sw,      // column selection (one-hot)

    output wire        vga_hs,
    output wire        vga_vs,
    output wire [3:0]  vga_r,
    output wire [3:0]  vga_g,
    output wire [3:0]  vga_b
);

    // Clock divider: 100 MHz to 25 MHz
    reg [1:0] clkdiv = 2'b00;
    always @(posedge CLK100MHZ) clkdiv <= clkdiv + 1'b1;
    wire pixclk = clkdiv[1];

    // Debounce buttons + generate single-clock pulses
    wire btnU_db;
    wire btnC_db;
    wire btnD_db;

    debounce #(18) dbU (.clk(pixclk), .btn_in(btnU), .btn_out(btnU_db));
    debounce #(18) dbC (.clk(pixclk), .btn_in(btnC), .btn_out(btnC_db));
    debounce #(18) dbD (.clk(pixclk), .btn_in(btnD), .btn_out(btnD_db));

    reg btnU_db_d = 1'b0;
    reg btnC_db_d = 1'b0;
    reg btnD_db_d = 1'b0;

    always @(posedge pixclk) begin
        btnU_db_d <= btnU_db;
        btnC_db_d <= btnC_db;
        btnD_db_d <= btnD_db;
    end

    wire btnU_pulse = btnU_db & ~btnU_db_d; // rising edge of debounced U
    wire btnC_pulse = btnC_db & ~btnC_db_d; // rising edge of debounced C
    wire btnD_pulse = btnD_db & ~btnD_db_d; // rising edge of debounced D

    // VGA timing counters
    reg [9:0] hcount = 0;
    reg [9:0] vcount = 0;

    always @(posedge pixclk) begin
        if (hcount == 799) begin
            hcount <= 10'd0;
            if (vcount == 524) vcount <= 10'd0;
            else vcount <= vcount + 1'b1;
        end else begin
            hcount <= hcount + 1'b1;
        end
    end

    assign vga_hs = ~((hcount >= 656) && (hcount < 752));
    assign vga_vs = ~((vcount >= 490) && (vcount < 492));

    wire visible = (hcount < 640) && (vcount < 480);

    // Instantiate game 
    wire [97:0] board_flat;
    wire [1:0] winner;
    wire q_I, q_UserPlays, q_CheckMove, q_CheckWinV, q_CheckWinH, q_CheckWinD1, q_CheckWinD2, q_GameOver;
    wire [2:0] RowOut, ColOut;
    wire [1:0] CurrPlayer;
    wire Win;

    connect_four game_inst (
        .Clk(pixclk),
        .Reset(btnU_db),
        .Start(btnD_pulse),
        .Ack(btnU_pulse),
        .BInput(btnC_pulse),
        .switchflipped(sw),

        .q_I(q_I),
        .q_UserPlays(q_UserPlays),
        .q_CheckMove(q_CheckMove),
        .q_CheckWinV(q_CheckWinV),
        .q_CheckWinH(q_CheckWinH),
        .q_CheckWinD1(q_CheckWinD1),
        .q_CheckWinD2(q_CheckWinD2),
        .q_GameOver(q_GameOver),

        .Win(Win),
        .WhoWon(winner),
        .RowOut(RowOut),
        .ColOut(ColOut),
        .CurrPlayer(CurrPlayer),

        .board_flat(board_flat)
    );

    // --- Board layout constants (same as your version) ---
    localparam CELL    = 60;
    localparam COLS    = 7;
    localparam ROWS    = 7;
    localparam BOARD_W = CELL * COLS;
    localparam BOARD_H = CELL * ROWS;
    localparam X0      = (640 - BOARD_W) / 2;
    localparam Y0      = (480 - BOARD_H) / 2;

    // --- Text overlay (bottom line) ---
    localparam MSG_SCALE      = 3;              // each font pixel is 3x3
    localparam MSG_CHAR_W     = 5 * MSG_SCALE;
    localparam MSG_CHAR_H     = 7 * MSG_SCALE;
    localparam MSG_MAX_CHARS  = 12;             // room for "YELLOW WINS"
    localparam MSG_X0         = 40;             // left margin for text
    localparam MSG_Y0         = 450;            // near bottom, under board

    reg  [7:0] msg_char;
    wire [4:0] msg_bits;
    wire [2:0] font_row;
    wire [2:0] font_col;
    wire       msg_pixel_on;
    wire       msg_region;

    font5x7 msg_font (
        .char(msg_char),
        .row(font_row),
        .bits(msg_bits)
    );

    assign msg_region =
        (vcount >= MSG_Y0) &&
        (vcount <  MSG_Y0 + MSG_CHAR_H) &&
        (hcount >= MSG_X0) &&
        (hcount <  MSG_X0 + MSG_CHAR_W * MSG_MAX_CHARS);

    wire [9:0] msg_local_x = hcount - MSG_X0;
    wire [9:0] msg_local_y = vcount - MSG_Y0;

    wire [3:0] msg_char_x = msg_local_x / MSG_CHAR_W;  // which character
    wire [4:0] msg_px_x   = msg_local_x % MSG_CHAR_W;
    wire [4:0] msg_px_y   = msg_local_y % MSG_CHAR_H;

    assign font_col = msg_px_x / MSG_SCALE; // 0..4
    assign font_row = msg_px_y / MSG_SCALE; // 0..6

    assign msg_pixel_on = msg_bits[4 - font_col]; // leftmost bit is bits[4]

    // Choose message text: "RED WINS", "YELLOW WINS", or "TIE GAME"
    always @* begin
        msg_char = " ";  // default

        if (q_GameOver) begin
            if (Win && winner == 2'b01) begin
                // "RED WINS" (8 chars)
                case (msg_char_x)
                    4'd0: msg_char = "R";
                    4'd1: msg_char = "E";
                    4'd2: msg_char = "D";
                    4'd3: msg_char = " ";
                    4'd4: msg_char = "W";
                    4'd5: msg_char = "I";
                    4'd6: msg_char = "N";
                    4'd7: msg_char = "S";
                    default: msg_char = " ";
                endcase
            end else if (Win && winner == 2'b10) begin
                // "YELLOW WINS" (11 chars, we have MSG_MAX_CHARS=12)
                case (msg_char_x)
                    4'd0: msg_char = "Y";
                    4'd1: msg_char = "E";
                    4'd2: msg_char = "L";
                    4'd3: msg_char = "L";
                    4'd4: msg_char = "O";
                    4'd5: msg_char = "W";
                    4'd6: msg_char = " ";
                    4'd7: msg_char = "W";
                    4'd8: msg_char = "I";
                    4'd9: msg_char = "N";
                    4'd10: msg_char = "S";
                    default: msg_char = " ";
                endcase
            end else begin
                // "TIE GAME" (8 chars)
                case (msg_char_x)
                    4'd0: msg_char = "T";
                    4'd1: msg_char = "I";
                    4'd2: msg_char = "E";
                    4'd3: msg_char = " ";
                    4'd4: msg_char = "G";
                    4'd5: msg_char = "A";
                    4'd6: msg_char = "M";
                    4'd7: msg_char = "E";
                    default: msg_char = " ";
                endcase
            end
        end
    end

    // pixel color logic (your existing board + debug drawing)
    reg [3:0] rc, gc, bc;
    integer cx, cy;
    integer local_x, local_y;
    integer dx, dy, dist2, R2;
    integer sw_idx;
    reg [2:0] cell_row, cell_col;
    reg [2:0] game_row;
    reg [1:0] cell_val;

    always @(*) begin
        // defaults
        rc = 4'd0; gc = 4'd0; bc = 4'd0;
        cell_row = 3'd0;
        cell_col = 3'd0;
        game_row = 3'd0;
        cell_val = 2'b00;

        if (!visible) begin
            rc = 4'd0; gc = 4'd0; bc = 4'd0;
        end else begin
            // board drawing
            if ((hcount >= X0) && (hcount < X0 + BOARD_W) &&
                (vcount >= Y0) && (vcount < Y0 + BOARD_H)) begin
                cell_col = (hcount - X0) / CELL;
                cell_row = (vcount - Y0) / CELL;
                game_row = 6 - cell_row;
                cell_val = board_flat[((game_row)*7 + cell_col)*2 +: 2];

                local_x = hcount - (X0 + cell_col * CELL);
                local_y = vcount - (Y0 + cell_row * CELL);

                // center
                cx = CELL/2;
                cy = CELL/2;
                dx = local_x - cx;
                dy = local_y - cy;
                dist2 = dx*dx + dy*dy;
                R2 = (CELL/2 - 6) * (CELL/2 - 6);

                if (dist2 < R2) begin
                    case (cell_val)
                        2'b01: begin rc = 4'hF; gc = 4'h0; bc = 4'h0; end // red
                        2'b10: begin rc = 4'hF; gc = 4'hF; bc = 4'h0; end // yellow
                        2'b00: begin rc = 4'h0; gc = 4'h0; bc = 4'h6; end // empty
                        default: begin rc = 4'h0; gc = 4'h0; bc = 4'h6; end
                    endcase
                end else begin
                    // blue board background and white grid lines
                    rc = 4'h1; gc = 4'h3; bc = 4'hC;
                    if ((local_x < 3) || (local_x > CELL-4) ||
                        (local_y < 3) || (local_y > CELL-4)) begin
                        rc = 4'hF; gc = 4'hF; bc = 4'hF;
                    end
                end
            end else begin
                // outside board background
                rc = 4'h1; gc = 4'h2; bc = 4'h3;
            end

            // Current player indicator  (off-board)
            // Region: x=160..200, y=0..40
            if (vcount < 20 && hcount >= 0) begin
                case (CurrPlayer)
                    2'b01: begin  // Red
                        rc = 4'hF; gc = 4'h0; bc = 4'h0;
                    end
                    2'b10: begin  // Yellow
                        rc = 4'hF; gc = 4'hF; bc = 4'h0;
                    end
                    default: begin
                        rc = 4'h0; gc = 4'h0; bc = 4'h0; // unknown / not started
                    end
                endcase
            end

            // --- WIN/TIE message overlay at bottom ---
            if (visible && q_GameOver && msg_region && msg_pixel_on) begin
                rc = 4'hF;
                gc = 4'hF;
                bc = 4'hF;
            end
        end
    end

    // Output the RGB values at the pixel clock
    reg [3:0] out_r, out_g, out_b;
    always @(posedge pixclk) begin
        out_r <= rc;
        out_g <= gc;
        out_b <= bc;
    end

    assign vga_r = out_r;
    assign vga_g = out_g;
    assign vga_b = out_b;

endmodule
