function Yhat = MTR_TSK_predict(model, X)
%MTR_TSK_PREDICT Predict Th, U and K concentrations with a trained model.
Xn = (X-model.xMean)./model.xStd;
Q = calc_x_g(Xn, model.centers, model.widths);
Yhat = (Q*model.W).*model.yStd + model.yMean;
end
