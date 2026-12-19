function NuclearMedicine_IQC_App
%NUCLEARMEDICINE_IQC_APP
%   Clinical-grade GUI for AI-assisted Nuclear Medicine Image Quality Control
%   Detects quality problems, quantifies noise & contrast, evaluates recovery
%   coefficients, and flags unreliable quantitative images.
%
%   Compatible with MATLAB R2020b+ (App Designer style using uifigure)
%   Requires: Image Processing Toolbox, (optional) DICOM support
%
%   Author: AI-assisted clinical tool prototype
%   Standards referenced: NEMA NU-2, ACR NM QC Manual, EANM/EARL

    % Add functions path
    thisDir = fileparts(mfilename('fullpath'));
    addpath(fullfile(thisDir, 'functions'));

    %-------------------- Create Main Figure --------------------
    fig = uifigure('Name', 'AI-Based Nuclear Medicine Image Quality Control', ...
        'Position', [80 60 1280 820], ...
        'Color', [0.94 0.95 0.97], ...
        'Resize', 'on');

    % Store application data
    appData = struct();
    appData.img = [];
    appData.meta = struct();
    appData.results = struct();
    appData.report = struct();
    guidata(fig, appData);

    %-------------------- Header --------------------
    uilabel(fig, 'Text', 'Nuclear Medicine  ·  Image Quality Control System', ...
        'Position', [20 770 700 30], 'FontSize', 18, 'FontWeight', 'bold', ...
        'FontColor', [0.12 0.25 0.45]);

    uilabel(fig, 'Text', 'Clinical Decision Support  |  Noise · Contrast · Recovery · Flagging', ...
        'Position', [20 748 600 20], 'FontSize', 11, 'FontColor', [0.35 0.4 0.5]);

    % Status lamp
    statusLamp = uilamp(fig, 'Position', [1180 775 18 18], 'Color', [0.7 0.7 0.7]);
    statusLabel = uilabel(fig, 'Text', 'Ready', 'Position', [1100 772 70 22], ...
        'FontSize', 11, 'HorizontalAlignment', 'right', 'FontColor', [0.3 0.3 0.3]);

    %-------------------- Left Control Panel --------------------
    pnlLeft = uipanel(fig, 'Title', 'Workflow', 'Position', [15 80 280 650], ...
        'BackgroundColor', [1 1 1], 'FontWeight', 'bold', 'FontSize', 12);

    % Load section
    uilabel(pnlLeft, 'Text', '1. Load Image / Phantom', 'Position', [15 590 240 22], ...
        'FontWeight', 'bold', 'FontSize', 12);

    btnLoadDICOM = uibutton(pnlLeft, 'Text', 'Load DICOM / File…', ...
        'Position', [15 550 250 32], 'FontSize', 11, ...
        'ButtonPushedFcn', @(src,evt) onLoadFile(fig, statusLamp, statusLabel));

    btnDemoFlood = uibutton(pnlLeft, 'Text', 'Demo: Flood Field', ...
        'Position', [15 510 120 28], 'FontSize', 10, ...
        'ButtonPushedFcn', @(src,evt) onDemo(fig, 'flood', statusLamp, statusLabel));

    btnDemoNEMA = uibutton(pnlLeft, 'Text', 'Demo: NEMA IQ', ...
        'Position', [145 510 120 28], 'FontSize', 10, ...
        'ButtonPushedFcn', @(src,evt) onDemo(fig, 'nema_iq', statusLamp, statusLabel));

    % Modality
    uilabel(pnlLeft, 'Text', 'Modality', 'Position', [15 470 80 20], 'FontSize', 11);
    ddModality = uidropdown(pnlLeft, 'Items', {'PET', 'SPECT', 'Flood / Planar'}, ...
        'Position', [100 468 165 24], 'Value', 'PET');

    % Analysis section
    uilabel(pnlLeft, 'Text', '2. Run Quality Analysis', 'Position', [15 420 240 22], ...
        'FontWeight', 'bold', 'FontSize', 12);

    btnUniformity = uibutton(pnlLeft, 'Text', 'Uniformity (Flood / Daily QC)', ...
        'Position', [15 380 250 30], 'FontSize', 11, ...
        'ButtonPushedFcn', @(src,evt) onUniformity(fig, ddModality, statusLamp, statusLabel));

    btnNoise = uibutton(pnlLeft, 'Text', 'Noise & Contrast (ROI)', ...
        'Position', [15 340 250 30], 'FontSize', 11, ...
        'ButtonPushedFcn', @(src,evt) onNoiseContrast(fig, ddModality, statusLamp, statusLabel));

    btnRC = uibutton(pnlLeft, 'Text', 'Recovery Coefficients (NEMA-style)', ...
        'Position', [15 300 250 30], 'FontSize', 11, ...
        'ButtonPushedFcn', @(src,evt) onRecovery(fig, ddModality, statusLamp, statusLabel));

    btnFull = uibutton(pnlLeft, 'Text', 'Full Automated QC Pipeline', ...
        'Position', [15 250 250 36], 'FontSize', 12, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.15 0.35 0.55], 'FontColor', [1 1 1], ...
        'ButtonPushedFcn', @(src,evt) onFullPipeline(fig, ddModality, statusLamp, statusLabel));

    % Flagging
    uilabel(pnlLeft, 'Text', '3. Clinical Flagging', 'Position', [15 200 240 22], ...
        'FontWeight', 'bold', 'FontSize', 12);

    btnFlag = uibutton(pnlLeft, 'Text', 'Evaluate & Flag Image', ...
        'Position', [15 160 250 32], 'FontSize', 11, ...
        'ButtonPushedFcn', @(src,evt) onFlag(fig, ddModality, statusLamp, statusLabel));

    % Report
    uilabel(pnlLeft, 'Text', '4. Reporting', 'Position', [15 115 240 22], ...
        'FontWeight', 'bold', 'FontSize', 12);

    btnReport = uibutton(pnlLeft, 'Text', 'Generate QC Report', ...
        'Position', [15 75 250 30], 'FontSize', 11, ...
        'ButtonPushedFcn', @(src,evt) onReport(fig));

    btnExport = uibutton(pnlLeft, 'Text', 'Export Results (MAT / CSV)', ...
        'Position', [15 35 250 28], 'FontSize', 10, ...
        'ButtonPushedFcn', @(src,evt) onExport(fig));

    %-------------------- Image Display --------------------
    axImg = uiaxes(fig, 'Position', [320 380 520 360]);
    title(axImg, 'Image / Phantom');
    xlabel(axImg, 'X (px)'); ylabel(axImg, 'Y (px)');
    axis(axImg, 'image');
    colormap(axImg, 'hot');
    colorbar(axImg);

    %-------------------- Results Tabs --------------------
    tg = uitabgroup(fig, 'Position', [320 80 520 280]);

    tabMetrics = uitab(tg, 'Title', 'Metrics');
    txtMetrics = uitextarea(tabMetrics, 'Position', [10 10 500 230], ...
        'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 11, ...
        'Value', {'Load an image or run a Demo to begin…'});

    tabFlags = uitab(tg, 'Title', 'Clinical Flags');
    txtFlags = uitextarea(tabFlags, 'Position', [10 10 500 230], ...
        'Editable', 'off', 'FontName', 'Consolas', 'FontSize', 11, ...
        'Value', {'No flagging performed yet.'});

    tabRC = uitab(tg, 'Title', 'Recovery Curve');
    axRC = uiaxes(tabRC, 'Position', [30 30 460 200]);
    title(axRC, 'Recovery / Contrast Recovery vs Sphere Size');
    xlabel(axRC, 'Sphere diameter (mm)'); ylabel(axRC, 'RC / CRC');
    grid(axRC, 'on');

    %-------------------- Right Summary Panel --------------------
    pnlRight = uipanel(fig, 'Title', 'QC Summary & Status', 'Position', [860 80 400 650], ...
        'BackgroundColor', [1 1 1], 'FontWeight', 'bold', 'FontSize', 12);

    % Overall status big label
    lblOverall = uilabel(pnlRight, 'Text', 'STATUS: —', ...
        'Position', [15 580 370 40], 'FontSize', 16, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'BackgroundColor', [0.9 0.9 0.9], ...
        'FontColor', [0.3 0.3 0.3]);

    % Key numbers
    uilabel(pnlRight, 'Text', 'Key Quantitative Indicators', 'Position', [15 540 300 22], ...
        'FontWeight', 'bold', 'FontSize', 12);

    lblIU   = uilabel(pnlRight, 'Text', 'Integral Uniformity (UFOV): —', 'Position', [20 505 360 22], 'FontSize', 12);
    lblCV   = uilabel(pnlRight, 'Text', 'Background CV / Noise: —', 'Position', [20 475 360 22], 'FontSize', 12);
    lblCNR  = uilabel(pnlRight, 'Text', 'Contrast-to-Noise (hot): —', 'Position', [20 445 360 22], 'FontSize', 12);
    lblRC   = uilabel(pnlRight, 'Text', 'Largest Sphere CRC: —', 'Position', [20 415 360 22], 'FontSize', 12);
    lblBV   = uilabel(pnlRight, 'Text', 'Background Variability: —', 'Position', [20 385 360 22], 'FontSize', 12);

    % Recommendations box
    uilabel(pnlRight, 'Text', 'Recommendations', 'Position', [15 345 200 22], ...
        'FontWeight', 'bold', 'FontSize', 12);
    txtRec = uitextarea(pnlRight, 'Position', [15 80 370 260], ...
        'Editable', 'off', 'FontSize', 11, ...
        'Value', {'Run analysis to obtain clinical recommendations.'});

    % Footer
    uilabel(fig, 'Text', ['Standards: NEMA NU-2 · ACR NM QC Manual · EANM/EARL  |  ' ...
        'For research & clinical decision support – validate locally before patient care use'], ...
        'Position', [20 25 1240 30], 'FontSize', 10, 'FontColor', [0.4 0.4 0.45], ...
        'HorizontalAlignment', 'center');

    % Store UI handles
    handles = struct();
    handles.axImg = axImg;
    handles.txtMetrics = txtMetrics;
    handles.txtFlags = txtFlags;
    handles.axRC = axRC;
    handles.lblOverall = lblOverall;
    handles.lblIU = lblIU;
    handles.lblCV = lblCV;
    handles.lblCNR = lblCNR;
    handles.lblRC = lblRC;
    handles.lblBV = lblBV;
    handles.txtRec = txtRec;
    handles.statusLamp = statusLamp;
    handles.statusLabel = statusLabel;
    handles.ddModality = ddModality;
    setappdata(fig, 'handles', handles);

    %-------------------- Nested Callbacks --------------------
    function setStatus(lamp, lbl, color, text)
        lamp.Color = color;
        lbl.Text = text;
        drawnow;
    end

    function onLoadFile(fig, lamp, lbl)
        setStatus(lamp, lbl, [0.9 0.7 0.1], 'Loading…');
        [file, path] = uigetfile({'*.dcm;*.DCM;*.ima;*.IMA', 'DICOM files'; ...
                                 '*.nii;*.nii.gz', 'NIfTI'; ...
                                 '*.mat', 'MATLAB'; ...
                                 '*.*', 'All files'}, 'Select Nuclear Medicine Image');
        if isequal(file, 0)
            setStatus(lamp, lbl, [0.7 0.7 0.7], 'Ready');
            return;
        end
        fullpath = fullfile(path, file);
        try
            [~,~,ext] = fileparts(file);
            if any(strcmpi(ext, {'.dcm','.ima',''})) || contains(lower(file), 'dcm')
                info = dicominfo(fullpath);
                img = dicomread(info);
                meta.modality = 'DICOM';
                meta.info = info;
                if isfield(info, 'PixelSpacing')
                    meta.pixelSize_mm = info.PixelSpacing(1);
                else
                    meta.pixelSize_mm = 1;
                end
            elseif any(strcmpi(ext, {'.nii','.gz'}))
                % Requires Tools for NIfTI or similar; fallback message
                uialert(fig, 'NIfTI loading requires additional toolbox. Use DICOM or Demo.', 'Info');
                setStatus(lamp, lbl, [0.7 0.7 0.7], 'Ready');
                return;
            elseif strcmpi(ext, '.mat')
                S = load(fullpath);
                fn = fieldnames(S);
                img = S.(fn{1});
                meta.modality = 'MAT';
                meta.pixelSize_mm = 1;
            else
                img = imread(fullpath);
                meta.modality = 'Image';
                meta.pixelSize_mm = 1;
            end
            img = double(img);
            if ndims(img) > 2
                % take central slice for display / 2D analysis
                mid = round(size(img,3)/2);
                img = img(:,:,mid);
            end
            appData = guidata(fig);
            appData.img = img;
            appData.meta = meta;
            appData.results = struct();
            guidata(fig, appData);
            h = getappdata(fig, 'handles');
            imagesc(h.axImg, img); axis(h.axImg, 'image'); colormap(h.axImg, 'hot');
            colorbar(h.axImg); title(h.axImg, ['Loaded: ' file]);
            setStatus(lamp, lbl, [0.2 0.7 0.3], 'Loaded');
        catch ME
            uialert(fig, ['Load failed: ' ME.message], 'Error');
            setStatus(lamp, lbl, [0.85 0.2 0.2], 'Error');
        end
    end

    function onDemo(fig, type, lamp, lbl)
        setStatus(lamp, lbl, [0.9 0.7 0.1], 'Generating…');
        [img, meta] = generateDemoPhantom(type, 0.08);
        appData = guidata(fig);
        appData.img = img;
        appData.meta = meta;
        appData.results = struct();
        guidata(fig, appData);
        h = getappdata(fig, 'handles');
        imagesc(h.axImg, img); axis(h.axImg, 'image'); colormap(h.axImg, 'hot');
        colorbar(h.axImg);
        title(h.axImg, meta.description);
        % Overlay sphere outlines for NEMA
        if strcmp(type, 'nema_iq') && isfield(meta, 'sphereMasks')
            hold(h.axImg, 'on');
            for i = 1:numel(meta.sphereMasks)
                bw = meta.sphereMasks{i};
                [B,~] = bwboundaries(bw, 'noholes');
                if ~isempty(B)
                    boundary = B{1};
                    plot(h.axImg, boundary(:,2), boundary(:,1), 'g-', 'LineWidth', 1.2);
                end
            end
            hold(h.axImg, 'off');
        end
        setStatus(lamp, lbl, [0.2 0.7 0.3], 'Demo ready');
        h.txtMetrics.Value = {['Demo phantom loaded: ' meta.description]; ...
            ['Noise level ≈ ' num2str(meta.noiseLevel*100) '%']; ...
            'Select an analysis button to continue.'};
    end

    function onUniformity(fig, dd, lamp, lbl)
        appData = guidata(fig);
        if isempty(appData.img)
            uialert(fig, 'Load an image or run a Demo first.', 'No Image');
            return;
        end
        setStatus(lamp, lbl, [0.9 0.7 0.1], 'Analyzing…');
        img = appData.img;
        mask = true(size(img));
        % simple intensity mask to exclude zero background
        mask = img > 0.05 * max(img(:));
        res = computeUniformity(img, mask);
        appData.results.uniformity = res;
        guidata(fig, appData);
        updateMetricsDisplay(fig);
        updateKeyLabels(fig);
        setStatus(lamp, lbl, [0.2 0.7 0.3], 'Uniformity done');
    end

    function onNoiseContrast(fig, dd, lamp, lbl)
        appData = guidata(fig);
        if isempty(appData.img)
            uialert(fig, 'Load an image or run a Demo first.', 'No Image');
            return;
        end
        setStatus(lamp, lbl, [0.9 0.7 0.1], 'Analyzing…');
        img = appData.img;
        meta = appData.meta;
        if isfield(meta, 'bgMask')
            bgMask = meta.bgMask;
        else
            % automatic central background estimate
            bgMask = img > 0.2*max(img(:)) & img < 0.6*max(img(:));
        end
        hotMask = [];
        if isfield(meta, 'sphereMasks') && ~isempty(meta.sphereMasks)
            hotMask = meta.sphereMasks{end};  % largest
        end
        res = computeNoiseContrast(img, bgMask, hotMask, []);
        appData.results.noiseContrast = res;
        guidata(fig, appData);
        updateMetricsDisplay(fig);
        updateKeyLabels(fig);
        setStatus(lamp, lbl, [0.2 0.7 0.3], 'Noise/Contrast done');
    end

    function onRecovery(fig, dd, lamp, lbl)
        appData = guidata(fig);
        if isempty(appData.img)
            uialert(fig, 'Load an image or run a Demo first.', 'No Image');
            return;
        end
        meta = appData.meta;
        if ~isfield(meta, 'sphereMasks')
            uialert(fig, 'Recovery analysis requires sphere masks (use NEMA IQ Demo or provide ROIs).', 'Info');
            return;
        end
        setStatus(lamp, lbl, [0.9 0.7 0.1], 'Computing RC…');
        img = appData.img;
        ratio = 4;
        if isfield(meta, 'trueRatio'), ratio = meta.trueRatio; end
        diams = [];
        if isfield(meta, 'sphereDiameters_mm'), diams = meta.sphereDiameters_mm; end
        res = computeRecoveryCoefficients(img, meta.sphereMasks, ratio, diams, meta.bgMask);
        appData.results.recovery = res;
        guidata(fig, appData);
        updateMetricsDisplay(fig);
        updateKeyLabels(fig);
        plotRC(fig, res);
        setStatus(lamp, lbl, [0.2 0.7 0.3], 'RC done');
    end

    function onFullPipeline(fig, dd, lamp, lbl)
        appData = guidata(fig);
        if isempty(appData.img)
            % auto-load NEMA demo
            onDemo(fig, 'nema_iq', lamp, lbl);
            appData = guidata(fig);
        end
        setStatus(lamp, lbl, [0.9 0.7 0.1], 'Full QC…');
        onUniformity(fig, dd, lamp, lbl);
        onNoiseContrast(fig, dd, lamp, lbl);
        if isfield(appData.meta, 'sphereMasks')
            onRecovery(fig, dd, lamp, lbl);
        end
        onFlag(fig, dd, lamp, lbl);
        setStatus(lamp, lbl, [0.2 0.7 0.3], 'Pipeline complete');
    end

    function onFlag(fig, dd, lamp, lbl)
        appData = guidata(fig);
        if isempty(fieldnames(appData.results))
            uialert(fig, 'Run at least one analysis first.', 'No Results');
            return;
        end
        setStatus(lamp, lbl, [0.9 0.7 0.1], 'Flagging…');
        % Merge metrics
        m = struct();
        if isfield(appData.results, 'uniformity')
            u = appData.results.uniformity;
            m.IU_UFOV = u.IU_UFOV; m.CV = u.CV;
        end
        if isfield(appData.results, 'noiseContrast')
            n = appData.results.noiseContrast;
            m.CV_BG = n.CV_BG; m.CNR_hot = n.CNR_hot;
        end
        if isfield(appData.results, 'recovery')
            r = appData.results.recovery;
            m.CRC_mean = r.CRC_mean; m.RC_mean = r.RC_mean; m.BV = r.BV;
        end
        modality = dd.Value;
        if contains(modality, 'Flood'), modality = 'Flood'; end
        report = flagImageQuality(m, modality);
        appData.report = report;
        guidata(fig, appData);
        updateFlagsDisplay(fig, report);
        updateKeyLabels(fig);
        setStatus(lamp, lbl, report.overallColor, 'Flagged');
    end

    function onReport(fig)
        appData = guidata(fig);
        if isempty(fieldnames(appData.report))
            uialert(fig, 'Run flagging first to generate a report.', 'No Report');
            return;
        end
        reportDir = fullfile(thisDir, 'reports');
        if ~exist(reportDir, 'dir'), mkdir(reportDir); end
        fname = fullfile(reportDir, ['NM_IQC_Report_' datestr(now, 'yyyymmdd_HHMMSS') '.txt']);
        fid = fopen(fname, 'w');
        fprintf(fid, '=============================================================\n');
        fprintf(fid, '  NUCLEAR MEDICINE IMAGE QUALITY CONTROL REPORT\n');
        fprintf(fid, '=============================================================\n\n');
        fprintf(fid, 'Timestamp : %s\n', appData.report.timestamp);
        fprintf(fid, 'Modality  : %s\n\n', appData.report.modality);
        fprintf(fid, 'OVERALL STATUS: %s\n\n', appData.report.overallStatus);
        fprintf(fid, '--- Detailed Flags ---\n');
        for i = 1:numel(appData.report.flags)
            fprintf(fid, '[%s] %s\n', appData.report.severity{i}, appData.report.flags{i});
        end
        fprintf(fid, '\n--- Recommendations ---\n');
        for i = 1:numel(appData.report.recommendations)
            fprintf(fid, '• %s\n', appData.report.recommendations{i});
        end
        fprintf(fid, '\n--- Quantitative Metrics ---\n');
        if isfield(appData.results, 'uniformity')
            u = appData.results.uniformity;
            fprintf(fid, 'IU UFOV: %.2f %%\nIU CFOV: %.2f %%\nCV: %.2f %%\n', u.IU_UFOV, u.IU_CFOV, u.CV);
        end
        if isfield(appData.results, 'noiseContrast')
            n = appData.results.noiseContrast;
            fprintf(fid, 'BG CV: %.2f %%\nCNR hot: %.2f\n', n.CV_BG, n.CNR_hot);
        end
        if isfield(appData.results, 'recovery')
            r = appData.results.recovery;
            fprintf(fid, 'Background Variability: %.2f %%\n', r.BV);
            fprintf(fid, 'CRC mean: %s\n', mat2str(r.CRC_mean, 3));
        end
        fprintf(fid, '\n--- Disclaimer ---\n');
        fprintf(fid, 'This report is a decision-support tool. Validate against local protocols\n');
        fprintf(fid, 'and manufacturer specifications before clinical use.\n');
        fprintf(fid, 'References: NEMA NU-2, ACR NM QC Manual, EANM EARL accreditation.\n');
        fclose(fid);
        uialert(fig, ['Report saved to:' newline fname], 'Report Generated', 'Icon', 'success');
    end

    function onExport(fig)
        appData = guidata(fig);
        if isempty(fieldnames(appData.results))
            uialert(fig, 'No results to export.', 'Empty');
            return;
        end
        [file, path] = uiputfile({'*.mat', 'MATLAB data'; '*.csv', 'CSV summary'}, 'Export Results');
        if isequal(file, 0), return; end
        fullpath = fullfile(path, file);
        [~,~,ext] = fileparts(file);
        if strcmpi(ext, '.mat')
            results = appData.results;
            report = appData.report;
            meta = appData.meta;
            save(fullpath, 'results', 'report', 'meta');
        else
            % simple CSV
            fid = fopen(fullpath, 'w');
            fprintf(fid, 'Metric,Value\n');
            if isfield(appData.results, 'uniformity')
                u = appData.results.uniformity;
                fprintf(fid, 'IU_UFOV,%.4f\nIU_CFOV,%.4f\nCV,%.4f\n', u.IU_UFOV, u.IU_CFOV, u.CV);
            end
            if isfield(appData.results, 'noiseContrast')
                n = appData.results.noiseContrast;
                fprintf(fid, 'CV_BG,%.4f\nCNR_hot,%.4f\n', n.CV_BG, n.CNR_hot);
            end
            fclose(fid);
        end
        uialert(fig, 'Export complete.', 'Success', 'Icon', 'success');
    end

    function updateMetricsDisplay(fig)
        appData = guidata(fig);
        h = getappdata(fig, 'handles');
        lines = {};
        if isfield(appData.results, 'uniformity')
            u = appData.results.uniformity;
            lines{end+1} = '=== UNIFORMITY (Flood / Daily QC) ===';
            lines{end+1} = sprintf('  Integral Uniformity UFOV : %6.2f %%', u.IU_UFOV);
            lines{end+1} = sprintf('  Integral Uniformity CFOV : %6.2f %%', u.IU_CFOV);
            lines{end+1} = sprintf('  Diff. Uniformity (approx): %6.2f %%', u.DU_UFOV);
            lines{end+1} = sprintf('  Coefficient of Variation : %6.2f %%', u.CV);
            lines{end+1} = sprintf('  Mean counts              : %6.1f', u.meanCounts);
            lines{end+1} = '';
        end
        if isfield(appData.results, 'noiseContrast')
            n = appData.results.noiseContrast;
            lines{end+1} = '=== NOISE & CONTRAST ===';
            lines{end+1} = sprintf('  Background mean          : %6.3f', n.meanBG);
            lines{end+1} = sprintf('  Background std           : %6.3f', n.stdBG);
            lines{end+1} = sprintf('  Background CV            : %6.2f %%', n.CV_BG);
            lines{end+1} = sprintf('  SNR (background)         : %6.2f', n.SNR_BG);
            if ~isnan(n.CNR_hot)
                lines{end+1} = sprintf('  CNR (hot lesion)         : %6.2f', n.CNR_hot);
                lines{end+1} = sprintf('  Contrast (hot)           : %6.3f', n.contrast_hot);
            end
            lines{end+1} = '';
        end
        if isfield(appData.results, 'recovery')
            r = appData.results.recovery;
            lines{end+1} = '=== RECOVERY COEFFICIENTS (NEMA-style) ===';
            lines{end+1} = sprintf('  Background Variability   : %6.2f %%', r.BV);
            lines{end+1} = sprintf('  True activity ratio      : %s', mat2str(r.trueRatio));
            if ~isempty(r.diameters)
                lines{end+1} = '  Diameter (mm) | CRC_mean | RC_mean | CNR';
                for i = 1:r.nSpheres
                    lines{end+1} = sprintf('  %8.1f    |  %6.3f  | %6.3f | %5.1f', ...
                        r.diameters(i), r.CRC_mean(i), r.RC_mean(i), r.CNR(i));
                end
            else
                lines{end+1} = sprintf('  CRC_mean: %s', mat2str(r.CRC_mean, 3));
            end
        end
        if isempty(lines)
            lines = {'No metrics computed yet.'};
        end
        h.txtMetrics.Value = lines;
    end

    function updateFlagsDisplay(fig, report)
        h = getappdata(fig, 'handles');
        lines = {['OVERALL: ' report.overallStatus]; ''};
        for i = 1:numel(report.flags)
            lines{end+1} = sprintf('[%s] %s', report.severity{i}, report.flags{i});
        end
        lines{end+1} = '';
        lines{end+1} = 'Recommendations:';
        for i = 1:numel(report.recommendations)
            lines{end+1} = ['  • ' report.recommendations{i}];
        end
        h.txtFlags.Value = lines;
        h.lblOverall.Text = ['STATUS: ' report.overallStatus];
        h.lblOverall.BackgroundColor = report.overallColor;
        h.lblOverall.FontColor = [1 1 1];
        h.txtRec.Value = report.recommendations;
        if isempty(report.recommendations)
            h.txtRec.Value = {'All checked metrics within limits.'};
        end
    end

    function updateKeyLabels(fig)
        appData = guidata(fig);
        h = getappdata(fig, 'handles');
        if isfield(appData.results, 'uniformity')
            u = appData.results.uniformity;
            h.lblIU.Text = sprintf('Integral Uniformity (UFOV): %.2f %%', u.IU_UFOV);
        end
        if isfield(appData.results, 'noiseContrast')
            n = appData.results.noiseContrast;
            h.lblCV.Text = sprintf('Background CV / Noise: %.2f %%', n.CV_BG);
            if ~isnan(n.CNR_hot)
                h.lblCNR.Text = sprintf('Contrast-to-Noise (hot): %.2f', n.CNR_hot);
            end
        end
        if isfield(appData.results, 'recovery')
            r = appData.results.recovery;
            h.lblBV.Text = sprintf('Background Variability: %.2f %%', r.BV);
            if ~isempty(r.CRC_mean)
                h.lblRC.Text = sprintf('Largest Sphere CRC: %.3f', r.CRC_mean(end));
            end
        end
    end

    function plotRC(fig, res)
        h = getappdata(fig, 'handles');
        cla(h.axRC);
        if isempty(res.diameters)
            x = 1:res.nSpheres;
            xlab = 'Sphere index';
        else
            x = res.diameters;
            xlab = 'Sphere diameter (mm)';
        end
        hold(h.axRC, 'on');
        plot(h.axRC, x, res.CRC_mean, '-o', 'LineWidth', 1.8, 'MarkerSize', 7, 'DisplayName', 'CRC mean');
        plot(h.axRC, x, res.RC_mean, '--s', 'LineWidth', 1.5, 'MarkerSize', 6, 'DisplayName', 'RC mean');
        % Reference ideal
        yline(h.axRC, 1.0, 'k:', 'Ideal', 'LabelHorizontalAlignment', 'left');
        % EARL-like lower guidance (approximate)
        if length(x) == 6
            earl_low = [0.52 0.85 1.00 1.01 1.01 1.05]; % rough RCmax lower from literature
            % scale to CRC-ish
            plot(h.axRC, x, earl_low*0.7, 'r--', 'LineWidth', 1, 'DisplayName', 'Guidance (approx)');
        end
        hold(h.axRC, 'off');
        xlabel(h.axRC, xlab); ylabel(h.axRC, 'Coefficient');
        title(h.axRC, 'Recovery / Contrast Recovery Coefficients');
        legend(h.axRC, 'Location', 'southeast');
        grid(h.axRC, 'on');
        ylim(h.axRC, [0 max(1.4, max(res.CRC_mean)*1.15)]);
    end
end
