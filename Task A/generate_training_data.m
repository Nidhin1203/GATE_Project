%% generate_training_data.m
% Task A - Nidhin (Environment Architect)
% Generates TrainingData.mat with PU and Noise samples

clear; clc; close all;

%% Parameters
numSamples   = 5000;   % total number of snapshots
snapshotLen  = 256;    % samples per snapshot
puFraction   = 0.5;    % 50% PU, 50% Noise
snrPU_dB     = 20;     % SNR for PU snapshots (in dB)

% Pre-allocate
X_train = zeros(snapshotLen, numSamples);   % each column = one snapshot
Y_train = zeros(numSamples, 1);            % label: 1 = PU, 0 = Noise

%% Main loop: generate data
for n = 1:numSamples
    
    isPU = rand < puFraction;  % randomly decide PU or Noise
    
    if isPU
        % ----- Primary User signal (QPSK + AWGN) -----
        sig = generate_qpsk(snapshotLen);     % clean QPSK baseband
        sig = awgn(sig, snrPU_dB, 'measured'); % add noise at given SNR
        label = 1;
    else
        % ----- Noise-only snapshot (AWGN) -----
        sig = randn(snapshotLen,1) + 1j*randn(snapshotLen,1); % complex noise
        % normalize power (optional)
        sig = sig ./ sqrt(mean(abs(sig).^2));
        label = 0;
    end
    
    % Store
    X_train(:, n) = sig;
    Y_train(n)    = label;
end

%% Save to MAT file
save('TrainingData.mat', 'X_train', 'Y_train');

disp('✔ TrainingData.mat created successfully!');
disp(['  Snapshots: ', num2str(numSamples)]);
disp(['  Length per snapshot: ', num2str(snapshotLen)]);
%% ===== Local function: QPSK generator =====
function sig = generate_qpsk(N)
%GENERATE_QPSK Generates N-sample baseband QPSK signal (unit power)

    % 2 bits per QPSK symbol
    numBits = 2 * N;
    
    % Random bits
    bits = randi([0 1], numBits, 1);
    
    % Group into pairs: [b_I; b_Q]
    bits = reshape(bits, 2, []);   % 2 x N
    
    % Map bits to ±1
    I = 2*bits(1,:) - 1;   % 0 -> -1, 1 -> +1
    Q = 2*bits(2,:) - 1;
    
    % QPSK symbols: I + jQ, normalized to unit power
    sig = (I + 1j*Q).' / sqrt(2);  % column vector (N x 1)
end
