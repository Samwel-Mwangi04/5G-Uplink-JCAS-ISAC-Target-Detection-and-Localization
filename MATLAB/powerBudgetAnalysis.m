function [communicationBudget_dBm, ...
          monostaticBudget1_dBm, monostaticBudget2_dBm, monostaticBudget3_dBm, ...
          bistaticBudget1_dBm,   bistaticBudget2_dBm,   bistaticBudget3_dBm, ...
          dists] = ...
    powerBudgetAnalysis(xbs, ybs, xue, yue, xt1, yt1, xt2, yt2, xt3, yt3)

    %% Euclidean distances
    dists.bs_ue   = hypot(xbs - xue, ybs - yue);
    dists.bs_tgt1 = hypot(xbs - xt1, ybs - yt1);
    dists.bs_tgt2 = hypot(xbs - xt2, ybs - yt2);
    dists.bs_tgt3 = hypot(xbs - xt3, ybs - yt3);
    dists.tgt1_ue = hypot(xt1 - xue, yt1 - yue);
    dists.tgt2_ue = hypot(xt2 - xue, yt2 - yue);
    dists.tgt3_ue = hypot(xt3 - xue, yt3 - yue);
    disp(dists);

    bs_ue   = dists.bs_ue;
    bs_tgt1 = dists.bs_tgt1;  bs_tgt2 = dists.bs_tgt2;  bs_tgt3 = dists.bs_tgt3;
    tgt1_ue = dists.tgt1_ue;  tgt2_ue = dists.tgt2_ue;  tgt3_ue = dists.tgt3_ue;

    %% Parameters
    f = 3.44e9;                    % Hz
    c = 3e8;                       % m/s
    lambda = c / f;                % m
    G_bs = 17.5;                   % dBi
    G_ue = 2;                      % dBi
    G_ue_linear = 10^(G_ue/10);    % linear
    sigma_dBsm = 10;               % target 1&2 (car) dBsm
    sigma = 10^(sigma_dBsm/10);    % target 1&2 (car) m^2
    sigma3_dBsm = 20;             % target 3 (clutter) dBsm
    sigma3 = 10^(sigma3_dBsm/10);  % target 3 (clutter) m^2
    Pbs_watts = 13;                % W (BS)
    Pbs_dBm = 10*log10(Pbs_watts*1000); % dBm (BS)
    Pue_watts = 0.2;              % W (UE)

    %% Noise power (dBm)
    k = physconst('Boltzmann');
    T = 290;          % K
    B = 40e6;         % Hz
    NF = 6;           % dB
    Pnoise_watts = k*T*B*10^(NF/10);
    Pnoise_dBm   = 10*log10(Pnoise_watts*1000);

    %% Communications link (BS - UE)
    FSPL = 20*log10((4*pi*f*bs_ue)/c);
    communicationBudget_dBm = Pbs_dBm + G_bs + G_ue - FSPL;

    %% Monostatic sensing (UE–target)
    monoWatts1 = (Pue_watts * G_ue_linear^2 * lambda^2 * sigma) / ((4*pi)^3 * tgt1_ue^4);
    monoWatts2 = (Pue_watts * G_ue_linear^2 * lambda^2 * sigma) / ((4*pi)^3 * tgt2_ue^4);
    monoWatts3 = (Pue_watts * G_ue_linear^2 * lambda^2 * sigma) / ((4*pi)^3 * tgt3_ue^4);

    monostaticBudget1_dBm = 10*log10(monoWatts1*1000);
    monostaticBudget2_dBm = 10*log10(monoWatts2*1000);
    monostaticBudget3_dBm = 10*log10(monoWatts3*1000);

    %% Bistatic sensing (BS–target–UE)
    Gbs_lin = 10^(G_bs/10);
    Gue_lin = 10^(G_ue/10);

    bistaticWatts1 = (Pbs_watts * Gbs_lin * Gue_lin * lambda^2 * sigma) / ((4*pi)^3 * bs_tgt1^2 * tgt1_ue^2);
    bistaticWatts2 = (Pbs_watts * Gbs_lin * Gue_lin * lambda^2 * sigma) / ((4*pi)^3 * bs_tgt2^2 * tgt2_ue^2);
    bistaticWatts3 = (Pbs_watts * Gbs_lin * Gue_lin * lambda^2 * sigma3) / ((4*pi)^3 * bs_tgt3^2 * tgt3_ue^2);

    bistaticBudget1_dBm = 10*log10(bistaticWatts1*1000);
    bistaticBudget2_dBm = 10*log10(bistaticWatts2*1000);
    bistaticBudget3_dBm = 10*log10(bistaticWatts3*1000);

    %% Output
    fprintf('Communication Link Budget:   %.3f dBm\n', communicationBudget_dBm);
    fprintf('Monostatic Sensing Budget1:  %.3f dBm\n', monostaticBudget1_dBm);
    fprintf('Monostatic Sensing Budget2:  %.3f dBm\n', monostaticBudget2_dBm);
    fprintf('Monostatic Sensing Budget3:  %.3f dBm\n', monostaticBudget3_dBm);
    fprintf('Bistatic Sensing Budget1:    %.3f dBm\n', bistaticBudget1_dBm);
    fprintf('Bistatic Sensing Budget2:    %.3f dBm\n', bistaticBudget2_dBm);
    fprintf('Bistatic Sensing Budget3:    %.3f dBm\n', bistaticBudget3_dBm);

    %% SNR Calculation (dB)
    Reference_dlSNR   = communicationBudget_dBm - Pnoise_dBm;
    Surveillance_ulSNR1 = monostaticBudget1_dBm - Pnoise_dBm;
    Surveillance_ulSNR2 = monostaticBudget2_dBm - Pnoise_dBm;
    Surveillance_ulSNR3 = monostaticBudget3_dBm - Pnoise_dBm;
    Surveillance_dlSNR1 = bistaticBudget1_dBm - Pnoise_dBm;
    Surveillance_dlSNR2 = bistaticBudget2_dBm - Pnoise_dBm;
    Surveillance_dlSNR3 = bistaticBudget3_dBm - Pnoise_dBm;

    fprintf('Reference downlink SNR:      %.3f dB\n', Reference_dlSNR);
    fprintf('Surveillance uplink SNR1:    %.3f dB\n', Surveillance_ulSNR1);
    fprintf('Surveillance uplink SNR2:    %.3f dB\n', Surveillance_ulSNR2);
    fprintf('Surveillance uplink SNR3:    %.3f dB\n', Surveillance_ulSNR3);
    fprintf('Surveillance downlink SNR1:  %.3f dB\n', Surveillance_dlSNR1);
    fprintf('Surveillance downlink SNR2:  %.3f dB\n', Surveillance_dlSNR2);
    fprintf('Surveillance downlink SNR3:  %.3f dB\n', Surveillance_dlSNR3);

    %% Save results
    save('powerBudgetAnalysis.mat', ...
        "Surveillance_ulSNR1","Surveillance_ulSNR2","Surveillance_ulSNR3", ...
        "tgt1_ue","tgt2_ue","tgt3_ue","bs_ue","bs_tgt1","bs_tgt2","bs_tgt3", ...
        "Reference_dlSNR","Surveillance_dlSNR1","Surveillance_dlSNR2","Surveillance_dlSNR3", ...
        "xbs","ybs","xue","yue",'xt1','yt1','xt2','yt2','xt3','yt3');

end
