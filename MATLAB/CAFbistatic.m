% Cleaned bistatic CAF processing chain

%% Load reference and surveillance signals
load("RefDLBistatic.mat", ...
    "ref_downlinkbistatic","carrier_frequency","Fs","tref");

S = load("SurvDLBistatic.mat", ...
    "surv_downlinkbistatic1","surv_downlinkbistatic2","surv_downlinkbistatic3");

s_ref   = ref_downlinkbistatic(:);
s_surv1 = S.surv_downlinkbistatic1(:);
s_surv2 = S.surv_downlinkbistatic2(:);
s_surv3 = S.surv_downlinkbistatic3(:);

%% Signal and radar parameters
fs      = Fs;
Ts      = 1/fs;

T_int   = 0.1;
N_int   = round(T_int * fs);

c       = physconst("LightSpeed");
fc      = carrier_frequency;
lambda  = c / fc;

%% Use a common processing length
s_ref   = s_ref(1:N_int);
s_surv1 = s_surv1(1:N_int);
s_surv2 = s_surv2(1:N_int);
s_surv3 = s_surv3(1:N_int);

%% CAF parameters
Ndop    = 1000;
Ndtime  = 1000;

tauVec  = (0:150) * Ts;

rng_bi  = c * tauVec;
vel_axis = (lambda/2) * freqB;

%% Compute CAFs
[RDM1, ~, freqB] = CAF(s_ref, s_surv1, Ts, Ndop, tauVec, Ndtime);
[RDM2, ~, ~]     = CAF(s_ref, s_surv2, Ts, Ndop, tauVec, Ndtime);
[RDM3, ~, ~]     = CAF(s_ref, s_surv3, Ts, Ndop, tauVec, Ndtime);

vel_axis = (lambda/2) * freqB;

%% Build combined RDM for visualization
RDM_max = max(cat(3, RDM1, RDM2, RDM3), [], 3);

%% Estimate the RDM noise floor
doppler_min = 50;
doppler_max = 350;

range_start = 400;
range_end   = 500;

dop_idx = (freqB >= doppler_min) & (freqB <= doppler_max);

[~, c1] = min(abs(rng_bi - range_start));
[~, c2] = min(abs(rng_bi - range_end));

P = abs(RDM_max).^2;

noiseSegment = P(dop_idx, c1:c2);

noise_lin = median(noiseSegment(:));
noise_dB  = 10*log10(noise_lin);

%% Normalize the RDM to the estimated noise floor
RDM_dB      = 10*log10(P);
RDM_norm_dB = RDM_dB - noise_dB;

%% Range-Doppler map
figure;
imagesc(rng_bi, freqB, RDM_norm_dB);

axis xy;
colormap jet;
colorbar;

xlabel("Bistatic range (m)");
ylabel("Doppler shift (Hz)");

title("Bistatic range-Doppler map");

%% Velocity-range map
figure;
imagesc(rng_bi, vel_axis, RDM_norm_dB);

axis xy;
colormap jet;
colorbar;

xlabel("Bistatic range (m)");
ylabel("Radial velocity (m/s)");

title("Velocity versus range");

%% CFAR detections
[detections1, R_bi1] = cfarRange(RDM1, rng_bi, freqB);
[detections2, R_bi2] = cfarRange(RDM2, rng_bi, freqB);
[detections3, R_bi3] = cfarRange(RDM3, rng_bi, freqB);

%% Display detections
printDetections("Target 1", detections1, R_bi1);
printDetections("Target 2", detections2, R_bi2);
printDetections("Target 3", detections3, R_bi3);

%% Save outputs
save("CAFbistatic.mat", ...
    "R_bi1","R_bi2","R_bi3", ...
    "detections1","detections2","detections3");

%% CFAR detector
function [detections, strongestRange] = cfarRange(RDM, rng_axis, doppler_axis)

    P = abs(RDM).^2;

    Pfa = 1e-5;
    Tr  = 12;
    Gr  = 2;

    Nr = 2 * Tr;

    kernel = [ones(1,Tr), zeros(1,2*Gr+1), ones(1,Tr)];

    noiseSum = imfilter(P, kernel, "replicate");

    mu = noiseSum / max(Nr,1);

    alpha = Pfa^(-1/Nr) - 1;

    threshold = mu * alpha;

    detectionsBinary = P > threshold;
    detectionsBinary = bwareaopen(detectionsBinary, 3);

    CC = bwconncomp(detectionsBinary);

    detections = struct("Range",[],"Doppler",[],"Power_dB",[],"SNR_dB",[]);
    strongestRange = NaN;

    if CC.NumObjects > 0

        stats = regionprops(CC, P, "PixelIdxList","MaxIntensity");

        detections(numel(stats)).Range = [];

        peakPowers = zeros(1, numel(stats));

        for k = 1:numel(stats)

            [~, localMaxIdx] = max(P(stats(k).PixelIdxList));

            linIdx = stats(k).PixelIdxList(localMaxIdx);

            [row, col] = ind2sub(size(P), linIdx);

            Ppk = P(row, col);

            detections(k).Range    = rng_axis(col);
            detections(k).Doppler  = doppler_axis(row);
            detections(k).Power_dB = 10*log10(Ppk + eps);
            detections(k).SNR_dB   = 10*log10(Ppk / mu(row,col));

            peakPowers(k) = Ppk;

        end

        [~, imax] = max(peakPowers);

        strongestRange = detections(imax).Range;

    end
end

%% Detection display function
function printDetections(tag, detections, strongestRange)

    fprintf("\nDetected targets - %s:\n", tag);
    fprintf("   #   Range [m]    Doppler [Hz]    Power [dB]    SNR [dB]\n");
    fprintf("------------------------------------------------------------\n");

    for k = 1:numel(detections)

        fprintf("%4d   %9.2f   %12.2f   %9.2f   %9.2f\n", ...
            k, ...
            detections(k).Range, ...
            detections(k).Doppler, ...
            detections(k).Power_dB, ...
            detections(k).SNR_dB);

    end

    fprintf("------------------------------------------------------------\n");

    if ~isnan(strongestRange)
        fprintf("Strongest bistatic range (%s): %.2f m\n", tag, strongestRange);
    else
        fprintf("Strongest bistatic range (%s): NaN (no detections)\n", tag);
    end
end
