function [img, meta] = generateDemoPhantom(type, noiseLevel)
%GENERATEDEMOPHANTOM Create synthetic nuclear medicine images for testing
%   type: 'flood' | 'nema_iq' | 'uniform_cylinder'
%   noiseLevel: relative noise (0.05 = 5% CV typical)

    if nargin < 1, type = 'nema_iq'; end
    if nargin < 2, noiseLevel = 0.08; end

    switch lower(type)
        case 'flood'
            N = 256;
            img = ones(N, N) * 1000;
            % mild non-uniformity
            [X,Y] = meshgrid(linspace(-1,1,N));
            img = img .* (1 + 0.03*X + 0.02*Y.^2);
            img = img + noiseLevel * 1000 * randn(N,N);
            img = max(img, 0);
            meta.type = 'flood';
            meta.pixelSize_mm = 2.0;
            meta.description = 'Synthetic flood field for uniformity QC';

        case 'uniform_cylinder'
            N = 128; Nz = 64;
            [X,Y,Z] = meshgrid(1:N, 1:N, 1:Nz);
            cx = N/2; cy = N/2;
            r = 40;
            mask = (X-cx).^2 + (Y-cy).^2 <= r^2;
            img = zeros(N,N,Nz);
            img(mask) = 1.0;   % SUV-like
            img = img + noiseLevel * randn(size(img));
            img = max(img, 0);
            meta.type = 'uniform';
            meta.pixelSize_mm = 3.0;
            meta.description = 'Uniform cylinder for noise & quantification QC';

        case 'nema_iq'
            % Approximate NEMA IEC body phantom slice (central)
            N = 192;
            img = zeros(N, N);
            [X,Y] = meshgrid(1:N, 1:N);
            cx = N/2; cy = N/2;

            % Background torso (elliptical-ish)
            bgMask = ((X-cx)/70).^2 + ((Y-cy)/55).^2 <= 1;
            trueBG = 1.0;
            img(bgMask) = trueBG;

            % Hot spheres (diameters approx 10,13,17,22,28,37 mm)
            % pixel size ~ 3 mm → radii in pixels
            diams_mm = [10 13 17 22 28 37];
            pxSize = 3.0;
            radii_px = (diams_mm / 2) / pxSize;
            trueRatio = 4;   % 4:1

            % Positions roughly around center
            angles = linspace(0, 2*pi, 7); angles(end) = [];
            dist = 35;  % pixels from center
            sphereMasks = cell(1,6);
            for i = 1:6
                sx = cx + dist * cos(angles(i));
                sy = cy + dist * sin(angles(i));
                m = (X-sx).^2 + (Y-sy).^2 <= radii_px(i)^2;
                img(m) = trueBG * trueRatio;
                sphereMasks{i} = m;
            end

            % Lung insert (cold)
            lung = ((X-cx+25)/18).^2 + ((Y-cy)/22).^2 <= 1;
            img(lung) = 0.05 * trueBG;

            % Add noise (Poisson-like)
            img = img + noiseLevel * sqrt(max(img,0.1)) .* randn(size(img));
            img = max(img, 0);

            meta.type = 'nema_iq';
            meta.pixelSize_mm = pxSize;
            meta.sphereDiameters_mm = diams_mm;
            meta.trueRatio = trueRatio;
            meta.sphereMasks = sphereMasks;
            meta.bgMask = bgMask & ~lung;
            meta.lungMask = lung;
            meta.description = 'Synthetic NEMA-like IQ phantom (central slice)';

        otherwise
            error('Unknown phantom type');
    end

    meta.noiseLevel = noiseLevel;
    meta.generated = datestr(now);
end
