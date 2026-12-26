%% UL surveillance signals

%% Loading reference signal, noise floor and path budgets
load("powerBudgetAnalysis.mat", "Surveillance_ulSNR1","Surveillance_ulSNR2","Surveillance_ulSNR3", ...
     "tgt1_ue","tgt2_ue","tgt3_ue");

Sref = load("RefULMonostatic.mat", "ref_uplinkmonostatic_ul","ul_mask_tx","info","cfgUL", ...
     "Fs","noiseVar_ul","sigma_common_ul");

ref_uplinkmonostatic_ul = Sref.ref_uplinkmonostatic_ul;
ul_mask_tx              = logical(Sref.ul_mask_tx(:));
info                    = Sref.info;
cfgUL                   = Sref.cfgUL;
Fs                      = Sref.Fs;
noiseVar_ul             = Sref.noiseVar_ul;
sigma_common_ul         = Sref.sigma_common_ul;

c = physconst("LightSpeed");
[numSamp, numCols] = size(ref_uplinkmonostatic_ul);
t_ms = (0:numSamp-1).' / Fs * 1e3;

%% Round-trip propagation delays
tau_rt1 = 2*tgt1_ue/c;  D1 = round(tau_rt1*Fs);
tau_rt2 = 2*tgt2_ue/c;  D2 = round(tau_rt2*Fs);
tau_rt3 = 2*tgt3_ue/c;  D3 = round(tau_rt3*Fs);

%% Creating delayed target echoes
delayed1 = delayseq(ref_uplinkmonostatic_ul, tau_rt1, Fs);
delayed2 = delayseq(ref_uplinkmonostatic_ul, tau_rt2, Fs);
delayed3 = delayseq(ref_uplinkmonostatic_ul, tau_rt3, Fs);

%% Aligning the active UL masks with each delayed echo
ul_mask_rx1 = shiftMaskRight(ul_mask_tx, D1);
ul_mask_rx2 = shiftMaskRight(ul_mask_tx, D2);
ul_mask_rx3 = shiftMaskRight(ul_mask_tx, D3);

%% Normalizing each echo using only its active UL samples
[delayed1_n, Psignal1] = normalizeActive(delayed1, ul_mask_rx1);
[delayed2_n, Psignal2] = normalizeActive(delayed2, ul_mask_rx2);
[delayed3_n, Psignal3] = normalizeActive(delayed3, ul_mask_rx3);

%% Scaling the echoes to the target surveillance SNRs
SNR1_dB = Surveillance_ulSNR1;  SNR1 = 10^(SNR1_dB/10);
SNR2_dB = Surveillance_ulSNR2;  SNR2 = 10^(SNR2_dB/10);
SNR3_dB = Surveillance_ulSNR3;  SNR3 = 10^(SNR3_dB/10);

scale1 = sqrt(SNR1 * noiseVar_ul);
scale2 = sqrt(SNR2 * noiseVar_ul);
scale3 = sqrt(SNR3 * noiseVar_ul);

delayed1_scaled = scale1 * delayed1_n;
delayed2_scaled = scale2 * delayed2_n;
delayed3_scaled = scale3 * delayed3_n;

%% Adding receiver noise to each surveillance channel
n1 = sigma_common_ul * (randn(numSamp,numCols) + 1j*randn(numSamp,numCols));

surv_uplinkmonostatic1 = delayed1_scaled + n1;
surv_uplinkmonostatic2 = delayed2_scaled + n1;
surv_uplinkmonostatic3 = delayed3_scaled + n1;

%% Checking measured in-burst SNRs
measSNR1 = measureSNR(delayed1_scaled, n1, ul_mask_rx1);
measSNR2 = measureSNR(delayed2_scaled, n1, ul_mask_rx2);
measSNR3 = measureSNR(delayed3_scaled, n1, ul_mask_rx3);

fprintf("Measured UL surveillance SNRs:\n");
fprintf("Target 1: %.3f dB\n", measSNR1);
fprintf("Target 2: %.3f dB\n", measSNR2);
fprintf("Target 3: %.3f dB\n", measSNR3);

%% Time-domain plots of the active UL surveillance echoes
plotActiveMagnitude(t_ms, surv_uplinkmonostatic1, ul_mask_rx1, "UL surveillance magnitude - Target 1");
plotActiveMagnitude(t_ms, surv_uplinkmonostatic2, ul_mask_rx2, "UL surveillance magnitude - Target 2");
plotActiveMagnitude(t_ms, surv_uplinkmonostatic3, ul_mask_rx3, "UL surveillance magnitude - Target 3");

%% Saving surveillance outputs
save("SurvULMonostatic.mat", "surv_uplinkmonostatic1","surv_uplinkmonostatic2","surv_uplinkmonostatic3", ...
     "ul_mask_tx","ul_mask_rx1","ul_mask_rx2","ul_mask_rx3", ...
     "Fs","D1","D2","D3","tau_rt1","tau_rt2","tau_rt3", ...
     "SNR1_dB","SNR2_dB","SNR3_dB","measSNR1","measSNR2","measSNR3", ...
     "noiseVar_ul","sigma_common_ul","Psignal1","Psignal2","Psignal3","scale1","scale2","scale3", ...
     "info","cfgUL","-v7.3");

%% Local helper functions
function [x_norm, Psignal] = normalizeActive(x, activeMask)
    Psignal = mean(abs(x(activeMask,:)).^2, "all");
    x_norm = x / sqrt(Psignal);
end

function snr_dB = measureSNR(signal, noise, activeMask)
    Ps = mean(abs(signal(activeMask,:)).^2, "all");
    Pn = mean(abs(noise(activeMask,:)).^2, "all");
    snr_dB = 10*log10(Ps/Pn);
end

function out = shiftMaskRight(mask, delaySamples)
    N = numel(mask);
    delaySamples = min(max(delaySamples,0),N);
    out = false(N,1);
    out(delaySamples+1:end) = mask(1:N-delaySamples);
end

function plotActiveMagnitude(t_ms, x, activeMask, plotTitle)
    y = mag2db(abs(x(:,1)));
    y(~activeMask) = NaN;

    figure;
    plot(t_ms, y);
    grid on;
    xlabel("Time (ms)");
    ylabel("Magnitude (dB)");
    title(plotTitle);
end
