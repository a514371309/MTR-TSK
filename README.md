# Multi-Target TSK Fuzzy Regression

MATLAB implementation of a multi-target Takagi-Sugeno-Kang fuzzy regression
workflow for uranium spectral gamma-ray logging and public MTR datasets.

## Requirements

- MATLAB R2022b or later
- Fuzzy Logic Toolbox (`fcm`)

## Supported datasets

The universal entry point supports:

- `uranium`
- `edm`
- `enb`
- `sf2`
- `scpf`
- `andro`
- `atp1d`
- `osales`
- `wq`
- `scm1d`
- `oes97`
- `oes10`

Dataset files are stored in `ML_TSKFS/Code/data/`. The ARFF loader supports
numeric and nominal attributes and imputes missing input values by the column
median. Rows with missing regression targets are removed.

## Running an experiment

Open MATLAB and run:

```matlab
cd('ML_TSKFS/Code')
datasetName = 'wq';
run('MLTSKFS/function/Main.m')
```

Change `datasetName` to select another dataset. Dataset metadata, target
dimensions, paper reference values, and default parameters are centralized in
`MLTSKFS/function/get_dataset_config.m`.

The script performs repeated 70/30 train/test splits, prints aRRMSE, RMSE and
R-squared, trains a final model on all observations, and saves it as
`MTR_TSK_<dataset>_model.mat` under `ML_TSKFS/Code/`.

## Main files

- `Main.m`: universal experiment entry point
- `MTR_TSK_train.m`: model training
- `MTR_TSK_predict.m`: prediction
- `validate_mtr_tsk.m`: repeated holdout evaluation
- `load_numeric_arff.m`: public ARFF dataset loader
- `load_uranium_xlsx.m`: uranium workbook loader
- `gene_ante_fcm.m`: fuzzy c-means antecedent estimation
- `calc_x_g.m`: TSK fuzzy feature mapping

## Reproducibility note

The reference paper does not provide the original random splits or all MTR-TSK
hyperparameters. Results produced by this repository are therefore a
formula-based reproduction and may differ from the reported tables.
