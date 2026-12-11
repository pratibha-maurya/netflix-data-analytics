# Excel guide: formulas used in `Netflix_Analysis.xlsx` (Hinglish)

## Workbook ka structure
| Sheet | Kya hai |
|---|---|
| README | Project overview + cleaning rules |
| Data_Quality_Report | Raw vs Cleaned checks (live formulas) |
| Analysis | KPIs, trend tables, top 10s + 7 charts |
| Insights | 10 business insights |
| Raw_Data | Original CSV, table `tblRaw` (A:L = show_id … description) |
| Cleaned_Data | Cleaned table `tblNetflix` (8,803 rows, 24 columns) |
| Country_Split | `tblCountry`: show_id + ek country per row |
| Genre_Split | `tblGenre`: show_id + ek genre per row |

## Raw_Data ke column letters (verified)
A show_id · B type · C title · D director · E cast · F country · G date_added · H release_year · I rating · J duration · K listed_in · L description

## Data quality formulas (khud practice kijiye)
| Check | Formula | Raw ka answer |
|---|---|---|
| Total rows | `=COUNTA(Raw_Data!A2:A8808)` | 8807 |
| Blank directors | `=COUNTBLANK(Raw_Data!D2:D8808)` | 2634 |
| Blank country | `=COUNTBLANK(Raw_Data!F2:F8808)` | 831 |
| Movies | `=COUNTIF(Raw_Data!B2:B8808,"Movie")` | 6131 |
| Rating mein "min" | `=SUMPRODUCT(--ISNUMBER(SEARCH("min",Raw_Data!I2:I8808)))` | 3 |
| date_added leading space | `=SUMPRODUCT(--(LEFT(Raw_Data!G2:G8808,1)=" "))` | 88 |
| Multi-country rows | `=COUNTIF(Raw_Data!F2:F8808,"*,*")` | 1320 |
| Distinct show_id | `=SUMPRODUCT(1/COUNTIF(Raw_Data!A2:A8808,Raw_Data!A2:A8808))` | 8807 |

## Cleaning formulas (agar haath se karna ho, helper columns mein)
Raw_Data ke right mein naye columns banaiye (M, N, O…). Row 2 ke formulas:

| Purpose | Formula (row 2) |
|---|---|
| Title clean (CHAR 160 bhi hataye) | `=TRIM(SUBSTITUTE(C2,CHAR(160)," "))` |
| date_added → real date | `=IF(G2="","",DATEVALUE(TRIM(G2)))` → format `dd-mmm-yyyy` |
| Year added | `=IF(M2="","",YEAR(M2))` (M = cleaned date column) |
| Rating fix | `=IF(OR(I2="",ISNUMBER(SEARCH("min",I2))),"Unknown",I2)` |
| Duration fix | `=IF(J2="",I2,J2)` |
| Duration number | `=VALUE(LEFT(fixed_duration,FIND(" ",fixed_duration)-1))` |
| Country fix (blank → Unknown) | `=IF(TRIM(F2)="","Unknown",TRIM(F2))` (Stray commas wali sirf 7 rows hain. Unhe filter `*,` / `,*` lagakar manually fix kijiye.) |
| Primary country | `=IFERROR(TRIM(LEFT(country,FIND(",",country)-1)),country)` |
| Duplicate flag | `=COUNTIFS(C:C,C2,B:B,B2,H:H,H2)>1` |

> ⚠️ `DATEVALUE("September 25, 2021")` ka result PC ki **region setting** par depend karta hai. India (English) locale mein ye kaam karta hai. Agar `#VALUE!` aaye, to Power Query wala tarika use kijiye: **Data → Get Data → From Table/Range**, column type **Date (Using Locale → English (United States))** set kijiye.

## Excel 365 dynamic-array formulas (Analysis practice)
Ye formulas Excel 365 mein **spill** hote hain, yaani apne aap neeche ki cells bhar dete hain. Ek blank sheet mein try kijiye:
```
=SORT(UNIQUE(tblNetflix[rating]))                       → sabhi ratings ki list
=COUNTIF(tblNetflix[rating], A2#)                        → har rating ka count (A2# = spilled list)
=TAKE(SORTBY(UNIQUE(tblGenre[genre]), COUNTIF(tblGenre[genre], UNIQUE(tblGenre[genre])), -1), 10)   → Top 10 genres
=XLOOKUP("s5542", tblNetflix[show_id], tblNetflix[duration])   → "74 min" (fixed row check)
=XLOOKUP(MAX(tblNetflix[movie_minutes]), tblNetflix[movie_minutes], tblNetflix[title])  → Black Mirror: Bandersnatch
```

## Pivot Tables (Phase 3, step by step)
1. `Cleaned_Data` sheet mein kisi bhi cell par click → **Insert → PivotTable → From Table/Range** → Table: `tblNetflix` → **New Worksheet** → OK.
2. **Movies vs TV Shows:** Rows = `type`, Values = `show_id` (Count). Value par right-click → **Show Values As → % of Grand Total**.
   ✅ Movie 6,128 (69.6%), TV Show 2,675 (30.4%)
3. **Year-wise:** Rows = `year_added`, Columns = `type`, Values = Count of `show_id`.
   ✅ 2019 = 2,014
4. **Rating:** Rows = `rating`, Values = Count. Sort: Count wale column par right-click → **Sort → Largest to Smallest**.
5. **Top 10 genres:** `tblGenre` se naya pivot banaiye → Rows = `genre`, Values = Count of `show_id` → genre dropdown → **Value Filters → Top 10**.
6. **Pivot Chart:** pivot mein click → **PivotTable Analyze → PivotChart** → Clustered Bar.
7. **Slicer:** **PivotTable Analyze → Insert Slicer** → `type`, `rating`.
8. Data badle to: **Data → Refresh All** (Ctrl + Alt + F5).
