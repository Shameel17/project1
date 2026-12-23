transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

asim +access +r +m+floating_point_addsub  -L xil_defaultlib -L xbip_utils_v3_0_18 -L axi_utils_v2_0_14 -L xbip_pipe_v3_0_14 -L xbip_dsp48_wrapper_v3_0_8 -L mult_gen_v12_0_27 -L floating_point_v7_2_0 -L secureip -O5 xil_defaultlib.floating_point_addsub

do {floating_point_addsub.udo}

run 1000ns

endsim

quit -force
