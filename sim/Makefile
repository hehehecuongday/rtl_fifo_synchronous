QUESTA_BIN := /mnt/c/questasim64_10.7c/win64

TESTNAME ?= fifo
TB_NAME  ?= fifo_tb
RADIX    ?= decimal
WORK     := work
RUN_DIR  := runs/$(TB_NAME)
LOG      := $(RUN_DIR)/sim.log

.PHONY: all build run wave clean distclean

all: build run

build:
	$(QUESTA_BIN)/vlib.exe $(WORK)
	$(QUESTA_BIN)/vmap.exe work $(WORK)
	$(QUESTA_BIN)/vlog.exe -sv -f compile.f | tee compile.log

run:
	mkdir -p $(RUN_DIR)
				$(QUESTA_BIN)/vsim.exe -c -voptargs="+acc" work.$(TB_NAME) -do "log -r /*; run -all; quit" | tee $(LOG)
	@mv vsim.wlf $(RUN_DIR)/vsim.wlf 2>/dev/null || true

wave:
	cp $(RUN_DIR)/vsim.wlf /mnt/c/questasim64_10.7c/tmp_$(TB_NAME).wlf
	$(QUESTA_BIN)/vsim.exe -i -view "C:\questasim64_10.7c\tmp_$(TB_NAME).wlf" -do "add wave -r /*; wave zoom full; wm state . zoomed; view close Objects; view close Locals; view close Processes; view close Library" &

clean:
	rm -rf $(WORK) transcript *.log *.wlf vsim.dbg *.ini

distclean: clean
	rm -rf runs/