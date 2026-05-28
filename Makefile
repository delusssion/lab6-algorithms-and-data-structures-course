SCRIPT = task24.sh
TESTS  = tests.sh

run: $(SCRIPT)
	chmod +x $(SCRIPT)
	./$(SCRIPT) txt result.txt .

run_tests: $(TESTS)
	chmod +x $(SCRIPT) $(TESTS)
	./$(TESTS)

clean:
	rm -f result.txt
