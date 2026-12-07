onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /multicycle_tb/reset
add wave -noupdate /multicycle_tb/clock
add wave -noupdate -divider {Hex Display}
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/HEX_display/in0
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/HEX_display/in1
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/HEX_display/in2
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/HEX_display/in3
add wave -noupdate -divider {multicycle.v inputs}
add wave -noupdate /multicycle_tb/KEY
add wave -noupdate /multicycle_tb/SW
add wave -noupdate -divider {multicycle.v outputs}
add wave -noupdate /multicycle_tb/LEDG
add wave -noupdate /multicycle_tb/LEDR
add wave -noupdate /multicycle_tb/HEX0
add wave -noupdate /multicycle_tb/HEX1
add wave -noupdate /multicycle_tb/HEX2
add wave -noupdate /multicycle_tb/HEX3
add wave -noupdate /multicycle_tb/HEX4
add wave -noupdate /multicycle_tb/HEX5
add wave -noupdate /multicycle_tb/HEX6
add wave -noupdate /multicycle_tb/HEX7
add wave -noupdate -radix binary /multicycle_tb/DUT/IR
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/perf_counter
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/R2wire
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/R1wire
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/RF_block/k0
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/RF_block/k1
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/RF_block/k2
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/RF_block/k3
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/Control/state

add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/X1wire 
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/X2wire 
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/v0
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/v1
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/v2
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/v3
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/R2wire 
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/Control/t_index 

add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/k6
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/k10
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/T0/*
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/T1/*
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/T2/*
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/T3/*

TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {822674 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 227
configure wave -valuecolwidth 57
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1000
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {125 ns} {2625 ns}
