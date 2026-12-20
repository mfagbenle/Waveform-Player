%% bin_to_capture.m
% Turns a player .bin into a fake "scope capture" that processQAM_current.m
% can load, plus a matching noise file. This checks the waveform files
% against the lab's own demodulator with no hardware at all.
%
% Then in processQAM_current.m point:
%   file_original   -> the matching player_files/<name>.mat
%   file_cap        -> sim_capture.mat
%   noise_file_name -> sim_noise.mat

clear; clc;

bin_file = 'player_files/4QAM_614p4Mbd_35Beta_1228p8MHz.bin';
fs = 4.9152e9;                       % the DAC's sample rate

fid = fopen(bin_file, 'r', 'ieee-le');
x = fread(fid, Inf, 'int16');
fclose(fid);
x = repmat(x / 32767, 4, 1);         % 4 loops = 16 frames, like the DAC playing it

Channel_1 = scope_struct(x, fs);
save('sim_capture.mat', 'Channel_1');

Channel_1 = scope_struct(1e-3 * randn(size(x)), fs);   % stand-in noise
save('sim_noise.mat', 'Channel_1');

fprintf('Wrote sim_capture.mat and sim_noise.mat (%d samples at %.4g GSa/s)\n', ...
    numel(x), fs/1e9);

function ch = scope_struct(y, fs)
% Same fields processQAM reads from a Keysight .mat capture.
ch.XInc        = 1/fs;
ch.YInc        = 1;
ch.YOrg        = 0;
ch.Data        = y;
ch.NumPoints   = numel(y);
ch.YDispOrigin = 0;
ch.YDispRange  = 2*max(abs(y));
end
