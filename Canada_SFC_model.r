# Canadian SFC Model for R
# Adapted from the Italy SFC Model by Rosa Canelli and Marco Veronese Passarella
# Original repository: https://github.com/marcoverpas/Italy-SFC-Model
# 
# This model replicates the structure of the Italian model but uses Canadian data
# from Statistics Canada
#
# Last change: October 29, 2025

################################################################################
# STEP 1: PREPARE THE WORK-SPACE
################################################################################

# Clear environment
rm(list=ls(all=TRUE))

# Clear plots
if(!is.null(dev.list())) dev.off()

# Clear console
cat("\014")

################################################################################
# STEP 2: UPLOAD LIBRARIES
################################################################################

# Check and install required packages
required_packages <- c("bimets", "knitr", "httr", "jsonlite", "dplyr", "tidyr")

for(pkg in required_packages){
  if(!require(pkg, character.only = TRUE)){
    install.packages(pkg, dependencies = TRUE)
    library(pkg, character.only = TRUE)
  }
}

################################################################################
# STEP 3: FETCH DATA FROM STATISTICS CANADA API
################################################################################

# Source the data extraction script
source("statcan_data_extraction.r")

# Extract Canadian data (1995-2021)
DataCA <- extract_canadian_data(start_year = 1995, end_year = 2021)

# Save the extracted data for future use
write.csv(DataCA, "canadian_sfc_data.csv", row.names = FALSE)

# Alternatively, load from saved file if already extracted:
# DataCA <- read.csv("canadian_sfc_data.csv")

################################################################################
# STEP 4: DEFINE THE MODEL STRUCTURE
################################################################################

Canada_model.txt="MODEL

COMMENT> FIRMS SECTOR ----------------------------------------------------------

COMMENT> GDP
IDENTITY> y
EQ> y = cons + id + gov + nx

COMMENT> Growth rate of nominal GDP (auxiliary)
IDENTITY> gy
EQ> gy = (y/TSLAG(y,1))-1

COMMENT> Depreciation rate (average value over the period 1996-2019)
IDENTITY> deltak
EQ> deltak = 0.046

COMMENT> Real investment net of capital depreciation
IDENTITY> idR
EQ> idR = exp(LidR)

COMMENT> Nominal investment including capital depreciation
IDENTITY> id
EQ> id = idR*p/100 + deltak*TSLAG(k,1)

COMMENT> Nominal capital stock
IDENTITY> k
EQ> k = TSLAG(k,1)*(1 - deltak) + id

COMMENT> Firms' profit
IDENTITY> ff
EQ> ff = y - intf - wb + opf

COMMENT> Interest payments on loans to firms
IDENTITY> intf
EQ> intf = rl*lf

COMMENT> Interest rate on loans to firms
IDENTITY> rl
EQ> rl = rstar + mul

COMMENT> Firms' undistributed profit
BEHAVIORAL> fuf
TSRANGE 1998 1 2019 1
EQ> fuf = theta*ff
COEFF> theta

COMMENT> Firms' distributed profit
IDENTITY> fdf
EQ> fdf = ff - fuf

COMMENT> Firms' demand for bank loans
IDENTITY> lf
EQ> lf = TSLAG(lf,1) + id - fuf - (es-TSLAG(es,1)) + (oaf-TSLAG(oaf,1))

COMMENT> Supply of shares
IDENTITY> es
EQ> es = eh

COMMENT> Total wealth accumulated by firms
IDENTITY> vf
EQ> vf = oaf - (lf + es)

COMMENT> HOUSEHOLD SECTOR ------------------------------------------------------

COMMENT> Disposable income
IDENTITY> yd
EQ> yd = wb - tax + tr + inth + fdf + fb + oph

COMMENT> Real consumption
IDENTITY> consR
EQ> consR = exp(LconsR)

COMMENT> Nominal consumption
IDENTITY> cons
EQ> cons = consR*p/100

COMMENT> Net wealth of households
IDENTITY> vh
EQ> vh = TSLAG(vh,1) + yd - cons

COMMENT> Loans to households
BEHAVIORAL> lh
TSRANGE 1998 1 2019 1
EQ> TSDELTALOG(lh,1) = phi1*TSLAG(cons/yd,1)
COEFF> phi1

COMMENT> Interests paid by households on personal loans
IDENTITY> intlh
EQ> intlh = rlh*TSLAG(lh,1)

COMMENT> Premium on government bills held by households
BEHAVIORAL> mubh
TSRANGE 1998 1 2019 1
EQ> mubh = mubh1*TSLAG(mubh,1) + mubh2*mub
COEFF> mubh1 mubh2

COMMENT> Interest rate received households on their government debt holdings
IDENTITY> rbh
EQ> rbh = rstar + mubh

COMMENT> Interests received by households on their government debt holdings
IDENTITY> intgh
EQ> intgh = rbh * TSLAG(bh,1)

COMMENT> Markup on loans to firms
BEHAVIORAL> mul
TSRANGE 1998 1 2019 1
EQ> mul = mul0 + mul1*TSLAG(mub,1)
COEFF> mul0 mul1

COMMENT> Net interest payments received by households
IDENTITY> inth
EQ> inth = intgh + intmh - intlh

COMMENT> Markup on personal loans to households
BEHAVIORAL> mulh
TSRANGE 1998 1 2019 1
EQ> mulh = mulh0 + mulh1*TSLAG(mub,1)
COEFF> mulh0 mulh1

COMMENT> Interest rate on loans to households
IDENTITY> rlh
EQ> rlh = rstar + mulh

COMMENT> Wage share (endogenous)
IDENTITY> Omega
EQ> Omega = wb/y

COMMENT> Other assets of households
BEHAVIORAL> oah
TSRANGE 1998 1 2019 1
EQ> oah = oah0 + lambda_oah*TSLAG(oah,1)
COEFF> oah0 lambda_oah

COMMENT> BANKING SECTOR --------------------------------------------------------

COMMENT> Total supply of loans
IDENTITY> ls
EQ> ls = lf + lh

COMMENT> Supply of bank deposits
IDENTITY> ms
EQ> ms = mh

COMMENT> Banks profit
IDENTITY> fb
EQ> fb = intb

COMMENT> Total interests payments received by banks
IDENTITY> intb
EQ> intb = intgb + intf + intlh - intmh

COMMENT> Net interest payments received by banks on government bills
IDENTITY> intgb
EQ> intgb = rbb*TSLAG(bb,1)

COMMENT> Stock of bills held by banks
BEHAVIORAL> Lbb
TSRANGE 1998 1 2019 1
EQ> Lbb = lambdabb1*TSLAG(log(ls+hbd+bb),1) + lambdabb2*dum
COEFF> lambdabb1 lambdabb2

COMMENT> bb
IDENTITY> bb
EQ> bb = exp(Lbb)

COMMENT> Total wealth accumulated by banks
IDENTITY> vb
EQ> vb = oab + hbd + bb + ls - ms

COMMENT> GOVERNMENT SECTOR -----------------------------------------------------

COMMENT> Tax revenue
BEHAVIORAL> tax
TSRANGE 1998 1 2019 1
EQ> tax = tau1*(TSLAG(wb,1)) + tau2*(TSLAG((yd - wb),1)) + tau3*(TSLAG(vh,1))
COEFF> tau1 tau2 tau3

COMMENT> Transfers and benefits
BEHAVIORAL> tr
TSRANGE 1998 1 2019 1
EQ> tr = tau4*TSLAG(tr,1) + tau5*TSDELTA(un,1)
COEFF> tau4 tau5

COMMENT> Government deficit
IDENTITY> def
EQ> def = gov + tr + intg - tax - fcb

COMMENT> Government debt stock
IDENTITY> deb
EQ> deb = bs

COMMENT> Interest payments on government debt
IDENTITY> intg
EQ> intg = rb*TSLAG(deb,1)

COMMENT> Supply of government bills and bonds
IDENTITY> bs
EQ> bs = TSLAG(bs,1) + def

COMMENT> Net wealth of goverment sector (Note: negative value)
IDENTITY> vg
EQ> vg = - bs + oag

COMMENT> PORTFOLIO EQUATIONS ---------------------------------------------------

COMMENT> Holdings of government bills (log)
BEHAVIORAL> Lbh
TSRANGE 1998 1 2019 1
EQ> Lbh = lambda20*TSLAG(log(vh),1) + lambda21*dum
COEFF> lambda20 lambda21

COMMENT> Holdings of shares (log)
BEHAVIORAL> Leh
TSRANGE 1998 1 2019 1
EQ> Leh = lambda10*TSLAG(log(vh),1)
COEFF> lambda10

COMMENT> Holding of shares
IDENTITY> eh
EQ> eh = exp(Leh)

COMMENT> Holding of government bills
IDENTITY> bh
EQ> bh = exp(Lbh)

COMMENT> Holdings of cash (log)
BEHAVIORAL> Lhh
TSRANGE 1998 1 2019 1
EQ> TSDELTA(Lhh,1) = lambdac*log(cons/pc)
COEFF> lambdac

COMMENT> Holding of cash
IDENTITY> hh
EQ> hh = exp(Lhh)

COMMENT> Holdings of deposits
IDENTITY> mh
EQ> mh = vh + lh - hh - bh - eh - oah

COMMENT> CENTRAL BANK ----------------------------------------------------------

COMMENT> CB holdings of government bills
IDENTITY> bcb
EQ> bcb = bs - bh - bb - brow

COMMENT> Supply of cash
IDENTITY> hs
EQ> hs = bcb + oacb - vcb

COMMENT> Profit realised and distributed by CB
IDENTITY> fcb
EQ> fcb = intg - intgh - intgb - introw

COMMENT> Reserve requirement: demand
IDENTITY> hbd
EQ> hbd = rho*ms

COMMENT> Reserve ratio
BEHAVIORAL> rho
TSRANGE 1998 1 2019 1
EQ> rho = rho_1*TSLAG(rho,1)
COEFF> rho_1

COMMENT> Total demand for cash and reserves (auxiliary)
IDENTITY> hd
EQ> hd = hbd + hh

COMMENT> FOREIGN SECTOR --------------------------------------------------------

COMMENT> Nominal import
IDENTITY> im
EQ> im = exp(LimR) * p / 100

COMMENT> Nominal export
IDENTITY> x
EQ> x = exp(LxR) * p / 100

COMMENT> Foreign income (using US GDP as proxy)
BEHAVIORAL> yf
TSRANGE 1998 1 2019 1
EQ> yf = yf1*TSLAG(yf,1)
COEFF> yf1

COMMENT> Net export (trade balance)
IDENTITY> nx
EQ> nx = x - im

COMMENT> Stock of Canadian bills debt held by foreign agents
IDENTITY> brow
EQ> brow = lambdarow*bs

COMMENT> Total wealth accumulated by RoW
IDENTITY> vrow
EQ> vrow = brow + oarow

COMMENT> Net interest payments received by RoW on government bills
IDENTITY> introw
EQ> introw = rbrow * TSLAG(brow,1)

COMMENT> Exchange rate: USD per 1 CAD
BEHAVIORAL> exr
TSRANGE 1998 1 2019 1
EQ> exr = exr1*MOVAVG(exr,2)
COEFF> exr1

COMMENT> Share of government bills purchased by foreign agents
BEHAVIORAL> lambdarow
TSRANGE 1998 1 2019 1
EQ> lambdarow = lambdarow1*TSLAG(lambdarow,1) + lambdarow2*TSLAG(rbrow,1)
COEFF> lambdarow1 lambdarow2

COMMENT> INTEREST RATES --------------------------------------------------------

COMMENT> Return rate on shares
IDENTITY> re
EQ> re = fdf/TSLAG(eh,1)

COMMENT> Policy rate (Bank of Canada overnight rate)
BEHAVIORAL> rstar
TSRANGE 1998 1 2019 1
EQ> rstar = r0
COEFF> r0

COMMENT> Average risk premium on government bond
IDENTITY> rb
EQ> rb = rstar + mub

COMMENT> Interest rate received by banks on their government debt holdings
IDENTITY> rbb
EQ> rbb = rstar + mubb

COMMENT> Interest rate received by RoW on their government debt holdings
IDENTITY> rbrow
EQ> rbrow = rstar + mubrow

COMMENT> Premium on government bills held by banks
BEHAVIORAL> mubb
TSRANGE 1998 1 2019 1
EQ> mubb = mubb1*TSLAG(mubb,1) + mubb2*mub
COEFF> mubb1 mubb2

COMMENT> Premium on government bills held by RoW
BEHAVIORAL> mubrow
TSRANGE 1998 1 2019 1
EQ> mubrow = mubrow1*TSLAG(mubrow,1) + mubrow2*mub
COEFF> mubrow1 mubrow2

COMMENT> Interests paid by banks to households on deposits and other A/L
BEHAVIORAL> intmh
TSRANGE 1998 1 2019 1
EQ> intmh = intmh0 + intmh1*mh
COEFF> intmh0 intmh1

COMMENT> LABOUR MARKET ---------------------------------------------------------

COMMENT> Wage bill
IDENTITY> wb
EQ> wb = w*nd

COMMENT> Labour productivity (real value added per employee)
BEHAVIORAL> prod
EQ> TSDELTALOG(prod,1) = nu0 + nu1 * TSDELTALOG(100*w/p,1) + nu2 * TSDELTALOG(100*y/p,2)
COEFF> nu0 nu1 nu2

COMMENT> Employment: demand for labour
IDENTITY> nd
EQ> nd = (100*y)/(prod*p)

COMMENT> Labour force (log)
BEHAVIORAL> Lns
TSRANGE 1998 1 2019 1
EQ> Lns = nu1*TSLAG(Lns,1) + nu2*( log(nd) -TSLAG(Lns,1))
COEFF> nu1 nu2

COMMENT> Labour force
IDENTITY> ns
EQ> ns = exp(Lns)

COMMENT> Wage rate growth
BEHAVIORAL> gw
TSRANGE 1998 1 2019 1
EQ> gw = omega1*TSDELTAP(p/100,1) + omega2*TSDELTA(un,1)
COEFF> omega1 omega2

COMMENT> Nominal wage rate
IDENTITY> w
EQ> w = TSLAG(w,1)*(1+gw)

COMMENT> Unemployment rate
IDENTITY> un
EQ> un = 1-(nd/ns)

COMMENT> PRODUCTION AND PRICES -------------------------------------------------

COMMENT> Price level (GDP deflator)
IDENTITY> p
EQ> p = exp(Lp)

COMMENT> Consumer price index
IDENTITY> pc
EQ> pc = exp(Lpc)

COMMENT> Log foreign price level --- exogenous
BEHAVIORAL> Lp_row
TSRANGE 1998 1 2019 1
EQ> Lp_row = prow0 + prow1*TSLAG(Lp_row,1)
COEFF> prow0 prow1

COMMENT> Foreign price level
IDENTITY> p_row
EQ> p_row = exp(Lp_row)

COMMENT> Price of import
IDENTITY> p_im
EQ> p_im = exp(Lp_im)

COMMENT> Inflation rate based on GDP deflator
IDENTITY> infl
EQ> infl = (p - TSLAG(p,1))/TSLAG(p,1)

COMMENT> Inflation rate based on CPI
IDENTITY> inflc
EQ> inflc = (pc - TSLAG(pc,1))/TSLAG(pc,1)

COMMENT> Deficit to GDP ratio
IDENTITY> def_ratio
EQ> def_ratio = def/y

COMMENT> Debt to GDP ratio
IDENTITY> deb_ratio
EQ> deb_ratio = deb/y

COMMENT> ENERGY IMPORT ---------------------------------------------------------

COMMENT> Energy Price level
IDENTITY> p_en
EQ> p_en = exp(Lp_en)

COMMENT> Share of energy products to total import
BEHAVIORAL> perc_en
TSRANGE 1998 1 2019 1
EQ> perc_en = enm1*infl_en + enm2*TSLAG(log(y/p),1)
COEFF> enm1 enm2

COMMENT> Import of energy products
IDENTITY> im_en
EQ> im_en = im * perc_en

COMMENT> Energy inflation rate
IDENTITY> infl_en
EQ> infl_en = (p_en - TSLAG(p_en,1))/TSLAG(p_en,1)

COMMENT> Log of energy price --- exogenous
BEHAVIORAL> Lp_en
TSRANGE 1998 1 2019 1
EQ> Lp_en = ep1*TSLAG(Lp_en,1)
COEFF> ep1

COMMENT> OTHER ACCOUNTING-CONSISTENCY EQUATIONS --------------------------------

COMMENT> Other payments or receipts received by firms
IDENTITY> opf
EQ> opf = vf - TSLAG(vf,1) - (cons + gov + nx - wb - intf - fdf)

COMMENT> Other payments or receipts received by banks
IDENTITY> opb
EQ> opb = fb - intb + (vb - tslag(vb,1))

COMMENT> Other payments or receipts by government
IDENTITY> opg
EQ> opg = vg - TSLAG(vg,1) - ( -gov + tax - tr - intg + fcb)

COMMENT> Other payments or receipts received by CB
IDENTITY> opcb
EQ> opcb = vcb - TSLAG(vcb,1)

COMMENT> Other payments or receipts received by RoW
IDENTITY> oprow
EQ> oprow = -(oph + opf + opg + opb + opcb)

COMMENT> Other payments or receipts of households
BEHAVIORAL> oph
TSRANGE 1998 1 2019 1
EQ> TSDELTAP(oph,1) = par_oph * TSDELTAP(oph,1)
COEFF> par_oph

COMMENT> Other financial assets held by RoW
IDENTITY> oarow
EQ> oarow = - (oah + oaf + oab + oacb + oag)

COMMENT> Total wealth accumulated by central bank
IDENTITY> vcb
EQ> vcb = -(vh + vf + vrow + vg + vb)

COMMENT> Other financial assets/liabilities of firms
BEHAVIORAL> oaf
TSRANGE 1998 1 2019 1
EQ> oaf = oaf0 + lambda_oaf*TSLAG(oaf,1)
COEFF> oaf0 lambda_oaf

COMMENT> Other financial assets/liabilities of government
BEHAVIORAL> oag
TSRANGE 1998 1 2019 1
EQ> oag = oag0 + lambda_oag*TSLAG(oag,1)
COEFF> oag0 lambda_oag

COMMENT> Other financial assets held by banks
BEHAVIORAL> oab
TSRANGE 1998 1 2019 1
EQ> oab = oab0 + lambda_oab*TSLAG(oab,1)
COEFF> oab0 lambda_oab

COMMENT> Other financial assets held by Bank of Canada
BEHAVIORAL> oacb
TSRANGE 1998 1 2019 1
EQ> oacb = oacb0 + lambda_oacb*TSLAG(oacb,1)
COEFF> oacb0 lambda_oacb

COMMENT> ADDITIONAL CALCULATIONS --------------------------------

COMMENT> Real GDP
IDENTITY> yR
EQ> yR = 100*y/p

COMMENT> Real investment including depreciation
IDENTITY> iddR
EQ> iddR = 100*id/p

COMMENT> Real export
IDENTITY> xR
EQ> xR = 100*x/p

COMMENT> Real import
IDENTITY> imR
EQ> imR = 100*im/p

COMMENT> KEY BEHAVIOURAL EQUATIONS --------------------------------

COMMENT> Real consumption (log)
BEHAVIORAL> LconsR
TSRANGE 1998 1 2019 1
EQ> LconsR = alpha1*TSLAG(log(y*100/pc),1) + alpha2*TSLAG( log(vh*100/pc),1)
COEFF> alpha1 alpha2

COMMENT> Government consumption
BEHAVIORAL> gov
TSRANGE 1998 1 2019 1
EQ> gov = sigma1*TSLAG((gov/p),1)*p
COEFF> sigma1
RESTRICT> sigma1 = 1.01

COMMENT> Real investment net of capital depreciation
BEHAVIORAL> LidR
TSRANGE 1998 1 2019 1
EQ> LidR = gamma0 + gamma1*TSLAG(log(y)/log(k),1)
COEFF> gamma0 gamma1

COMMENT> Log of real export
BEHAVIORAL> LxR
TSRANGE 1998 1 2019 1
EQ> LxR = x0 + x1*TSLAG(log(yf),1) + x2*TSLAG(exr*p/p_row,1)
COEFF> x0 x1 x2

COMMENT> Log of real import
BEHAVIORAL> LimR
TSRANGE 1998 1 2019 1
EQ> LimR = m0 + m1*TSLAG(log(y),1) + m2*TSLAG(p_im/p,1)
COEFF> m0 m1 m2

COMMENT> Log of price of import
BEHAVIORAL> Lp_im
TSRANGE 1998 1 2019 1
EQ> Lp_im = pim0 + pim1*TSLAG(exr,1) + pim2*TSLAG(Lp_row,1)
COEFF> pim0 pim1 pim2

COMMENT> Log of price level (GDP deflator)
BEHAVIORAL> Lp
TSRANGE 1998 1 2019 1
EQ> Lp = viy1*TSLAG(Lp_en,1) + viy2*TSLAG(Lp_row,1) + viy3*TSLAG(log(100*y/p),1)
COEFF> viy1 viy2 viy3

COMMENT> Log of consumer price index
BEHAVIORAL> Lpc
TSRANGE 1998 1 2019 1
EQ> Lpc = vic1*TSLAG(Lp_en,1) + vic2*TSLAG(Lp_row,1) + vic3*TSLAG(log(100*y/p),1)
COEFF> vic1 vic2 vic3

COMMENT> Average premium on government bills
BEHAVIORAL> mub
TSRANGE 1998 1 2019 1
EQ> mub = mub2*TSLAG(deb/y,1) + mub3*bcb/bs + mub4*rstar
COEFF> mub2 mub3 mub4

END"

################################################################################
# STEP 5: LOAD THE MODEL
################################################################################

Canada_model <- LOAD_MODEL(modelText = Canada_model.txt)

################################################################################
# STEP 6: ASSOCIATE DATA WITH MODEL
################################################################################

# This section will be populated after data extraction is complete
# See the data extraction script for variable mapping

# Note: The model expects specific variable names and formats
# All variables must be TIMESERIES objects with START and FREQ parameters

################################################################################
# STEP 7: ESTIMATE MODEL COEFFICIENTS
################################################################################

# Estimate coefficients using historical data (1998-2019)
# Canada_model <- ESTIMATE(Canada_model,
#                          TSRANGE = c(1998,1,2019,1),
#                          forceTSRANGE = TRUE,
#                          CHOWTEST = FALSE)

################################################################################
# STEP 8: SIMULATE AND ANALYZE
################################################################################

# After estimation, the model can be simulated for policy analysis
# See separate analysis scripts for simulation scenarios

################################################################################

print("Canadian SFC Model loaded successfully!")
print("Run the data extraction script to fetch Statistics Canada data.")
print("Then re-run this script to complete model estimation.")
