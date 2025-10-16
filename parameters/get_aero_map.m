function aero_map = get_aero_map(cLA_base, cLA_peak, peak_width, peak_location)
delta = 0:0.1:80;
cLA = cLA_base + (cLA_peak-cLA_base)*gaussmf(delta,[peak_width peak_location]);

aero_map.delta = [-fliplr(delta(2:end)), delta];
aero_map.cLA_map   = [fliplr(cLA(2:end)), cLA];
aero_map.cDA_map = 1.35*ones(size(aero_map.cLA_map));
aero_map.AeroDistr_map = 0.53*ones(size(aero_map.cLA_map));
aero_map.type = 'steering_angle_map';
end
