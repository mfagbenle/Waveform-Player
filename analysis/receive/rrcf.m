function H = rrcf(f, fc, Rs, beta, mode)
% RRCF  Frequency-domain root-raised-cosine filter.
%   H = rrcf(f, fc, Rs, beta, mode)
%   f    - frequency vector (Hz), e.g. from fftshift'ed FFT bins
%   fc   - center frequency (Hz)
%   Rs   - symbol rate (Baud)
%   beta - roll-off factor
%   mode - 'single': one passband centered at +fc
%          'double': passbands at +fc and -fc (for real signals)
%   H has unity gain in the passband and is the same size as f.

if nargin < 5, mode = 'single'; end

H = rrcShape(f - fc, Rs, beta);
if strcmpi(mode, 'double')
    H = max(H, rrcShape(f + fc, Rs, beta));   % max() avoids doubling when fc = 0
end
end

function H = rrcShape(df, Rs, beta)
df = abs(df);
f1 = (1 - beta)*Rs/2;          % end of flat passband
f2 = (1 + beta)*Rs/2;          % end of roll-off
H  = zeros(size(df));
H(df <= f1) = 1;
if beta > 0
    k = (df > f1) & (df <= f2);
    H(k) = cos(pi/(2*beta*Rs) * (df(k) - f1));   % sqrt of raised-cosine roll-off
end
end