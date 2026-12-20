% Full QPSK signal receive chain for real, noisy data.
% Includes equalization, phase and timing correction, and demodulation.

clearvars -except my_original final_original_symbols
tic

file_original = ...
    "player_files/4QAM_614p4Mbd_35Beta_1228p8MHz.mat";
load(file_original);

file_cap = ...
    "4qam.mat";
load(file_cap);

% Fraction of the captured signal to process.  Necessary for very long
% captures.
sig_fraction = 100; % As a percent;

% OSCILLATOR SETTINGS
tx_lo = 120e9;
rx_lo = 120e9;

% Set to select if we recover the "original" bit sequence from the data
% itself (1), or from the original waveform file (0).  Only select (1) for
% a VERY GOOD SNR signal.
recover_bits = 0;

% If you have ALREADY run this script with recover_bits=1, and want to USE
% those recovered bits to compute the BER THIS time around, set this flag
% to 1.
use_recovered_bits = 0;

%%
% If you accidentally screwed up the AWG settings and used the wrong sample
% rate, manually enter the instrument and waveform settings below to
% correct teh issue.
%SR_FROM_FILE = 27.648e9; % (stop sample 1 less)
SR_FROM_FILE = original.sample_rate; % (stop sample 1 less)

%WF_LEN = 884736;
WF_LEN = numel(original.samples);

% This is what the sample rate of the TX waveform was SUPPOSED to be.
%WF_SAMPLE_RATE = 16.25e9;
WF_SAMPLE_RATE = original.sample_rate;

% This is what the sample rate of the TX waveform ACTUALLY WAS coming out
% of the AWG.
%SOURCE_SAMPLE_RATE = 16.25e9;
SOURCE_SAMPLE_RATE = WF_SAMPLE_RATE;

% Calculate the corrections and away we go!
% sr_error = WF_SAMPLE_RATE/SR_FROM_FILE;
sr_error = WF_SAMPLE_RATE/original.sample_rate;

if sr_error ~= 1
    warning("You screwed up the AWG settings AGAIN; the sample rate error is %.2f times the intended value.", sr_error);
end

original.symbol_rate = original.symbol_rate*sr_error;
%sweep_time = (5e-6)/sr_error;
%rate_sweep = bw_sweep / (sweep_time/2);
%max_range = sweep_time*c/2;
%range_res = c/(2*bw_sweep);
%tx.rate_samp = actual_AWG_sample_rate;

%%


rate_samp = 1./Channel_4.XInc;
diagnostics_on = 1;
%diagnostics_on = 1;
M = original.modulation_order;
fc = tx_lo + original.fc*sr_error - rx_lo;
if fc < 0
    fc = abs(fc);
    warning("RX IF is negative; spectrum will be reversed!")
end

% Uncomment this if you've already run this program and have a clear
% constellation but can't recover the data.  See the note later on; search
% for "my_original."
%{
if use_recovered_bits
    original.samples = my_original((end + 1 - numel(original.samples)):end);
end
%}

% Set up the signal and time vectors.
signal = Channel_4.YInc*double(Channel_4.Data(:)) + Channel_4.YOrg;
signal = signal(1:ceil((numel(signal)*sig_fraction/100)));

figure(); plot(signal);


slicelen = 2*2533060;  % slicelen = numel(signal) - 1;

startidx = 1;

% signal = signal(startidx:(startidx + slicelen));

% signal = signal(1:round(numel(signal)/20)); % Truncate signal for fast processing during debug.

duration = (numel(signal))*(1/rate_samp);
time_in = Channel_4.XInc*((1:numel(signal)) - 1);
time_in = time_in(:);

% Put it frequency domain
sig_fftscale = 1/numel(signal);
s = sig_fftscale*fftshift(fft(signal));
f = (-numel(s)/2:numel(s)/2-1)/numel(s)*rate_samp; f = f(:);




%% DIRECTLY CALCULATE SNR
% This calculates the SNR of the in-band signal after RRCF filtering.

% The noise-only measurement is in this file:
noise_file_name = "zeros.mat";

% LOAD THE NOISE WAVEFORM
load(noise_file_name);


noise_signal = Channel_4.YInc*double(Channel_4.Data(:)) + Channel_4.YOrg;
noise_time = Channel_4.XInc*((1:Channel_4.NumPoints) - 1);

% We're starting with a voltage signal, so the proper coefficient in front
% of the logarithm is 20, not 10.
impedence = 50; % Impedance of the system, in ohms

% If yscale = 1, then powers are in dBW, and signals are in Volts.
yscale = 1; % Units of volts; spectrum is in dBW.
%yscale = 1e3; % Now in units of mV.  Spectrum will be in dBm.
noise_signal = noise_signal*yscale;

% Take Fourier transform, and ensure it is properly scaled.
noise_fftscale = 1/numel(noise_signal);
noise_s = noise_fftscale*fftshift(fft(noise_signal));
noise_f = (-numel(noise_s)/2:numel(noise_s)/2-1)/numel(noise_s)*(1/Channel_4.XInc);
noise_f = noise_f(:);

bw_occupied = original.symbol_rate*(original.rcf_rolloff + 1);
filt = rrcf(noise_f, fc, original.symbol_rate, original.rcf_rolloff, 'double');
noise_s_filt = noise_s.*filt;
noise_filtered = abs(ifft(fftshift(noise_s_filt))/noise_fftscale);


% You can also use PN = 10*log10(bandpower(noise_filtered));
RMS_NOISE_VOLTAGE = rms(noise_filtered);
PN = 10*log10(abs((RMS_NOISE_VOLTAGE^2)/impedence));
NPSD = 10*log10((RMS_NOISE_VOLTAGE^2)/(impedence*bw_occupied));
% Note: we have to take the sqrt(bandwidth) here because of the leading
% coefficient of 20 would otherwise make the overall units dBm / Hz^2,
% which would be wrong.

% PRINT THE RESULTS
fprintf("\nFile Name: %s\n", noise_file_name);
fprintf("RMS noise voltage is %.2f mV.\n", RMS_NOISE_VOLTAGE*1e3);
fprintf("Noise PSD is %.2f dBm/Hz.\n", NPSD+30);
fprintf("Total in-band noise power is %.2f dBm.\n", PN+30);
fprintf("\n");

% NOW, GET THE POWER OF THE SIGNAL
filt = rrcf(f, fc, original.symbol_rate, original.rcf_rolloff, 'single');
s_filt_fd = s.*filt;
signal_filtered = abs(ifft(fftshift(s_filt_fd))/sig_fftscale);

% You can also use PN = 10*log10(bandpower(signal_filtered));
RMS_SIG_VOLTAGE = rms(signal_filtered);
PSIG = 10*log10(abs((RMS_SIG_VOLTAGE^2)/impedence));
SIGPSD = 10*log10((RMS_SIG_VOLTAGE^2)/(impedence*bw_occupied));
% Note: we have to take the sqrt(bandwidth) here because of the leading
% coefficient of 20 would otherwise make the overall units dBm / Hz^2,
% which would be wrong.

% PRINT THE RESULTS
fprintf("RMS signal voltage is %.2f mV.\n", RMS_SIG_VOLTAGE*1e3);
fprintf("Signal PSD is %.2f dBm/Hz.\n", SIGPSD+30);
fprintf("Total in-band signal power is %.2f dBm.\n", PSIG+30);
fprintf("\n");

%% PLOT THE TIME DOMAIN WAVEFORMS
figure(1); clf; hold on;
xlim([noise_time(1), noise_time(end)]);
ylim(yscale*[Channel_4.YDispOrigin - Channel_4.YDispRange/2, Channel_4.YDispOrigin + Channel_4.YDispRange/2])
title("Voltage Signal Versus Time")

plot(noise_time, abs(noise_signal));
plot(noise_time, noise_filtered);


% PLOT THE SIGNAL SPECTRUM
figure(2); clf; hold on;
title("Power Spectrum Versus Frequency")
xlabel("Frequency (GHz)")
ylabel("Noise Power (dBm)")
xlim([4.4e9, 17e9]/1e9)
ylim([-150, -24.8])

plot(f/1e9, 20*log10(abs(s)), '.', 'MarkerSize',0.5);
plot(f/1e9, 20*log10(abs(s_filt_fd)), '.', 'MarkerSize',0.5);

plot(noise_f/1e9, 20*log10(abs(noise_s)), '.', 'MarkerSize',0.5);
plot(noise_f/1e9, 20*log10(abs(noise_s_filt)), '.', 'MarkerSize',0.5)

SNR_raw = 20*log10(rms(signal_filtered)/rms(noise_filtered));

%{
% IFFT back to time domain
tdsigfilt = ifft(fftshift(s_sig_filt)/sig_fftscale);
tdnoisefilt = ifft(fftshift(s_noise_filt)/sig_fftscale);
tdsigfiltpow = sum(abs(tdsigfilt(:)).^2)/numel(tdsigfilt);
tdnoisefiltpow = sum(abs(tdnoisefilt(:)).^2)/numel(tdnoisefilt);

% This is the SNR of the signal after filtering.
SNR_raw = 10*log10(abs(tdsigfiltpow/tdnoisefiltpow));
%}

%s = s.*scalefactor;
%signal = ifft(fftshift(s));

%% SHIFT AND SCALE THE SIGNAL
% Do this after calculating the SNR or it will be very wrong.

% IN hardware, this will be automatic gain control (AGC)

% Make the time-domain waveform zero-mean
signal = signal - mean(signal);

% Apply a uniform gain so signal peak is unity
signal = signal/max(abs(signal));

% Scale to the RMS value is 1
%signal = signal/(sqrt(mean(abs(signal.^2))));


%% MIX THE SIGNAL WITH A LOCAL OSCILLATOR
% This shifts the signal back down to baseband.  It also places a signal
% image at 2x fc, which must be filtered out (in the next step).

% IN hardware, this is a mixer.  Probably (?) external to the FPGA.

signal = signal.*exp(1j*2*pi*fc*time_in);

% Fourier Transform the signal
sig_fftscale = 1/numel(signal);
s = sig_fftscale*fftshift(fft(signal));

% Remove 2x component from the signal
filt = rrcf(f, 0, original.symbol_rate, original.rcf_rolloff, 'single');
s = s.*filt;
s(isnan(s) | isinf(s)) = 0;

% IFFT signal back to time domain
sig_fftscale = 1; %1/numel(signal);
signal = ifft(fftshift(s)/sig_fftscale);


%% SHIFT AND SCALE
% Now that we've removed the noise and shifted everything to baseband,
% we'll shift and scale again.  It shouldn't have a huge effect, but if
% there were significant out-of-band signal components, it may be
% necessary.

% Make the time-domain waveform zero-mean
signal = signal - mean(signal);

% Apply a uniform gain so signal's RMS power is 1
signal = signal/(sqrt(mean(abs(signal.^2))));

if diagnostics_on
    figure(100); clf; hold on; axis equal;
    title("Mixed and filtered")
    plot(signal, '.', 'MarkerSize', 5);
end


%% EXTRACT, SCALE, AND INTERPOLATE THE WAVEFORM
% Sample the baseband waveform at a lower sampling rate to save memory and
% speed up processing. Do this after mixing, otherwish the Nyquist
% constraint would force us to use a high resampling rate to avoid ailising
% the carrier.

% Calculate samples per symbol, and force it do be an integer.
% (An integer SPS is required by communication toolbox system objects)

% IN hardware, this will controlled by setting your ADC sample rate.
% Make it greater than the Nyquist rate, but not higher than necessary.

% Different RCF rolloffs have varrying excess bandwidth.
excess_bw = 1 + original.rcf_rolloff; % Excess bandwidth is 1+beta.
rate_samp_min = (2*original.symbol_rate*excess_bw);

% Observe the Nyquist limit.
sps_min = rate_samp_min/original.symbol_rate;
sps = 2*ceil(sps_min/2); % SPS should be even, and almost certianly 4.
rate_samp = sps*original.symbol_rate;

% Create downsampled time (query) vector.
% From here until sampling, time corresponds to signal.
time = 0:(1/rate_samp):(duration - 1/rate_samp);
time = time(:);

% Downsample by interpolation
signal = interp1(time_in, signal, time, 'spline');
sig_fftscale = 1/numel(signal);
s = sig_fftscale*fftshift(fft(signal));
f = (-numel(s)/2:numel(s)/2-1)/numel(s)*rate_samp;
f = f(:);

% Diagnostics
if diagnostics_on
    figure(100);
    title("Downsampled")
    plot(signal, '.', 'MarkerSize', 5);
end


%% AUTOMATIC GAIN CONTROL
% Only necessary for signals with rapidly changing power.
%{
% Attempts to smooth out fading and hold the signal power constant
automaticGainControl = comm.AGC;
    automaticGainControl.AdaptationStepSize = .002;
    automaticGainControl.DesiredOutputPower = 1; %W
    automaticGainControl.MaxPowerGain = 60; % dB

[signal, powerLevel] = automaticGainControl(signal);

% Diagnostics
if diagnostics_on
    figure(100);
    title("AGC")
    plot(signal, '.', 'MarkerSize', 4);
    axis equal;
end
%}


%% COARSE FREQUENCY COMPENSATION
% Corrects Clock Skew
% We've already removed significant clock skew and ostensibly shifted the
% signal to baseband, but "baseband" could still be several megahertz.
% Corse clock skew knocks out most of this remaining rotation.
modtype = "QAM";
if M == 2
    modtype = "BPSK";
elseif M == 4
    modtype = "QPSK";
end

coarseFrequencyComp = comm.CoarseFrequencyCompensator;
coarseFrequencyComp.Modulation = modtype;
coarseFrequencyComp.Algorithm = 'FFT-based';
coarseFrequencyComp.FrequencyResolution = 10e3; % Hz
coarseFrequencyComp.SampleRate = rate_samp; % Hz
[signal, ~] = coarseFrequencyComp(signal);

if diagnostics_on
    figure(100);
    title("Coarse freq comp")
    plot(signal, '.', 'MarkerSize', 2);
    axis equal;
end

%% FINE FREQUENCY COMPENSATOR
% Performs Carrier Synchronization and removes phase offset
% You guessed it - the coarse frequency compensator leaves a smidge of
% frequency offset, and doesn't remove the constant phase term.  This block
% does.

% We do this before the symbol timing recovery recovery because STR will
% fail if the symbols are clustered on a decision boundary. FFC ensures
% that this will not be the case.
carrSync = comm.CarrierSynchronizer;
carrSync.Modulation = modtype;
carrSync.ModulationPhaseOffset = 'Auto';
%carrSync.CustomPhaseOffset = 0;
carrSync.SamplesPerSymbol = sps;
carrSync.DampingFactor = 8;
carrSync.NormalizedLoopBandwidth = 0.003; % 0.01
[signal, ~] = carrSync(signal);

if diagnostics_on
    figure(100);
    title("Fine freq comp");
    plot(signal, '.', 'MarkerSize', 2);
    axis equal;
end

% We can now assert this is true:
fc = 0;

%% Pre-equalization
% Now, we pause the actual decoding of the signal.  Before we perform
% symbol timing recovery, we need to equalize any masive channel
% impairment.  If we don't, and channel impairment is severe enough, it
% will prevent successful STR.

% IDEA:  Match the amplitude of the RRCF filter.
%{
filt = rrcf(f, 0, original.symbol_rate, original.rcf_rolloff, 'single');
s = fftshift(fft(signal));

mag_filt = abs(filt);
phi_filt = angle(filt);

mag_s = abs(s);
phi_s = angle(s);

s = mag_s.*exp(1j*phi_s);

signal = ifft(fftshift(s));
%}

%% TIMING RECOVERY
% (Symbol Synchronization)
% Zero-crossing method — The zero-crossing method is a decision-directed
% technique that requires 2 samples per symbol at the input to the
% synchronizer. It is used in low-SNR conditions for all values of excess
% bandwidth and in moderate-SNR conditions for moderate excess bandwidth
% factors in the approximate range [0.4, 0.6].

% Mueller-Muller method — The Mueller-Muller method is a decision-directed
% feedback method that requires prior recovery of the carrier phase. When
% the input signal has Nyquist pulses (for example, when using a raised
% cosine filter), the Mueller-Muller method has no self noise. For
% narrowband signaling in the presence of noise, the performance of the
% Mueller-Muller method improves as the excess bandwidth factor of the
% pulse decreases.

% Because the decision-directed methods (zero-crossing and Mueller-Muller)
% estimate timing error based on the sign of the in-phase and quadrature
% components of signals passed to the synchronizer, they are not
% recommended for constellations that have points with either a zero
% in-phase or a quadrature component.

symbolSync = comm.SymbolSynchronizer;
symbolSync.Modulation = 'PAM/PSK/QAM';
symbolSync.TimingErrorDetector = 'Zero-Crossing (decision-directed)';
symbolSync.SamplesPerSymbol = sps;
symbolSync.DampingFactor = 7.707; % originally 0.707
symbolSync.NormalizedLoopBandwidth = 0.001; % Originally 0.003
symbolSync.DetectorGain = 10; % Originally 1
[samples, timing_error] = symbolSync(signal);
%samples = samples / mean(abs(samples));

% From here on, we're working with samples of the waveform.
% Create a timing vector for symbol time.
time_samples = 0:(1/original.symbol_rate):((length(samples)-1)*(1/original.symbol_rate));
time_samples = time_samples(:);

if diagnostics_on
    % Main plot
    figure(100);
    title("Symbol Sync")
    plot(samples, '.', 'MarkerSize', 1);

    refpts = qammod((0:(M-1))', M, UnitAveragePower=true);
    figure(100); plot(real(refpts), imag(refpts), '+',Color='k');

    axis equal;

    % Timing error
    figure(102); clf; hold on;
    timing_unwrapped = unwrap(timing_error*2*pi)/(2*pi);
    timing_unwrapped = timing_unwrapped - timing_unwrapped(end);
    plot(time,timing_unwrapped, '.');
    title('Symbol Timing Error (timing recovery)');
    xlabel('Time (s)');
    ylabel('Timing Error (samples)');
end

%% EQUALIZATION, + Preamble Detection and Frame Synchronization

%
% Now, we need to calculate the impluse response of the measured data.
% In this loop, we divide the captured signal up into blocks of length
% equal to the original waveform.  That way the spectra are equal length
% and spacing after fft.

% NOTE:  This also trims the captured data to be an integer multiple of the
% original frame length.

blocklen = numel(original.samples); % Must be larger than the offset between original and measured samples
% blocklen = 2^12;
% 2^12 for 8192 MBd
% 2^11 for 4096 MBd
% 2^10 for 2048 MBd (?)

blocks = floor(numel(samples)/blocklen);
leftover = numel(samples) - blocks*blocklen;
s_h_avg = 0;

% Any symbols we trim will come from the front fo the capture, where they
% are most affected by the "spin-up" of the PLLs and filter initialization
% time.
samples = samples(leftover + (1:(blocks*blocklen)));

% If you can't sync the original and measured data for some reason, but the
% constellation is stil clear, you can uncomment the following lines of
% code to recover the origianl bit sequence.  This is only valid of you
% have a very clear constellation diagram; otherwise you're cheating and
% will get inaccurate results.

if recover_bits

    % Trim to an integer number of frames.
    temp = samples((end + 1 - blocklen*floor(numel(samples)/blocklen)):end);

    % Reshape and average.
    temp = reshape(temp, blocklen, []);
    avgsamp = mean(temp,2);

    my_original = qammod(qamdemod(avgsamp(:), M, UnitAveragePower=true), M, UnitAveragePower=true);

    %my_original = my_original((1:blocklen) + blocklen);

    if use_recovered_bits
        original.samples = my_original;
    end
end
%}


%{
for idx = 2:1:(blocks-1)

    % Header length.
    hlen = 2^6;

    % Grab a new block of signal.
    range = (1:blocklen) + (idx-1)*blocklen;
    bigrange = (2:(blocklen + hlen)) - hlen/2 + (idx-1)*blocklen;
    head = range(1:hlen);

    stx = scale*fftshift(fft(original.samples(1:hlen)));
    %sx = scale*fftshift(fft(original.samples(range)));
    srx = scale*fftshift(fft(samples(head)));

    srx = srx(:);
    stx = stx(:);

    % Grab only points with high enough SNR to be meaningful.
    %SNRfilt = (abs(sy) > 10*mean(abs(s_noise))) & (abs(sx) > 10*mean(abs(s_noise)));
    %sy(~SNRfilt) = 0;
    %sx(~SNRfilt) = 0;

    % Get the transfer function for this block by dividing measured by
    % original.
    hinv = stx./srx;
    hinv(isnan(hinv)) = 0;
    hinv(isinf(hinv)) = 0;

    % Apply RCF, since RCF filtering is removed by division in the prior
    % step.  Since both sx and sy were multiplied by the RCF, the division
    % removes the RCF effects; we re-apply it here for propoer
    % pulse-shaping.
    %shinv = shinv.*filt;

    eqfilt = ifft(fftshift(hinv));

    bigblock = samples(bigrange);
    centerblock = conv(bigblock, eqfilt, 'valid');
    samples(range) = centerblock;
end
%}





% NOTE:  We start from the 2nd block in both this loop and the next to
% discard the first frame, which usually has some corrupted symbols in it
% due to "spin-up" for the frequency compensators and symbol timing
% recovery block.
%
for idx = 2:blocks %floor(blocks/2 - blocks/7):1:ceil(blocks/2 + blocks/7)

    % Grab a new block of signal.
    range = (1:blocklen) + (idx-1)*blocklen;


    % take the fft of the measured and original data.
    sig_fftscale = 1;
    sx = sig_fftscale*fftshift(fft(original.samples));
    %sx = scale*fftshift(fft(original.samples(range)));
    sy = sig_fftscale*fftshift(fft(samples(range)));

    %SSS = samples(range);
    %abs(SSS(1:10) - original.samples(1:10))

    sy = sy(:);
    sx = sx(:);
    % Grab only points with high enough SNR to be meaningful.
    %SNRfilt = (abs(sy) > 10*mean(abs(s_noise))) & (abs(sx) > 10*mean(abs(s_noise)));
    %sy(~SNRfilt) = 0;
    %sx(~SNRfilt) = 0;

    % Get the transfer function for this block by dividing measured by
    % original.
    sh = sy./(sx+1e3*eps);
    sh(isnan(sh)) = 0;
    sh(isinf(sh)) = 0;

    % Apply RCF, since RCF filtering is removed by division in the prior
    % step.  Since both sx and sy were multiplied by the RCF, the division
    % removes the RCF effects; we re-apply it here for propoer
    % pulse-shaping.
    %sh = sh.*filt;

    % Average the calculated transfer function across all blocks.
    s_h_avg = s_h_avg + sh/blocks;
end
hinv = 1./s_h_avg;
hinv(isnan(hinv)) = 0;
hinv(isinf(hinv)) = 0;
eqfilt = ifft(fftshift(hinv));

%
ssamp = [];
for idx = 2:blocks %floor(blocks/2 - blocks/7):1:ceil(blocks/2 + blocks/7)

    % Grab a new block of signal
    range = (1:blocklen) + (idx-1)*blocklen;

    % take the fft of the measured data.
    sig_fftscale = 1;
    sy = sig_fftscale*fftshift(fft(samples(range)));
    sy = sy(:);

    % Equalize by dividing by the average channel transfer function.
    ss = sy(:)./(s_h_avg(:) + eps*1e3);
    ss(isnan(sh)) = 0;
    ss(isinf(sh)) = 0;

    % Reconstruct the waveform.
    temp = ifft(fftshift(ss));
    ssamp = [ssamp(:); temp(:)];
end

samples = ssamp;
%}

%{
temp = leftover + (1:(blocklen*blocks));
samples = samples(temp);
samples = filter((1./s_h_avg), 1, samples);
%}

%% Data Demodulation

% Get the post-processing SNR of the signal
% Method: subtract the original sample values from the measured ones.
% The difference between the two is noise (assuming correct scaling).

% First, scale the signal to have an RMS power of 1.
samples = samples/rms(samples);

% Convert the original samples into demodulated symbols
original_symbol_frame = qamdemod(original.samples/rms(original.samples), M, UnitAveragePower=true);

% Length matching
nframes = max(floor(numel(samples)/numel(original.samples)), 1);
original_samples = repmat(original.samples, nframes, 1);
original_samples = original_samples / rms(original_samples);

original_symbols = repmat(original_symbol_frame, nframes, 1);
if numel(samples) < numel(original_samples)
    original_samples = original_samples(1:numel(samples));
    original_symbols = original_symbols(1:numel(samples));
    original.samples = original.samples(1:numel(samples));
else
    samples = samples(1:numel(original_samples));
end

% Demodulation
symbols = qamdemod(samples, M, UnitAveragePower=true);










% Scaling
% This is not necessary if you've already scaled to an RMS amplitude of 1.
%samples = sqrt(2)*samples/mean(abs(samples));
%original_samples = sqrt(2)*original_samples/mean(abs(original_samples));

% Get the VOLTAGE SIGNAL noise (not power).
% Contains both noise and ISI, if any still remains
noise_voltage = (samples - original_samples);

% Get the SNR, in dB.  Takes voltages as inputs, not powers.
SNR_est = snr(original_samples, noise_voltage);


%% Recover bits
% The final attempt to recover the original bits.  We already made a rough
% guess at the original symbol sequence prior to equalization, but now
% we're using the equalized results to make another guess.  If equalization
% improved things, this guess will be better than the one before, and might
% enable better performance the next round.
% If you're not using recover_bits, then this has no effect.

% Trim to an integer number of frames.
temp = samples((end + 1 - blocklen*floor(numel(samples)/blocklen)):end);

% Reshape and average.
temp = reshape(temp, blocklen, []);
avgsap = round(mean(temp,2));

final_original_symbols = qammod(qamdemod(avgsap(:), M, UnitAveragePower=true), M, UnitAveragePower=true);


%% Get the SER and BER
% Note: we don't calculate the BER/SNR directly, but instead hand back the
% number of bit errors and symbol errors, as well as the number of symbols
% sent.  This lets the user perform the calculation, and provides more
% useful information.

% Calculates the number of bit errors
biterrors = 0;
bitdiff = bitxor(symbols,original_symbols);
for idx_sym = 1:length(bitdiff)
    biterrors = biterrors + sum(bitget(bitdiff(idx_sym), log2(M):-1:1));
end

% Calculate the number of symbol errors
symerrors = sum(symbols ~= original_symbols);

% Collect and hand back all the important information
nsym = numel(symbols);

errors = struct;
errors.bit = biterrors;
errors.sym = symerrors;

data = struct;
data.symbols = symbols;
data.samples = samples;

idx_err = (symbols ~= original_symbols);

% Diagnostic: Show errors on a constellation diagram
if diagnostics_on


    % Show noise on a constellation diagram
    figure(105); clf; hold on;
    plot(awgn(original_samples + 1j*eps, SNR_est), '.');
    plot(samples + 1j*eps, '.');
    plot(samples(idx_err) + 1j*eps, '.');
    plot(original_samples + 1j*eps, '+');
    title("Noise Comparison Constellation");
    if any(idx_err)
        legend("AWGN at SNR", "Measured", "In Error", "Ideal");
    else
        legend("AWGN at SNR", "Measured", "Ideal");
    end
    axis equal;

    % Show noise spectrum
    figure(106); clf; hold on;
    [f, s_n_meas] = singfourSAFE(time_samples, noise_voltage.^2);
    [~, s_n_awgn] = singfourSAFE(time_samples, (awgn(original_samples, SNR_est) - original_samples).^2);
    plot(f, abs(s_n_meas), f, abs(s_n_awgn));
    title("Noise Power Spectrum");
    xlabel("Frequency (Hz)");

    % Mark sample times on time-domain waveform
    figure(107); clf; hold on;
    plot(time_samples(~idx_err), real(samples(~idx_err)), 'o');
    plot(time_samples(~idx_err), imag(samples(~idx_err)), 'o');

    plot(time_samples(idx_err), real(samples(idx_err)), 'x');
    plot(time_samples(idx_err), imag(samples(idx_err)), 'x');


    title("Samples in Time Domain");
    if any(idx_err)
        legend("I channel", "Q channel", "I channel ERR", "Q channel ERR");
    else
        legend("I channel", "Q channel");
    end

    % Calculate and plot the impulse response of the channel.
    % If the equalizer is enables and working properly, the impulse
    % response should be an impulse function at t=0;
    measured_frame = samples(1:numel(original.samples));
    original_frame = original.samples;
    measured_frame = measured_frame/(sqrt(mean(abs(measured_frame).^2)));
    original_frame = original_frame/(sqrt(mean(abs(original_frame).^2)));

    sig_fftscale = 1/numel(measured_frame);
    s_meas = sig_fftscale*fftshift(fft(measured_frame));
    s_orig = sig_fftscale*fftshift(fft(original_frame));
    s_filt = s_meas./s_orig;
    s_filt(isnan(s_filt) | isinf(s_filt)) = 0;

    ir = ifft(fftshift(s_filt)/sig_fftscale);
    ir = ir/max(abs(ir));

    figure(97); clf; hold on;
    symboltime = time_samples(1:numel(ir));
    plot(symboltime, real(ir));
    plot(symboltime, imag(ir));
    title("Impulse Response");
    xlabel("Time (s)");
    legend("Real Part", "Imaginary Part");
    %xlim([0, 10e-9]);
    xlim([0, 1e-9]);
end

% Show noise on a constellation diagram
figure(321); clf; hold on;
plot(samples + 1j*eps, '.', 'markersize', 1);
plot(samples(idx_err) + 1j*eps, '.', 'markersize', 1);
plot(unique(original_samples) + 1j*eps, 'k+', 'markersize', 9);
ttlstr = sprintf('%.2f Gbit/s, %s', original.symbol_rate*log2(original.modulation_order)/1e9, modtype);
title(ttlstr);
xlabel("In-Phase Aplitude");
ylabel("Quadrature Amplitude")
if any(idx_err)
    legend("Measured", "In Error", "Ideal", 'orientation', 'horizontal', 'location', 'north');
else
    legend("Measured", "Ideal", 'orientation', 'horizontal', 'location', 'north');
end
axis equal;
xlim([-1.75, 1.75]);
ylim([-1.75, 1.75]);
filepath = sprintf('/%.0fMbps_%s_Constellation.fig', original.symbol_rate*log2(original.modulation_order)/1e6, modtype);
saveas(figure(321),[pwd filepath]);
filepath = sprintf('/%.0fMbps_%s_Constellation.png', original.symbol_rate*log2(original.modulation_order)/1e6, modtype);
saveas(figure(321),[pwd filepath]);


results_filename = sprintf('%.0fMbps_%s_Results.txt', original.symbol_rate*log2(original.modulation_order)/1e6, modtype);
results_file = fullfile(pwd, results_filename);
fileID = fopen(results_file,'w');

%fprintf("\nFILE NAME:  %s", file_cap);
fprintf(fileID, "\nBit Rate:  %.0f Mbit/s, %s", original.symbol_rate*log2(original.modulation_order)/1e6, modtype);
fprintf(fileID, "\n%i symbols sent (%i bits).", nsym, (nsym*log2(original.modulation_order)));
fprintf(fileID, "\nPre-processing (estimated)  SNR is %.2f", SNR_raw);
fprintf(fileID, "\nPost-processing (effective) SNR is %.2f", SNR_est);
fprintf(fileID, "\nSym errors: %i", errors.sym);
fprintf(fileID, "\nBit errors: %i", errors.bit);
%fprintf(fileID, "\nProcessed %i symbols/s.", round(nsym/toc));
if errors.bit > 0
    fprintf(fileID, "\nSER is %.3E", errors.sym/nsym);
    fprintf(fileID, "\nBER is %.3E", errors.bit/(nsym*log2(original.modulation_order)));
else
    fprintf(fileID, "\nSER is better than %.3E", (1/nsym));
    fprintf(fileID, "\nBER is better than %.3E", (1/(nsym*log2(original.modulation_order))));
end



% Print the information saved in the file to the screen.
fclose(fileID);
fileID = fopen(results_file,'r');
tline = fgetl(fileID);
fprintf("\n")
while ischar(tline)
    disp(tline)
    tline = fgetl(fileID);
end
fclose(fileID);

%results_mat_file = "C:\Users\karll\Desktop\July_10_experiment\Results\all_results.mat";
%load(results_mat_file);





fprintf("\n")
toc
fprintf("\n")
