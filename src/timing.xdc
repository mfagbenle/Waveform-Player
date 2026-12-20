# Board pins (from htg_zrf8_pins.xdc)
set_property PACKAGE_PIN D10  [get_ports I2C_RST_N_PL]
set_property IOSTANDARD LVCMOS33 [get_ports I2C_RST_N_PL]
set_property PACKAGE_PIN AV13 [get_ports SI5341_CLK_RST_N]
set_property PACKAGE_PIN AF15 [get_ports SI5341_CLK_SYNC_N]
set_property PACKAGE_PIN AV15 [get_ports SI5341_CLK_FDEC]
set_property PACKAGE_PIN AW16 [get_ports SI5341_CLK_FINC]
set_property IOSTANDARD LVCMOS18 [get_ports {SI5341_CLK_RST_N SI5341_CLK_SYNC_N SI5341_CLK_FDEC SI5341_CLK_FINC}]

# The ARM side and the DAC side run on unrelated clocks
set_clock_groups -asynchronous \
    -group [get_clocks -include_generated_clocks -of_objects [get_pins -hier -filter {NAME =~ */pl_clk0}]] \
    -group [get_clocks -include_generated_clocks -of_objects [get_pins -hier -filter {NAME =~ */clk_dac0}]]
