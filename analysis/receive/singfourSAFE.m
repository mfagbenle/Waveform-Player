function [f, S] = singfourSAFE(t, x)
% SINGFOURSAFE  Scaled Fourier spectrum of a sampled signal.
%   [f, S] = singfourSAFE(t, x)
%   t - time vector (only the sample spacing is used, so it may be
%       longer or shorter than x)
%   x - signal (real or complex)
%   Real x:    returns the single-sided spectrum, 0 to fs/2.
%   Complex x: returns the two-sided spectrum, -fs/2 to fs/2, since the
%              negative frequencies carry distinct information.

x  = x(:);
N  = numel(x);
dt = t(2) - t(1);
fs = 1/dt;

X = fft(x)/N;

if isreal(x)
    nHalf = floor(N/2) + 1;
    S = X(1:nHalf);
    if mod(N, 2) == 0
        S(2:end-1) = 2*S(2:end-1);   % don't double DC or Nyquist
    else
        S(2:end) = 2*S(2:end);
    end
    f = (0:nHalf-1).' * fs/N;
else
    S = fftshift(X);
    f = (-floor(N/2):ceil(N/2)-1).' * fs/N;
end
end