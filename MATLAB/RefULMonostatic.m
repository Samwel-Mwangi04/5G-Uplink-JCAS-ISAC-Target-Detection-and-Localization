%% Uplink reference signal
%% Load shared receiver noise floor from downlink reference
Sdl = load('RefDLBistatic.mat', 'noiseVar');
noiseVar_ul = Sdl.noiseVar;
sigma_common_ul = sqrt(noiseVar_ul/2);

%% Uplink carrier configuration
cfgUL = nrULCarrierConfig;
cfgUL.Label = 'Carrier1';
cfgUL.FrequencyRange = 'FR1';
cfgUL.ChannelBandwidth = 40;
cfgUL.NCellID = 1;
cfgUL.NumSubframes = 100;
cfgUL.InitialNSubframe = 0;
cfgUL.WindowingPercent = 0;
cfgUL.SampleRate = [];
cfgUL.CarrierFrequency = 3440000000;

%% SCS specific carriers
scscarrier = nrSCSCarrierConfig;
scscarrier.SubcarrierSpacing = 30;
scscarrier.NSizeGrid = 106;
scscarrier.NStartGrid = 3;
cfgUL.SCSCarriers = {scscarrier};

%% Bandwidth Part
bwp = nrWavegenBWPConfig;
bwp.BandwidthPartID = 1;
bwp.Label = 'BWP1';
bwp.SubcarrierSpacing = 30;
bwp.CyclicPrefix = 'normal';
bwp.NSizeBWP = 106;
bwp.NStartBWP = 3;
cfgUL.BandwidthParts = {bwp};

%% Intracell Guard Bands 
gb = nrIntraCellGuardBandsConfig;
gb.GuardBandSize = zeros(0,2);
gb.SubcarrierSpacing = 15;
cfgUL.IntraCellGuardBands = {gb};

%% PUSCH Instances 
% PUSCH 1
pusch1 = nrWavegenPUSCHConfig;
pusch1.Enable = true; 
pusch1.Label = 'PUSCH1'; 
pusch1.Power = 0;
pusch1.BandwidthPartID = 1; 
pusch1.Modulation = 'QPSK'; 
pusch1.NumLayers = 1;
pusch1.MappingType = 'B'; 
pusch1.SymbolAllocation = [12 2];
pusch1.SlotAllocation = 3; 
pusch1.Period = 5; 
pusch1.PRBSet = 0:105;
pusch1.TransformPrecoding = false; 
pusch1.TransmissionScheme = 'nonCodebook';
pusch1.NumAntennaPorts = 1; 
pusch1.TPMI = 0; 
pusch1.CodebookType = 'codebook1_ng1n4n1';
pusch1.FrequencyHopping = 'neither'; 
pusch1.SecondHopStartPRB = 1;
pusch1.Interlacing = false; 
pusch1.RNTI = 1; 
pusch1.NID = [];
pusch1.Coding = true; 
pusch1.TargetCodeRate = 0.513671875; 
pusch1.XOverhead = 0;
pusch1.LimitedBufferRateMatching = false; 
pusch1.MaxNumLayers = 8;
pusch1.MCSTable = 'qam256'; 
pusch1.RVSequence = [0 2 3 1];
pusch1.DataSource = 'PN9-ITU'; 
pusch1.DMRSPower = 0; 
pusch1.EnablePTRS = false;

pusch1DMRS = nrPUSCHDMRSConfig;
pusch1DMRS.DMRSConfigurationType = 1;
pusch1DMRS.DMRSTypeAPosition    = 2;
pusch1DMRS.DMRSAdditionalPosition = 0;
pusch1DMRS.DMRSLength           = 1;
pusch1DMRS.NumCDMGroupsWithoutData = 2;
pusch1.DMRS = pusch1DMRS;

% PUSCH 2
pusch2 = nrWavegenPUSCHConfig;
pusch2.Enable = true; 
pusch2.Label = 'PUSCH2'; 
pusch2.Power = 0;
pusch2.BandwidthPartID = 1; 
pusch2.Modulation = 'QPSK'; 
pusch2.NumLayers = 1;
pusch2.MappingType = 'B'; 
pusch2.SymbolAllocation = [0 14];
pusch2.SlotAllocation = 4; 
pusch2.Period = 5; 
pusch2.PRBSet = 0:105;
pusch2.TransformPrecoding = false; 
pusch2.TransmissionScheme = 'nonCodebook';
pusch2.NumAntennaPorts = 1; 
pusch2.TPMI = 0; 
pusch2.CodebookType = 'codebook1_ng1n4n1';
pusch2.FrequencyHopping = 'neither'; 
pusch2.SecondHopStartPRB = 1;
pusch2.Interlacing = false; 
pusch2.RNTI = 1; 
pusch2.NID = [];
pusch2.Coding = true; 
pusch2.TargetCodeRate = 0.513671875; 
pusch2.XOverhead = 0;
pusch2.LimitedBufferRateMatching = false; 
pusch2.MaxNumLayers = 8;
pusch2.MCSTable = 'qam256'; 
pusch2.RVSequence = [0 2 3 1];
pusch2.DataSource = 'PN9-ITU'; 
pusch2.DMRSPower = 0; 
pusch2.EnablePTRS = false;

puschdmrs = nrPUSCHDMRSConfig;
puschdmrs.DMRSConfigurationType  = 1;
puschdmrs.DMRSTypeAPosition      = 2;
puschdmrs.DMRSAdditionalPosition = 0;
puschdmrs.DMRSLength             = 1;
puschdmrs.NumCDMGroupsWithoutData = 2;
pusch2.DMRS = puschdmrs;

% contiguous bandwidth 
% RB utilization 
eta = 0.5;                         
Nrb = scscarrier.NSizeGrid;
rbSubset = sort(randperm(Nrb, max(1, round(eta*Nrb)))) - 1; 
 
pusch1.PRBSet = rbSubset;
pusch2.PRBSet = rbSubset;

% Time duty
duty = 1;                        
len1 = max(1, round(duty*2));
len2 = max(1, round(duty*14));
pusch1.SymbolAllocation = [14-len1, len1];   
pusch2.SymbolAllocation = [0, len2];         

cfgUL.PUSCH = {pusch1,pusch2};

%% Disabling unused uplink channels
cfgUL.PUCCH = {nrWavegenPUCCH0Config('Enable',false)};
cfgUL.SRS = {nrWavegenSRSConfig('Enable',false)};

%% Generating uplink waveform
[ref_uplinkmonostatic, info] = nrWaveformGenerator(cfgUL);

Fs = info.ResourceGrids(1).Info.SampleRate;
[numSamp, numCols] = size(ref_uplinkmonostatic);
t_ms = (0:numSamp-1).' / Fs * 1e3;

%% OFDM-symbol based UL mask -- derived dynamically from the ACTUAL
%% PUSCH allocations (so it never desyncs from duty/eta changes)
ofiTmp = nrOFDMInfo(scscarrier.NSizeGrid, scscarrier.SubcarrierSpacing, ...
    'CyclicPrefix', bwp.CyclicPrefix);
symbolsPerSlot = ofiTmp.SymbolsPerSlot;
slotsPerPeriod = pusch1.Period;   % 5, shared by both PUSCH instances

activeInCycle = computeActiveSymbols(cfgUL.PUSCH, symbolsPerSlot);

ul_mask_tx = makeULMask_NR(scscarrier.NSizeGrid, scscarrier.SubcarrierSpacing, ...
    bwp.CyclicPrefix, cfgUL.NumSubframes, slotsPerPeriod, activeInCycle, numSamp);

%% Keeping only active UL bursts
ref_uplinkmonostatic_ul = ref_uplinkmonostatic;
ref_uplinkmonostatic_ul(~ul_mask_tx,:) = 0;

%% Normalizing using only active UL samples
Psignal_ul = mean(abs(ref_uplinkmonostatic_ul(ul_mask_tx,:)).^2, 'all');
Psignal_ul_dB = 10 * log10(Psignal_ul);
disp(Psignal_ul_dB);


ref_uplinkmonostatic_ul = ref_uplinkmonostatic_ul / sqrt(Psignal_ul);

%% Time-domain magnitude plot
figure;
y_ul = mag2db(abs(ref_uplinkmonostatic_ul(:,1)));
y_ul(~ul_mask_tx) = NaN;
plot(t_ms, y_ul);
grid on;
xlabel('Time (ms)');
ylabel('Magnitude (dB)');
title('UL monostatic reference magnitude');

%% Spectrogram
samplerate = info.ResourceGrids(1).Info.SampleRate;
nfft = info.ResourceGrids(1).Info.Nfft;

figure;
spectrogram(ref_uplinkmonostatic_ul(:,1), ones(nfft,1), 0, ...
    nfft, 'centered', samplerate, 'yaxis', 'MinThreshold', -130);
title('Spectrogram of 5G UL reference signal');

%% Save reference waveform, mask and receiver noise floor
save('RefULMonostatic.mat', ...
    'ref_uplinkmonostatic_ul', ...
    'ref_uplinkmonostatic', ...
    'ul_mask_tx', ...
    'info', ...
    'cfgUL', ...
    'scscarrier', ...
    'bwp', ...
    'Fs', ...
    'noiseVar_ul', ...
    'sigma_common_ul', ...
    'Psignal_ul', ...
    '-v7.3');

%% Compute the set of "active-in-cycle" OFDM symbol indices directly
%% from a cell array of nrWavegenPUSCHConfig objects. Each PUSCH's
%% SlotAllocation/SymbolAllocation is converted to absolute symbol
%% offsets within one Period-length cycle, so the mask always matches
%% whatever duty/allocation values are currently configured.
function activeInCycle = computeActiveSymbols(puschList, symbolsPerSlot)
    activeInCycle = [];
    for k = 1:numel(puschList)
        p = puschList{k};
        if ~p.Enable
            continue;
        end
        for slotIdx = p.SlotAllocation(:).'   % supports multiple slots too
            symStart = slotIdx*symbolsPerSlot + p.SymbolAllocation(1);
            symEnd   = symStart + p.SymbolAllocation(2) - 1;
            activeInCycle = [activeInCycle, symStart:symEnd]; %#ok<AGROW>
        end
    end
    activeInCycle = unique(activeInCycle);
end

%% OFDM-symbol based UL mask function 
function ul_mask = makeULMask_NR(NRB, SCS, CP, numSubframes, ...
    slotsPerPeriod, activeInCycle, waveLen)

    ofi = nrOFDMInfo(NRB, SCS, 'CyclicPrefix', CP);

    if isfield(ofi,'FFTLength')
        nfft = ofi.FFTLength;
    else
        nfft = ofi.Nfft;
    end

    cpLensSlot = ofi.CyclicPrefixLengths(:);
    symbolsPerSlot = ofi.SymbolsPerSlot;
    slotsPerSubframe = ofi.SlotsPerSubframe;
    numSlots = slotsPerSubframe * numSubframes;

    symLensSlot = nfft + cpLensSlot;
    symLens = repmat(symLensSlot, numSlots, 1);
    symBeg = [1; cumsum(symLens(1:end-1)) + 1];

    cycleSymbols = slotsPerPeriod * symbolsPerSlot;
    ul_mask = false(sum(symLens),1);

    for s = 1:numel(symLens)
        symbolInCycle = mod(s-1, cycleSymbols);

        if any(symbolInCycle == activeInCycle)
            idxStart = symBeg(s);
            idxEnd = idxStart + symLens(s) - 1;
            ul_mask(idxStart:idxEnd) = true;
        end
    end

    if numel(ul_mask) ~= waveLen
        L = min(numel(ul_mask), waveLen);
        tmp = false(waveLen,1);
        tmp(1:L) = ul_mask(1:L);
        ul_mask = tmp;
    end
end