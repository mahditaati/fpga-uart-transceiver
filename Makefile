SRC   = $(wildcard src/*.v)
TESTS = OnePulser Freq_Divider Debouncer Transmitter Receiver UART UART_PC

.PHONY: test lint clean

test: $(addprefix build/,$(addsuffix .log,$(TESTS)))
	@for t in $(TESTS); do \
		if grep -q "ERROR" build/$$t.log || ! grep -Eq "finished.*errors ?= ?0$$" build/$$t.log; then \
			echo "FAIL $$t"; fail=1; \
		else \
			echo "ok   $$t"; \
		fi; \
	done; exit $${fail:-0}

build/%.log: tb/%_tb.v $(SRC) | build
	iverilog -g2012 -Wall -o build/$* $(SRC) $<
	vvp -n build/$* > $@

lint:
	verilator --lint-only -Wall -Wno-SYNCASYNCNET --top-module UART $(SRC)

build:
	mkdir -p build

clean:
	rm -rf build
