# Prints the functional coverage report after a UVM run (Questa).
# On EDA Playground: tick "Use run.do Tcl file" and paste this into run.do.
# Questa Starter has no covergroup license, so this does not run there.

# keep vsim alive when UVM calls $finish
onfinish stop
run -all
# functional coverage, bin by bin
coverage report -cvg -details
quit -f
