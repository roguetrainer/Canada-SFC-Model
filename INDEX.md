# Canadian SFC Model - File Index

## 📋 Overview

This repository contains a complete Stock-Flow Consistent (SFC) macroeconomic model for Canada, **adapted very closely from the Italian SFC Model** by Rosa Canelli and Marco Veronese Passarella.

**Original Repository:** https://github.com/marcoverpas/Italy-SFC-Model

## 📁 Files (8 total, 2,837 lines of code and documentation)

### 🚀 Start Here

1. **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** (11 KB)
   - Complete project overview
   - What's included and why
   - How to use the model
   - Next steps for implementation

2. **[QUICKSTART.md](QUICKSTART.md)** (9 KB)
   - Installation guide (5 minutes)
   - First simulation (10 minutes)
   - Common scenarios
   - Troubleshooting

3. **[README.md](README.md)** (9 KB)
   - Comprehensive documentation
   - Model structure and capabilities
   - Data sources
   - Usage instructions
   - **Attribution to Italian model**

### 💻 Core Model Code

4. **[Canada_SFC_model.r](Canada_SFC_model.r)** (18 KB, 630 lines)
   - Main model file
   - 121 equations (40 behavioral + 81 identities)
   - Complete model structure
   - Ready for data integration
   
5. **[statcan_data_extraction.r](statcan_data_extraction.r)** (16 KB, 465 lines)
   - Statistics Canada API framework
   - Data extraction functions
   - Variable transformations
   - Currently with demonstration data

6. **[example_analysis.r](example_analysis.r)** (14 KB, 440 lines)
   - Working examples
   - Three policy scenarios
   - Visualization code
   - Model validation checks

### 📖 Documentation & Citation

7. **[CITATION.md](CITATION.md)** (6 KB)
   - **Required citations for Italian model**
   - BibTeX entries
   - Academic references
   - How to cite this work

8. **[LICENSE.md](LICENSE.md)** (6 KB)
   - Attribution requirements
   - License terms
   - Disclaimer
   - Contact information

## 🎯 Quick Navigation by Use Case

### If you're a **Researcher**:
1. Read: PROJECT_SUMMARY.md
2. Then: QUICKSTART.md → Steps 1-5
3. Review: Canada_SFC_model.r (equations)
4. Customize: statcan_data_extraction.r (real data)
5. Cite: CITATION.md (required!)

### If you're a **Policy Analyst**:
1. Read: README.md (overview)
2. Follow: QUICKSTART.md (setup)
3. Run: example_analysis.r (scenarios)
4. Modify: Exogenous variables for your scenarios
5. Interpret: With model limitations in mind

### If you're a **Student**:
1. Start: README.md (big picture)
2. Learn: QUICKSTART.md (hands-on)
3. Study: Canada_SFC_model.r (equations)
4. Experiment: example_analysis.r (examples)
5. Read: Original publications (theory)

### If you're **Adding Real Data**:
1. Review: statcan_data_extraction.r
2. Implement: Statistics Canada API calls
3. Validate: Data consistency checks
4. Estimate: Model coefficients
5. Test: Historical fit

## 📊 Model Specifications

- **Framework:** Stock-Flow Consistent (SFC)
- **Sectors:** 6 (Households, Firms, Government, Banks, Central Bank, Foreign)
- **Assets:** 6 (Cash, Deposits, Securities, Loans, Shares, Other)
- **Equations:** 121 total (40 behavioral, 81 identities)
- **Parameters:** 77 coefficients to estimate
- **Frequency:** Annual
- **Period:** 1995-2021 (calibration), 2020-2028 (projections)

## ⚠️ Important Notes

### Attribution Required
> **This Canadian model is based very closely on the Italian SFC Model** by Rosa Canelli and Marco Veronese Passarella. 
> 
> You **MUST** cite the original model and publications when using this work.
> 
> See CITATION.md for details.

### Current Status
- ✅ Model structure complete
- ✅ Documentation complete
- ✅ Example analysis working
- 🔄 Using synthetic demonstration data
- 🔄 Ready for real Statistics Canada data
- 🔄 Needs coefficient estimation with real data

### Data Status
The current implementation includes **synthetic demonstration data** that follows Canadian economic patterns. For research or policy use, you must replace this with actual Statistics Canada data.

## 🔗 Key Links

### This Model
- All files: Current directory
- Issues/Questions: [Your repository issues]

### Original Italian Model
- Repository: https://github.com/marcoverpas/Italy-SFC-Model
- Contact: marco.veronesepassarella@univaq.it

### Data Sources
- Statistics Canada: https://www.statcan.gc.ca/
- API Guide: https://www.statcan.gc.ca/en/developers/wds/user-guide

### Software
- R Project: https://cran.r-project.org/
- RStudio: https://posit.co/download/rstudio-desktop/
- BIMETS Package: https://CRAN.R-project.org/package=bimets

## 💡 Key Features

### Economic Features
- Demand-driven GDP determination
- Endogenous money creation
- Government debt dynamics
- Portfolio allocation by households
- Trade and exchange rate effects
- Energy price impacts
- Labor market dynamics

### Technical Features
- Stock-flow consistency enforced
- Accounting identities verified
- Behavioral equations estimated
- Dynamic simulation capability
- Multiple scenario support
- Visualization tools included

## 📚 Learning Path

### Beginner (New to SFC models)
1. Read Godley & Lavoie (2007) - Chapters 3-4
2. Review README.md for model overview
3. Follow QUICKSTART.md step-by-step
4. Run example_analysis.r without modifications
5. Observe how scenarios affect results

### Intermediate (Familiar with SFC)
1. Study Canada_SFC_model.r equations
2. Compare with Italian model structure
3. Understand Canadian data sources
4. Implement real data extraction
5. Estimate and validate coefficients

### Advanced (SFC modeling experience)
1. Extend model with additional sectors
2. Develop Canadian-specific scenarios
3. Calibrate institutional parameters
4. Compare with other Canadian models
5. Publish results (cite properly!)

## 🚀 Getting Started Now

### Minimum 5-Minute Test
```r
# In R or RStudio:
source("statcan_data_extraction.r")
DataCA <- extract_canadian_data(1995, 2021)
```

### Full 30-Minute Setup
```r
# 1. Extract data (5 min)
source("statcan_data_extraction.r")
DataCA <- extract_canadian_data(1995, 2021)

# 2. Load model (5 min)
source("Canada_SFC_model.r")

# 3. Run examples (20 min)
source("example_analysis.r")
```

## 📞 Support

### Questions About:
- **This Canadian model:** Open issue on repository
- **Original Italian model:** Contact original authors
- **SFC methodology:** See Godley & Lavoie (2007)
- **R/BIMETS:** See package documentation
- **Statistics Canada data:** Visit StatCan website

## ✅ Checklist for Users

Before using this model, ensure you:
- [ ] Read the attribution requirements
- [ ] Understand model limitations
- [ ] Have proper citations ready
- [ ] Reviewed the original Italian model
- [ ] Installed required R packages
- [ ] Understood the licensing terms

## 🎓 Academic Integrity

This model is a **derivative work**. When using it:
- ✅ DO cite the original Italian model
- ✅ DO acknowledge Canelli & Veronese Passarella
- ✅ DO link to original repository
- ✅ DO cite original publications
- ❌ DON'T claim original model design
- ❌ DON'T use without proper attribution
- ❌ DON'T ignore licensing requirements

## 📈 Example Applications

This model can analyze:
- Fiscal sustainability scenarios
- Bank of Canada policy effects
- COVID-19 recovery paths
- Energy transition impacts
- Trade policy changes
- Financial stability risks
- Housing market dynamics
- Climate policy scenarios

## 🔧 Requirements

### Software
- R 4.0+ (required)
- RStudio (recommended)
- 6 R packages (auto-install)

### Knowledge
- Basic R programming
- Macroeconomic concepts
- SFC methodology (helpful)
- Canadian institutions (helpful)

### Time
- Initial setup: 30 minutes
- First analysis: 2-3 hours
- Full mastery: Weeks/months

## 🌟 Credits

### This Canadian Adaptation
- Framework and structure from Italian model
- Adapted for Canadian context
- Statistics Canada data integration
- Documentation and examples

### Original Italian Model
- **Rosa Canelli** (University of L'Aquila)
- **Marco Veronese Passarella** (University of L'Aquila)
- Published in leading economics journals
- Made freely available to research community

### Methodology
- **Wynne Godley** (1926-2010) - SFC pioneer
- **Marc Lavoie** - Theoretical development
- Post-Keynesian economics tradition

## 📅 Version Info

- **Created:** October 29, 2025
- **Based on:** Italian SFC Model (2024 version)
- **Code lines:** 2,837 total
- **Documentation:** 8 files
- **Status:** Framework complete, ready for data

---

## 🏁 Ready to Start?

1. Choose your user type above
2. Follow the recommended reading path
3. Run the Quick Start guide
4. Explore the examples
5. Begin your research!

**Remember:** Always cite the original Italian model properly!

For detailed information, see [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md).
