# vancomycin-ci-meta-analysis
R code for systematic review and meta-analysis: Continuous vs Intermittent Vancomycin Infusion
# Vancomycin Continuous vs Intermittent Infusion: Meta-Analysis

R code for the systematic review and meta-analysis published in *[Journal Name]*.

## Citation

&gt; Ma X, Xu L, Zhang J, et al. Continuous Infusion versus Intermittent Infusion of Vancomycin: 
&gt; A Systematic Review and Meta-Analysis with a Focus on Nephrotoxicity, Target Attainment, 
&gt; and Clinical Outcomes. *Journal*. 2026.

## Repository Structure
├── R/
│   └── main_analysis.R          # Complete analysis script
├── output/                       # Generated figures and tables (after running)
├── README.md                     # This file
└── vancomycin-ci-meta-analysis.Rproj  # RStudio project

## Requirements

- R ≥ 4.0
- Packages: `meta`, `metafor`, `robvis`, `ggplot2`, `gridExtra`

```r
install.packages(c("meta", "metafor", "robvis", "ggplot2", "gridExtra"))
Usage
Open vancomycin-ci-meta-analysis.Rproj in RStudio
Run R/main_analysis.R
All outputs (figures, tables, report) will be saved to output/ folder

Usage
Open vancomycin-ci-meta-analysis.Rproj in RStudio
Run R/main_analysis.R
All outputs (figures, tables, report) will be saved to output/ folder
Outputs
表格
File	Description
Figure_*_forest.pdf	Forest plots for 6 outcomes
Figure_*_funnel.pdf	Funnel plots
Figure_*_sensitivity.pdf	Leave-one-out sensitivity analyses
Figure_ROB_*.pdf	Risk of bias assessments
Table_*_studies.csv	Individual study effect estimates
Table_Summary_results.csv	Pooled results summary
Meta_analysis_report.txt	Full analysis report
Contact
Corresponding author: Tao Tao (taotao2017@vip.163.com)
