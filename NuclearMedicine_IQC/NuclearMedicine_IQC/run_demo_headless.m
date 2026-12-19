%RUN_DEMO_HEADLESS
%   Non-GUI verification of the Nuclear Medicine IQC analysis pipeline.
%   Useful for CI / unit testing or first-time validation.

clear; clc;
thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, 'functions'));

fprintf('=== Nuclear Medicine IQC – Headless Demo ===\n\n');

%% 1. Flood uniformity
fprintf('1. Generating flood phantom...\n');
[imgFlood, metaFlood] = generateDemoPhantom('flood', 0.05);
mask = imgFlood > 0.1*max(imgFlood(:));
resU = computeUniformity(imgFlood, mask);
fprintf('   IU UFOV = %.2f %%   CV = %.2f %%\n', resU.IU_UFOV, resU.CV);

%% 2. NEMA-like IQ phantom
fprintf('\n2. Generating NEMA-style IQ phantom...\n');
[imgIQ, metaIQ] = generateDemoPhantom('nema_iq', 0.08);
resN = computeNoiseContrast(imgIQ, metaIQ.bgMask, metaIQ.sphereMasks{end}, []);
fprintf('   BG CV = %.2f %%   CNR (largest) = %.2f\n', resN.CV_BG, resN.CNR_hot);

resRC = computeRecoveryCoefficients(imgIQ, metaIQ.sphereMasks, ...
    metaIQ.trueRatio, metaIQ.sphereDiameters_mm, metaIQ.bgMask);
fprintf('   Background Variability = %.2f %%\n', resRC.BV);
fprintf('   CRC_mean per sphere: %s\n', mat2str(resRC.CRC_mean, 3));

%% 3. Flagging
fprintf('\n3. Clinical flagging...\n');
metrics = struct();
metrics.IU_UFOV = resU.IU_UFOV;
metrics.CV = resU.CV;
metrics.CV_BG = resN.CV_BG;
metrics.CNR_hot = resN.CNR_hot;
metrics.CRC_mean = resRC.CRC_mean;
metrics.BV = resRC.BV;

report = flagImageQuality(metrics, 'PET');
fprintf('   Overall: %s\n', report.overallStatus);
for i = 1:numel(report.flags)
    fprintf('   [%s] %s\n', report.severity{i}, report.flags{i});
end

fprintf('\n=== Demo completed successfully ===\n');
fprintf('Launch the full GUI with:  NuclearMedicine_IQC_App\n');
