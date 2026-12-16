#****************************************************************************
#
# SPDX-License-Identifier: MIT-0
# SPDX-FileCopyrightText: Copyright (C) 2025 Altera Corporation
#
#****************************************************************************
#
# Sample SDC for Agilex GHRD.
#
#****************************************************************************

set_time_format -unit ns -decimal_places 3

# 100MHz board input clock. The EMIF reference clock is constrained by the
# HPS EMIF IP generated SDC.
create_clock -name MAIN_CLOCK -period 10 [get_ports fpga_clk_100]

create_clock -name PCS_CLOCK -period 8 [get_ports enet_refclk]
set_false_path -from [get_registers {soc_inst|hps_mge|hps_to_mge_gmii_adapter_1|hps_to_mge_gmii_adapter_inst|u_hps_to_mge_gmii_adapter_core|u_csr|ctrl}] -to [get_registers {soc_inst|hps_mge|hps_to_mge_gmii_adapter_1|hps_to_mge_gmii_adapter_inst|u_hps_to_mge_gmii_adapter_core|missalign}]
set_false_path -from [get_registers {soc_inst|hps_mge|hps_to_mge_gmii_adapter_2|hps_to_mge_gmii_adapter_inst|u_hps_to_mge_gmii_adapter_core|u_csr|ctrl}] -to [get_registers {soc_inst|hps_mge|hps_to_mge_gmii_adapter_2|hps_to_mge_gmii_adapter_inst|u_hps_to_mge_gmii_adapter_core|missalign}]

# sourcing JTAG related SDC
source ./jtag.sdc


# FPGA IO port constraints
set_false_path -from [get_ports {fpga_button_pio[0]}] -to *
set_false_path -from [get_ports {fpga_button_pio[1]}] -to *
set_false_path -from [get_ports {fpga_button_pio[2]}] -to *
set_false_path -from [get_ports {fpga_button_pio[3]}] -to *
set_false_path -from [get_ports {fpga_dipsw_pio[0]}] -to *
set_false_path -from [get_ports {fpga_dipsw_pio[1]}] -to *
set_false_path -from [get_ports {fpga_dipsw_pio[2]}] -to *
set_false_path -from [get_ports {fpga_dipsw_pio[3]}] -to *
set_false_path -from * -to [get_ports {fpga_led_pio[0]}]
set_false_path -from * -to [get_ports {fpga_led_pio[1]}]
set_false_path -from * -to [get_ports {fpga_led_pio[2]}]
set_false_path -from * -to [get_ports {fpga_led_pio[3]}]

set_output_delay -clock MAIN_CLOCK 5 [get_ports {fpga_led_pio[0]}] -add_delay
set_output_delay -clock MAIN_CLOCK 5 [get_ports {fpga_led_pio[1]}] -add_delay
set_output_delay -clock MAIN_CLOCK 5 [get_ports {fpga_led_pio[2]}] -add_delay
set_output_delay -clock MAIN_CLOCK 5 [get_ports {fpga_led_pio[3]}] -add_delay


set_max_skew -to [get_ports "emac2_mdc"] 2
set_max_skew -to [get_ports "emac2_mdio"] 2

set_false_path -from * -to [ get_ports emac1_phy_rst_n ]
set_output_delay -clock MAIN_CLOCK 5 [ get_ports emac1_phy_rst_n ] -add_delay
set_false_path -from * -to [ get_ports emac2_phy_rst_n ]
set_output_delay -clock MAIN_CLOCK 5 [ get_ports emac2_phy_rst_n ] -add_delay

# The MGE PCS tx_clkout and rx_clkout clocks are created by the transceiver
# native IP generated SDC.

set_clock_groups -asynchronous -group [get_clocks {*tx_clkout*}] -group [get_clocks {*rx_clkout*}]


set_false_path -from [get_ports {fpga_reset_n}] -to *

set_false_path -from * -to {soc_inst|rst_controller_*altera_reset_synchronizer_int_chain[1]}


