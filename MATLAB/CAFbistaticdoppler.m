function dopplershifted = CAFbistaticdoppler

%% Load data
Pos = load("position.mat","p1","p2","p3","Rbase");

ref = load("RefDLBistatic.mat", ...
    "ref_downlinkbistatic","carrier_frequency","Fs","tref");

sv = load("SurvDLBistatic.mat", ...
    "surv_downlinkbistatic1","surv_downlinkbistatic2","surv_downlinkbistatic3", ...
    "noise_downlinkbistatic1","noise_downlinkbistatic2","noise_downlinkbistatic3");

GT = load("powerBudgetAnalysis.mat");

%% True target candidates
p_true1 = [GT.xt1, GT.yt1];
p_true2 = [GT.xt2, GT.yt2];
p_true3 = [GT.xt3, GT.yt3];

p0_1 = selectTrueCandidate(Pos.p1, p_true1);
p0_2 = selectTrueCandidate(Pos.p2, p_true2);
p0_3 = selectTrueCandidate(Pos.p3, p_true3);

%% Parameters
fs     = double(ref.Fs);
Ts     = 1/fs;
c      = physconst("LightSpeed");
fc     = double(ref.carrier_frequency);
lambda = c/fc;

bs   = [0, 0];
ue0  = [Pos.Rbase, 0];
v_ue = [10, 10];

T_int = 0.1;
N = round(T_int * fs);
n = (0:N-1).';

t_all  = 0:0.1:1.0;
t_plot = [0.4 0.6 0.8 1.0];

%% Motion model
v0_1 = [30,  30];  a0_1 = [3,  3];
v0_2 = [30, -30];  a0_2 = [3, -3];
v0_3 = [0,    0];  a0_3 = [0,  0];

%% Signals
s_ref = ref.ref_downlinkbistatic(:);
s_ref = s_ref(1:N);

s1 = sv.surv_downlinkbistatic1(:);
s2 = sv.surv_downlinkbistatic2(:);
s3 = sv.surv_downlinkbistatic3(:);

s1 = s1(1:N);
s2 = s2(1:N);
s3 = s3(1:N);

noise1 = sv.noise_downlinkbistatic1(:);
noise2 = sv.noise_downlinkbistatic2(:);
noise3 = sv.noise_downlinkbistatic3(:);

noise1 = noise1(1:N);
noise2 = noise2(1:N);
noise3 = noise3(1:N);

%% CAF setup
Ndop   = 1000;
Ndtime = 1000;

tauVec = (0:150) * Ts;
rng_bi = c * tauVec;

nTimes = numel(t_all);

RDM_stack   = cell(1,nTimes);
freqB_saved = [];

fd_log    = nan(nTimes,3);
rng_log   = nan(nTimes,3);
dop_logHz = nan(nTimes,3);
vel_log   = nan(nTimes,3);
pwr_logdB = nan(nTimes,3);
snr_logdB = nan(nTimes,3);

%% Time processing
for it = 1:nTimes

    t = t_all(it);
    t_block = t + n*Ts;

    ue_t = ue0 + v_ue*t;

    p1 = p0_1 + v0_1*t + 0.5*a0_1*t^2;  v1 = v0_1 + a0_1*t;
    p2 = p0_2 + v0_2*t + 0.5*a0_2*t^2;  v2 = v0_2 + a0_2*t;
    p3 = p0_3 + v0_3*t + 0.5*a0_3*t^2;  v3 = v0_3 + a0_3*t;

    %% Motion delay
    dSamp1 = bistaticDelaySamples(p0_1, p1, bs, ue0, ue_t, c, fs);
    dSamp2 = bistaticDelaySamples(p0_2, p2, bs, ue0, ue_t, c, fs);
    dSamp3 = bistaticDelaySamples(p0_3, p3, bs, ue0, ue_t, c, fs);

    x1 = shiftZeroPad(s1, dSamp1, N);
    x2 = shiftZeroPad(s2, dSamp2, N);
    x3 = shiftZeroPad(s3, dSamp3, N);

    %% Doppler injection
    ue_x = ue0(1) + v_ue(1)*t_block;
    ue_y = ue0(2) + v_ue(2)*t_block;

    [px1,py1] = targetTrajectory(p0_1,v0_1,a0_1,t_block);
    [px2,py2] = targetTrajectory(p0_2,v0_2,a0_2,t_block);
    [px3,py3] = targetTrajectory(p0_3,v0_3,a0_3,t_block);

    S1 = bistaticPath(px1,py1,bs,ue_x,ue_y,Pos.Rbase);
    S2 = bistaticPath(px2,py2,bs,ue_x,ue_y,Pos.Rbase);
    S3 = bistaticPath(px3,py3,bs,ue_x,ue_y,Pos.Rbase);

    x1 = x1 .* exp(1j*(2*pi/lambda)*(S1 - S1(1)));
    x2 = x2 .* exp(1j*(2*pi/lambda)*(S2 - S2(1)));
    x3 = x3 .* exp(1j*(2*pi/lambda)*(S3 - S3(1)));

    %% Add receiver noise after Doppler
    x1 = x1 + noise1;
    x2 = x2 + noise2;
    x3 = x3 + noise3;

    %% Theoretical Doppler
    fd_log(it,:) = [ ...
        bistaticDoppler(p1,v1,bs,ue_t,v_ue,lambda), ...
        bistaticDoppler(p2,v2,bs,ue_t,v_ue,lambda), ...
        bistaticDoppler(p3,v3,bs,ue_t,v_ue,lambda)];

    %% CAF and CFAR
    [RDM1,~,freqB] = CAF(s_ref,x1,Ts,Ndop,tauVec,Ndtime);
    [RDM2,~,~]     = CAF(s_ref,x2,Ts,Ndop,tauVec,Ndtime);
    [RDM3,~,~]     = CAF(s_ref,x3,Ts,Ndop,tauVec,Ndtime);

    if isempty(freqB_saved)
        freqB_saved = freqB;
    end

    det1 = selectBestDetection(cfarDetector(RDM1,rng_bi,freqB));
    det2 = selectBestDetection(cfarDetector(RDM2,rng_bi,freqB));
    det3 = selectBestDetection(cfarDetector(RDM3,rng_bi,freqB));

    rng_log(it,:)   = [det1.Range, det2.Range, det3.Range];
    dop_logHz(it,:) = [det1.Doppler, det2.Doppler, det3.Doppler];
    vel_log(it,:)   = lambda * dop_logHz(it,:);
    pwr_logdB(it,:) = [det1.Power_dB, det2.Power_dB, det3.Power_dB];
    snr_logdB(it,:) = [det1.SNR_dB, det2.SNR_dB, det3.SNR_dB];

    %% RDM for plotting
    RDM_max = max(cat(3,RDM1,RDM2,RDM3),[],3);
    P = abs(RDM_max).^2;

    dop_idx = freqB >= 50 & freqB <= 350;
    [~,c1] = min(abs(rng_bi - 250));
    [~,c2] = min(abs(rng_bi - 300));

    noiseSegment = P(dop_idx,c1:c2);
    noise_dB = 10*log10(median(noiseSegment(:)) + eps);

    RDM_stack{it} = 10*log10(P + eps) - noise_dB;

end

%% Save Doppler values
%% Save Doppler values
fd1 = fd_log(end,1);
fd2 = fd_log(end,2);
fd3 = fd_log(end,3);

%% Saving final bistatic ranges at t = 1 s
[~, idx1s] = min(abs(t_all - 1.0));

R_bi1_final = rng_log(idx1s,1);
R_bi2_final = rng_log(idx1s,2);
R_bi3_final = rng_log(idx1s,3);

save("CAFbistaticdoppler.mat","fd1","fd2","fd3","fd_log", ...
     "rng_log","dop_logHz","vel_log","pwr_logdB","snr_logdB", ...
     "R_bi1_final","R_bi2_final","R_bi3_final");

%% Plot RDM snapshots
vel_bi_axis = lambda * freqB_saved;

plot_idx = zeros(size(t_plot));
for k = 1:numel(t_plot)
    [~,plot_idx(k)] = min(abs(t_all - t_plot(k)));
end

fig = figure("Name","Bistatic RDMs with detections");
tiledlayout(2,2,"TileSpacing","compact","Padding","compact");

for k = 1:numel(t_plot)

    idx = plot_idx(k);

    nexttile;
    imagesc(rng_bi,vel_bi_axis,RDM_stack{idx});
    axis xy;
    colormap jet;
    colorbar;
    grid on;
    hold on;

    xlabel("Bistatic range (m)");
    ylabel("Bistatic velocity (m/s)");
    title(sprintf("RDM at t = %.1f s",t_all(idx)));

    plotDetectionCircle(rng_log(idx,1),vel_log(idx,1),"w");
    plotDetectionCircle(rng_log(idx,2),vel_log(idx,2),"k");
    plotDetectionCircle(rng_log(idx,3),vel_log(idx,3),"r");

end

saveas(fig,"Bistatic_RDMs_with_detections.png");

%% Print results
fprintf("\nTheoretical bistatic Dopplers (Hz)\n");
for it = 1:nTimes
    fprintf("t=%.1f s : T1=%+9.2f   T2=%+9.2f   T3=%+9.2f\n", ...
        t_all(it),fd_log(it,1),fd_log(it,2),fd_log(it,3));
end

fprintf("\nDetections per time step\n");
fprintf("Time[s] | Target |  Range[m]   Doppler[Hz]   Vel[m/s]   Power[dB]   SNR[dB]\n");
fprintf("-----------------------------------------------------------------------------\n");

for it = 1:nTimes
    for tgt = 1:3
        fprintf("  %.1f   |   T%d   | %9.2f   %11.2f   %8.2f   %9.2f   %8.2f\n", ...
            t_all(it),tgt,rng_log(it,tgt),dop_logHz(it,tgt), ...
            vel_log(it,tgt),pwr_logdB(it,tgt),snr_logdB(it,tgt));
    end
end

fprintf("-----------------------------------------------------------------------------\n");

dopplershifted = fd_log;

end

%% Local functions
function dSamp = bistaticDelaySamples(p0,p1,bs,ue0,ue1,c,fs)

Rbase_old = norm(ue0 - bs);
Rbase_new = norm(ue1 - bs);

S_old = norm(p0 - bs) + norm(p0 - ue0) - Rbase_old;
S_new = norm(p1 - bs) + norm(p1 - ue1) - Rbase_new;

dTau = (S_new - S_old)/c;
dSamp = round(dTau * fs);

end

function fd_bi = bistaticDoppler(p,v_tgt,bs,ue_t,v_ue,lambda)

r_tx = p - bs;
r_rx = p - ue_t;

R_tx = norm(r_tx);
R_rx = norm(r_rx);

if R_tx == 0 || R_rx == 0
    fd_bi = 0;
    return;
end

u_tx = r_tx / R_tx;
u_rx = r_rx / R_rx;

fd_bi = (dot(v_tgt,u_tx) + dot(v_tgt - v_ue,u_rx)) / lambda;

end

function y = shiftZeroPad(x,dSamp,Nwant)

x = x(:);
L = numel(x);

if dSamp > 0
    y = [zeros(dSamp,1); x(1:max(L-dSamp,0))];
elseif dSamp < 0
    d = -dSamp;
    y = [x(min(1+d,L+1):L); zeros(d,1)];
else
    y = x;
end

if numel(y) >= Nwant
    y = y(1:Nwant);
else
    y = [y; zeros(Nwant-numel(y),1)];
end

end

function [px,py] = targetTrajectory(p0,v0,a0,t)

px = p0(1) + v0(1)*t + 0.5*a0(1)*t.^2;
py = p0(2) + v0(2)*t + 0.5*a0(2)*t.^2;

end

function S = bistaticPath(px,py,bs,ue_x,ue_y,Rbase)

S = sqrt((px-bs(1)).^2 + (py-bs(2)).^2) + ...
    sqrt((px-ue_x).^2 + (py-ue_y).^2) - Rbase;

end

function detections = cfarDetector(RDM,rng_axis,doppler_axis)

P = abs(RDM).^2;

Pfa = 1e-5;
Tr  = 12;
Gr  = 2;

kernel = [ones(1,Tr), zeros(1,2*Gr+1), ones(1,Tr)];
Nr = sum(kernel(:));

noiseSum = imfilter(P,kernel,"replicate");
mu = noiseSum / max(Nr,1);

alpha = Pfa^(-1/Nr) - 1;
threshold = mu * alpha;

detectionsBinary = P > threshold;
detectionsBinary = bwareaopen(detectionsBinary,3);

CC = bwconncomp(detectionsBinary);
detections = struct("Range",[],"Doppler",[],"Power_dB",[],"SNR_dB",[]);

if CC.NumObjects > 0

    stats = regionprops(CC,P,"PixelIdxList","MaxIntensity");
    detections(numel(stats)).Range = [];

    for k = 1:numel(stats)

        [~,localMaxIdx] = max(P(stats(k).PixelIdxList));
        linIdx = stats(k).PixelIdxList(localMaxIdx);
        [row,col] = ind2sub(size(P),linIdx);

        Ppk = P(row,col);
        localNoise = max(mu(row,col),eps);

        detections(k).Range    = rng_axis(col);
        detections(k).Doppler  = doppler_axis(row);
        detections(k).Power_dB = 10*log10(Ppk + eps);
        detections(k).SNR_dB   = 10*log10(Ppk / localNoise);

    end
end

end

function det = selectBestDetection(detections)

det = struct("Range",nan,"Doppler",nan,"Power_dB",nan,"SNR_dB",nan);

if isempty(detections)
    return;
end

[~,idx] = max([detections.SNR_dB]);
det = detections(idx);

end

function p_sel = selectTrueCandidate(P,p_true)

p_true = p_true(:).';

d1 = norm(P(1,:) - p_true);
d2 = norm(P(2,:) - p_true);

if d1 < d2
    p_sel = P(1,:);
else
    p_sel = P(2,:);
end

end

function plotDetectionCircle(rangeValue,velocityValue,circleColor)

if isnan(rangeValue) || isnan(velocityValue)
    return;
end

plot(rangeValue,velocityValue,"o", ...
    "MarkerSize",9, ...
    "LineWidth",1.8, ...
    "Color",circleColor, ...
    "MarkerFaceColor","none");

end