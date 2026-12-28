%% 1~5 frequency: Normalization and Gaussian Mapping (A / D / E)
clear;
close all;
clc;

%% 1. Parameters and File Configuration
numPoints  = 2000;
scaleRange = [1.5, 2.3];

% Gaussian mapping parameters
gaussParams.y0 = 2.28347;
gaussParams.xc = 1.90558;
gaussParams.w  = 0.23244;
gaussParams.A  = 12.09861;

% Whether to normalize pred using the min/max of the corresponding real channel:
%   false = keep original independent per-channel normalization
%   true  = normalize pred using the corresponding real channel's min/max (recommended)
useRealRangeForPred = false;

% Variable names inside .mat files (loaded via struct to avoid shadowing built-ins 'all' / 'real')
predVarName = 'all';
realVarName = 'real';

% File lists for each dataset (adjust filenames if your files follow a different naming scheme)
groups = {'A', 'D', 'E'};
fileConfig.A.pred = {'id_A1_pred.mat', 'A2_pred.mat', 'A3_pred.mat', 'A4_pred.mat', 'A5_pred.mat'};
fileConfig.A.real = {'id_A1_real.mat', 'A2_real.mat', 'A3_real.mat', 'A4_real.mat', 'A5_real.mat'};

fileConfig.D.pred = {'id_D1_pred.mat', 'D2_pred.mat', 'D3_pred.mat', 'D4_pred.mat', 'D5_pred.mat'};
fileConfig.D.real = {'id_D1_real.mat', 'D2_real.mat', 'D3_real.mat', 'D4_real.mat', 'D5_real.mat'};

fileConfig.E.pred = {'id_E1_pred.mat', 'E2_pred.mat', 'E3_pred.mat', 'E4_pred.mat', 'E5_pred.mat'};
fileConfig.E.real = {'id_E1_real.mat', 'E2_real.mat', 'E3_real.mat', 'E4_real.mat', 'E5_real.mat'};

%% 2. Batch Loading and Processing
results = struct();
for g = 1:numel(groups)
    name = groups{g};
    [results.(name).pred, results.(name).real] = processGroup( ...
        fileConfig.(name).pred, fileConfig.(name).real, ...
        predVarName, realVarName, numPoints, scaleRange, gaussParams, useRealRangeForPred);
end

% Expose individual workspace variables for downstream export or analysis
A_pred = results.A.pred;  A_real = results.A.real;
D_pred = results.D.pred;  D_real = results.D.real;
E_pred = results.E.pred;  E_real = results.E.real;

%% 3. Visualization (3 Groups x Real / Pred)
figure('Name', 'A / D / E: Real vs Pred', 'Color', 'w');
tiledlayout(numel(groups), 2, 'TileSpacing', 'compact', 'Padding', 'compact');

for g = 1:numel(groups)
    name = groups{g};

    nexttile;
    imagesc(results.(name).real);
    colormap('turbo');
    colorbar;
    title(sprintf('%s\\_real', name));
    xlabel('Time step (#)');
    ylabel('Neurons (#)');

    nexttile;
    imagesc(results.(name).pred);
    colormap('turbo');
    colorbar;
    title(sprintf('%s\\_pred', name));
    xlabel('Time step (#)');
    ylabel('Neurons (#)');
end

%% ==================== Local Functions ====================

function [matPred, matReal] = processGroup( ...
    predFiles, realFiles, predVar, realVar, numPoints, scaleRange, gaussParams, useRealRangeForPred)

    nCh = numel(predFiles);
    assert(numel(realFiles) == nCh, 'Mismatch between number of pred and real files.');

    matPred = zeros(nCh, numPoints);
    matReal = zeros(nCh, numPoints);

    for ch = 1:nCh
        rawReal = loadRowVector(realFiles{ch}, realVar);
        rawPred = loadRowVector(predFiles{ch}, predVar);

        realMin = min(rawReal(:));
        realMax = max(rawReal(:));

        % Linearly scale to [scaleRange(1), scaleRange(2)]
        normReal = normalizeToRange(rawReal, scaleRange(1), scaleRange(2), realMin, realMax);
        if useRealRangeForPred
            normPred = normalizeToRange(rawPred, scaleRange(1), scaleRange(2), realMin, realMax);
        else
            normPred = normalizeToRange(rawPred, scaleRange(1), scaleRange(2), min(rawPred(:)), max(rawPred(:)));
        end

        % Slice the first numPoints samples and apply vectorized Gaussian mapping
        matReal(ch, :) = applyGaussian(normReal(1, 1:numPoints), gaussParams);
        matPred(ch, :) = applyGaussian(normPred(1, 1:numPoints), gaussParams);
    end
end

function x = loadRowVector(filePath, varName)
    assert(isfile(filePath), 'File not found: %s', filePath);
    s = load(filePath, varName);
    assert(isfield(s, varName), 'Variable "%s" not found in file %s.', varName, filePath);
    x = double(s.(varName));
    if iscolumn(x)
        x = x.';
    end
end

function y = normalizeToRange(x, targetMin, targetMax, refMin, refMax)
    denom = refMax - refMin;
    if denom == 0
        y = repmat(targetMin, size(x));
    else
        y = targetMin + ((targetMax - targetMin) / denom) * (x - refMin);
    end
end

function y = applyGaussian(x, p)
    amp = p.A / (p.w * sqrt(pi / 2));
    y   = p.y0 + amp * exp(-2 * ((x - p.xc) / p.w).^2);
    y   = y/50;
end