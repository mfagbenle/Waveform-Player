%% make_player_waveforms.m
% Makes the waveform player's measurement files from Ethan's symbols.
%
% For each format it writes two files into out_dir:
%   <name>.bin   1 MB for the FPGA:  sudo ./play <name>.bin
%   <name>.mat   the 'original' struct, for processQAM later
%
% The 1.2288 GHz carrier is built into the samples here; the FPGA just
% plays them. Each file holds 4 copies of one 16384-symbol frame, made
% circularly, so it loops with no glitch.
%
% Needs the Signal Processing Toolbox (rcosdesign, upfirdn).

clear; clc;

%% Settings
src_dir = 'AWG_signals';      % AWG waveform folder (the one with QAM/ and PSK/)
out_dir = 'player_files';

Fs   = 4.9152e9;              % DAC sample rate
fc   = Fs/4;                  % IF carrier: 1.2288 GHz
sps  = 8;                     % samples per symbol
Rs   = Fs/sps;                % symbol rate: 614.4 MBd
beta = 0.35;                  % RRC roll-off
span = 32;                    % RRC filter length, in symbols
N    = 524288;                % samples per file = 1 MB of int16

formats = {
    '4QAM',  'QAM/4QAM_512Mbd_35Beta_10000MHz.mat'
    '16QAM', 'QAM/16QAM_512Mbd_35Beta_10000MHz.mat'
    '2QAM',  'QAM/2QAM_512Mbd_35Beta_10000MHz.mat'
    '8PSK',  'PSK/8PSK_512Mbd_35Beta_10000MHz.mat'
    '32QAM', 'QAM/32QAM_512Mbd_35Beta_10000MHz.mat'
    '64QAM', 'QAM/64QAM_512Mbd_35Beta_10000MHz.mat'
    };

%% Make the files
if ~exist(out_dir, 'dir'), mkdir(out_dir); end
h = rcosdesign(beta, span, sps, 'sqrt').';    % pulse-shaping filter (column)

for k = 1:size(formats, 1)
    S = load(fullfile(src_dir, formats{k,2}));
    original = S.original;
    txsym  = double(original.samples(:));       % one frame of symbols
    nsym = numel(txsym);
    L    = nsym * sps;                         % samples per frame (131072)
    assert(mod(N, L) == 0, 'frame (%d samples) must divide the file (%d)', L, N);

    % 1. Pulse shaping, done as if the frame repeats forever.
    bb = shape_circular(txsym, h, sps);

    % 2. Put I and Q on the carrier
    n = (0:L-1)';
    x = real(bb) .* cospi(2*fc/Fs*n) + imag(bb) .* sinpi(2*fc/Fs*n);

    % 3. Fill exactly 1 MB with whole frames, then scale and write.
    wave = repmat(x, N/L, 1);
    name = sprintf('%s_%sMbd_%dBeta_%sMHz', formats{k,1}, ...
        strrep(sprintf('%.1f', Rs/1e6), '.', 'p'), round(beta*100), ...
        strrep(sprintf('%.1f', fc/1e6), '.', 'p'));
    write_fpga_bin(wave, fullfile(out_dir, [name '.bin']));

    % 4. The 'original' struct for processQAM, with the player's numbers.
    original.symbol_rate = Rs;
    original.sample_rate = Fs;
    original.fc          = fc;
    save(fullfile(out_dir, [name '.mat']), 'original');

    % 5. Self-check: read the .bin back, demodulate it, compare symbols.
    [evm_db, nerr, rms_dbfs] = check_file(fullfile(out_dir, [name '.bin']), ...
        txsym, h, sps, fc, Fs, L);
    fprintf('%-34s %d frames  level %5.1f dBFS rms  EVM %6.1f dB  symbol errors %d\n', ...
        name, N/L, rms_dbfs, evm_db, nerr);
end
fprintf('Done. Files are in %s\n', out_dir);


%% ---------- local functions ----------

function bb = shape_circular(txsym, h, sps)
% Upsample and RRC-filter one frame as if it repeated forever: filter
% three copies and keep the middle one, so its edges see the right
% neighbours. Symbol j lands on sample j*sps.
nsym  = numel(txsym);
delay = (numel(h) - 1) / 2;
y     = upfirdn([txsym; txsym; txsym], h, sps, 1);
y     = y(:);
bb    = y(delay + nsym*sps + (1:nsym*sps));
end

function write_fpga_bin(wave, fname)
% Raw int16, little-endian, no header, exactly 1 MB (from the design notes).
N = 524288;
assert(isreal(wave), 'must be the real IF signal');
assert(numel(wave) == N, 'wrong length: %d, need %d', numel(wave), N);
x = wave / max(abs(wave));
x = int16(round(x * 32767 * 0.99));
fid = fopen(fname, 'w', 'ieee-le'); fwrite(fid, x, 'int16'); fclose(fid);
end

function [evm_db, nerr, rms_dbfs] = check_file(fname, txsym, h, sps, fc, Fs, L)
% Demodulate the first frame of the written file the simple way:
% undo the carrier, matched-filter, take one sample per symbol.
fid = fopen(fname, 'r', 'ieee-le'); x = fread(fid, Inf, 'int16'); fclose(fid);
rms_dbfs = 20*log10(sqrt(mean(x.^2)) / 32767);

x  = x(1:L);
n  = (0:L-1)';
bb = 2 * x .* (cospi(2*fc/Fs*n) + 1j*sinpi(2*fc/Fs*n));   % undoes step 2

delay = (numel(h) - 1) / 2;
y = conv([bb; bb; bb], h);                 % matched filter, circular
y = y(:);
y = y(delay + L + (1:L));
r = y(1:sps:end);                          % one sample per symbol

A = (txsym' * r) / (txsym' * txsym);             % overall gain
evm_db = 10*log10(sum(abs(r - A*txsym).^2) / sum(abs(A*txsym).^2));

pts = unique(txsym);                         % the constellation
[~, idx] = min(abs(r/A - pts.'), [], 2);   % nearest point
nerr = sum(pts(idx) ~= txsym);
end
