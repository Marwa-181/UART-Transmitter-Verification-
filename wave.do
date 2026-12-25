onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix binary /Uart_TX_TB/clk_period
add wave -noupdate -radix binary /Uart_TX_TB/clk
add wave -noupdate -radix binary /Uart_TX_TB/rst_n
add wave -noupdate -color {Violet Red} -radix binary /Uart_TX_TB/tx_start
add wave -noupdate -radix binary /Uart_TX_TB/data_in
add wave -noupdate -radix binary /Uart_TX_TB/parity_en
add wave -noupdate -radix binary /Uart_TX_TB/even_parity
add wave -noupdate -radix binary /Uart_TX_TB/tx
add wave -noupdate -color Gold -radix binary /Uart_TX_TB/tx_busy
add wave -noupdate -radix binary /Uart_TX_TB/passed_tests
add wave -noupdate -radix binary /Uart_TX_TB/failed_tests
add wave -noupdate -radix binary /Uart_TX_TB/stim
add wave -noupdate -radix binary /Uart_TX_TB/cg
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {761425 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {761340 ns} {762340 ns}
