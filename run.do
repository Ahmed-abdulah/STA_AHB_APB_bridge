vlib work
vlog *.v
vlog -sv *.sv
vsim -voptargs=+acc tb_complete_system
run -all
