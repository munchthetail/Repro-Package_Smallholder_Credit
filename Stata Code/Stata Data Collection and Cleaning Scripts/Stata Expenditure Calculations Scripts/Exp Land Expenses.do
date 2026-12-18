//this file collects data from both the post harvest and post planting surveys on land expenses 
//(land purchases and rent) and is collected in "Exp Master Pulls.do"
	clear all      // clears data, value labels, saved results, and programs
	set more off   // prevents output from pausing with "more"

	
	//Wave 5
	//Post Planting
		//agricultural survey
			//land expensitures
				use "${root}/Source Data/Nigeria GHS Wave 5/Raw DTA files/sect11b1_plantingw5.dta", clear
				
				keep hhid plotid s11b1q3 s11b1q5 s11b1q11 s11b1q20 s11b1q21 s11b1q22 s11b1q23 s11b1q30
				rename (s11b1q3 s11b1q5 s11b1q11 s11b1q20 s11b1q21 s11b1q22 s11b1q23 s11b1q30) /// 
					(land_purchase_dt land_purchase_cost land_legal_titling_expense land_rent rent_period payment_in_kind_eqivalent_rent PIKE_period share_crop_value_in_kind_expense)
				
				//dating land purchase
				replace land_purchase_dt = . if land_purchase_dt==9999 //unknown reponse
				//land purchses and titling expenses are treated as annual expenses if the purchases occured year >=2022
				replace land_purchase_cost=0 if land_purchase_dt<2022 | land_purchase_dt==.
				replace land_legal_titling_expense=0 if land_purchase_dt<2022 | land_purchase_dt==.
				 
				//NOTE: for the purpose of days calculation, we assume dry/wet season covers roughly 6 months, 
				//for the purpose of sharecropping, we assume the payment covers 1 year
				
				//renting
					//here we standardize rental payments to annual levels depending primarily on edge cases as outlined below
					gen days_sum2 = .
					replace days_sum2 = 365 if rent_period == 1
					replace days_sum2 = 365/2 if inlist(rent_period,2,3,4)
					
					//NOTE: the "other, specify" text for the rent period (s11b1q21_os) is no longer in the public GHS-Panel release,
					//so a rent with an "other" period cannot be annualized and enters at its stated value
					
					//method for annualizing rental expenses based on the implied rental period
					gen year_converter = .
					replace year_converter = days_sum2/365
					//annualizing
					replace land_rent = land_rent/year_converter if !missing(year_converter)
				
				//payment in kind and sharecropping
					//payment in kind
					gen days_sum3 = .
					replace days_sum3 = 365 if PIKE_period == 1
					replace days_sum3 = 365/2 if inlist(PIKE_period,2,3,4)
					replace year_converter = .
					replace year_converter = days_sum3/365
					//annualizing
					replace payment_in_kind_eqivalent_rent = payment_in_kind_eqivalent_rent/year_converter if !missing(year_converter)
					
					//share cropping
					gen days_sum4 = .
					replace days_sum4 = 365 if share_crop_value_in_kind_expense != . & share_crop_value_in_kind_expense != 0
					replace year_converter = .
					replace year_converter = days_sum4/365
					//annualizing
					replace share_crop_value_in_kind_expense = share_crop_value_in_kind_expense/year_converter if !missing(year_converter)
					
				//pulling data together for one variable of expenditures on land
					egen days = rowmax(days_*)
					egen land_rent_total = rowtotal(land_rent payment_in_kind_eqivalent_rent share_crop_value_in_kind_expense)
					egen land_purchase_titling = rowtotal(land_legal_titling_expense land_purchase_cost)
					
					//winsorizing consistent with many other variabels in the analysis
					winsor2 land_rent_total land_purchase_titling, replace cut(0 99)
					
					//summing by household
					collapse (sum) land_rent_total land_purchase_titling (max) days, by(hhid)
					
					//total land expenditures variable including titling fees
					gen land_total_exp = land_rent_total + land_purchase_titling 
					
					gen wave=5
					drop if days==. & land_total_exp!=0 //dropping people with alternative payment schedules that cannot be accurately classified under a given day schedule
					drop days
				
				//saving
				tempfile land_w5
				save `land_w5'
						
	//Wave 4
	//Post Planting
		//agricultural survey
			//land expensitures
				use "${root}/Source Data/Nigeria GHS Wave 4/Raw DTA files/sect11b1_plantingw4.dta", clear
				keep hhid plotid s11b1q3 s11b1q5 s11b1q8a s11b1q13 s11b1q13a s11b1q14 s11b1q14a  s11b1q14b1 // s11b1q23_os Other category for PIKE doesn't seems to be in data set resulting in 2 observations dropped
				drop if s11b1q14a==5
				rename (s11b1q3 s11b1q5 s11b1q8a s11b1q13 s11b1q13a s11b1q14 s11b1q14a  s11b1q14b1) /// 
					(land_purchase_dt land_purchase_cost land_legal_titling_expense land_rent rent_period payment_in_kind_eqivalent_rent PIKE_period share_crop_value_in_kind_expense)
				
				//dating land purchase
				replace land_purchase_dt = . if land_purchase_dt==9999 //IDK reponse
				//land purchses and titling expenses are treated as annual expenses if the purchases occured year >=2017
				replace land_purchase_cost=0 if land_purchase_dt<2017 | land_purchase_dt==.
				replace land_legal_titling_expense=0 if land_purchase_dt<2017| land_purchase_dt==.
				 
				//NOTE: for the purpose of days calculation, we assume dry/wet season covers roughly 6 months, 
				//for the purpose of sharecropping, we assume the payment covers 1 year
				
				//renting
					//here we standardize rental payments to annual levels depending primarily on edge cases as outlined below
					gen days_sum2 = .
					replace days_sum2 = 365 if rent_period == 1
					replace days_sum2 = 365/2 if inlist(rent_period,2,3,4)
					
					//NOTE: the "other, specify" text for the rent period (s11b1q13a_os) is no longer in the public GHS-Panel release,
					//so a rent with an "other" period cannot be annualized and enters at its stated value
					
					//method for annualizing rental expenses based on the implied rental period
					gen year_converter = .
					replace year_converter = days_sum2/365
					//annualizing
					replace land_rent = land_rent/year_converter if !missing(year_converter)
				
				//payment in kind and sharecropping
					//payment in kind
					gen days_sum3 = .
					replace days_sum3 = 365 if PIKE_period == 1
					replace days_sum3 = 365/2 if inlist(PIKE_period,2,3,4)
					replace year_converter = .
					replace year_converter = days_sum3/365
					//annualizing
					replace payment_in_kind_eqivalent_rent = payment_in_kind_eqivalent_rent/year_converter if !missing(year_converter)
					
					//share cropping
					gen days_sum4 = .
					replace days_sum4 = 365 if share_crop_value_in_kind_expense != . & share_crop_value_in_kind_expense != 0
					replace year_converter = .
					replace year_converter = days_sum4/365
					//annualizing
					replace share_crop_value_in_kind_expense = share_crop_value_in_kind_expense/year_converter if !missing(year_converter)
					
				//pulling data together for one variable of expenditures on land
					egen days = rowmax(days_*)
					egen land_rent_total = rowtotal(land_rent payment_in_kind_eqivalent_rent share_crop_value_in_kind_expense)
					egen land_purchase_titling = rowtotal(land_legal_titling_expense land_purchase_cost)
					
					//summing by household
					collapse (sum) land_rent_total land_purchase_titling (max) days, by(hhid)
					
					//winsorizing consistent with many other variabels in the analysis
					winsor2 land_rent_total land_purchase_titling, replace cut(0 99)
					
					//total land expenditures variable including titling fees
					gen land_total_exp = land_rent_total + land_purchase_titling 
					
					gen wave=4
					
					drop if days==. & land_total_exp!=0 //dropping people with alternative payment schedules that cannot be accurately classified under a given day schedule
					drop days
				
	//appending wave 5 data
	append using `land_w5'
	
	//saving
	save "${root}/Stata Code/Stata Data Landing/land_expenditure_data.dta", replace
