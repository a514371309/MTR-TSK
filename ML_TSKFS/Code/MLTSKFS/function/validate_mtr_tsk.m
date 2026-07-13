function [results, predictions] = validate_mtr_tsk(X, Y, groupId, options, targetNames)
%VALIDATE_MTR_TSK Repeated 70/30 validation used in the uranium paper.
if nargin < 3 || isempty(groupId), groupId = ones(size(X,1),1); end
if nargin < 5 || isempty(targetNames)
    targetNames = arrayfun(@(k) sprintf('Target%d',k), 1:size(Y,2), ...
        'UniformOutput', false);
end
targetNames = targetNames(:);
rng(options.randomSeed, 'twister');
numTargets = size(Y,2);
rmse = zeros(options.numRepeats, numTargets);
r2 = zeros(options.numRepeats, numTargets);
arrmse = zeros(options.numRepeats,1);
predictions = cell(options.numRepeats,1);

for repeat = 1:options.numRepeats
    % Sample each well independently so all three drilling wells occur in
    % both partitions, while retaining the paper's overall 70/30 ratio.
    trainIndex = false(size(groupId));
    for w = unique(groupId(:))'
        idx = find(groupId == w);
        idx = idx(randperm(numel(idx)));
        trainIndex(idx(1:round(options.trainRatio*numel(idx)))) = true;
    end
    testIndex = ~trainIndex;

    model = MTR_TSK_train(X(trainIndex,:), Y(trainIndex,:), options);
    Yhat = MTR_TSK_predict(model, X(testIndex,:));
    truth = Y(testIndex,:);
    residual = Yhat-truth;
    rmse(repeat,:) = sqrt(mean(residual.^2,1));
    denominator = sum((truth-mean(truth,1)).^2,1);
    r2(repeat,:) = 1-sum(residual.^2,1)./max(denominator,eps);
    trainMean = mean(Y(trainIndex,:),1);
    rrmse = sqrt(sum(residual.^2,1)./max(sum((truth-trainMean).^2,1),eps));
    arrmse(repeat) = mean(rrmse);
    predictions{repeat} = struct('testIndex',find(testIndex), ...
        'truth',truth, 'prediction',Yhat);
    fprintf('Repeat %d/%d: aRRMSE %.4f; RMSE %s\n', ...
        repeat, options.numRepeats, arrmse(repeat), mat2str(rmse(repeat,:),5));
end

results = struct;
results.rmse = rmse;
results.r2 = r2;
results.aRRMSE = arrmse;
results.summary = table(targetNames, mean(rmse,1)', std(rmse,0,1)', ...
    mean(r2,1)', std(r2,0,1)', 'VariableNames', ...
    {'Target','MeanRMSE','StdRMSE','MeanR2','StdR2'});
results.mean_aRRMSE = mean(arrmse);
results.std_aRRMSE = std(arrmse);
fprintf('Mean aRRMSE over %d repeats: %.4f +/- %.4f\n', ...
    options.numRepeats, results.mean_aRRMSE, results.std_aRRMSE);
end
