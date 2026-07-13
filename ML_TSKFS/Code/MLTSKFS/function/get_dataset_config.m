function config = get_dataset_config(datasetName)
%GET_DATASET_CONFIG Metadata and reproducible defaults for paper datasets.
name = lower(char(datasetName));
% name, file, targets, paper aRRMSE, rules, width, lasso
catalog = {
    'uranium','data.xlsx',3,0.3467,3,1,1e-3;
    'edm','edm.arff',2,0.763,2,10,1e-1;
    'enb','enb.arff',2,0.122,20,10,1e-2;
    'sf2','sf2.arff',3,0.776,4,1,1;
    'scpf','scpf.arff',3,0.759,2,1,1;
    'andro','andro.arff',6,0.393,6,10,1e-1;
    'atp1d','atp1d.arff',6,0.384,3,1,1;
    'osales','osales.arff',12,0.643,3,1,1e-1;
    'wq','wq.arff',14,0.847,2,10,1;
    'scm1d','scm1d.arff',16,0.285,2,10,1;
    'oes97','oes97.arff',16,0.432,3,1,1e-1;
    'oes10','oes10.arff',16,0.336,3,1,1e-1};
row = find(strcmp(catalog(:,1),name),1);
assert(~isempty(row),'Unknown dataset "%s". See get_dataset_config.m.',name);
config = struct('name',catalog{row,1},'filename',catalog{row,2}, ...
    'numTargets',catalog{row,3},'paperARRMSE',catalog{row,4}, ...
    'numRules',catalog{row,5},'fcmScale',catalog{row,6}, ...
    'lasso',catalog{row,7},'ridge',1e-6,'maxIter',150, ...
    'numRepeats',10);
if strcmp(name,'uranium'), config.numRepeats = 5; end
if any(strcmp(name,{'wq','scm1d'})), config.numRepeats = 5; end
end
