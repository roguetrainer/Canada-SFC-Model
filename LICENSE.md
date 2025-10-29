# License and Attribution

## Canadian SFC Model

This Canadian Stock-Flow Consistent (SFC) Macroeconomic Model is a derivative work based very closely on the **Italian SFC Model** created by Rosa Canelli and Marco Veronese Passarella.

### Original Work

**Title:** Italy SFC Model - R codes for empirical stock-flow consistent modeling  
**Authors:** Rosa Canelli and Marco Veronese Passarella  
**Repository:** https://github.com/marcoverpas/Italy-SFC-Model  
**Institution:** University of L'Aquila, Italy

### Attribution Requirements

Any use of this Canadian SFC Model **MUST** include:

1. **Clear acknowledgment** that this model is based on the Italian SFC Model by Canelli and Veronese Passarella

2. **Citation of the original model** and relevant publications (see CITATION.md)

3. **Link to the original repository:** https://github.com/marcoverpas/Italy-SFC-Model

### Suggested Attribution Text

When using this model in academic publications, reports, or presentations, please include:

> "This research uses the Canadian Stock-Flow Consistent Macroeconomic Model, which is based very closely on the Italian SFC Model developed by Rosa Canelli and Marco Veronese Passarella (https://github.com/marcoverpas/Italy-SFC-Model)."

### Academic Citations Required

Please cite the following publications when using this model:

1. **For the model structure and methodology:**
   - Canelli, R., Fontana, G., Realfonzo, R. and Veronese Passarella, M. (2024) "Energy crisis, economic growth and public finance in Italy", *Energy Economics* (forthcoming)
   - Canelli, R., Fontana, G., Realfonzo, R. and Veronese Passarella, M. (2022) "Is the Italian government debt sustainable? Scenarios after the Covid-19 shock", *Cambridge Journal of Economics*, 46(3), pp. 581-605

2. **For SFC methodology:**
   - Godley, W. and Lavoie, M. (2007) *Monetary Economics: An Integrated Approach to Credit, Money, Income, Production and Wealth*, Palgrave Macmillan

See CITATION.md for complete citation information and BibTeX entries.

## License Terms

This work inherits the licensing terms of the original Italian SFC Model. Please contact the original authors regarding specific licensing questions:

**Marco Veronese Passarella**  
Email: marco.veronesepassarella@univaq.it  
Department of Industrial and Information Engineering and Economics  
University of L'Aquila, Italy

### Permitted Uses

This model is made available for:
- Academic research
- Educational purposes
- Policy analysis (with appropriate caveats)
- Non-commercial applications

### Restrictions

- **Commercial use** may require permission from original authors
- **Derivative works** must maintain attribution to original Italian model
- **No warranty** is provided - see disclaimer below

## Disclaimer

THE SOFTWARE AND MODEL ARE PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.

IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE OR MODEL.

**This model is for research and educational purposes.** Policy recommendations should be made with caution and proper validation. The authors and contributors are not responsible for any policy decisions made based on model outputs.

## Data Sources

### Canadian Data

Canadian data is sourced from **Statistics Canada** (subject to Statistics Canada's terms of use):
- Website: https://www.statcan.gc.ca/
- Open Government License: https://open.canada.ca/en/open-government-licence-canada

When using Statistics Canada data, please follow their citation requirements.

### Synthetic Demonstration Data

The current implementation includes synthetic demonstration data for illustration purposes. Users should replace this with actual Statistics Canada data for production use.

## Software Dependencies

This model uses the following open-source R packages:

- **bimets** - Time Series and Econometric Modeling (CRAN)
- **knitr** - Dynamic Report Generation (CRAN)
- **httr** - Tools for Working with URLs and HTTP (CRAN)
- **jsonlite** - JSON Parser and Generator (CRAN)
- **dplyr** - Grammar of Data Manipulation (CRAN)
- **tidyr** - Tidy Messy Data (CRAN)

Each package has its own license (typically GPL-2, GPL-3, or MIT). Please review individual package licenses.

## Contributing

Contributions to this Canadian adaptation are welcome! Please:

1. Maintain attribution to the original Italian model
2. Document any significant changes or extensions
3. Follow the existing code style and structure
4. Include appropriate tests and validation

## Contact

### For this Canadian Adaptation
- Repository: [Your repository URL]
- Issues: [Your repository issues URL]

### For the Original Italian Model
- Marco Veronese Passarella: marco.veronesepassarella@univaq.it
- Original repository: https://github.com/marcoverpas/Italy-SFC-Model

## Version History

- **Version 1.0** (October 2025) - Initial Canadian adaptation
  - Based on Italian SFC Model structure
  - Implemented Statistics Canada data extraction framework
  - Adapted for Canadian institutional context

## Acknowledgments

We gratefully acknowledge:

1. **Rosa Canelli and Marco Veronese Passarella** for creating and sharing the original Italian SFC Model

2. **The SFC modeling community** including Wynne Godley, Marc Lavoie, and many others who developed the theoretical and empirical foundations

3. **Statistics Canada** for providing high-quality open economic data

4. **The R community and CRAN maintainers** for the excellent statistical computing tools

---

**Last Updated:** October 29, 2025

For questions about licensing, please contact the original authors of the Italian SFC Model.
