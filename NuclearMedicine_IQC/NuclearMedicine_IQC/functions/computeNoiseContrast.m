function results = computeNoiseContrast(img, bgMask, hotMask, coldMask)
%COMPUTENOISECONTRAST Quantify noise, SNR, CNR and contrast metrics
%   Suitable for uniform regions and lesion / sphere analysis.
%
%   Inputs:
%     img      - 2D or 3D image (activity concentration or counts)
%     bgMask   - logical background ROI
%     hotMask  - optional hot lesion / sphere ROI
%     coldMask - optional cold lesion ROI
%
%   Outputs include SNR, CNR, CV_bg, contrast, etc.
%   Clinical references: NEMA NU-2, EARL, ACR (CV_bg typically <=10-15%)

    if nargin < 2 || isempty(bgMask)
        error('Background mask is required.');
    end
    if nargin < 3, hotMask = []; end
    if nargin < 4, coldMask = []; end

    img = double(img);
    bg = img(bgMask);
    bg = bg(isfinite(bg));

    results.meanBG   = mean(bg);
    results.stdBG    = std(bg);
    results.CV_BG    = 100 * results.stdBG / max(results.meanBG, eps);  % %
    results.SNR_BG   = results.meanBG / max(results.stdBG, eps);
    results.nBG      = numel(bg);

    % Hot lesion metrics
    if ~isempty(hotMask) && any(hotMask(:))
        hot = img(hotMask);
        hot = hot(isfinite(hot));
        results.meanHot = mean(hot);
        results.stdHot  = std(hot);
        results.maxHot  = max(hot);
        results.CNR_hot = (results.meanHot - results.meanBG) / max(results.stdBG, eps);
        results.contrast_hot = (results.meanHot - results.meanBG) / max(results.meanHot + results.meanBG, eps);
        results.SNR_hot = results.meanHot / max(results.stdHot, eps);
    else
        results.meanHot = NaN; results.stdHot = NaN; results.maxHot = NaN;
        results.CNR_hot = NaN; results.contrast_hot = NaN; results.SNR_hot = NaN;
    end

    % Cold lesion metrics
    if ~isempty(coldMask) && any(coldMask(:))
        cold = img(coldMask);
        cold = cold(isfinite(cold));
        results.meanCold = mean(cold);
        results.stdCold  = std(cold);
        results.CNR_cold = (results.meanBG - results.meanCold) / max(results.stdBG, eps);
        results.contrast_cold = (results.meanBG - results.meanCold) / max(results.meanBG, eps);
    else
        results.meanCold = NaN; results.stdCold = NaN;
        results.CNR_cold = NaN; results.contrast_cold = NaN;
    end
end
