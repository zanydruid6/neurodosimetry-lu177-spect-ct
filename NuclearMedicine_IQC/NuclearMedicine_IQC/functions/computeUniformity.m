function results = computeUniformity(img, mask)
%COMPUTEUNIFORMITY Calculate Integral and Differential Uniformity (NEMA-style)
%   For flood-field / uniform phantom images commonly used in daily NM QC.
%
%   results.IU_UFOV, results.IU_CFOV  - Integral Uniformity (%)
%   results.DU_UFOV, results.DU_CFOV  - Differential Uniformity (%)
%   results.CV                        - Coefficient of Variation (%)
%   results.meanCounts, results.stdCounts
%
%   Reference: NEMA NU 1, ACR NM QC Manual

    if nargin < 2 || isempty(mask)
        mask = true(size(img));
    end

    img = double(img);
    data = img(mask);
    data = data(isfinite(data) & data > 0);

    if isempty(data)
        results = emptyResults();
        return;
    end

    % Smooth lightly (9-point or Gaussian) as recommended for uniformity
    if ndims(img) == 2
        imgSm = imgaussfilt(img, 1.0);
    else
        % Use central slice if volume
        mid = round(size(img,3)/2);
        imgSm = imgaussfilt(img(:,:,mid), 1.0);
        mask = mask(:,:,min(mid,size(mask,3)));
    end

    dataSm = imgSm(mask);
    dataSm = dataSm(isfinite(dataSm) & dataSm > 0);

    meanC = mean(dataSm);
    stdC  = std(dataSm);
    maxC  = max(dataSm);
    minC  = min(dataSm);

    % Integral Uniformity (IU)
    IU = 100 * (maxC - minC) / (maxC + minC);

    % Approximate Differential Uniformity (local max difference in 5x5 or row/col)
    % Simplified robust DU: max relative difference in neighboring pixels after smoothing
    [gx, gy] = gradient(imgSm);
    localDiff = sqrt(gx.^2 + gy.^2);
    localDiff = localDiff(mask);
    localDiff = localDiff(isfinite(localDiff));
    if ~isempty(localDiff)
        DU = 100 * max(localDiff) / meanC;   % conservative approximation
    else
        DU = NaN;
    end

    % CFOV approximation: central 75% linear dimensions
    sz = size(imgSm);
    r = round(0.75 * min(sz(1:2))/2);
    cy = round(sz(1)/2); cx = round(sz(2)/2);
    [X,Y] = meshgrid(1:sz(2), 1:sz(1));
    cfovMask = ((X-cx).^2 + (Y-cy).^2) <= r^2 & mask;
    dataC = imgSm(cfovMask);
    dataC = dataC(isfinite(dataC) & dataC > 0);
    if ~isempty(dataC)
        IU_C = 100 * (max(dataC)-min(dataC)) / (max(dataC)+min(dataC));
    else
        IU_C = IU;
    end

    results.IU_UFOV   = IU;
    results.IU_CFOV   = IU_C;
    results.DU_UFOV   = DU;
    results.DU_CFOV   = DU;          % simplified
    results.CV        = 100 * stdC / meanC;
    results.meanCounts = meanC;
    results.stdCounts  = stdC;
    results.maxCounts  = maxC;
    results.minCounts  = minC;
    results.nPixels    = numel(dataSm);
end

function r = emptyResults()
    r.IU_UFOV = NaN; r.IU_CFOV = NaN;
    r.DU_UFOV = NaN; r.DU_CFOV = NaN;
    r.CV = NaN; r.meanCounts = NaN; r.stdCounts = NaN;
    r.maxCounts = NaN; r.minCounts = NaN; r.nPixels = 0;
end
