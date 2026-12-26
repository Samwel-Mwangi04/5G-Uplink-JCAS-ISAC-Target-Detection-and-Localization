%% Reference downlink signal generation

%% Loading link budget values
load("powerBudgetAnalysis.mat", "bs_ue", "Reference_dlSNR");

R = bs_ue;                         % BS-to-UE distance (m)
c = physconst("LightSpeed");
tref = R/c;                        % propagation delay of the reference path (s)
SNR = Reference_dlSNR;             % required reference SNR (dB)

%% Downlink carrier configuration
cfgDL = nrDLCarrierConfig;
cfgDL.Label = "Carrier1";
cfgDL.FrequencyRange = "FR1";
cfgDL.ChannelBandwidth = 40;
cfgDL.NCellID = 1;
cfgDL.NumSubframes = 100;
cfgDL.InitialNSubframe = 0;
cfgDL.WindowingPercent = 0;
cfgDL.SampleRate = [];
cfgDL.CarrierFrequency = 3.44e9;
        
%% SCS carrier and bandwidth part
scscarrier = nrSCSCarrierConfig;
scscarrier.SubcarrierSpacing = 30;
scscarrier.NSizeGrid = 106;
scscarrier.NStartGrid = 3;
cfgDL.SCSCarriers = {scscarrier};

bwp = nrWavegenBWPConfig;
bwp.BandwidthPartID = 1;
bwp.Label = "BWP1";
bwp.SubcarrierSpacing = 30;
bwp.CyclicPrefix = "normal";
bwp.NSizeBWP = 106;
bwp.NStartBWP = 3;
cfgDL.BandwidthParts = {bwp};

%% Synchronization signal burst
ssburst = nrWavegenSSBurstConfig;
ssburst.Enable = true;
ssburst.Power = 0;
ssburst.BlockPattern = "Case B";
ssburst.TransmittedBlocks = ones(1,4);
ssburst.Period = 20;
ssburst.NCRBSSB = [];
ssburst.KSSB = 0;
ssburst.DataSource = "MIB";
ssburst.DMRSTypeAPosition = 2;
ssburst.CellBarred = false;
ssburst.IntraFreqReselection = false;
ssburst.PDCCHConfigSIB1 = 0;
ssburst.SubcarrierSpacingCommon = 30;
cfgDL.SSBurst = ssburst;

%% CORESET and search space
coreset1 = nrCORESETConfig;
coreset1.CORESETID = 0;
coreset1.Label = "CORESET0";
coreset1.FrequencyResources = ones(1,8);
coreset1.Duration = 2;
coreset1.CCEREGMapping = "interleaved";
coreset1.REGBundleSize = 6;
coreset1.InterleaverSize = 2;
coreset1.ShiftIndex = 0;
coreset1.PrecoderGranularity = "sameAsREG-bundle";
coreset1.RBOffset = [];

coreset2 = nrCORESETConfig;
coreset2.CORESETID = 1;
coreset2.Label = "CORESET1";
coreset2.FrequencyResources = ones(1,8);
coreset2.Duration = 2;
coreset2.CCEREGMapping = "interleaved";
coreset2.REGBundleSize = 6;
coreset2.InterleaverSize = 2;
coreset2.ShiftIndex = 0;
coreset2.PrecoderGranularity = "sameAsREG-bundle";
coreset2.RBOffset = [];

cfgDL.CORESET = {coreset1, coreset2};

searchspace = nrSearchSpaceConfig;
searchspace.SearchSpaceID = 1;
searchspace.Label = "SearchSpace1";
searchspace.CORESETID = 1;
searchspace.SearchSpaceType = "ue";
searchspace.StartSymbolWithinSlot = 0;
searchspace.SlotPeriodAndOffset = [1 0];
searchspace.Duration = 1;
searchspace.NumCandidates = [8 8 4 2 1];
cfgDL.SearchSpaces = {searchspace};

%% PDCCH configuration
pdcch = nrWavegenPDCCHConfig;
pdcch.Enable = true;
pdcch.Label = "PDCCH1";
pdcch.Power = 0;
pdcch.BandwidthPartID = 1;
pdcch.SearchSpaceID = 1;
pdcch.AggregationLevel = 8;
pdcch.AllocatedCandidate = 1;
pdcch.CCEOffset = [];
pdcch.SlotAllocation = 0;
pdcch.Period = 2;
pdcch.Coding = true;
pdcch.DataBlockSize = 20;
pdcch.DataSource = "PN9-ITU";
pdcch.RNTI = 1;
pdcch.DMRSScramblingID = 2;
pdcch.DMRSPower = 0;
cfgDL.PDCCH = {pdcch};

%% PDSCH configuration
pdsch1 = nrWavegenPDSCHConfig;
pdsch1.Enable = true;
pdsch1.Label = "PDSCH1";
pdsch1.Power = 0;
pdsch1.BandwidthPartID = 1;
pdsch1.Modulation = "QPSK";
pdsch1.NumLayers = 1;
pdsch1.MappingType = "A";
pdsch1.ReservedCORESET = [];
pdsch1.SymbolAllocation = [0 14];
pdsch1.SlotAllocation = 0:2;
pdsch1.Period = 5;
pdsch1.PRBSet = 0:105;
pdsch1.PRBSetType = "VRB";
pdsch1.VRBToPRBInterleaving = false;
pdsch1.VRBBundleSize = 2;
pdsch1.NID = [];
pdsch1.RNTI = 1;
pdsch1.Coding = true;
pdsch1.TargetCodeRate = 0.513671875;
pdsch1.TBScaling = 1;
pdsch1.XOverhead = 0;
pdsch1.LimitedBufferRateMatching = true;
pdsch1.MaxNumLayers = 8;
pdsch1.MCSTable = "qam256";
pdsch1.RVSequence = [0 2 3 1];
pdsch1.DataSource = "PN9-ITU";
pdsch1.DMRSPower = 0;
pdsch1.EnablePTRS = false;
pdsch1.PTRSPower = 0;

pdsch1ReservedPRB = nrPDSCHReservedConfig;
pdsch1ReservedPRB.PRBSet = [];
pdsch1ReservedPRB.SymbolSet = [];
pdsch1ReservedPRB.Period = [];
pdsch1.ReservedPRB = {pdsch1ReservedPRB};

pdsch1DMRS = nrPDSCHDMRSConfig;
pdsch1DMRS.DMRSConfigurationType = 1;
pdsch1DMRS.DMRSReferencePoint = "CRB0";
pdsch1DMRS.DMRSTypeAPosition = 2;
pdsch1DMRS.DMRSAdditionalPosition = 0;
pdsch1DMRS.DMRSLength = 1;
pdsch1DMRS.CustomSymbolSet = [];
pdsch1DMRS.DMRSPortSet = [];
pdsch1DMRS.NIDNSCID = [];
pdsch1DMRS.NSCID = 0;
pdsch1DMRS.NumCDMGroupsWithoutData = 2;
pdsch1DMRS.DMRSDownlinkR16 = false;
pdsch1DMRS.DMRSEnhancedR18 = false;
pdsch1.DMRS = pdsch1DMRS;

pdsch1PTRS = nrPDSCHPTRSConfig;
pdsch1PTRS.TimeDensity = 1;
pdsch1PTRS.FrequencyDensity = 2;
pdsch1PTRS.REOffset = "00";
pdsch1PTRS.PTRSPortSet = [];
pdsch1.PTRS = pdsch1PTRS;

pdsch2 = nrWavegenPDSCHConfig;
pdsch2.Enable = true;
pdsch2.Label = "PDSCH2";
pdsch2.Power = 0;
pdsch2.BandwidthPartID = 1;
pdsch2.Modulation = "QPSK";
pdsch2.NumLayers = 1;
pdsch2.MappingType = "A";
pdsch2.ReservedCORESET = [];
pdsch2.SymbolAllocation = [0 10];
pdsch2.SlotAllocation = 3;
pdsch2.Period = 5;
pdsch2.PRBSet = 0:105;
pdsch2.PRBSetType = "VRB";
pdsch2.VRBToPRBInterleaving = false;
pdsch2.VRBBundleSize = 2;
pdsch2.NID = [];
pdsch2.RNTI = 1;
pdsch2.Coding = true;
pdsch2.TargetCodeRate = 0.513671875;
pdsch2.TBScaling = 1;
pdsch2.XOverhead = 0;
pdsch2.LimitedBufferRateMatching = true;
pdsch2.MaxNumLayers = 8;
pdsch2.MCSTable = "qam256";
pdsch2.RVSequence = [0 2 3 1];
pdsch2.DataSource = "PN9-ITU";
pdsch2.DMRSPower = 0;
pdsch2.EnablePTRS = false;
pdsch2.PTRSPower = 0;

pdsch2ReservedPRB = nrPDSCHReservedConfig;
pdsch2ReservedPRB.PRBSet = [];
pdsch2ReservedPRB.SymbolSet = [];
pdsch2ReservedPRB.Period = [];
pdsch2.ReservedPRB = {pdsch2ReservedPRB};

pdsch2DMRS = nrPDSCHDMRSConfig;
pdsch2DMRS.DMRSConfigurationType = 1;
pdsch2DMRS.DMRSReferencePoint = "CRB0";
pdsch2DMRS.DMRSTypeAPosition = 2;
pdsch2DMRS.DMRSAdditionalPosition = 0;
pdsch2DMRS.DMRSLength = 1;
pdsch2DMRS.CustomSymbolSet = [];
pdsch2DMRS.DMRSPortSet = [];
pdsch2DMRS.NIDNSCID = [];
pdsch2DMRS.NSCID = 0;
pdsch2DMRS.NumCDMGroupsWithoutData = 2;
pdsch2DMRS.DMRSDownlinkR16 = false;
pdsch2DMRS.DMRSEnhancedR18 = false;
pdsch2.DMRS = pdsch2DMRS;

pdsch2PTRS = nrPDSCHPTRSConfig;
pdsch2PTRS.TimeDensity = 1;
pdsch2PTRS.FrequencyDensity = 2;
pdsch2PTRS.REOffset = "00";
pdsch2PTRS.PTRSPortSet = [];
pdsch2.PTRS = pdsch2PTRS;

% % RB utilization 
eta = 0.5;                         
Nrb = scscarrier.NSizeGrid;
rbSubset = sort(randperm(Nrb, max(1, round(eta*Nrb)))) - 1; 

pdsch1.PRBSet = rbSubset;
pdsch2.PRBSet = rbSubset;



% Time duty  
duty = 1;                        
pdsch1.SymbolAllocation = [0 max(1, round(duty*14))];   
pdsch2.SymbolAllocation = [0 max(1, round(duty*10))];

cfgDL.PDSCH = {pdsch1, pdsch2};

%% CSI-RS configuration
csirs = nrWavegenCSIRSConfig;
csirs.Enable = false;
csirs.Label = "CSIRS1";
csirs.Power = 0;
csirs.BandwidthPartID = 1;
csirs.CSIRSType = "nzp";
csirs.CSIRSPeriod = [4 0];
csirs.RowNumber = 3;
csirs.Density = "one";
csirs.SymbolLocations = 0;
csirs.SubcarrierLocations = 0;
csirs.NumRB = 52;
csirs.RBOffset = 0;
csirs.NID = 0;
cfgDL.CSIRS = {csirs};

%% Generating the downlink waveform
[dl_waveform, info] = nrWaveformGenerator(cfgDL);

Fs = info.ResourceGrids(1).Info.SampleRate;
carrier_frequency = cfgDL.CarrierFrequency;
[numSamp, numCols] = size(dl_waveform);

%% OFDM-based DL transmit mask -- derived dynamically from the ACTUAL
%% PDSCH allocations (so it never desyncs from duty/eta changes)
ofiTmp = nrOFDMInfo(scscarrier.NSizeGrid, scscarrier.SubcarrierSpacing, ...
    'CyclicPrefix', bwp.CyclicPrefix);
symbolsPerSlot = ofiTmp.SymbolsPerSlot;
slotsPerPeriod = pdsch1.Period;   % 5, shared by both PDSCH instances

activeInCycle = computeActiveSymbolsDL(cfgDL.PDSCH, symbolsPerSlot);

% kept for logging/inspection -- now reflects the ACTUAL duty-scaled length
SLOT3_ACTIVE_SYMS = pdsch2.SymbolAllocation(2);

dl_mask_tx = makeDLMask_NR(scscarrier.NSizeGrid, scscarrier.SubcarrierSpacing, ...
    bwp.CyclicPrefix, cfgDL.NumSubframes, slotsPerPeriod, activeInCycle, numSamp);

dl_waveform_tx = dl_waveform;
dl_waveform_tx(~dl_mask_tx,:) = 0;

%% Applying reference-path delay and aligning the receive mask
delayed_signal = delayseq(dl_waveform_tx, tref, Fs);

D_round = round(tref*Fs);
dl_mask_rx = false(numSamp,1);

if D_round < numSamp
    dl_mask_rx((D_round+1):end) = dl_mask_tx(1:(end-D_round));
end

%% Normalizing the active DL samples
activeSamples = delayed_signal(dl_mask_rx,:);
Psignal = mean(abs(activeSamples(:)).^2);
Psignal_dl_dB = 10 * log10(Psignal);
disp(Psignal_dl_dB);

delayed_normalized = delayed_signal/sqrt(Psignal);

%% Adding complex AWGN at the required SNR
SNR_linear = 10^(SNR/10);
sigma = sqrt(1/(2*SNR_linear));
noise = sigma*(randn(numSamp,numCols) + 1j*randn(numSamp,numCols));
noiseVar = 2*sigma^2;

ref_downlinkbistatic = delayed_normalized + noise;
txNorm = delayed_normalized;

%% Time-domain plot
t_ms = (0:numSamp-1).'/Fs*1e3;
y_dB = mag2db(abs(ref_downlinkbistatic(:,1)));
y_dB(~dl_mask_rx) = NaN;
figure;
plot(t_ms, y_dB);
grid on;
xlabel("Time (ms)");
ylabel("Magnitude (dB)");
title("Downlink reference signal magnitude");


%% Receiver processing for the QPSK reference constellation
carrier = nrCarrierConfig;
carrier.NCellID = cfgDL.NCellID;
carrier.NSizeGrid = scscarrier.NSizeGrid;
carrier.SubcarrierSpacing = scscarrier.SubcarrierSpacing;
carrier.CyclicPrefix = bwp.CyclicPrefix;

[offset,~] = nrTimingEstimate(carrier, ref_downlinkbistatic, info.ResourceGrids.ResourceGridBWP);
rxWaveform = ref_downlinkbistatic(1+offset:end,:);
rxWaveform = [rxWaveform; zeros(offset, numCols)];  
rxGrid = nrOFDMDemodulate(carrier, rxWaveform);

pdschResources = info.WaveformResources.PDSCH.Resources;
symbolsPerSlot = carrier.SymbolsPerSlot;
allEq = [];

for n = 1:numel(pdschResources)
    slotID = pdschResources(n).NSlot;
    slotSymbols = (1:symbolsPerSlot) + slotID*symbolsPerSlot;

    if slotSymbols(end) > size(rxGrid,2)
        continue;
    end

    rxSlot = rxGrid(:,slotSymbols,:);
    refSlot = info.ResourceGrids.ResourceGridBWP(:,slotSymbols,:);
    pdschIndices = pdschResources(n).ChannelIndices;

    estChannelGrid = nrChannelEstimate(carrier, rxSlot, refSlot);
    [pdschRx,pdschHest] = nrExtractResources(pdschIndices, rxSlot, estChannelGrid);
    [pdschEq,~] = nrEqualizeMMSE(pdschRx, pdschHest, noiseVar);

    pdschEq = pdschEq(:);
    pdschEq = pdschEq(isfinite(pdschEq));
    if ~isempty(pdschEq)
        allEq = [allEq; pdschEq]; %#ok<AGROW>
    end
end

if isempty(allEq)
    warning("No valid PDSCH symbols were recovered for the constellation plot.");
else
    allEq = allEq/sqrt(mean(abs(allEq).^2));
    refConstellation = qammod(0:3, 4, "UnitAveragePower", true);

    figure;
    plot(real(allEq), imag(allEq), ".", "MarkerSize", 8);
    hold on;
    plot(real(refConstellation), imag(refConstellation), "ro", "LineWidth", 2);
    grid on;
    axis equal;
    xlim([-1.5 1.5]); ylim([-1.5 1.5]);
    xlabel("In-Phase");
    ylabel("Quadrature");
    title("QPSK constellation of the downlink reference signal");
end

%% Saving reference data
rg = info.ResourceGrids(1).Info;

meta = struct("NRB", bwp.NSizeBWP, "SCS", scscarrier.SubcarrierSpacing, ...
    "CP", bwp.CyclicPrefix, "Sps", rg.SymbolsPerSlot, ...
    "SlotsPerSubframe", rg.SlotsPerSubframe, "SampleRate", rg.SampleRate, ...
    "NumSubframes", cfgDL.NumSubframes);

save("RefDLBistatic.mat", "ref_downlinkbistatic", "dl_waveform_tx", "txNorm", ...
    "carrier_frequency", "info", "cfgDL", "scscarrier", "bwp", "Fs", ...
    "dl_mask_tx", "dl_mask_rx", "SLOT3_ACTIVE_SYMS", "tref", "D_round", ...
    "sigma", "noiseVar", "SNR", "meta", "allEq", "-v7.3");

%% Compute the set of "active-in-cycle" OFDM symbol indices directly
%% from a cell array of nrWavegenPDSCHConfig objects. Each PDSCH's
%% SlotAllocation (which may be a vector, e.g. 0:2) / SymbolAllocation
%% is converted to absolute symbol offsets within one Period-length
%% cycle, so the mask always matches whatever duty/allocation values
%% are currently configured.
function activeInCycle = computeActiveSymbolsDL(pdschList, symbolsPerSlot)
    activeInCycle = [];
    for k = 1:numel(pdschList)
        p = pdschList{k};
        if ~p.Enable
            continue;
        end
        for slotIdx = p.SlotAllocation(:).'   % handles multi-slot allocations
            symStart = slotIdx*symbolsPerSlot + p.SymbolAllocation(1);
            symEnd   = symStart + p.SymbolAllocation(2) - 1;
            activeInCycle = [activeInCycle, symStart:symEnd]; %#ok<AGROW>
        end
    end
    activeInCycle = unique(activeInCycle);
end

%% OFDM  mask function -- now takes activeInCycle directly (like the UL
%% version) instead of hardcoding "slots 0-2 always fully active"
function dl_mask = makeDLMask_NR(NRB, SCS, CP, numSubframes, slotsPerPeriod, activeInCycle, waveLenRows)
    ofdmInfo = nrOFDMInfo(NRB, SCS, "CyclicPrefix", CP);

    if isfield(ofdmInfo, "FFTLength")
        nfft = ofdmInfo.FFTLength;
    else
        nfft = ofdmInfo.Nfft;
    end

    cpLensSlot = ofdmInfo.CyclicPrefixLengths(:);
    symbolsPerSlot = ofdmInfo.SymbolsPerSlot;
    slotsPerSubframe = ofdmInfo.SlotsPerSubframe;

    numSlots = slotsPerSubframe*numSubframes;
    symLensSlot = nfft + cpLensSlot;
    symLens = repmat(symLensSlot, numSlots, 1);
    numSymbols = numel(symLens);
    symStart = [1; cumsum(symLens(1:end-1)) + 1];

    cycleSymbols = slotsPerPeriod*symbolsPerSlot;
    dl_mask = false(sum(symLens),1);

    for symIdx = 1:numSymbols
        cycleIdx = mod(symIdx-1, cycleSymbols);

        if any(cycleIdx == activeInCycle)
            i0 = symStart(symIdx);
            i1 = i0 + symLens(symIdx) - 1;
            dl_mask(i0:i1) = true;
        end
    end

    % Matching the exact waveform length returned by nrWaveformGenerator.
    if numel(dl_mask) ~= waveLenRows
        L = min(numel(dl_mask), waveLenRows);
        tmp = false(waveLenRows,1);
        tmp(1:L) = dl_mask(1:L);
        dl_mask = tmp;
    end
end