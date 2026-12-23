vlib modelsim_lib/work
vlib modelsim_lib/msim

vlib modelsim_lib/msim/xbip_utils_v3_0_18
vlib modelsim_lib/msim/axi_utils_v2_0_14
vlib modelsim_lib/msim/xbip_pipe_v3_0_14
vlib modelsim_lib/msim/xbip_dsp48_wrapper_v3_0_8
vlib modelsim_lib/msim/mult_gen_v12_0_27
vlib modelsim_lib/msim/floating_point_v7_2_0
vlib modelsim_lib/msim/xil_defaultlib

vmap xbip_utils_v3_0_18 modelsim_lib/msim/xbip_utils_v3_0_18
vmap axi_utils_v2_0_14 modelsim_lib/msim/axi_utils_v2_0_14
vmap xbip_pipe_v3_0_14 modelsim_lib/msim/xbip_pipe_v3_0_14
vmap xbip_dsp48_wrapper_v3_0_8 modelsim_lib/msim/xbip_dsp48_wrapper_v3_0_8
vmap mult_gen_v12_0_27 modelsim_lib/msim/mult_gen_v12_0_27
vmap floating_point_v7_2_0 modelsim_lib/msim/floating_point_v7_2_0
vmap xil_defaultlib modelsim_lib/msim/xil_defaultlib

vcom -work xbip_utils_v3_0_18  -93  \
"../../../ipstatic/hdl/xbip_utils_v3_0_rfs.vhd" \

vcom -work axi_utils_v2_0_14  -93  \
"../../../ipstatic/hdl/axi_utils_v2_0_rfs.vhd" \

vcom -work xbip_pipe_v3_0_14  -93  \
"../../../ipstatic/hdl/xbip_pipe_v3_0_rfs.vhd" \

vcom -work xbip_dsp48_wrapper_v3_0_8  -93  \
"../../../ipstatic/hdl/xbip_dsp48_wrapper_v3_0_rfs.vhd" \

vcom -work mult_gen_v12_0_27  -93  \
"../../../ipstatic/hdl/mult_gen_v12_0_rfs.vhd" \

vcom -work floating_point_v7_2_0  -93  \
"../../../ipstatic/hdl/floating_point_v7_2_rfs.vhd" \

vcom -work xil_defaultlib  -93  \
"../../../../project_2.gen/sources_1/ip/floating_point_addsub/sim/floating_point_addsub.vhd" \


