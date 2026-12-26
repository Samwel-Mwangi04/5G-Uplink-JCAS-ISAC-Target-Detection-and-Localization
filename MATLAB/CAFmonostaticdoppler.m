function dopplershifted = CAFmonostaticdoppler
% CAFMONOSTATICDOPPLER
% Adds target motion to the UL monostatic surveillance echoes, evaluates the
% CAF over time, extracts Doppler/range detections, and saves the final
% values used by the geometry disambiguation stage.

%% Load geometry, CAF ranges, reference signal and surveillance echoes
Pos = load("position.mat", "p1","p2","p3","Rbase");
Ref = load("RefULMonostatic.mat", "ref_uplinkmonostatic_ul","Fs");
Surv = load("SurvULMonostatic.mat", ...
    "surv_uplinkmonostatic1","surv_uplinkmonostatic2","surv_uplinkmonostatic3");
GT = load("powerBudgetAnalysis.mat");

p_true1 = [GT.xt1, GT.yt1];
p_true2 = [GT.xt2, GT.yt2];
p_true3 = [GT.xt3, GT.yt3];

P1 = Pos.p1;
P2 = Pos.p2;
P3 = Pos.p3;

%% Selecting the right position candidate 
p0_1 = selectTrueCandidate(P1, p_true1);
p0_2 = selectTrueCandidate(P2, p_true2);
p0_3 = selectTrueCandidate(P3, p_true3);

%% Signal and radar parameters
fs     = double(Ref.Fs);
Ts     = 1/fs;
c      = physconst("LightSpeed");
fc     = 3.44e9;
lambda = c/fc;

% ue location and velocity
ue0  = [Pos.Rbase, 0];
v_ue = [10, 10];


%% Target motion model
t_all  = 0:0.1:1.0;
t_plot = [0.4 0.6 0.8 1.0];

v0_1 = [30,  30];  a0_1 = [3,  3];
v0_2 = [30, -30];  a0_2 = [3, -3];
v0_3 = [0,    0];  a0_3 = [0,  0];

%% Reference and surveillance signals
T_int = 0.1;
N = round(T_int * fs);

s_ref   = Ref.ref_uplinkmonostatic_ul(:);
s_surv1 = Surv.surv_uplinkmonostatic1(:);
s_surv2 = Surv.surv_uplinkmonostatic2(:);
s_surv3 = Surv.surv_uplinkmonostatic3(:);

s_ref   = s_ref(1:N);
s_surv1 = s_surv1(1:N);
s_surv2 = s_surv2(1:N);
s_surv3 = s_surv3(1:N);

n = (0:N-1).';

%% CAF setup
Ndop   = 2000;
Ndtime = 2000;
tauVec = (0:150) * Ts;

rng_axis = tauVec * c / 2;

%% Storage
nTimes = numel(t_all);

RDM_scale   = cell(1, nTimes);
freqB_saved = [];

fd_log    = zeros(nTimes, 3);
rng_log   = nan(nTimes, 3);
dop_logHz = nan(nTimes, 3);
vel_log   = nan(nTimes, 3);
pwr_logdB = nan(nTimes, 3);
snr_log   = nan(nTimes, 3);

dets_store = cell(nTimes, 3);

%% Time loop
for it = 1:nTimes

    t = t_all(it);
    ue_t = ue0 + v_ue*t;

    p1 = p0_1 + v0_1*t + 0.5*a0_1*t^2;  v1 = v0_1 + a0_1*t;
    p2 = p0_2 + v0_2*t + 0.5*a0_2*t^2;  v2 = v0_2 + a0_2*t;
    p3 = p0_3 + v0_3*t + 0.5*a0_3*t^2;  v3 = v0_3 + a0_3*t;

    dSamp1 = delaySamples(p0_1, p1, ue0, ue_t, fs, c);
    dSamp2 = delaySamples(p0_2, p2, ue0, ue_t, fs, c);
    dSamp3 = delaySamples(p0_3, p3, ue0, ue_t, fs, c);

    x1 = shiftZeroPad(s_surv1, dSamp1, N);
    x2 = shiftZeroPad(s_surv2, dSamp2, N);
    x3 = shiftZeroPad(s_surv3, dSamp3, N);

    %% Apply Doppler phase from target motion
    t_block = t + n*Ts;

    ue_x = ue0(1) + v_ue(1)*t_block;
    ue_y = ue0(2) + v_ue(2)*t_block;

    px1 = p0_1(1) + v0_1(1)*t_block + 0.5*a0_1(1)*t_block.^2;
    py1 = p0_1(2) + v0_1(2)*t_block + 0.5*a0_1(2)*t_block.^2;

    px2 = p0_2(1) + v0_2(1)*t_block + 0.5*a0_2(1)*t_block.^2;
    py2 = p0_2(2) + v0_2(2)*t_block + 0.5*a0_2(2)*t_block.^2;

    px3 = p0_3(1) + v0_3(1)*t_block + 0.5*a0_3(1)*t_block.^2;
    py3 = p0_3(2) + v0_3(2)*t_block + 0.5*a0_3(2)*t_block.^2;

    R1 = sqrt((px1-ue_x).^2 + (py1-ue_y).^2);
    R2 = sqrt((px2-ue_x).^2 + (py2-ue_y).^2);
    R3 = sqrt((px3-ue_x).^2 + (py3-ue_y).^2);

    x1 = x1 .* exp(1j*(4*pi/lambda)*(R1 - R1(1)));
    x2 = x2 .* exp(1j*(4*pi/lambda)*(R2 - R2(1)));
    x3 = x3 .* exp(1j*(4*pi/lambda)*(R3 - R3(1)));

    [~, fd1] = dopplerMonostatic(p1, v1, ue_t, lambda, v_ue);
    [~, fd2] = dopplerMonostatic(p2, v2, ue_t, lambda, v_ue);
    [~, fd3] = dopplerMonostatic(p3, v3, ue_t, lambda, v_ue);

    fd_log(it,:) = [fd1, fd2, fd3];

    %% CAF and CFAR processing
    [RDM1, ~, freqB] = CAF(s_ref, x1, Ts, Ndop, tauVec, Ndtime);
    [RDM2, ~, ~]     = CAF(s_ref, x2, Ts, Ndop, tauVec, Ndtime);
    [RDM3, ~, ~]     = CAF(s_ref, x3, Ts, Ndop, tauVec, Ndtime);

    if isempty(freqB_saved)
        freqB_saved = freqB;
    end

    dets1 = cfarDetector(RDM1, rng_axis, freqB);
    dets2 = cfarDetector(RDM2, rng_axis, freqB);
    dets3 = cfarDetector(RDM3, rng_axis, freqB);

    dets_store{it,1} = dets1;
    dets_store{it,2} = dets2;
    dets_store{it,3} = dets3;

    det1 = selectBestDetection(dets1);
    det2 = selectBestDetection(dets2);
    det3 = selectBestDetection(dets3);

    rng_log(it,:)   = [det1.Range, det2.Range, det3.Range];
    dop_logHz(it,:) = [det1.Doppler, det2.Doppler, det3.Doppler];
    vel_log(it,:)   = (lambda/2) * dop_logHz(it,:);
    pwr_logdB(it,:) = [det1.Power_dB, det2.Power_dB, det3.Power_dB];
    snr_log(it,:)   = [det1.SNR_dB, det2.SNR_dB, det3.SNR_dB];

    RDM_max = max(cat(3, RDM1, RDM2, RDM3), [], 3);
    P = abs(RDM_max).^2;

    noise_dB = 10*log10(median(P(:)) + eps);
    RDM_scale{it} = 10*log10(P + eps) - noise_dB;

end

%% Saving final Doppler values
fdul1 = fd_log(end,1);
fdul2 = fd_log(end,2);
fdul3 = fd_log(end,3);

save("CAFmonostaticdoppler.mat", "fdul1","fdul2","fdul3");

%% Plots
vel_axis_mps = (lambda/2) * freqB_saved;

plot_idx = zeros(size(t_plot));
for k = 1:numel(t_plot)
    [~, plot_idx(k)] = min(abs(t_all - t_plot(k)));
end

fig = figure("Name","Monostatic RDMs with detections");
tiledlayout(2,2,"TileSpacing","compact","Padding","compact");

for k = 1:numel(t_plot)

    idx = plot_idx(k);

    nexttile;
    imagesc(rng_axis, vel_axis_mps, RDM_scale{idx});

    axis xy;
    colormap jet;
    colorbar;
    grid on;
    hold on;

    xlabel("Monostatic range (m)");
    ylabel("Radial velocity (m/s)");
    title(sprintf("RDM at t = %.1f s", t_all(idx)));

    plotDetectionCircle(rng_log(idx,1), vel_log(idx,1), "w");
    plotDetectionCircle(rng_log(idx,2), vel_log(idx,2), "k");
    plotDetectionCircle(rng_log(idx,3), vel_log(idx,3), "r");

end

saveas(fig, "Monostatic_RDMs_with_detections.png");

%% Doppler and detection summary
fprintf("\nInjected theoretical Dopplers (Hz) from geometry:\n");
for it = 1:nTimes
    fprintf("t=%.1f s : T1=%+9.2f   T2=%+9.2f   T3=%+9.2f\n", ...
        t_all(it), fd_log(it,1), fd_log(it,2), fd_log(it,3));
end

fprintf("\nDetections per time step\n");
fprintf("Time[s] | Target |  Range[m]   Doppler[Hz]   Vel[m/s]   Power[dB]   SNR[dB]\n");
fprintf("-----------------------------------------------------------------------------\n");

for it = 1:nTimes
    for tgt = 1:3
        fprintf("  %3.1f   |   T%d   | %9.2f   %11.2f   %8.2f   %9.2f   %8.2f\n", ...
            t_all(it), tgt, rng_log(it,tgt), dop_logHz(it,tgt), ...
            vel_log(it,tgt), pwr_logdB(it,tgt), snr_log(it,tgt));
    end
end

fprintf("-----------------------------------------------------------------------------\n\n");

%% Saving t = 1 s detections  
[~, idx1s] = min(abs(t_all - 1.0));

S_mn1_final = rng_log(idx1s,1);
S_mn2_final = rng_log(idx1s,2);
S_mn3_final = rng_log(idx1s,3);

detections1 = dets_store{idx1s,1};
detections2 = dets_store{idx1s,2};
detections3 = dets_store{idx1s,3};

fprintf("Saving final monostatic ranges from t = %.1f s to CAFmonostaticdoppler.mat\n", t_all(idx1s));

save("CAFmonostaticdoppler.mat", ...
     "S_mn1_final","S_mn2_final","S_mn3_final", ...
     "detections1","detections2","detections3", "-append");

dopplershifted = fd_log;

end

%% Delay change caused by motion
function dSamp = delaySamples(p0, p1, ue0, ue1, fs, c)
    R0 = norm(p0 - ue0);
    R1 = norm(p1 - ue1);
    dtau = 2*(R1 - R0)/c;
    dSamp = round(dtau * fs);
end

%% Shift signal with zero padding
function y = shiftZeroPad(x, dSamp, Nwant)

    x = x(:);
    L = numel(x);

    if dSamp > 0
        if dSamp >= L
            y = zeros(0,1);
        else
            y = [zeros(dSamp,1); x(1:L-dSamp)];
        end
    elseif dSamp < 0
        d = -dSamp;
        if d >= L
            y = zeros(0,1);
        else
            y = [x(1+d:L); zeros(d,1)];
        end
    else
        y = x;
    end

    if numel(y) >= Nwant
        y = y(1:Nwant);
    else
        y = [y; zeros(Nwant-numel(y),1)];
    end

end

%% Monostatic Doppler from radial velocity
function [v_rad, fd] = dopplerMonostatic(p, v_tgt, ue_pos, lambda, v_ue)

    r = p - ue_pos;
    R = norm(r);

    if R == 0
        v_rad = 0;
        fd = 0;
        return;
    end

    v_rel = v_tgt - v_ue;
    v_rad = (r * v_rel.') / R;
    fd = 2*v_rad/lambda;

end

%% Range CFAR over the RDM
function detections = cfarDetector(RDM, rng_axis, doppler_axis)

    P = abs(RDM).^2;

    Pfa = 1e-6;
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

    if CC.NumObjects > 0

        stats = regionprops(CC, P, "PixelIdxList","MaxIntensity");

        detections(numel(stats)).Range = [];

        for k = 1:numel(stats)

            [~, localMaxIdx] = max(P(stats(k).PixelIdxList));
            linIdx = stats(k).PixelIdxList(localMaxIdx);

            [row, col] = ind2sub(size(P), linIdx);

            Ppk = P(row, col);

            detections(k).Range    = rng_axis(col);
            detections(k).Doppler  = doppler_axis(row);
            detections(k).Power_dB = 10*log10(Ppk + eps);
            detections(k).SNR_dB   = 10*log10(Ppk / mu(row,col));

        end
    end
end

%% Selecting the strongest detection
function det = selectBestDetection(detections)

    det = struct("Range",nan,"Doppler",nan,"Power_dB",nan,"SNR_dB",nan);

    if isempty(detections)
        return;
    end

    [~, idx] = max([detections.SNR_dB]);
    det = detections(idx);

end

%% Selecting the candidate closest to the known target position
function p_sel = selectTrueCandidate(P, p_true)

    p_true = p_true(:).';

    d1 = norm(P(1,:) - p_true);
    d2 = norm(P(2,:) - p_true);

    if d1 < d2
        p_sel = P(1,:);
    else
        p_sel = P(2,:);
    end

end

%% detection 
function plotDetectionCircle(rangeValue, velocityValue, circleColor)

    if isnan(rangeValue) || isnan(velocityValue)
        return;
    end

    plot(rangeValue, velocityValue, "o", ...
        "MarkerSize", 9, ...
        "LineWidth", 1.8, ...
        "Color", circleColor, ...
        "MarkerFaceColor", "none");

end
