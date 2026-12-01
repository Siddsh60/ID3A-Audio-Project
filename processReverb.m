%% processReverb.m -- Room acoustics reverb model
%  Team 02-Barillas-Audio1
%
%  Impulses: hand clap and balloon pop (3 trials each).
%  Test sounds: piano scale, speech, Bach prelude (3 room recordings each).
%
%  Reads 44.1 kHz WAVs from wav/. Needs audioHelper.m and visualHelper.m
%  in the same folder.

clear; clc; close all;

%% ======================= SETTINGS =======================
wavDir = 'wav';
outDir = 'output';
fs0        = 44100;    % required sampling rate
targetRMS  = 0.1;      % RMS normalization target (Appendix C)
irTail     = 1.25;     % seconds of impulse response kept after the peak
preRoll    = 0.005;    % seconds kept before the peak
playSounds = false;    % true: play modelled then recorded for each case

irFiles  = {'clap1.wav','Clap2.wav','Clap3.wav', ...
            'balloon1.wav','Balloon2.wav','Balloon3.wav'};
irLabels = {'Clap1','Clap2','Clap3','Balloon1','Balloon2','Balloon3'};

test(1).label = 'Scale';
test(1).dry   = 'Scale_audio_original.wav';
test(1).wet   = {'Note1.wav','Note2.wav','Note3.wav'};

test(2).label = 'Speech';
test(2).dry   = 'Test_voice_dry.wav';
test(2).wet   = {'Speech1.wav','Speech2.wav','Speech3.wav'};

test(3).label = 'Music';
test(3).dry   = 'Music_dry.wav';
test(3).wet   = {'Music1.wav','Music2.wav','Music3.wav'};

if ~exist(outDir,'dir'), mkdir(outDir); end
W = @(f) fullfile(wavDir, f);

%% ======================= 1. IMPULSE RESPONSES (steps 8-9, 11-12) =======================
% Load, check the sampling rate, trim to the peak and the quiet tail,
% then normalize to RMS = 0.1.
nIR = numel(irFiles);
IR  = cell(1,nIR);
for k = 1:nIR
    [x, fs] = loadMono(W(irFiles{k}));
    if fs ~= fs0, error('%s is at %d Hz, not 44100 Hz.', irFiles{k}, fs); end
    [~, pk] = max(abs(x));
    i0 = max(1, pk - round(preRoll*fs));
    i1 = min(numel(x), i0 + round(irTail*fs));
    IR{k} = rmsNorm(x(i0:i1), targetRMS);
end

%% ======================= 2. PROCESS THE TEST SOUNDS (step 13, 16) =======================
% Convolve every dry test sound with every impulse response using audioHelper.
% Saves the modelled sounds and one recorded sound per test to output/.
modelled = cell(numel(test), nIR);
recorded = cell(numel(test), 1);

for t = 1:numel(test)
    dry = rmsNorm(loadMono(W(test(t).dry)), targetRMS);
    recorded{t} = rmsNorm(loadMono(W(test(t).wet{1})), targetRMS);

    for k = 1:nIR
        modelled{t,k} = rmsNorm(audioHelper(dry, IR{k}), targetRMS);
        audiowrite(fullfile(outDir, sprintf('%s_%s_modelled.wav', ...
                   test(t).label, irLabels{k})), modelled{t,k}, fs0);
        fprintf('Processed %s with %s\n', test(t).label, irLabels{k});

        % Step 15: modelled sound, then the recording from the room
        if playSounds
            soundsc(modelled{t,k}, fs0); pause(numel(modelled{t,k})/fs0 + 1);
            soundsc(recorded{t},   fs0); pause(numel(recorded{t})/fs0 + 1);
        end
    end
    audiowrite(fullfile(outDir, sprintf('%s_recorded.wav', test(t).label)), ...
               recorded{t}, fs0);
end

%% ======================= 3. COMPARE MODEL TO ROOM =======================
% Overlay the magnitude spectrum of the modelled sound (clap and balloon)
% with the sound recorded in the room.
figure('Name','Modelled vs recorded spectra');
for t = 1:numel(test)
    subplot(numel(test),1,t);
    plotSpectrumDB(recorded{t}, fs0); hold on;
    plotSpectrumDB(modelled{t,1}, fs0);
    plotSpectrumDB(modelled{t,4}, fs0); hold off;
    legend('Recorded in room', irLabels{1}, irLabels{4}, 'Location','southwest');
    title(test(t).label);
end

%% ======================= 4. FREQUENCY PLOTS OF THE IMPULSE RESPONSES (step 18) =======================
figure('Name','Impulse responses (time domain)');
subplot(2,1,1); plot((0:numel(IR{1})-1)/fs0, IR{1});
title(irLabels{1}); xlabel('Time (s)'); ylabel('Amplitude'); grid on;
subplot(2,1,2); plot((0:numel(IR{4})-1)/fs0, IR{4});
title(irLabels{4}); xlabel('Time (s)'); ylabel('Amplitude'); grid on;

figure('Name','Impulse responses (visualHelper)');
subplot(2,1,1); visualHelper(IR{1}', fs0); title(irLabels{1});
subplot(2,1,2); visualHelper(IR{4}', fs0); title(irLabels{4});

figure('Name','Impulse response spectra (dB)');
plotSpectrumDB(IR{1}, fs0); hold on; plotSpectrumDB(IR{4}, fs0); hold off;
legend(irLabels{1}, irLabels{4}, 'Location','southwest');
title('Impulse response magnitude spectra');

%% ======================= 5. OTHER EFFECTS: response1 and response2 (step 19) =======================
% Put response1 and response2 (.mat or .wav) in this folder. Each is applied
% to the piano scale and plotted with visualHelper.
dryScale = rmsNorm(loadMono(W(test(1).dry)), targetRMS);
for f = {'response1','response2'}
    name = f{1}; h = [];
    if exist([name '.mat'],'file')
        S = load([name '.mat']); fn = fieldnames(S); h = S.(fn{1});
    elseif exist([name '.wav'],'file')
        h = loadMono([name '.wav']);
    end
    if isempty(h)
        fprintf('%s not found in this folder -- skipped.\n', name);
        continue
    end
    h = h(:);

    % Is it a low-pass or a high-pass? Compare average level at low vs high frequencies.
    N = 2^nextpow2(numel(h)); H = 20*log10(abs(fft(h, N)) + eps);
    f_ = (0:N-1)'*fs0/N;
    lowDB  = mean(H(f_ >= 100  & f_ <= 1000));
    highDB = mean(H(f_ >= 4000 & f_ <= 10000));
    if lowDB > highDB, kind = 'low-pass'; else, kind = 'high-pass'; end
    fprintf('%s looks like a %s filter.\n', name, kind);

    y = audioHelper(dryScale, h);
    figure('Name',['Effect: ' name]);
    subplot(2,1,1); visualHelper(h', fs0);        title([name ' (the effect itself)']);
    subplot(2,1,2); visualHelper(y(:)', fs0);     title([name ' applied to the piano scale']);
end

%% ======================= LOCAL FUNCTIONS =======================

function [x, fs] = loadMono(fname)
    [x, fs] = audioread(fname);
    if size(x,2) > 1, x = mean(x,2); end
    x = x(:);
end

function y = rmsNorm(x, target)
    r = sqrt(mean(x.^2));
    if r == 0, y = x; else, y = target * x / r; end
end

function plotSpectrumDB(x, fs)
    N = 2^nextpow2(numel(x));
    X = abs(fft(x, N)); X = X(1:N/2);
    f = (0:N/2-1)'*fs/N;
    semilogx(f, 20*log10(movmean(X,257) + eps));
    xlim([20 20000]); grid on;
    xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
end
