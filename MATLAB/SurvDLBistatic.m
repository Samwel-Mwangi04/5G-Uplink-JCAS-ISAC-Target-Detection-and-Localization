%% Downlink bistatic surveillance echoes

%% Load inputs
load("powerBudgetAnalysis.mat", ...
     "bs_tgt1","bs_tgt2","bs_tgt3", ...
     "tgt1_ue","tgt2_ue","tgt3_ue", ...
     "Surveillance_dlSNR1","Surveillance_dlSNR2","Surveillance_dlSNR3");

load("RefDLBistatic.mat", ...
     "dl_waveform_tx","dl_mask_tx","Fs","noiseVar","SLOT3_ACTIVE_SYMS");

%% Delays and SNR scaling
c = physconst("LightSpeed");

R_bi = [bs_tgt1 + tgt1_ue, bs_tgt2 + tgt2_ue, bs_tgt3 + tgt3_ue];
t_bi = R_bi / c;
D_bi = round(t_bi * Fs);

SNR_dB  = [Surveillance_dlSNR1, Surveillance_dlSNR2, Surveillance_dlSNR3];
SNR_lin = 10.^(SNR_dB/10);

[numSamp,numCols] = size(dl_waveform_tx);
sigma_common = sqrt(noiseVar/2);

%% Generate clean surveillance echoes
surv_downlinkbistatic = cell(1,3);
dl_mask_rx = cell(1,3);

for k = 1:3
    delayed = delayseq(dl_waveform_tx, t_bi(k), Fs);
    dl_mask_rx{k} = shiftMaskRight(dl_mask_tx, D_bi(k));

    active_power = mean(abs(delayed(dl_mask_rx{k},:)).^2, "all");
    delayed_norm = delayed / sqrt(active_power);

    surv_downlinkbistatic{k} = sqrt(SNR_lin(k) * noiseVar) * delayed_norm;
end

%% Generate receiver noise for later use
noise_downlinkbistatic = cell(1,3);

for k = 1:3
    noise_downlinkbistatic{k} = sigma_common * ...
        (randn(numSamp,numCols) + 1j*randn(numSamp,numCols));
end

%% Assign outputs
surv_downlinkbistatic1 = surv_downlinkbistatic{1};
surv_downlinkbistatic2 = surv_downlinkbistatic{2};
surv_downlinkbistatic3 = surv_downlinkbistatic{3};

noise_downlinkbistatic1 = noise_downlinkbistatic{1};
noise_downlinkbistatic2 = noise_downlinkbistatic{2};
noise_downlinkbistatic3 = noise_downlinkbistatic{3};

dl_mask_rx1 = dl_mask_rx{1};
dl_mask_rx2 = dl_mask_rx{2};
dl_mask_rx3 = dl_mask_rx{3};

%% Save outputs
save("SurvDLBistatic.mat", ...
     "surv_downlinkbistatic1","surv_downlinkbistatic2","surv_downlinkbistatic3", ...
     "noise_downlinkbistatic1","noise_downlinkbistatic2","noise_downlinkbistatic3", ...
     "dl_mask_tx","dl_mask_rx1","dl_mask_rx2","dl_mask_rx3", ...
     "Fs","noiseVar","sigma_common","t_bi","D_bi","SNR_dB", ...
     "SLOT3_ACTIVE_SYMS","-v7.3");

%% Local function
function shifted_mask = shiftMaskRight(mask, delay_samples)
    delay_samples = min(max(delay_samples,0), numel(mask));
    shifted_mask = [false(delay_samples,1); mask(1:end-delay_samples)];
end