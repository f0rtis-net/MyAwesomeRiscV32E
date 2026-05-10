all_tests:	
	verilator --binary -j 0 --timing -Wall \
		rtl/rv32e_pkg.sv rtl/alu.sv tb/tb_alu.sv \
		--top-module tb_alu \
		-Mdir sim/obj_alu

	verilator --binary -j 0 --timing -Wall \
		rtl/rv32e_pkg.sv rtl/instruction_decoder.sv tb/tb_decoder.sv \
		--top-module tb_decoder \
		-Mdir sim/obj_decoder

	./sim/obj_alu/Vtb_alu
	./sim/obj_decoder/Vtb_decoder

clean:
	rm -r ./sim/*