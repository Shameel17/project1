transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

vlib work
vlib riviera/xbip_utils_v3_0_18
vlib riviera/axi_utils_v2_0_14
vlib riviera/xbip_pipe_v3_0_14
vlib riviera/xbip_dsp48_wrapper_v3_0_8
vlib riviera/mult_gen_v12_0_27
vlib riviera/floating_point_v7_2_0
vlib riviera/xil_defaultlib

vmap xbip_utils_v3_0_18 riviera/xbip_utils_v3_0_18
vmap axi_utils_v2_0_14 riviera/axi_utils_v2_0_14
vmap xbip_pipe_v3_0_14 riviera/xbip_pipe_v3_0_14
vmap xbip_dsp48_wrapper_v3_0_8 riviera/xbip_dsp48_wrapper_v3_0_8
vmap mult_gen_v12_0_27 riviera/mult_gen_v12_0_27
vmap floating_point_v7_2_0 riviera/floating_point_v7_2_0
vmap xil_defaultlib riviera/xil_defaultlib

vcom -work xbip_utils_v3_0_18  -93  -incr \
"../../../ipstatic/hdl/xbip_utils_v3_0_rfs.vhd" \

vcom -work axi_utils_v2_0_14  -93  -incr \
"../../../ipstatic/hdl/axi_utils_v2_0_rfs.vhd" \

vcom -work xbip_pipe_v3_0_14  -93  -incr \
"../../../ipstatic/hdl/xbip_pipe_v3_0_rfs.vhd" \

vcom -work xbip_dsp48_wrapper_v3_0_8  -93  -incr \
"../../../ipstatic/hdl/xbip_dsp48_wrapper_v3_0_rfs.vhd" \

vcom -work mult_gen_v12_0_27  -93  -incr \
"../../../ipstatic/hdl/mult_gen_v12_0_rfs.vhd" \

vcom -work floating_point_v7_2_0  -93  -incr \
"../../../ipstatic/hdl/floating_point_v7_2_rfs.vhd" \

vcom -work xil_defaultlib  -93  -incr \
"../../../../project_2.gen/sources_1/ip/floating_point_addsub/sim/floating_point_addsub.vhd" \


