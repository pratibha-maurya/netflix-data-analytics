# 🎬 Netflix Content Analytics — Excel & Power BI

End-to-end data analytics project on the Kaggle **Netflix Movies and TV Shows** dataset: data profiling, data cleaning and a quality report in **Microsoft Excel**, plus an interactive Netflix-style dashboard in **Power BI** (Power Query + DAX).

🔴 **Live interactive dashboard:** https://pratibha-maurya.github.io/netflix-data-analytics/

![Web dashboard](web_dashboard.png)
<!-- After building the Power BI report, add its screenshot as images/powerbi_dashboard.png -->

---

## 📌 Business problem
Netflix's content team wants to understand **what is in the catalogue, where it comes from, who it is for, and how it has changed over time**, so it can guide future content investment.

**Questions answered**
1. What is the split between Movies and TV Shows?
2. How many titles were released / added each year?
3. Which genres and countries dominate the catalogue?
4. Who is the audience? (rating distribution)
5. How long are movies, and how many seasons do TV shows run?
6. How quickly does content reach Netflix after its release?

## 🗂️ Dataset
| Item | Value |
|---|---|
| Source | [Kaggle – shivamb/netflix-shows](https://www.kaggle.com/datasets/shivamb/netflix-shows) |
| File | `data/raw/netflix_titles.csv` |
| Raw size | 8,807 rows × 12 columns |
| After cleaning | 8,803 rows × 24 columns |
| Coverage | Titles added 1 Jan 2008 – 25 Sep 2021 (2021 is a partial year) |

Columns: `show_id, type, title, director, cast, country, date_added, release_year, rating, duration, listed_in, description`

## 🛠️ Tools
- **Microsoft Excel 365**: Power Query import, Excel Tables, COUNTIFS / COUNTBLANK / SUMPRODUCT / INDEX-MATCH, charts
- **Power BI Desktop**: Power Query (M), data modelling (star schema with bridge tables), DAX measures, custom theme
- **Python (pandas)**: used to cross-check every number in Excel and Power BI
- **HTML + D3.js**: web version of the dashboard, hosted on GitHub Pages (`index.html`)

## 🧹 Data cleaning (documented in `Data_Quality_Report` sheet)
| Issue found | Rows | Fix |
|---|---|---|
| Missing `director` | 2,634 | Filled "Not Available" |
| Missing `country` | 831 | Filled "Unknown" |
| Missing `cast` | 825 | Filled "Not Available" |
| Missing `date_added` | 10 | Left blank (cannot be guessed) |
| Duration typed in `rating` column (Louis C.K. specials) | 3 | Moved to `duration`, rating = "Unknown" |
| Missing `rating` | 4 | Filled "Unknown" |
| Leading spaces in `date_added` | 88 | TRIM, then converted text to real date |
| Hidden non-breaking space (CHAR 160) in title | 1 | SUBSTITUTE + TRIM |
| Stray commas in `country` | 7 | Removed |
| Duplicate titles (same title/type/year/country) | 4 | Removed, kept latest `date_added` |
| Multi-value `country` / `listed_in` | 1,314 / 6,787 | Split into bridge tables (`tblCountry`, `tblGenre`) |
| Quoted line breaks inside 2 cells | 2 | Imported with `QuoteStyle.Csv` so records stay whole |

Derived columns: `year_added, month_added, years_to_netflix, duration_value, movie_minutes, tv_seasons, movie_length_group, audience, primary_country, primary_genre`.

## 📊 Key insights
1. **Movies dominate**: 6,128 of 8,803 titles (69.6%) are movies; 2,675 (30.4%) are TV shows.
2. **Recent growth**: 99.3% of titles were added in 2015 or later. Additions peaked in **2019 (2,014)** and fell to 1,879 in 2020.
3. **TV share is rising**: TV shows were 29.3% of 2019 additions, 31.7% in 2020 and 33.7% in 2021 (Jan–Sep).
4. **International first**: "International Movies" (2,749) is the #1 genre tag, then Dramas (2,425) and Comedies (1,672).
5. **US leads production**: United States 3,689 titles, India 1,046, UK 806; content from 122 countries.
6. **Different country strategies**: India is 92% movies (962 of 1,046), while South Korea (170 of 231) and Japan (199 of 318) are mostly TV.
7. **Adult-skewed catalogue**: TV-MA is the top rating (3,204); adult ratings are 45.5% of titles and kids' ratings only 6.5%.
8. **Feature-length movies**: median movie is 98 min; 50% of movies run 90–119 min.
9. **Short TV runs**: 67% of TV shows have just 1 season on Netflix.
10. **Fresh content**: median gap between release and Netflix listing is 1 year; 36.9% of titles were added in their release year.

## 📁 Repository structure
```
netflix-data-analytics/
├── data/
│   ├── raw/netflix_titles.csv          # original Kaggle file (untouched)
│   └── cleaned/                        # cleaned table + country/genre bridge tables + cleaning log
├── excel/Netflix_Analysis.xlsx         # README, Data_Quality_Report, Analysis (+charts), Insights, data sheets
├── powerbi/
│   ├── 01_power_query_import.m         # import cleaned Excel tables
│   ├── 02_power_query_full_cleaning.m  # same cleaning done fully in Power Query
│   ├── 03_dax_measures.dax             # all DAX measures with expected values
│   └── netflix_theme.json              # black & red Netflix theme
├── docs/
│   ├── PowerBI_Build_Guide.md          # step-by-step dashboard build
│   ├── Excel_Guide.md                  # formulas + pivot table steps
│   └── Portfolio_Kit.md                # resume lines, LinkedIn post, interview Q&A
├── scripts/clean_crosscheck.py         # pandas script used to cross-check the cleaning
├── images/                             # dashboard screenshots
├── index.html                          # interactive web dashboard (GitHub Pages)
└── README.md
```

## ▶️ How to use
1. Open `excel/Netflix_Analysis.xlsx` → start at the **README** sheet.
2. In Power BI Desktop: follow `docs/PowerBI_Build_Guide.md` (import → model → DAX → visuals → theme).
3. Save your report as `powerbi/Netflix_Dashboard.pbix` and add screenshots to `images/`.
4. Web dashboard: open `index.html` in any browser, or visit the GitHub Pages link above.

## 📝 Limitations
- 2021 data stops at 25 Sep 2021, so 2021 totals are partial.
- `duration` for TV shows is seasons on Netflix, not total episodes.
- 9.4% of titles have no country, so country rankings are a lower bound.
- Dataset is a 2021 snapshot; Netflix's catalogue has changed since.

## 👤 Author
**Pratibha Maurya** · [LinkedIn](https://www.linkedin.com/in/pratibha-maurya-762558285) · [GitHub](https://github.com/pratibha-maurya)
