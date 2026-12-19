# Clinical User Guide – Nuclear Medicine IQC GUI

## Intended Users
- Nuclear Medicine Technologists (daily / weekly QC)
- Medical Physicists (acceptance, annual surveys, trend analysis)
- Research teams performing quantitative PET/SPECT studies

## Typical Daily Workflow (Flood / Planar)

1. Acquire extrinsic or intrinsic flood according to institutional protocol.
2. Launch `NuclearMedicine_IQC_App`.
3. **Load DICOM** of the flood (or use Demo: Flood Field for training).
4. Select modality **Flood / Planar**.
5. Click **Uniformity (Flood / Daily QC)**.
6. Click **Evaluate & Flag Image**.
7. If status is **PASS** → release system for clinical use.  
   If **WARNING** or **FAIL** → follow on-screen recommendations and escalate to physics / service.

## Phantom Image Quality (NEMA / EARL style)

1. Acquire NEMA IEC body phantom (or equivalent) with known sphere-to-background ratio (typically 4:1 or 8:1).
2. Reconstruct with clinical protocol.
3. Load the reconstructed volume / central slices.
4. For the Demo, click **Demo: NEMA IQ** then **Full Automated QC Pipeline**.
5. Review:
   - Background CV / Variability
   - CRC or RC curve versus sphere diameter
   - Overall flag status
6. Export report for accreditation or research records.

## Interpreting Flags

| Status | Meaning | Action |
|--------|---------|--------|
| **PASS** | Metrics within literature / guideline limits | Proceed |
| **WARNING** | Borderline or elevated noise / reduced recovery | Review reconstruction, counts, or correction maps; interpret quantification cautiously |
| **FAIL** | Critical non-uniformity or recovery failure | Do not use for quantitative patient studies until resolved |

## Customizing Thresholds

Edit `functions/flagImageQuality.m` to match:
- Local acceptance criteria
- Manufacturer specifications
- EARL accreditation limits for your scanner model

## Limitations of the Current Prototype

- 2-D analysis on central slice (extendable to 3-D).
- Automatic sphere detection is demo-only; clinical use should use carefully drawn or template VOIs.
- No absolute activity calibration input yet (add dose calibrator values for true SUV accuracy checks).
- Rule-based “AI”; can be upgraded with trained models on local structured-noise or artifact libraries.

## Support & Validation

Before clinical deployment:
1. Compare results against vendor QC software on the same floods / phantoms.
2. Document agreement in a validation report.
3. Establish local action limits.
4. Include the tool in the site’s quality management system documentation.
