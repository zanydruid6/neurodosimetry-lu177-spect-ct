# AI-Based Nuclear Medicine Image Quality Control
### MATLAB Clinical GUI Application (Advanced)

**Purpose**  
Automated system to detect image quality problems, quantify noise and contrast, evaluate recovery coefficients, and flag unreliable quantitative images for PET / SPECT / planar nuclear medicine.

Designed for **clinical decision support** with a professional GUI suitable for technologist / physicist workflow.

---

## Features

| Module | Description | Clinical Reference |
|--------|-------------|--------------------|
| **Uniformity** | Integral Uniformity (IU) UFOV/CFOV, Differential Uniformity, CV | NEMA NU-1, ACR NM QC Manual |
| **Noise & Contrast** | Background CV, SNR, CNR, lesion contrast | NEMA NU-2, literature (CV ≤10–15%) |
| **Recovery Coefficients** | RC / CRC for hot spheres, Background Variability | NEMA NU-2 Image Quality, EANM EARL |
| **AI / Rule-based Flagging** | Pass / Warning / Fail with actionable recommendations | ACR, EARL, institutional thresholds |
| **Reporting** | Text QC report + MAT/CSV export | Audit trail ready |

---

## Requirements

- MATLAB **R2020b** or later (tested conceptually with R2021–R2024)
- **Image Processing Toolbox** (required)
- DICOM support (built-in `dicomread` / `dicominfo`)
- Optional: Parallel Computing Toolbox for large volumes

---

## Quick Start

```matlab
% Add project to path and launch
cd('path/to/NuclearMedicine_IQC')
NuclearMedicine_IQC_App
```

### Recommended first run
1. Click **Demo: NEMA IQ**
2. Click **Full Automated QC Pipeline**
3. Review the **Clinical Flags** tab and right-hand summary panel
4. Generate a QC Report

### Real data
- Use **Load DICOM / File…** for clinical or phantom DICOM series (central slice used for 2-D analysis).
- For multi-slice volumes the central slice is extracted automatically; extend the code for full 3-D VOI analysis as needed.

---

## Project Structure

```
NuclearMedicine_IQC/
├── NuclearMedicine_IQC_App.m      % Main GUI application
├── functions/
│   ├── computeUniformity.m
│   ├── computeNoiseContrast.m
│   ├── computeRecoveryCoefficients.m
│   ├── flagImageQuality.m
│   └── generateDemoPhantom.m
├── reports/                       % Auto-generated QC reports
├── demo_data/
├── docs/
└── README.md
```

---

## Clinical Thresholds (Default)

| Metric | Pass | Warning | Fail |
|--------|------|---------|------|
| Integral Uniformity (UFOV) | ≤ 3 % | 3–5 % | > 5 % |
| Background CV | ≤ 10 % | 10–15 % | > 15 % |
| Large-sphere CRC / RC | ≥ 0.7 | 0.5–0.7 | < 0.5 |
| Hot CNR | ≥ 2 | < 2 | — |

These can be adjusted in `flagImageQuality.m` to match local acceptance criteria or manufacturer specifications.

---

## Extending the Application

- **3-D VOI analysis**: Replace central-slice extraction with full volume masks and spherical VOIs.
- **True AI**: Add a trained classifier (e.g., anomaly detection on NPS / SNI – Structured Noise Index) or deep-learning artifact detector.
- **Batch mode**: Wrap the analysis functions for overnight QC of multiple studies.
- **Database**: Log results to a table or institutional database for trend analysis.
- **SUV cross-calibration**: Add dose-calibrator / phantom activity input for absolute quantification checks.

---

## Disclaimer

This software is a **research / educational / decision-support prototype**.  
It must be validated against local protocols, phantom measurements, and manufacturer specifications before any clinical patient-care use.  
The authors assume no liability for clinical decisions made on the basis of this tool.

References  
- NEMA NU 2 Performance Measurements of Positron Emission Tomographs  
- ACR Nuclear Medicine Quality Control Manual  
- EANM EARL accreditation program  
- AAPM / IAEA guidance on quantitative SPECT & PET  

---

*Built for advanced MATLAB users and nuclear medicine physics teams.*
