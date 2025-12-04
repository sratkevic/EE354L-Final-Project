//////////////////////////////////////////////////////////////////////////////////
// Author:			Genevieve Kuhn and Sarah Ratkevic
// Create Date:   11/15/2025
// File Name:		ee354_connect_four.v
// Description: 
//      2 player game of Connect 4 on a 7x7 board
//      
//           -------------------------------
//   row 6  | C43 |   |   |   |   |   | C49 |
//   row 5  | C36 |   |   |   |   |   | C42 |
//   row 4  | C29 |   |   |   |   |   | C35 |
//   row 3  | C22 |   |   |   |   |   | C28 |
//   row 2  | C15 |   |   |   |   |   | C21 |
//   row 1  | C8  |   |   |   |   |   | C14 |
//   row 0  | C1  |   |   |   |   |   | C7  |
//           -------------------------------
// columns:    0    1   2   3   4   5   6
//
//
//
// Revision: 		
// Additional Comments:  
//////////////////////////////////////////////////////////////////////////////////

module connect_four(
    input        Clk,
    input        Reset,
    input        Start,
    input        Ack,
    input        BInput, //BInput = when the user uses the button to enter the column (switch) they picked
    input  [6:0] switchflipped, //the switch that the user flips 
    output       q_I,
    output       q_UserPlays,
    output       q_CheckMove,
    output       q_CheckWinV,
    output       q_CheckWinH,
    output       q_CheckWinD1,
    output       q_CheckWinD2,
    output       q_GameOver,
    output reg   Win,  //flag for when a win is found
    output reg [1:0] WhoWon, //will store the winning player when a win is found (00=not determined yet or tie)(01=red won)(10=yellow won)
    output [2:0] RowOut,     // row of the last placed piece
    output [2:0] ColOut,     // column of the last placed piece
    output [1:0] CurrPlayer,  // current player (01=red, 10=yellow)
    //ADDED:
    output reg [97:0] board_flat // flattened board for display: 98 bits (row*7+col)*2 +:2
    ); 
	
	
 

    reg [1:0] board [6:0] [6:0]; //2D array, 7x7 board, each cell is 2bits
    //when a cell holds: 00=empty cell, 01=red placed a chip here, 10=yellow placed a chip here
    reg [2:0] ColumnPlacement, RowPlacement; //to store where the latest chip that has been place for checking win analysis
    reg [5:0] turn; //stores the turn we are on, max 49 turns total for a 7x7 board, even turns are red and odd are yellow (last turn == 48 == 110000)
    reg [1:0] player; // will store which player's turn it currently is based on the turn variable value we are on (01=red, 10=yellow)
    reg [2:0] columnfullness [6:0]; // each value within the array will store how many cells in a column have been filled so far, max in each column is 7 == 111
        // columnfullness[i] tells me how many cells in column i are filled already 
    integer stepsup, stepsupflag, inarow_cnt;    
    integer i, r, c; //for for loops   
    reg diag1_win, diag2_win; 

    


	// store current state
    reg [7:0] state;	
		
	localparam 	
	I               = 8'b00000001, 
    USERPLAYS       = 8'b00000010, 
    CHECKMOVE       = 8'b00000100, 
    CHECKWINVERT    = 8'b00001000,
    CHECKWINHORIZ   = 8'b00010000,
    CHECKWIND1      = 8'b00100000,
    CHECKWIND2      = 8'b01000000,
    GAMEOVER        = 8'b10000000, 
    UNK             = 8'bXXXXXXXX;
	
    assign {q_GameOver, q_CheckWinD2, q_CheckWinD1, q_CheckWinH, q_CheckWinV, q_CheckMove, q_UserPlays, q_I} = state;

    assign RowOut     = RowPlacement;
    assign ColOut     = ColumnPlacement;
    assign CurrPlayer = player;

    localparam
        empty   = 2'b00,
        Red     = 2'b01,
        Yellow  = 2'b10;

    reg  [2:0] col_idx;
    reg        valid_onehot;

    always @* begin
        valid_onehot = 1'b0;
        col_idx      = 3'd8;

        case (switchflipped)
            7'b0000001: begin col_idx = 3'd0; valid_onehot = 1'b1; end // column 0
            7'b0000010: begin col_idx = 3'd1; valid_onehot = 1'b1; end // column 1
            7'b0000100: begin col_idx = 3'd2; valid_onehot = 1'b1; end // column 2
            7'b0001000: begin col_idx = 3'd3; valid_onehot = 1'b1; end // column 3
            7'b0010000: begin col_idx = 3'd4; valid_onehot = 1'b1; end // column 4
            7'b0100000: begin col_idx = 3'd5; valid_onehot = 1'b1; end // column 5
            7'b1000000: begin col_idx = 3'd6; valid_onehot = 1'b1; end // column 6
            default: begin
                //col_idx      = 3'd0;      // dummy value
                valid_onehot = 1'b0;      // invalid pattern
            end
        endcase
    end

    wire no_switch    = (switchflipped == 7'b0000000);
    wire exactly_one  = valid_onehot & ~no_switch;
    wire multi_switch = ~valid_onehot & ~no_switch;
	integer bi;
	//ADDED:
	// initialize board_flat combinationally from board array
    
    always @(*) begin
        // pack with index = row*7 + col, row 0 is LSB group
        bi = 0;
        board_flat = 98'd0;
        for (r = 0; r < 7; r = r + 1) begin
            for (c = 0; c < 7; c = c + 1) begin
                board_flat[(r*7 + c)*2 +: 2] = board[6-r][c];
            end
        end
    end

    // NSL AND SM
	always @ (posedge Clk, posedge Reset)
	begin 
		if(Reset) 
		  begin
			state <= I;
			ColumnPlacement <= 3'bx; 
            RowPlacement <= 3'bx;
            turn <= 6'b0;
            player <= 2'bx;
            Win <= 1'b0;		
            stepsup <= 0;
            stepsupflag <= 0;
            inarow_cnt <= 0;
            WhoWon <= 2'b00;

            // clear column fullness
            for (i = 0; i < 7; i = i + 1) begin
                columnfullness[i] <= 3'd0;
            end

            // clear board
            for (r = 0; r < 7; r = r + 1) begin
                for (c = 0; c < 7; c = c + 1) begin
                    board[r][c] <= empty;
                end
            end


		  end
		else				
				case(state)	
					I:
					begin
                        if (Start) begin
                            state <= USERPLAYS;
                            Win <= 0;
                            turn <= 0;
                            player <= Red;


                            // clear column fullness
                            for (i = 0; i < 7; i = i + 1) begin
                                columnfullness[i] <= 3'd0;
                            end

                            // clear board
                            for (r = 0; r < 7; r = r + 1) begin
                                for (c = 0; c < 7; c = c + 1) begin
                                    board[r][c] <= empty;
                                end
                            end
                        end
                    end

                    USERPLAYS:
                    begin
                        // display which players turn it is and direct them to pick a column (flip a switch) and lock it in with the button
                        //get input from switches
                        if (BInput) begin
                            state <= CHECKMOVE;
                            ColumnPlacement <= col_idx;
                        end

                    end

                    CHECKMOVE:
                    begin
                        if (multi_switch || no_switch) begin
                            state <= USERPLAYS;
                            //invalid selection, cannot flip more than 1 column or flip no switches, user must repick a column
                            //display that it was an invalid selection and that the player must pick a new column
                        end
                        else if (exactly_one) begin
                            if (columnfullness[ColumnPlacement] == 7) begin
                                state <= USERPLAYS;
                                // the column the user picked is full, user must repick a column
                                //display that it was an invalid selection and that the player must pick a new column
                            end
                            else begin // the column the user picked is not full, their chip can be placed there
                                state <= CHECKWINVERT; // now we need to check if there are any wins from the new placement
                                RowPlacement <= columnfullness[ColumnPlacement]; // we know what row the chip will be placed
                                columnfullness[ColumnPlacement] <= columnfullness[ColumnPlacement] + 1; //increase the count of values in that column by 1
                                board[columnfullness[ColumnPlacement]][ColumnPlacement] <= player; //filling that cell in the board with the player that placed it
                            end

                        end

                    end

                    CHECKWINVERT:
                    begin 
                        //----------------------------check vertical -----------------------------------------------------------------
                            
                        if (turn < 6) begin // not enough turns have happened for any win to be possible
                            state <= USERPLAYS;
                            if (player == Red) begin //switch player
                                player <= Yellow;
                            end else begin
                                player <= Red;
                            end
                            turn <= turn + 1;
                            //add any other variables if needed
                        end else begin 
                            // just check if board[row][col] and 3 below it are all the same player in one if statement 
                            if (RowPlacement < 3) begin
                                // the chip is not high enough in the column for a win to be vertical in this column
                                state <= CHECKWINHORIZ;
                            end else begin
                                if ((board[RowPlacement][ColumnPlacement] == player) &&
                                    (board[RowPlacement - 1][ColumnPlacement] == player) &&
                                    (board[RowPlacement - 2][ColumnPlacement] == player) &&
                                    (board[RowPlacement - 3][ColumnPlacement] == player)) begin
                                        //win found
                                        state <= GAMEOVER;
                                        Win <= 1;
                                        WhoWon <= player;
                                    end else begin
                                        state <= CHECKWINHORIZ;
                                    end
                            end
                        end
                    end

                    CHECKWINHORIZ:
                    begin
                        if (RowPlacement == 0) begin 
                        end 

                        // ---------------------check horizontal ------------------------------------------
                        // a row has indexes 0-6, if 0-3, 1-4, 2-5, or 3-6 are all the same color then there is 4 in a row
                        // if statements checking all possible combos to get a win horizontally: 
                        if ((board[RowPlacement][0] == player) && (board[RowPlacement][1] == player) && (board[RowPlacement][2] == player) && (board[RowPlacement][3] == player)) begin
                            state <= GAMEOVER;
                            Win <= 1;
                            WhoWon <= player;
                        end else if ((board[RowPlacement][1] == player) && (board[RowPlacement][2] == player) && (board[RowPlacement][3] == player) && (board[RowPlacement][4] == player)) begin
                            state <= GAMEOVER;
                            Win <= 1;
                            WhoWon <= player;
                        end else if ((board[RowPlacement][2] == player) && (board[RowPlacement][3] == player) && (board[RowPlacement][4] == player) && (board[RowPlacement][5] == player)) begin
                            state <= GAMEOVER;
                            Win <= 1;
                            WhoWon <= player;
                        end else if ((board[RowPlacement][3] == player) && (board[RowPlacement][4] == player) && (board[RowPlacement][5] == player) && (board[RowPlacement][6] == player)) begin
                            state <= GAMEOVER;
                            Win <= 1;
                            WhoWon <= player;
                        end else begin // no win found in horizontal, check the first diagonal way
                            state <= CHECKWIND1;
                        end

                    end

                    CHECKWIND1:
                    begin
                        // ---------- check 1st diagonal "\" (top-left to bottom-right) ----------
                        // We scan all rows r=0..6, and compute column c so that (r,c) lies on the
                        // same "\" diagonal as (RowPlacement, ColumnPlacement):
                        //    r - RowPlacement = c - ColumnPlacement  =>  c = ColumnPlacement + (r - RowPlacement)

                        inarow_cnt = 0;
                        diag1_win  = 1'b0;

                        for (r = 0; r < 7; r = r + 1) begin
                            c = ColumnPlacement + (r - RowPlacement);

                            if ((c >= 0) && (c < 7)) begin
                                if (board[r][c] == player) begin
                                    inarow_cnt = inarow_cnt + 1;
                                    if (inarow_cnt >= 4) begin
                                        diag1_win = 1'b1;
                                    end
                                end else begin
                                    inarow_cnt = 0;
                                end
                            end
                        end

                        if (diag1_win) begin
                            state  <= GAMEOVER;
                            Win    <= 1'b1;
                            WhoWon <= player;
                        end else begin
                            // no "\" win, go check "/" diagonal
                            state <= CHECKWIND2;
                        end
                    end

                    CHECKWIND2:
                    begin
                        // ---------- check 2nd diagonal "/" (top-right to bottom-left) ----------
                        // Here r - RowPlacement = -(c - ColumnPlacement),
                        // so c = ColumnPlacement - (r - RowPlacement)

                        inarow_cnt = 0;
                        diag2_win  = 1'b0;

                        for (r = 0; r < 7; r = r + 1) begin
                            c = ColumnPlacement - (r - RowPlacement);

                            if ((c >= 0) && (c < 7)) begin
                                if (board[r][c] == player) begin
                                    inarow_cnt = inarow_cnt + 1;
                                    if (inarow_cnt >= 4) begin
                                        diag2_win = 1'b1;
                                    end
                                end else begin
                                    inarow_cnt = 0;
                                end
                            end
                        end

                        if (diag2_win) begin
                            // found "/" diagonal win
                            state  <= GAMEOVER;
                            Win    <= 1'b1;
                            WhoWon <= player;
                        end else begin
                            // no diagonal win; either tie or continue
                            if (turn == 48) begin
                                // 49th move (0..48) and no winner => tie
                                state  <= GAMEOVER;
                                Win    <= 1'b0;
                                WhoWon <= 2'b00; // tie
                            end else begin
                                state <= USERPLAYS;
                                if (player == Red)
                                    player <= Yellow;
                                else
                                    player <= Red;
                                turn <= turn + 1;
                            end
                        end
                    end


                    GAMEOVER:
                    begin
                        // display who won or if it was a tie (if win != 1 and we reach this state then it is a tie otherwise its a win)
                        // WhoWon stores which player won (if 0 then it was a tie) 
                        // ask if they want to play again
                        
                        if (Ack) begin
                            state <= I;
                        end
                    end

                    default:		
						state <= UNK;
				endcase
    end
endmodule