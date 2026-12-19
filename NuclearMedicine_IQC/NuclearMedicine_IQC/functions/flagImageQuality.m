function report = flagImageQuality(metrics, modality)
%FLAGIMAGEQUALITY Rule-based clinical flagging of unreliable quantitative images
%   Uses thresholds inspired by ACR, NEMA NU-2, EANM/EARL and literature.
%
%   metrics  - struct containing results from uniformity / noise / RC functions
%   modality - 'PET', 'SPECT', or 'Flood' (default 'PET')
%
%   Returns a structured report with Pass/Fail/Warning and explanations.

    if nargin < 2 || isempty(modality)
        modality = 'PET';
    end
    modality = upper(modality);

    flags = {};
    severity = {};   % 'FAIL', 'WARN', 'PASS'
    recommendations = {};

    % ---------- Uniformity thresholds (flood / daily QC) ----------
    if isfield(metrics, 'IU_UFOV')
        IU = metrics.IU_UFOV;
        if IU > 5.0
            flags{end+1} = sprintf('Integral Uniformity UFOV = %.2f%% exceeds 5%% limit', IU);
            severity{end+1} = 'FAIL';
            recommendations{end+1} = 'Do not use system for clinical imaging. Perform service / update uniformity correction.';
        elseif IU > 3.0
            flags{end+1} = sprintf('Integral Uniformity UFOV = %.2f%% is elevated (preferred <3%%)', IU);
            severity{end+1} = 'WARN';
            recommendations{end+1} = 'Monitor closely; consider updating correction maps.';
        else
            flags{end+1} = sprintf('Integral Uniformity UFOV = %.2f%% within acceptable limits', IU);
            severity{end+1} = 'PASS';
        end
    end

    if isfield(metrics, 'CV')
        CV = metrics.CV;
        lim = 10;  % general recommendation
        if strcmp(modality,'SPECT'), lim = 12; end
        if CV > lim
            flags{end+1} = sprintf('Coefficient of Variation = %.2f%% exceeds %.0f%%', CV, lim);
            severity{end+1} = 'FAIL';
            recommendations{end+1} = 'High noise or non-uniformity. Check counts, reconstruction, or detector performance.';
        elseif CV > lim*0.7
            flags{end+1} = sprintf('Coefficient of Variation = %.2f%% is borderline', CV);
            severity{end+1} = 'WARN';
        else
            flags{end+1} = sprintf('CV = %.2f%% acceptable', CV);
            severity{end+1} = 'PASS';
        end
    end

    % ---------- Noise / Background Variability (NEMA IQ style) ----------
    if isfield(metrics, 'CV_BG')
        cvbg = metrics.CV_BG;
        % Literature / proposed: CV_BG <= 10% preferred, <=14% acceptable for detectability
        if cvbg > 15
            flags{end+1} = sprintf('Background CV = %.1f%% >15%% – image too noisy for reliable quantification', cvbg);
            severity{end+1} = 'FAIL';
            recommendations{end+1} = 'Increase acquisition time / counts or adjust reconstruction (more smoothing / iterations).';
        elseif cvbg > 10
            flags{end+1} = sprintf('Background CV = %.1f%% elevated (preferred ≤10%%)', cvbg);
            severity{end+1} = 'WARN';
            recommendations{end+1} = 'Quantification may have increased variability; interpret SUVs cautiously.';
        else
            flags{end+1} = sprintf('Background CV = %.1f%% acceptable', cvbg);
            severity{end+1} = 'PASS';
        end
    end

    if isfield(metrics, 'BV')
        bv = metrics.BV;
        if bv > 15
            flags{end+1} = sprintf('Background Variability = %.1f%% high', bv);
            severity{end+1} = 'WARN';
        end
    end

    % ---------- Recovery Coefficients ----------
    if isfield(metrics, 'CRC_mean') || isfield(metrics, 'RC_mean')
        rc = [];
        if isfield(metrics, 'CRC_mean'), rc = metrics.CRC_mean; end
        if isempty(rc) && isfield(metrics, 'RC_mean'), rc = metrics.RC_mean; end

        % Very low recovery on larger spheres indicates serious problem
        if ~isempty(rc)
            largeIdx = length(rc);  % assume last is largest
            if ~isnan(rc(largeIdx)) && rc(largeIdx) < 0.5
                flags{end+1} = sprintf('Large-sphere recovery (%.2f) critically low – quantitative accuracy compromised', rc(largeIdx));
                severity{end+1} = 'FAIL';
                recommendations{end+1} = 'Check calibration, attenuation/scatter correction, and reconstruction parameters.';
            elseif ~isnan(rc(largeIdx)) && rc(largeIdx) < 0.7
                flags{end+1} = sprintf('Large-sphere recovery (%.2f) suboptimal', rc(largeIdx));
                severity{end+1} = 'WARN';
            end

            % Small sphere detectability proxy
            if length(rc) >= 1 && ~isnan(rc(1)) && rc(1) < 0.2
                flags{end+1} = 'Smallest sphere recovery very low – limited lesion detectability';
                severity{end+1} = 'WARN';
            end
        end
    end

    % ---------- CNR ----------
    if isfield(metrics, 'CNR_hot') && ~isnan(metrics.CNR_hot)
        if metrics.CNR_hot < 2
            flags{end+1} = sprintf('Hot lesion CNR = %.2f < 2 (poor detectability)', metrics.CNR_hot);
            severity{end+1} = 'WARN';
        end
    end

    % Overall status
    if any(strcmp(severity, 'FAIL'))
        overall = 'FAIL – Image / system NOT suitable for quantitative clinical use';
        color = [0.85 0.2 0.2];
    elseif any(strcmp(severity, 'WARN'))
        overall = 'WARNING – Use with caution; review recommendations';
        color = [0.9 0.6 0.1];
    else
        overall = 'PASS – Metrics within acceptable clinical limits';
        color = [0.2 0.7 0.3];
    end

    report.overallStatus = overall;
    report.overallColor  = color;
    report.flags         = flags;
    report.severity     = severity;
    report.recommendations = recommendations;
    report.timestamp     = datestr(now, 'yyyy-mm-dd HH:MM:SS');
    report.modality      = modality;
end
