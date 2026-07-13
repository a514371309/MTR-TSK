function model = MTR_TSK_train(X, Y, options)
%MTR_TSK_TRAIN Multi-target TSK fuzzy regression from equations (1)-(19).

[Xn, xMean, xStd] = standardize_train(X);
[Yn, yMean, yStd] = standardize_train(Y);

tskOptions = struct('k', options.numRules, 'h', options.fcmScale);
[centers, widths] = gene_ante_fcm(Xn, tskOptions);
Q = calc_x_g(Xn, centers, widths);

% Dual ridge initialization avoids forming a 2406-by-2406 inverse for the
% paper's 801 features and three rules.
n = size(Q,1);
W = Q' * ((Q*Q' + options.ridge*eye(n)) \ Yn);
Wprev = W;
momentum = 1;
L = normest(Q)^2;
L = max(L, eps);

for iter = 1:options.maxIter
    nextMomentum = (1 + sqrt(1 + 4*momentum^2))/2;
    Z = W + ((momentum-1)/nextMomentum) * (W-Wprev);
    gradient = Q' * (Q*Z-Yn);
    Wnext = soft_threshold(Z-gradient/L, options.lasso/L);
    relativeChange = norm(Wnext-W,'fro') / max(1,norm(W,'fro'));
    Wprev = W;
    W = Wnext;
    momentum = nextMomentum;
    if relativeChange < options.tolerance, break; end
end

% Equations (18), (A2) and (A4): high-order target self-representation.
m = size(Yn,2);
one = ones(size(Yn,1),1);
bias = ones(m,1);
H = zeros(m,m);
for k = 1:20
    H = (Yn'*Yn + options.corrRidge*eye(m)) \ (Yn'*Yn - Yn'*one*bias');
    bias = (Yn'*one - H'*Yn'*one) / (size(Yn,1) + options.corrRidge);
end

model = struct('W',W, 'centers',centers, 'widths',widths, ...
    'xMean',xMean, 'xStd',xStd, 'yMean',yMean, 'yStd',yStd, ...
    'targetCorrelation',H, 'correlationBias',bias, ...
    'iterations',iter, 'options',options);
end

function [Z, mu, sigma] = standardize_train(A)
mu = mean(A,1);
sigma = std(A,0,1);
sigma(sigma < eps) = 1;
Z = (A-mu)./sigma;
end

function Z = soft_threshold(A, threshold)
Z = max(A-threshold,0) - max(-A-threshold,0);
end
