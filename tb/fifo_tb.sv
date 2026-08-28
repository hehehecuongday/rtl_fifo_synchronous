module fifo_tb;

  localparam DATA_WIDTH = 8;
  localparam DEPTH      = 8;

  logic clk, resetn, wr_en, rd_en;
  logic [DATA_WIDTH-1:0] wr_data, rd_data;
  logic full, empty;
  logic [$clog2(DEPTH):0] count;

  int pass_cnt = 0;
  int fail_cnt = 0;

  fifo #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) dut (.*);

  // Golden model
  bit [DATA_WIDTH-1:0] model_q[$];

  always #5 clk = ~clk;

  // Scoreboard: ch?y song song m?i clock edge
  always @(posedge clk) begin
    if (resetn) begin
      if (wr_en && (model_q.size() < DEPTH))
        model_q.push_back(wr_data);
      if (rd_en && (model_q.size() > 0)) begin
        automatic bit [DATA_WIDTH-1:0] expected = model_q.pop_front();
        #1; // d?i rd_data c?p nh?t xong (non-blocking) tru?c khi so sánh
        if (rd_data !== expected) begin
          $display("[FAIL] time=%0t rd_data=%h expected=%h", $time, rd_data, expected);
          fail_cnt++;
        end else begin
          pass_cnt++;
        end
      end
    end
  end

  task automatic do_write(input [DATA_WIDTH-1:0] data);
    wr_en = 1; wr_data = data; rd_en = 0;
    @(posedge clk);
    wr_en = 0;
  endtask

  task automatic do_read();
    rd_en = 1; wr_en = 0;
    @(posedge clk);
    rd_en = 0;
  endtask

  initial begin
    clk = 0; resetn = 0; wr_en = 0; rd_en = 0; wr_data = 0;
    #12 resetn = 1;

    // Test 1: ghi A,B,C r?i d?c ra, ki?m tra dúng th? t?
    do_write(8'hAA);
    do_write(8'hBB);
    do_write(8'hCC);
    do_read();
    do_read();
    do_read();

    // Test 2: d?c khi r?ng (no-op)
    do_read();

    // Test 3: ghi d?y DEPTH l?n
    for (int i = 0; i < DEPTH; i++) do_write(i);
    // ghi thêm khi dã full -> ph?i b? discard
    do_write(8'hFF);

    // Test 4: d?c h?t ra
    for (int i = 0; i < DEPTH; i++) do_read();

    // Test 5: simultaneous read/write khi có 1 ph?n t?
    do_write(8'h11);
    wr_en = 1; wr_data = 8'h22; rd_en = 1;
    @(posedge clk);
    wr_en = 0; rd_en = 0;
    do_read();

    #20;
    $display("==================================");
    $display("PASS = %0d, FAIL = %0d", pass_cnt, fail_cnt);
    $display("==================================");
    $finish;
  end

endmodule
