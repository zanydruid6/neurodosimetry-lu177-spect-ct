function results = computeRecoveryCoefficients(img, sphereMasks, trueActivityRatio, sphereDiameters_mm, bgMask)
%COMPUTERECOVERYCOEFFICIENTS NEMA-style Recovery / Contrast Recovery Coefficients
%
%   sphereMasks      - cell array of logical masks (one per sphere)
%   trueActivityRatio- scalar or vector (activity_hot / activity_bg). Default 4 or 8 (NEMA)
%   sphereDiameters_mm - vector of known diameters for reporting
%   bgMask           - background ROI mask
%
%   RC = measured_hot / true_hot   (or mean in VOI)
%   CRC = (C_hot - C_bg) / (C_true_hot - C_true_bg)   [NEMA contrast recovery]
%
%   References: NEMA NU 2-2018 Image Quality, EANM EARL, ACR

    if nargin < 3 || isempty(trueActivityRatio)
        trueActivityRatio = 4;   % common clinical / NEMA value
    end
    if nargin < 4, sphereDiameters_mm = []; end
    if nargin < 5 || isempty(bgMask)
        error('Background mask required for CRC calculation.');
    end

    img = double(img);
    bgVals = img(bgMask);
    bgVals = bgVals(isfinite(bgVals));
    C_bg = mean(bgVals);
    std_bg = std(bgVals);
    BV = 100 * std_bg / max(C_bg, eps);   % background variability %

    nS = numel(sphereMasks);
    if isscalar(trueActivityRatio)
        trueActivityRatio = trueActivityRatio * ones(1, nS);
    end

    RC_mean  = nan(1, nS);
    RC_max   = nan(1, nS);
    CRC_mean = nan(1, nS);
    CRC_max  = nan(1, nS);
    CNR      = nan(1, nS);
    meanHot  = nan(1, nS);
    maxHot   = nan(1, nS);

    for i = 1:nS
        m = sphereMasks{i};
        if isempty(m) || ~any(m(:)), continue; end
        vals = img(m);
        vals = vals(isfinite(vals));
        if isempty(vals), continue; end

        meanHot(i) = mean(vals);
        maxHot(i)  = max(vals);

        % True hot activity concentration (relative)
        C_true_hot = trueActivityRatio(i) * C_bg;   % assuming bg is known true

        % Recovery Coefficient (absolute style)
        RC_mean(i) = meanHot(i) / max(C_true_hot, eps);
        RC_max(i)  = maxHot(i)  / max(C_true_hot, eps);

        % Contrast Recovery Coefficient (NEMA)
        CRC_mean(i) = (meanHot(i) - C_bg) / max(C_true_hot - C_bg, eps);
        CRC_max(i)  = (maxHot(i)  - C_bg) / max(C_true_hot - C_bg, eps);

        CNR(i) = (meanHot(i) - C_bg) / max(std_bg, eps);
    end

    results.RC_mean   = RC_mean;
    results.RC_max    = RC_max;
    results.CRC_mean  = CRC_mean;
    results.CRC_max   = CRC_max;
    results.CNR       = CNR;
    results.meanHot   = meanHot;
    results.maxHot    = maxHot;
    results.C_bg      = C_bg;
    results.BV        = BV;                 % %
    results.std_bg    = std_bg;
    results.diameters = sphereDiameters_mm;
    results.trueRatio = trueActivityRatio;
    results.nSpheres  = nS;
end
