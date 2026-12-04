-- Databricks notebook source
-- DBTITLE 1,HQLA Levels

--
-- Matching rules (apply them in the join, see the template at the bottom):
--   Exact  : the whole description equals the key
--   Prefix : the description starts with the key
--   Exact beats Prefix. Among Prefix matches the longest key wins.
--   Keys are compared after UPPER, TRIM and collapsing repeated spaces (match_key).
--
-- Run as is to get the mapping table, or wrap it in
CREATE OR REPLACE VIEW finance.REFERENCE.hqla_level_map AS 
SELECT
  description,
  match_type,
  gl_group,
  security_name,
  security_name2,
  hqla_level,
  regexp_replace(upper(trim(description)), ' +', ' ')  AS match_key,
  CASE match_type WHEN 'Exact' THEN 0 ELSE 1 END       AS match_rank,
  length(trim(description))                            AS match_len
FROM VALUES
  ('FN AN1371', 'Exact', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('CALEDONIA GENERA', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('CAROLINA FINANCIAL CAP TR', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('COLONY BANKCORP INC', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('FIRST COMMERCIAL BANCSHARES INC', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('SABINE BANCSHARES, INC.', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('SOUTHERN STATES BANCSHR', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('SOUTHSTATE CORP', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('SUNTRUST CAPITAL I', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('TOWNEBANK/PORTSMOUTH VA', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('TRUSTMARK PREFERRED CAP TR I', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('UNITED STATUTORY TRUST V', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('USB CAPITAL IX', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('WELLS FARGO & COMPANY', 'Exact', 'Corporate Bonds', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('FN BM5483', 'Exact', 'FN/FH MBS', 'FN/FH Mtge Secs', 'FNMA/FHLMC MBS', 'Level 2A'),
  ('FN BM8010', 'Exact', 'FN/FH MBS', 'FN/FH Mtge Secs', 'FNMA/FHLMC MBS', 'Level 2A'),
  ('FN BM8048', 'Exact', 'FN/FH MBS', 'FN/FH Mtge Secs', 'FNMA/FHLMC MBS', 'Level 2A'),
  ('ABILENE TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ALDINE TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ALEDO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ALLEN TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ALVARADO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ALVIN TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('AMARILLO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ANGLETON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ANNE ARUNDEL CNTY MD', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ARGYLE TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ARLINGTON TX HGR EDU FIN CORP', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ARLINGTON TX HGR EDU FIN CORPE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ARLINGTON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ATLANTA GA URBAN RSDL FIN AUTH', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('AUGUSTA GA HSG AUTH MF TAX-EXE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('AUSTIN TX WTR & WSTWTR SYS REV', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BAINBRIDGE GA COMB UTILITY REV', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BARBERS HILL TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BEAUFORT SC HSG AUTH MF HSG RE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BIG SPRING TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BIRDVILLE TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BOULDER VLY CO SCH DIST #RE-2', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BRAZORIA CNTY TX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BRIDGE CITY TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('BURTON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CALALLEN TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CEDAR HILL TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CELINA TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CHARLOTTE NC WTR & SWR SYS REV', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CLARKSVILLE TN WTR SWR & GAS R', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CLEVELAND TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CLIFTON TX HGR EDU FIN CORP ED', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CMNTY TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('COLLIER CNTY FL WTR-SWR DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('COLUMBIA SC HSG AUTH MF TAX EX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('COMAL TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CONROE TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CORPUS CHRISTI TX INDEP SCH DI', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CRANDALL TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('CYPRESS-FAIRBANKS TX INDEP SCH', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('DALLAS TX AREA RAPID TRANSIT S', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('DENTON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('DIST OF COLUMBIA HSG FIN AGY M', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('DONNA TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('DUBLIN OH CITY SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('EAGLE MOUNTAIN & SAGINAW TX IN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('EL PASO TX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('EL PASO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('EL PASO TX WTR & SWR REVENUE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FLORIDA ST BRD OF EDU PUBLIC E', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FORNEY TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FORT BEND TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FRANKLIN CNTY TN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FRANKLIN TN SPL SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FRIENDSWOOD TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FRISCO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FULTON CNTY GA WTR & SWR REVEN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('GALENA PARK TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('GALLATIN TN HLTH EDUCTNL & HSG', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('GALVESTON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('GEORGIA ST HSG & FIN AUTH REVE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('GEORGIA ST ROAD & TOLLWAY AUTH', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('GONZALES TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('GOOSE CREEK TX CONSOL INDEP SC', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('GREENSBORO NC ENTERPRISE SYS R', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HAMSHIRE-FANNETT TX INDEP SCHD', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HARRIS CNTY TX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HARRIS CNTY TX FLOOD CONTROL D', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HAYS TX CONSOL INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HIDALGO CNTY TX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HIGH POINT NC COMB ENTERPRISES', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HOLLYWOOD FL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HOUSTON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HOUSTON TX UTILITY SYS REVENUE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('HURST-EULESS-BEDFORD TX INDEP', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('IDAHO ST HSG & FIN ASSN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('IDAHO ST HSG & FIN ASSN SF MTG', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('INLIVIAN NC MF TAX EXEMPT MTGE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('JUDSON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('KATY TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('KELLER TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('KLEIN TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('KRUM TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('LAKE CNTY IL WARREN TWP HIGH S', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('LAKE TRAVIS TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('LAREDO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('LEANDER TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('LIBERTY HILL TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('LONE STAR TX CLG SYS', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('LUBBOCK COOPER TX INDEP SCH DI', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('LUBBOCK TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MALAKOFF TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MANOR TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MANSFIELD TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MARION TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MASSACHUSETTS ST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MELISSA TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MELISSA TX ISD', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MEMPHIS TN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MESQUITE TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MET GOVT NASHVILLE & DAVIDSON', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MET GOVT NASHVILLE & DAVIDSONC', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MIAMI BEACH FL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MIAMI-DADE CNTY FL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MIAMI-DADE CNTY FL TRANSIT SAL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MIAMI-DADE CNTY FL WTR & SWR R', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MINNESOTA ST HSG FIN AGY HOMEO', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MISSOURI ST HSG DEV COMMISSION', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MOUNT PLEASANT SC WTR & SWR RE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('MTEMS 2021-31 FN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NEEDVILLE TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NEW BRAUNFELS TX INDEP SCH DIS', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NEW CANEY TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NEW CANEY TX MUNI UTILITY DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NEW DEAL TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NEW YORK CITY NY TRANSITIONAL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NOLENSVILLE-CLG GROVE TN UTILI', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NORMANGEE TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NORTH CAROLINA ST CAPITAL FACS', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NORTH CAROLINA ST HSG FIN AGY', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NORTH CAROLINA ST MED CARE COM', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NORTH CAROLINA ST TURNPIKE AUT', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NORTH DAKOTA ST HSG FIN AGY', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('NORTHWEST TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('OHIO ST WTR DEV AUTH WTR POLL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('OKLAHOMA ST WTR RES BRD ST LOA', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('OMAHA NE PUBLIC PWR DIST ELEC', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PALACIOS TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PASADENA TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PASCO CNTY FL WTR & SWR REVENU', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PFLUGERVILLE TX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PILOT POINT TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PLEASANT GROVE TX INDEP SCH DI', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PLEASANT VIEW TN UTL DT CHEATH', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('POMPANO BEACH FL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PORT ARTHUR TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PORT FREEPORT TX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PORT HOUSTON TX AUTH', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PORT OF PORT ARTHUR TX NAV DIS', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PRINCETON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('PROSPER TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('RICHARDSON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('RIO GRANDE CITY TX CONSOL INDE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ROCKWALL TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('ROYSE CITY TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SAINT CHARLES CNTY MO PUBLIC W', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SALADO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SAN ANTONIO TX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SAN ANTONIO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SAN ANTONIO TX WTR REVENUE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SANTA CLARA CNTY CA', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SARASOTA CNTY FL UTILITY SYS R', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SEATTLE WA MUNI LIGHT & PWR RE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SHELDON TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SOCORRO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SOUTH CAROLINA ST HSG FIN & DE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SOUTH CAROLINA ST HSG FIN & DEV ATUH MTGE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SOUTH CAROLINA ST HSG FIN & DEV AUTH MF', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('SPARTANBURG SC HSG AUTH MF TAX', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('TENNESSEE HSG DEV AGY RSDL FIN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('TENNESSEE ST SCH BOND AUTH', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('TEXAS ST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('TEXAS ST DEPT OF HSG & CMNTY A', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('TEXAS ST WTR DEV BRD', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('TOLEDO OH WTRWKS REVENUE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('TOMBALL TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('TRIBOROUGH NY BRIDGE & TUNNEL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('UNION CNTY NC', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('UNITED TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('UNIV OF NORTH CAROLINA NC AT C', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('UNIV OF NORTH CAROLINA NC HOSP', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('UNIV OF SOUTH CAROLINA SC HGRE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('UNIV OF TEXAS TX UNIV REVENUES', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('UNIV OF VIRGINIA VA UNIV REVEN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('UTAH ST HSG CORP', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('VIDOR TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('VIRGINIA HSG DEV AUTH', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('VIRGINIA ST CLG BLDG AUTH EDUC', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('VIRGINIA ST CMWLTH TRANSPRTN B', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('VIRGINIA ST HSG DEV AUTH CMWLT', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WALLER TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WESLACO TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WEST PALM BEACH FL', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WEST TRAVIS CNTY TX PUBLIC UTI', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WEST VIEW PA WTR AUTH WTR REVE', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WILSON CNTY TN', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WIMBERLEY TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WINSTON-SALEM NC WTR & SWR SYS', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WSTRN CAROLINA NC UNIV', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('WYLIE TX INDEP SCH DIST TAYLOR', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('YAMHILL CNTY OR SCH DIST #29J', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('YORK CNTY SC SCH DIST #4 FORT', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('YSLETA TX INDEP SCH DIST', 'Exact', 'Muni', 'Municipals', 'Municipal Bonds', 'Level 2B'),
  ('FHMS', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FN A 20', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FN BL', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FN BM', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FN BS', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FN BZ', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FNA', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FR WD', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FR WN', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('FR WR', 'Prefix', 'A-CMBS PT', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('GNR 2015-67', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2016-177', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2016-98', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2017-1', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2017-23', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2017-29', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2017-53', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2020-110', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2020-3', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2021-80', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2024-70', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2024-74', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2024-87', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2024-93', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('GNR 2024-98', 'Prefix', 'A-CMBS PT', 'GNMA Mtge Secs', 'GNMA CMBS', 'Level 1'),
  ('FHR', 'Prefix', 'A-CMO', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMOs', 'Level 2A'),
  ('FHS', 'Prefix', 'A-CMO', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMOs', 'Level 2A'),
  ('FNR', 'Prefix', 'A-CMO', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMOs', 'Level 2A'),
  ('GNR', 'Prefix', 'A-CMO', 'GNMA Mtge Secs', 'GNMA CMOs', 'Level 1'),
  ('FAMCA', 'Prefix', 'Agency Notes/Bonds - FR', 'Agencies', 'Agency Debenture', 'Level 2A'),
  ('FFCB', 'Prefix', 'Agency Notes/Bonds - FR', 'Agencies', 'Agency Debenture', 'Level 2A'),
  ('FHLB', 'Prefix', 'Agency Notes/Bonds - FR', 'Agencies', 'Agency Debenture', 'Level 2A'),
  ('FHLMC', 'Prefix', 'Agency Notes/Bonds - FR', 'Agencies', 'Agency Debenture', 'Level 2A'),
  ('FNMA', 'Prefix', 'Agency Notes/Bonds - FR', 'Agencies', 'Agency Debenture', 'Level 2A'),
  ('AMSR', 'Prefix', 'Asset-Backed Securities - FR', 'Asset-Backed Securities', 'Asset-Backed Securities', 'Non-HQLA'),
  ('FKH', 'Prefix', 'Asset-Backed Securities - FR', 'Asset-Backed Securities', 'Asset-Backed Securities', 'Non-HQLA'),
  ('HPA', 'Prefix', 'Asset-Backed Securities - FR', 'Asset-Backed Securities', 'Asset-Backed Securities', 'Non-HQLA'),
  ('MTEMS', 'Prefix', 'Asset-Backed Securities - FR', 'Asset-Backed Securities', 'Asset-Backed Securities', 'Non-HQLA'),
  ('NRMLT', 'Prefix', 'Asset-Backed Securities - FR', 'Asset-Backed Securities', 'Asset-Backed Securities', 'Non-HQLA'),
  ('PROG', 'Prefix', 'Asset-Backed Securities - FR', 'Asset-Backed Securities', 'Asset-Backed Securities', 'Non-HQLA'),
  ('FRESB', 'Prefix', 'CMBS - CMO', 'FN/FH Mtge Secs', 'FNMA/FHLMC CMBS', 'Level 2A'),
  ('CBAN', 'Prefix', 'Corporate Bonds - Fixed Rate', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('FCBSMS', 'Prefix', 'Corporate Bonds - Fixed Rate', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('NEWCAL', 'Prefix', 'Corporate Bonds - Fixed Rate', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('SABBAN', 'Prefix', 'Corporate Bonds - Fixed Rate', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('SSB', 'Prefix', 'Corporate Bonds - Fixed Rate', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('SSBK', 'Prefix', 'Corporate Bonds - Fixed Rate', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('WFC Float', 'Prefix', 'Corporate Bonds - Var Rate', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('FG', 'Prefix', 'FN/FH MBS', 'FN/FH Mtge Secs', 'FNMA/FHLMC MBS', 'Level 2A'),
  ('FH', 'Prefix', 'FN/FH MBS', 'FN/FH Mtge Secs', 'FNMA/FHLMC MBS', 'Level 2A'),
  ('FN', 'Prefix', 'FN/FH MBS', 'FN/FH Mtge Secs', 'FNMA/FHLMC MBS', 'Level 2A'),
  ('FR', 'Prefix', 'FN/FH MBS', 'FN/FH Mtge Secs', 'FNMA/FHLMC MBS', 'Level 2A'),
  ('G2', 'Prefix', 'GNMA MBS', 'GNMA Mtge Secs', 'GNMA MBS', 'Level 1'),
  ('CARO Float', 'Prefix', 'Preferred Securities - VR', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('USB Float PERP', 'Prefix', 'Preferred Securities - VR', 'Corporate Bonds', 'IG Corporate Debt', 'Non-HQLA'),
  ('SBAP', 'Prefix', 'SBA Loan Pools - Fixed Rate', 'Asset-Backed Securities', 'Asset-Backed Securities', 'Non-HQLA'),
  ('SBIC', 'Prefix', 'SBA Loan Pools - Fixed Rate', 'Asset-Backed Securities', 'Asset-Backed Securities', 'Non-HQLA'),
  ('B', 'Prefix', 'UST-Debt', 'Treasuries', 'US Treasuries', 'Level 1'),
  ('T', 'Prefix', 'UST-Debt', 'Treasuries', 'US Treasuries', 'Level 1')
  AS t(description, match_type, gl_group, security_name, security_name2, hqla_level)

-- ---------------------------------------------------------------------------
-- Join template (replace the angle-bracket names, then put the query above in
-- a CTE called hqla_map, or use the view)
--
-- SELECT
--   s.*,
--   COALESCE(m.hqla_level, 'UNMAPPED') AS hqla_level,
--   m.gl_group, m.security_name, m.security_name2, m.match_type
-- FROM <securities_table> s
-- LEFT JOIN hqla_map m
--   ON (m.match_type = 'Exact'
--       AND regexp_replace(upper(trim(s.<security_description>)), ' +', ' ') = m.match_key)
--   OR (m.match_type = 'Prefix'
--       AND startswith(regexp_replace(upper(trim(s.<security_description>)), ' +', ' '), m.match_key))
-- QUALIFY row_number() OVER (
--           PARTITION BY s.<unique_row_key>
--           ORDER BY m.match_rank, m.match_len DESC) = 1
--
-- Check for gaps after you run it:
--   SELECT <security_description>, SUM(<market_value>) FROM (...) WHERE hqla_level = 'UNMAPPED' GROUP BY ALL

-- COMMAND ----------

-- DBTITLE 1,Pledge Codes

--
-- pledged_inst is your code exactly as it appears in the file.
-- pledge_group is an added column (PSE or Non-PSE) that Outflow - Secured needs.
-- It is my assumption: the state codes and MCA are PSE, everything else is Non-PSE.
-- Change the IN list if you group them differently.
--
-- Match on the whole description (Exact only), after UPPER, TRIM and collapsing repeated spaces.
--
-- Run as is to get the mapping table, or wrap it in
CREATE OR REPLACE VIEW finance.reference.pledge_code_map AS 

SELECT
  description,
  pledged_inst,
  CASE
    WHEN pledged_inst IS NULL THEN NULL
    WHEN pledged_inst IN ('SC','GA','NC','FL','AL','TN','VA','KY','MD','DC','MCA') THEN 'PSE'
    ELSE 'Non-PSE'
  END                                                  AS pledge_group,
  regexp_replace(upper(trim(description)), ' +', ' ')  AS match_key
FROM VALUES
  ('CORDOVA HOUSING AUTHORITY', 'AL'),
  ('HOUSING AUTHORITY WALKER COUNTY AL', 'AL'),
  ('SOLID WASTE  DISPOSAL AUTHORITY - HUNTSVILLE AL', 'AL'),
  ('STATE TREASURER OF ALABAMA', 'AL'),
  ('Bankruptcy Trustee', 'Bankruptcy'),
  ('US TRUSTEE EASTERN DISTRICT NY', 'Bankruptcy'),
  ('US TRUSTEE R-10 INDIANAPOLIS', 'Bankruptcy'),
  ('US TRUSTEE R-21 ATLANTA', 'Bankruptcy'),
  ('US TRUSTEE R-21 MIAMI', 'Bankruptcy'),
  ('US TRUSTEE R-21 TALLAHASSEE', 'Bankruptcy'),
  ('US TRUSTEE R-21 TAMPA', 'Bankruptcy'),
  ('US TRUSTEE R-6 DALLAS', 'Bankruptcy'),
  ('US TRUSTEE R-9 DETROIT', 'Bankruptcy'),
  ('Collateral Swap', 'Collateral Swap'),
  ('FIRST COMMERCIAL BANK BIRMINGHAM CORP TRUST', 'CorpTrust'),
  ('METROPOLITAN WASHINGTON AIRPORTS AUTHORITY', 'DC'),
  ('FEDERAL HOME LOAN BANK - ATL - ADVANCES', 'FHLB - ATL ADV'),
  ('FEDERAL HOME LOAN BANK - LOC', 'FHLBLOC'),
  ('FLORIDA DEPARTMENT OF FINANCIAL SERVICES', 'FL'),
  ('HOUSING AUTHORITY CRESTVIEW FL', 'FL'),
  ('HOUSING AUTHORITY FORT WALTON BEACH FL', 'FL'),
  ('STATE TREASURER OF FLORIDA', 'FL'),
  ('CITY OF LAGRANGE GA HOUSING AUTHORITY', 'GA'),
  ('GEORGIA HAP ADMINISTRATION AKA NATIONAL HSG COMPLIANCE', 'GA'),
  ('GEORGIA SECURED DEPOSIT PROGRAM', 'GA'),
  ('HOUSING AUTHORITY ALBANY GA', 'GA'),
  ('HOUSING AUTHORITY OF BOWDON GEORGIA', 'GA'),
  ('HOUSING AUTHORITY OF BREMEN GA', 'GA'),
  ('HOUSING AUTHORITY OF CITY OF FORT VALLEY', 'GA'),
  ('HOUSING AUTHORITY OF COLUMBUS GA', 'GA'),
  ('HOUSING AUTHORITY OF MACON-BIBB COUNTY', 'GA'),
  ('METTER HOUSING AUTHORITY', 'GA'),
  ('NORTHWEST GA HOUSING AUTHORITY', 'GA'),
  ('STATE OF GEORGIA', 'GA'),
  ('UNIVERSITY OF KENTUCKY', 'KY'),
  ('SOUTH CAROLINA STATE PORTS AUTHORITY - MCA', 'MCA'),
  ('THE HOUSING COMM OF ANNE ARUNDEL COUNT', 'MD'),
  ('ASHEBORO HOUSING AUTHORITY', 'NC'),
  ('BURLINGTON HOUSING AUTHORITY', 'NC'),
  ('CITY OF ALBEMARLE', 'NC'),
  ('NORTH CAROLINA STATE TREASURER', 'NC'),
  ('THOMASVILLE HOUSING AUTHORITY', 'NC'),
  ('ADVANCED TECHNOLOGY INTERNATIONAL', 'ATI'),
  ('OPIOIDS SETTLEMENT FUND QSF DISTRIBUTION', 'ATI'),
  ('Quasi Governmental-Non public fund', 'ATI'),
  ('THE COTTON BOARD', 'ATI'),
  ('Customer Repurchase Sweeps', 'Repo'),
  ('REPURCHASE AGREEMENT', 'Repo'),
  ('SYNOVUS REPOS', 'Repo'),
  ('CHARLESTON COUNTY SCHOOL DISTRICT', 'SC'),
  ('CHARLESTON CTY SC HUMAN SVS DBA PALMETO COMM ACTION', 'SC'),
  ('CITY OF BISHOPVILLE SC', 'SC'),
  ('CITY OF LORIS SC', 'SC'),
  ('CITY OF MYRTLE BEACH', 'SC'),
  ('CITY OF NORTH CHARLESTON SC', 'SC'),
  ('CITY OF NORTH MYRTLE BEACH SC', 'SC'),
  ('COLLIER''S INTERNATIONAL FBO CITY OF COLLEGE PARK SC', 'SC'),
  ('FLORENCE COUNTY SC TREASURER', 'SC'),
  ('HORRY COUNTY SC TREASURER', 'SC'),
  ('KERSHAW HEALTH DBA THE HEALTH SERVICES DISTRICT OF KERSHAW CO', 'SC'),
  ('LEE COUNTY SC DSN BOARD', 'SC'),
  ('MIDLANDS TECHNICAL COLLEGE', 'SC'),
  ('REIDVILLE AREA FIRE DISTRICT', 'SC'),
  ('RICHLAND COUNTY SC CLERK OF COURT', 'SC'),
  ('RICHLAND COUNTY SC TREASURER', 'SC'),
  ('SANTEE COOPER AUTHORITY', 'SC'),
  ('SANTEE-LYNCHES REGIONAL COUNCIL OF GOVERNMENTS', 'SC'),
  ('SOUTH CAROLINA STATE TREASURER - DEDICATED', 'SC'),
  ('SPARTANBURG COUNTY SC PUBLIC LIBRARIES', 'SC'),
  ('SPARTANBURG COUNTY SC TREASURER', 'SC'),
  ('STATE TREASURER OF SOUTH CAROLINA - POOL', 'SC'),
  ('TOWN OF AWENDAW SOUTH CAROLINA', 'SC'),
  ('Town of McClellanville', 'SC'),
  ('WILLIAMSBURG COUNTY DISABILITIES & SPECIAL NEEDS BOARD', 'SC'),
  ('WELLS FARGO CME - MARGIN', 'Swap Margin'),
  ('STATE OF TENNESSEE', 'TN'),
  ('TENNESSEE STATE COLLATERAL POOL', 'TN'),
  ('PNB TRUST DEPT', 'PNB Trust'),
  ('SYNOVUS TRUST COMPANY, N.A.', 'STC'),
  ('VA TREASURY BOARD', 'VA'),
  ('Wells Fargo FCM', NULL)
  AS t(description, pledged_inst)

-- ---------------------------------------------------------------------------
-- Join template (replace the angle-bracket names)
--
-- SELECT
--   d.*,
--   COALESCE(p.pledged_inst, 'UNMAPPED') AS pledged_inst,
--   p.pledge_group
-- FROM <deposit_or_pledge_table> d
-- LEFT JOIN pledge_code_map p
--   ON regexp_replace(upper(trim(d.<pledgee_description>)), ' +', ' ') = p.match_key
--
-- Check for gaps after you run it:
--   SELECT <pledgee_description>, SUM(<balance>) FROM (...) WHERE pledged_inst = 'UNMAPPED' GROUP BY ALL

-- COMMAND ----------

CREATE OR REPLACE TEMP VIEW security_level_map AS
SELECT 'Level 2A' level, 'FG' securitydesc_prefix UNION ALL
SELECT 'Level 2A', 'FH' UNION ALL
SELECT 'Level 2A', 'FHLMC' UNION ALL
SELECT 'Level 2A', 'FHMS' UNION ALL
SELECT 'Level 2A', 'FHR' UNION ALL
SELECT 'Level 2A', 'FHS' UNION ALL
SELECT 'Level 2A', 'FR' UNION ALL
SELECT 'Level 2A', 'FRESB' UNION ALL
SELECT 'Level 2A', 'FN' UNION ALL
SELECT 'Level 2A', 'FNA' UNION ALL
SELECT 'Level 2A', 'FNR' UNION ALL
SELECT 'Level 1', 'G2' UNION ALL
SELECT 'Level 1', 'GN' UNION ALL
SELECT 'Level 1', 'GNR' UNION ALL
SELECT 'No Level', 'BDVC' UNION ALL
SELECT 'No Level', 'WFC' UNION ALL
SELECT 'Level 2A', 'FFCB' UNION ALL
SELECT 'Level 2A', 'FHLB' UNION ALL
SELECT 'Level 1', 'T' UNION ALL
SELECT 'Level 2A', 'SBIC' UNION ALL
SELECT 'No Level', 'JPSF' UNION ALL
SELECT 'Level 1', 'HUD';


SELECT * FROM silver_dev.tpg_reports.cusip_description

-- COMMAND ----------


SELECT as_of_date, sum(PledgedMarketValue) FROM silver_dev.tpg_reports.pg91_pledges_to_pledgee_portfolio_consolidate GROUP BY as_of_date


--Pledged $1B to FHLB ... so they are not real pledged. 
--Must be the last day of the month

-- COMMAND ----------

WITH params AS (SELECT DATE'2026-10-31' AS report_date),		
pg91_book AS (		
  SELECT trim(Cusip) AS Cusip, As_Of_Date, CustomerAccount, PledgeName,		
         SUM(PledgedBookValue) AS PledgedBookValue		
  FROM silver_dev.tpg_reports.pg91_pledges_to_pledgee_portfolio_consolidate		
  GROUP BY 1,2,3,4		
),		
unpledged AS (SELECT    u.as_of_date             		
AS AsOfDate,		
    trim(u.Cusip)            AS Cusip,		
    u.SecurityDesc           AS CusipDescription,		
    u.CustomerName           AS CustomerAccount,		
    pr.CustomerAccountNumber AS Portfolio,		
    'Unpledged'              AS PledgeStatus,		
    ''                       AS PledgedToInstitution,		
    u.SafeKeepingLocation    AS SafekeepingLocation,		
    u.StatedMaturityDate     AS MaturityDate,		
    u.CpnRate                AS CouponRate,		
    u.UnpledgedAmount        AS OriginalPar,		
    u.UnpledgedParValue      AS ParValue,		
    u.UnpledgedBookValue     AS BookValue,		
    u.UnpledgedMarketValue   AS FairValue,		
    CAST(0 AS DECIMAL(24,2))                        AS PledgedMarketValue,		
    CAST(COALESCE(u.UnpledgedMarketValue, 0) AS DECIMAL(24,2)) AS UnpledgedMarketValue		
  FROM silver_dev.tpg_reports.pg92_unpledged_securities u		
  JOIN params p ON u.as_of_date = p.report_date		
  JOIN silver_dev.tpg_reports.position_report pr		
    ON u.TransNo = pr.PositionID AND u.as_of_date = pr.AsOfDate		
  WHERE u.HoldingCompName = 'PINNACLE FINANCIAL PARTNERS INC'),		
pledged AS (SELECT g.AsOfDate, trim(g.Cusip) AS Cusip,		
    g.CusipDescription,		
    g.CustomerAccount,		
    g.CustomerAccount          AS Portfolio,		
    'Pledged'                  AS PledgeStatus,		
    g.PledgedToInstitutionName AS PledgedToInstitution,		
    g.SafekeepingLocationName  AS SafekeepingLocation,		
    g.MaturityDate,		
    g.CouponRate,		
    g.PledgedOriginalPar       AS OriginalPar,		
    g.PledgeParValue           AS ParValue,		
    b.PledgedBookValue         AS BookValue,		
    g.PledgeFairValue          AS FairValue,		
    CAST(COALESCE(g.PledgeFairValue, 0) AS DECIMAL(24,2)) AS PledgedMarketValue,		
    CAST(0 AS DECIMAL(24,2))                        AS UnpledgedMarketValue		
  FROM silver_dev.tpg_reports.pledgee g		
  JOIN params p ON g.AsOfDate = p.report_date		
  JOIN pg91_book b		
    ON trim(g.Cusip) = b.Cusip		
    AND g.AsOfDate = b.As_Of_Date		
    AND g.CustomerAccount = b.CustomerAccount		
    AND g.PledgedToInstitutionName = b.PledgeName)		
SELECT * FROM pledged		
UNION ALL		
SELECT * FROM unpledged		
ORDER BY Cusip, PledgeStatus, PledgedToInstitution		


-- COMMAND ----------

---%sql
WITH snv_unpledged AS (
  SELECT
    as_of_date,
    HoldingCompName,
    substring_index(SecurityDesc, ' ', 1) as securitydesc_prefix,
    SUM(unpledgedmarketvalue),
    SUM(unpledgedmarketvalue)
  FROM
    silver_dev.tpg_reports.pg92_unpledged_securities
  WHERE
    as_of_date = '2026-09-30'
    AND HoldingCompName <> 'PINB SNV TAX'
    GROUP BY ALL
)

SELECT snv.*,
  sm.level
FROM
  snv_unpledged snv
  LEFT JOIN security_level_map sm
  ON snv.securitydesc_prefix = sm.securitydesc_prefix

-- COMMAND ----------

WITH line_def AS (
  SELECT * FROM VALUES
    -- line_number, line_name, schedule_ref, parent_line_number, parent_line_name, section_number, section_name
    ('1.1.1',   'Stable Retail - Insured',                          '32.a.1',            '1.1',   'Stable Retail (Total)',                         '1', 'Retail Deposits'),
    ('1.1.2',   'Stable Retail - Insured, Time <=30d',              '32.a.1.LT30',       '1.1',   'Stable Retail (Total)',                         '1', 'Retail Deposits'),
    ('1.2.1',   'Other Retail - Uninsured',                         '32.a.2',            '1.2',   'Other Retail (Total)',                          '1', 'Retail Deposits'),
    ('1.2.2',   'Other Retail - Uninsured, Time <=30d',             '32.a.2.LT30',       '1.2',   'Other Retail (Total)',                          '1', 'Retail Deposits'),
    ('2.1.1',   'Consumer ICS - Insured',                           '32.g.5',            '2.1',   'Brokered / Reciprocal / Sweeps (32.g.1-3,5,7)', '2', 'Brokered, Reciprocal and Sweeps'),
    ('2.1.2',   'CDARS mature <=30 days - Insured',                 '32.g.5.LT30',       '2.1',   'Brokered / Reciprocal / Sweeps (32.g.1-3,5,7)', '2', 'Brokered, Reciprocal and Sweeps'),
    ('2.1.3',   'Insured Sweeps',                                   '32.g.7',            '2.1',   'Brokered / Reciprocal / Sweeps (32.g.1-3,5,7)', '2', 'Brokered, Reciprocal and Sweeps'),
    ('2.1.4',   'Brokered CDs mat <=30 days - Insured',             '32.g.1',            '2.1',   'Brokered / Reciprocal / Sweeps (32.g.1-3,5,7)', '2', 'Brokered, Reciprocal and Sweeps'),
    ('2.1.5',   'Brokered CDs mat >30 days - Insured',              '32.g.2',            '2.1',   'Brokered / Reciprocal / Sweeps (32.g.1-3,5,7)', '2', 'Brokered, Reciprocal and Sweeps'),
    ('2.1.6',   'Brokered NMD - Insured',                           '32.g.3',            '2.1',   'Brokered / Reciprocal / Sweeps (32.g.1-3,5,7)', '2', 'Brokered, Reciprocal and Sweeps'),
    ('2.1.7',   'Brokered Term NMD - Insured',                      '32.g.3.Term',       '2.1',   'Brokered / Reciprocal / Sweeps (32.g.1-3,5,7)', '2', 'Brokered, Reciprocal and Sweeps'),
    ('3.1.1',   'Operational Commercial - Insured',                 '32.h.4 - Insured',  '3.1',   'Operational Commercial (32.h.4)',               '3', 'Unsecured Wholesale'),
    ('3.1.2',   'Operational Commercial - Uninsured',               '32.h.4 - Uninsured','3.1',   'Operational Commercial (32.h.4)',               '3', 'Unsecured Wholesale'),
    ('3.2.1',   'Non-Operational Commercial - Insured',             '32.h.1.i',          '3.2',   'Non-Operational Commercial (32.h.1)',           '3', 'Unsecured Wholesale'),
    ('3.2.2',   'Non-Operational Commercial - Uninsured',           '32.h.1.ii.A',       '3.2',   'Non-Operational Commercial (32.h.1)',           '3', 'Unsecured Wholesale'),
    ('3.2.3.1', 'Commercial ICS - Reciprocal Wholesale NMDs',       '32.h.1.ii.B',       '3.2.3', 'Commercial ICS (32.h.1.ii.B)',                  '3', 'Unsecured Wholesale'),
    ('3.2.3.2', 'Commercial ICS - Reciprocal Wholesale TDs LT30',   '32.h.1.ii.B',       '3.2.3', 'Commercial ICS (32.h.1.ii.B)',                  '3', 'Unsecured Wholesale'),
    ('3.2.3.3', 'Commercial ICS - Reciprocal Wholesale TDs 30plus', '32.h.1.ii.B',       '3.2.3', 'Commercial ICS (32.h.1.ii.B)',                  '3', 'Unsecured Wholesale'),
    ('3.2.3.4', 'Commercial ICS - Insured Sweep Wholesale',         '32.h.1.ii.B',       '3.2.3', 'Commercial ICS (32.h.1.ii.B)',                  '3', 'Unsecured Wholesale'),
    ('3.2.3.5', 'Commercial ICS - Uninsured Sweep Wholesale',       '32.h.1.ii.B',       '3.2.3', 'Commercial ICS (32.h.1.ii.B)',                  '3', 'Unsecured Wholesale'),
    ('3.3.1',   'Financial Sector Entity - Non-Operational',        '32.h.5',            '3.3',   'Financial Sector Entity (CONFIRM REF)',         '3', 'Unsecured Wholesale'),
    ('4.1.1',   'Unsecured Portion of Secured Funding - PSE',       '32.h',              '4.1',   'Secured Funding (32.h)',                        '4', 'Secured Funding'),
    ('4.1.2',   'Unsecured Portion of Secured Funding - Non-PSE',   '32.h',              '4.1',   'Secured Funding (32.h)',                        '4', 'Secured Funding')
  AS t(line_number, line_name, schedule_ref, parent_line_number, parent_line_name, section_number, section_name)
),

class_map AS (
  SELECT * FROM VALUES
    -- lcr_class, line_number, entity_type, insurance_status
    ('RetailTraditionalInsuredNMD',           '1.1.1',   'Retail',  'Insured'),
    ('RetailTraditionalInsuredTimeGT30',      '1.1.1',   'Retail',  'Insured'),
    ('RetailTraditionalInsuredTimeLT30',      '1.1.2',   'Retail',  'Insured'),
    ('RetailTraditionalUninsuredNMD',         '1.2.1',   'Retail',  'Uninsured'),
    ('RetailTraditionalUninsuredTimeGT30',    '1.2.1',   'Retail',  'Uninsured'),
    ('RetailTraditionalUninsuredTimeLT30',    '1.2.2',   'Retail',  'Uninsured'),
    ('RetailReciprocalUninsuredNMD',          '1.2.1',   'Retail',  'Uninsured'),
    ('RetailReciprocalUninsuredTimeGT30',     '1.2.1',   'Retail',  'Uninsured'),
    ('RetailReciprocalUninsuredTimeLT30',     '1.2.2',   'Retail',  'Uninsured'),
    ('RetailReciprocalInsuredNMD',            '2.1.1',   'Retail',  'Insured'),
    ('RetailReciprocalInsuredTimeGT30',       '2.1.1',   'Retail',  'Insured'),
    ('RetailReciprocalInsuredTimeLT30',       '2.1.2',   'Retail',  'Insured'),
    ('BrokeredTimeLT30',                      '2.1.4',   'Brokered','Insured'),
    ('BrokeredTimeGT30',                      '2.1.5',   'Brokered','Insured'),
    ('BrokeredNMDLT30',                       '2.1.6',   'Brokered','Insured'),
    ('NFSEOperationalInsured',                '3.1.1',   'NFSE',    'Insured'),
    ('NFSEOperationalUninsured',              '3.1.2',   'NFSE',    'Uninsured'),
    ('FSEOperationalInsured',                 '3.1.1',   'FSE',     'Insured'),
    ('FSEOperationalUninsured',               '3.1.2',   'FSE',     'Uninsured'),
    ('WholesaleTraditionalInsuredNMD',        '3.2.1',   'NFSE',    'Insured'),
    ('WholesaleTraditionalInsuredTimeGT30',   '3.2.1',   'NFSE',    'Insured'),
    ('WholesaleTraditionalInsuredTimeLT30',   '3.2.1',   'NFSE',    'Insured'),
    ('WholesaleTraditionalUninsuredNMD',      '3.2.2',   'NFSE',    'Uninsured'),
    ('WholesaleTraditionalUninsuredTimeGT30', '3.2.2',   'NFSE',    'Uninsured'),
    ('WholesaleTraditionalUninsuredTimeLT30', '3.2.2',   'NFSE',    'Uninsured'),
    ('WholesaleReciprocalInsuredNMD',         '3.2.3.1', 'NFSE',    'Insured'),
    ('WholesaleReciprocalUninsuredNMD',       '3.2.3.1', 'NFSE',    'Uninsured'),
    ('WholesaleReciprocalUninsuredTimeLT30',  '3.2.3.2', 'NFSE',    'Uninsured'),
    ('WholesaleReciprocalUninsuredTimeGT30',  '3.2.3.3', 'NFSE',    'Uninsured'),
    ('FSETraditionalNMD',                     '3.3.1',   'FSE',     'n/a'),
    ('FSETraditionalTimeGT30',                '3.3.1',   'FSE',     'n/a'),
    ('FSETraditionalTimeLT30',                '3.3.1',   'FSE',     'n/a'),
    ('FSEReciprocalNMD',                      '3.3.1',   'FSE',     'n/a'),
    ('FSEReciprocalTimeGT30',                 '3.3.1',   'FSE',     'n/a'),
    ('FSEReciprocalTimeLT30',                 '3.3.1',   'FSE',     'n/a'),
    ('SecuredPSE',                            '4.1.1',   'Secured', 'n/a'),
    ('SecuredNonPSE',                         '4.1.2',   'Secured', 'n/a')
  AS t(lcr_class, line_number, entity_type, insurance_status)
)

SELECT
  reg.asofdate,
  reg.lcr_class,
  ld.section_number,
  ld.section_name,
  ld.parent_line_number,
  ld.parent_line_name,
  ld.line_number,
  ld.line_name,
  ld.schedule_ref,
  cm.entity_type,
  cm.insurance_status,
  reg.gl_bs_acct,
  reg.counterparty_type,
  reg.bdsp_flag,
  SUM(reg.ledger_balance)  AS ledger_balance,
  SUM(reg.op_balance)      AS op_balance,
  SUM(reg.non_op_balance)  AS non_op_balance,
  SUM(reg.ics_reciprocal_balance) AS ics_balance
FROM finance.staging.deposits_reg reg
LEFT JOIN class_map cm
  ON reg.lcr_class = cm.lcr_class
LEFT JOIN line_def ld
  ON cm.line_number = ld.line_number
WHERE reg.eobm_flag = 'Y' 

AND asofdate = '2026-08-31'
GROUP BY ALL
ORDER BY reg.asofdate, ld.line_number

-- COMMAND ----------

-- DBTITLE 1,Deposits!
SELECT
  reg.asofdate,
  reg.legacy_bank,
  reg.lcr_class,
  SUM(reg.ledger_balance) as ledger_balance,
  SUM(reg.op_balance) AS op_balance,
  SUM(reg.non_op_balance) AS non_op_balance,
  SUM(reg.ledger_balance) + COALESCE(SUM(reg.ics_reciprocal_balance), 0) AS ics_balance,
  reg.gl_bs_acct,
  reg.counterparty_type,
  reg.bdsp_flag
FROM
  finance.staging.deposits_reg reg
WHERE
  reg.eobm_flag = 'Y'
  AND asofdate > '2026-01-01'
  AND internal_flag = 'N'
GROUP BY
  ALL

-- COMMAND ----------

SELECT
  reg.asofdate,
  reg.legacy_bank,
  reg.collateral_flag,
  SUM(reg.ledger_balance) as ledger_balance,
  SUM(reg.op_balance) AS op_balance,
  SUM(reg.non_op_balance) AS non_op_balance,
  SUM(reg.ledger_balance) + COALESCE(SUM(reg.ics_reciprocal_balance), 0) AS ics_balance,
  reg.gl_bs_acct,
  reg.counterparty_type,
  reg.bdsp_flag
FROM
  finance.staging.deposits_reg reg
WHERE
  reg.eobm_flag = 'Y'
  AND asofdate > '2026-01-01'
  AND internal_flag = 'N'
GROUP BY
  ALL

-- COMMAND ----------


SELECT * FROM   silver_prod.mart_raw.dep where src_ac_tp_code =  ---- WHERE bdsp_flag = 'Y' --and eomdate = '2026-10-31'

-- COMMAND ----------

CREATE OR REPLACE TEMP VIEW gl_lkup AS
SELECT
  dim_dates.last_business_day_of_month as asofdate,
  regexp_replace(tm1.projects, 'No Project', '') as legacy_bank,
  dim_dates.date as eomdate,
  gl.`Level 4 ID` as level4_id,
  gl.`Level 5 ID` as level5_id,
  gl.`Account Desc` as gl_bs_acct_name,
  gl.`Account ID` as gl_bs_acct,
  SUM(CAST(tm1.vvalue AS DOUBLE)) as gl_balance
--   tm1.Entities as entity,
-- e.entity_desc,
--   e.Parent1,
--   e.LOB_LVL05_node,
--     e.LOB_LVL05_description
-- gl.`Z_Account Attributes.ReconType` as Recon_Type,
-- gl.`Z_Account Attributes.ReconGroup` as Recon_Group
FROM
  silver_prod.p021.tm1_financetrialbalancepbi tm1
    JOIN silver_prod.reference_data.d_gl_account gl
      ON tm1.Accounts = gl.`Account ID`
    JOIN finance.default.dim_dates dim_dates
      ON dim_dates.date = TO_DATE(tm1.prcs_dte, 'yyyyMMdd')
    LEFT JOIN silver_prod.reference_data.d_entity_hierarchy_wide e
      ON e.entity_id = tm1.Entities
WHERE
  Versions = 'ACTUAL'
  AND DataSources = 'TotalCur'
  AND FinanceMeasures = 'EndBal'
  -- Deposits plus Repos (2328128 sits under Level 4 FUNDREP / Level 5 REPUR, not DEPOSITS)
  AND (
    gl.`Level 4 ID` = 'DEPOSITS'
    OR gl.`Level 5 ID` = 'REPUR'
    OR gl.`Level 6 ID` IN ('FUNDSPUR', 'NOTESPAYREG', '2411007', '2410009')
  )
  AND RIGHT(Periods, 3) = 'YTD'
  AND dim_dates.date = '2026-10-31'
  AND dim_dates.date = dim_dates.end_of_month
GROUP BY
  ALL;

SELECT
  *
FROM
  gl_lkup

-- COMMAND ----------



-- COMMAND ----------

--Non - Op balance are only for those in the ODM table, if they do not have one cast it as null.
-- 

-- COMMAND ----------

-- DBTITLE 1,Brokered Deposits
SELECT
  as_of_date,
  level6_id,
  product_type,
  CASE
    WHEN maturity_bucket = '0-30 days' THEN 'LT30'
    ELSE 'GT30'
  END AS MAT_BUCK,
  SUM(current_balance)
FROM
  finance.reporting.wholesalefunding
  GROUP BY ALL

-- COMMAND ----------

create or replace temp view map as
select distinct
  name,
  accountnum,
  TM1Parent
from
  finance.ftp_validation.alm_account_matrix;

SELECT
  STARTDATE,
  ENDDATE,
  map.TM1Parent,
  -- map.name,
  -- L.ACCOUNTNUM,
  SUM(LGapIO),
  SUM(LGapPO),
  sum(LGap)
FROM
  silver_dev.empyrean_cashflow_mart.loans_cashflow l
    LEFT JOIN MAP
      ON MAP.ACCOUNTNUM = l.accountnum
--WHERE
  -- StartDate = '2026-08-01'
group by
  all

-- COMMAND ----------

select * from   silver_dev.empyrean_cashflow_mart.loans_cashflow where SecID = 'LN_1500600471'

-- COMMAND ----------

select * from finance.ftp_validation.emp_ftp_results

-- COMMAND ----------

select * from  finance.reporting.wholesalefunding WHERE deposit_flag = TRUE 


-- COMMAND ----------

WITH snv_unpledged AS (
  SELECT
    as_of_date,
    -- HoldingCompName,
    substring_index(SecurityDesc, ' ', 1) as securitydesc_prefix,
    SUM(unpledgedmarketvalue),
    SUM(unpledgedmarketvalue)
  FROM
    silver_dev.tpg_reports_pnfp.pg92_unpledged_securities
  WHERE
    as_of_date = '2026-08-31'
    GROUP BY ALL
)

SELECT snv.*,
  sm.level
FROM
  snv_unpledged snv
  LEFT JOIN security_level_map sm
  ON snv.securitydesc_prefix = sm.securitydesc_prefix