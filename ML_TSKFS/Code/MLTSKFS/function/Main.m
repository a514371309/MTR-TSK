% Universal entry point for the MTR-TSK experiments in the paper.
% Change this value to select an experiment:
% uranium, edm, enb, sf2, scpf, andro, atp1d, osales, wq, scm1d,
% oes97, or oes10.
if ~exist('datasetName','var'), datasetName = 'enb'; end
clearvars -except datasetName; clc; close all;
tic;

codeRoot = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(codeRoot));
config = get_dataset_config(datasetName);

if strcmpi(config.name,'uranium')
    sourceFile = fullfile(codeRoot,'data','data.xlsx');
    [X,Y,groupId,meta] = load_uranium_xlsx(sourceFile,134,934);
    inputNames = arrayfun(@(k) sprintf('Channel%d',k),134:934, ...
        'UniformOutput',false);
    targetNames = meta.targetNames;
else
    sourceFile = fullfile(codeRoot,'data',config.filename);
    [X,Y,inputNames,targetNames] = load_numeric_arff(sourceFile,config.numTargets);
    groupId = [];
end

options = struct('numRules',config.numRules, ...
    'fcmScale',config.fcmScale, 'lasso',config.lasso, ...
    'ridge',config.ridge, 'corrRidge',1e-2, ...
    'maxIter',config.maxIter, 'tolerance',1e-6, ...
    'numRepeats',config.numRepeats, 'trainRatio',0.7, ...
    'randomSeed',2026);

fprintf('Dataset: %s; %d samples, %d inputs, %d targets.\n', ...
    upper(config.name),size(X,1),size(X,2),size(Y,2));
fprintf('Paper aRRMSE: %.3f\n',config.paperARRMSE);
[results,predictions] = validate_mtr_tsk(X,Y,groupId,options,targetNames);
disp(results.summary);
fprintf('Observed aRRMSE: %.4f +/- %.4f\n', ...
    results.mean_aRRMSE,results.std_aRRMSE);
if floor(100*results.mean_aRRMSE) == floor(100*config.paperARRMSE)
    fprintf('MATCH: the first two decimal digits agree with the paper.\n');
else
    fprintf('NOT MATCHED: paper %.3f versus observed %.4f.\n', ...
        config.paperARRMSE,results.mean_aRRMSE);
end

finalModel = MTR_TSK_train(X,Y,options);
finalModel.inputNames = inputNames;
finalModel.targetNames = targetNames;
finalModel.dataset = config.name;
finalModel.paperARRMSE = config.paperARRMSE;
outputFile = fullfile(codeRoot,sprintf('MTR_TSK_%s_model.mat',lower(config.name)));
save(outputFile,'finalModel','results','predictions','config');
fprintf('Saved model and results to %s\n',outputFile);
toc;
