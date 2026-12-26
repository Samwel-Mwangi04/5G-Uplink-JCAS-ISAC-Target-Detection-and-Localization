% Cleaned CAF monostatic processing chain

%% Load reference and surveillance signals
load("RefULMonostatic.mat", "ref_uplinkmonostatic_ul", "Fs");

S = load("SurvULMonostatic.mat", ...
    "surv_uplinkmonostatic1","surv_uplinkmonostatic2","surv_uplinkmonostatic3");

s_ref   = ref_uplinkmonostatic_ul(:);
s_surv1 = S.surv_uplinkmonostatic1(:);
s_surv2 = S.surv_uplinkmonostatic2(:);
s_surv3 = S.surv_uplinkmonostatic3(:);

%% CAF parameters
fs      = Fs;
Ts      = 1/fs;
fc      = 3.44e9;
c       = physconst("LightSpeed");
lambda  = c/fc;

T_int   = 0.1;                 
N_int   = round(T_int * fs);

Ndop    = 1000;
Ndtime  = 1000;
tauVec  = (0:150) * Ts;

%% Compute CAF for each target
[RDM1, ~, freqB] = CAF(s_ref, s_surv1, Ts, Ndop, tauVec, Ndtime);
[RDM2, ~, ~]     = CAF(s_ref, s_surv2, Ts, Ndop, tauVec, Ndtime);
[RDM3, ~, ~]     = CAF(s_ref, s_surv3, Ts, Ndop, tauVec, Ndtime);

%% Axes
rng_m    = tauVec * c / 2;
vel_axis = (lambda/2) * freqB;

RDM_max = max(cat(3, RDM1, RDM2, RDM3), [], 3);

%% Estimate the RDM noise floor
doppler_min = 50;
doppler_max = 350;

range_start = 250;
range_end   = 300;

dop_idx = (freqB >= doppler_min) & (freqB <= doppler_max);

[~, c1] = min(abs(rng_m - range_start));
[~, c2] = min(abs(rng_m - range_end));

P = abs(RDM_max).^2;

noiseSegment = P(dop_idx, c1:c2);

noise_lin = median(noiseSegment(:));
noise_dB  = 10*log10(noise_lin);

%% Normalize the RDM to the estimated noise floor
RDM_dB      = 10*log10(P);
RDM_norm_dB = RDM_dB - noise_dB;

%% Range-Doppler map
figure;
imagesc(rng_m, freqB, RDM_norm_dB);

axis xy;
colormap jet;
colorbar;

xlabel("Monostatic range (m)");
ylabel("Doppler shift (Hz)");

title("Monostatic range-Doppler map");

%% Velocity-range map
figure;
imagesc(rng_m, vel_axis, RDM_norm_dB);

axis xy;
colormap jet;
colorbar;

xlabel("Monostatic range (m)");
ylabel("Radial velocity (m/s)");

title("Velocity versus range");

%% CFAR detections
[d1, S_mn1] = cfarDetector(RDM1, rng_m, freqB);
[d2, S_mn2] = cfarDetector(RDM2, rng_m, freqB);
[d3, S_mn3] = cfarDetector(RDM3, rng_m, freqB);

%% Display detections
printDetections("Target 1", d1, S_mn1);
printDetections("Target 2", d2, S_mn2);
printDetections("Target 3", d3, S_mn3);

%% Save outputs
detections1 = d1;
detections2 = d2;
detections3 = d3;

save("CAFmonostatic.mat", ...
    "S_mn1","S_mn2","S_mn3", ...
    "detections1","detections2","detections3");

%% CFAR detector
function [detections, S_mn] = cfarDetector(RDM, rng_m, freqB)

    P = abs(RDM).^2;

    Pfa = 1e-5;
    Tr  = 12;
    Gr  = 2;

    kernelSize = 2*(Tr + Gr) + 1;

    kernel = ones(1, kernelSize);
    kernel(Tr+1-Gr : Tr+1+Gr) = 0;

    Ntr = sum(kernel(:));

    noiseSum = imfilter(P, kernel, "replicate");

    mu = noiseSum / max(Ntr,1);

    alpha = Pfa^(-1/Ntr) - 1;

    threshold = mu * alpha;

    detectionsBinary = P > threshold;
    detectionsBinary = bwareaopen(detectionsBinary, 3);

    CC = bwconncomp(detectionsBinary);

    detections = struct("Range",[],"Doppler",[],"Power_dB",[],"SNR_dB",[]);
    S_mn = NaN;

    if CC.NumObjects > 0

        stats = regionprops(CC, P, "PixelIdxList","MaxIntensity");

        detections(numel(stats)).Range = [];

        peakPowers = zeros(1, numel(stats));

        for k = 1:numel(stats)

            [~, localMaxIdx] = max(P(stats(k).PixelIdxList));

            linIdx = stats(k).PixelIdxList(localMaxIdx);

            [row, col] = ind2sub(size(P), linIdx);

            Ppk = P(row, col);

            detections(k).Range    = rng_m(col);
            detections(k).Doppler  = freqB(row);
            detections(k).Power_dB = 10*log10(Ppk);
            detections(k).SNR_dB   = 10*log10(Ppk / mu(row,col));

            peakPowers(k) = Ppk;

        end

        [~, imax] = max(peakPowers);

        S_mn = detections(imax).Range;

    end
end

%% Detection display function
function printDetections(tag, detections, strongestRange)

    fprintf("\nDetected targets (%s):\n", tag);
    fprintf("   #   Range [m]    Doppler [Hz]    Power [dB]    SNR [dB]\n");

    for k = 1:numel(detections)

        fprintf("%4d   %9.2f   %11.2f   %9.2f   %9.2f\n", ...
            k, ...
            detections(k).Range, ...
            detections(k).Doppler, ...
            detections(k).Power_dB, ...
            detections(k).SNR_dB);

    end

    if ~isnan(strongestRange)
        fprintf("Strongest monostatic range (%s): %.2f m\n", tag, strongestRange);
    else
        fprintf("Strongest monostatic range (%s): NaN (no detections)\n", tag);
    end
end
