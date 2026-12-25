vlib work
vlog -sv enum_pkg.sv Uart_classes.sv uart_tx.v UART_TX_TB.sv +cover -covercells
vsim -voptargs=+accs work.Uart_TX_TB -cover
do wave.do
coverage save -onexit cov.ucdb
run -all

coverage report -cvg -details -output functional_coverage.txt
coverage report -code bcesft -details -output all_code_coverage.txt
coverage report -code s -details -output line_coverage.txt
coverage report -code t -details -output toggle_coverage.txt
coverage report -code f -details -output fsm_coverage.txt
coverage report -code b -details -output branch_coverage.txt
coverage report -code c -details -output condition_coverage.txt
coverage report -code e -details -output expression_coverage.txt