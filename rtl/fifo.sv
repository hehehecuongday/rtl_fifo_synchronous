module fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH      = 8
) (
    input  logic                    clk,
    input  logic                    resetn,
    input  logic                    wr_en,
    input  logic [DATA_WIDTH-1:0]   wr_data,
    input  logic                    rd_en,
    output logic [DATA_WIDTH-1:0]   rd_data,
    output logic                    full,
    output logic                    empty,
    output logic [$clog2(DEPTH):0]  count
);

  logic [DATA_WIDTH-1:0] fifo_mem [DEPTH-1:0];
  logic [$clog2(DEPTH):0] wr_pt, rd_pt;

  always_ff @(posedge clk) begin
    if (resetn == 1'b0) begin
      wr_pt <= 0;
      rd_pt <= 0;
      count <= 0;
    end
    else begin
      case ({wr_en, rd_en})
        2'b10: begin
          if (!full) begin
            wr_pt <= (wr_pt == DEPTH-1) ? '0 : wr_pt + 1;
            count <= count + 1;
            fifo_mem[wr_pt] <= wr_data;
          end
        end

2'b01: begin
          if (!empty) begin
            rd_pt   <= (rd_pt == DEPTH-1) ? '0 : rd_pt + 1;
            count   <= count - 1;
            rd_data <= fifo_mem[rd_pt];
          end
        end

        2'b11: begin
          if (!full && !empty) begin
            wr_pt <= (wr_pt == DEPTH-1) ? '0 : wr_pt + 1;
            rd_pt <= (rd_pt == DEPTH-1) ? '0 : rd_pt + 1;
            fifo_mem[wr_pt] <= wr_data;
            rd_data <= fifo_mem[rd_pt];
          end
          else if (full && !empty) begin
            rd_pt   <= (rd_pt == DEPTH-1) ? '0 : rd_pt + 1;
            count   <= count - 1;
            rd_data <= fifo_mem[rd_pt];
          end
          else if (!full && empty) begin
            wr_pt <= (wr_pt == DEPTH-1) ? '0 : wr_pt + 1;
            count <= count + 1;
            fifo_mem[wr_pt] <= wr_data;
          end
        end

        default: ;
      endcase
    end
  end

  assign empty = (count == 0);
  assign full  = (count == DEPTH);

endmodule
