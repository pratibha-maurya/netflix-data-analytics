# Portfolio Kit: Netflix Content Analytics

Har number is project ke actual data se liya gaya hai. Resume ya interview mein koi fake metric (jaise "efficiency 40% badhi") mat jodiye.

---

## 1. Project title
**Netflix Content Analytics: End-to-End Data Cleaning, Analysis & Interactive Dashboard (Excel + Power BI)**

Short version: *Netflix Content Strategy Dashboard | Excel · Power Query · DAX · Power BI*

## 2. Resume entry (copy-paste)
**Netflix Content Analytics Dashboard | Excel, Power Query, Power BI, DAX**
- Profiled and cleaned the Kaggle Netflix dataset (8,807 titles, 12 columns): handled 4,300+ missing values, fixed 3 column-shifted records, removed 4 duplicate titles and converted text dates and durations into analysis-ready fields.
- Built a formula-driven Data Quality Report in Excel (COUNTBLANK, COUNTIFS, SUMPRODUCT, INDEX-MATCH) comparing raw vs cleaned data across 12 columns.
- Designed a star-style Power BI model with country and genre bridge tables to analyse multi-valued fields correctly, and wrote 15 DAX measures (KPIs, % share, YoY growth).
- Delivered an interactive Netflix-themed dashboard (KPI cards, donut, map, trend, Top-N charts, 4 slicers), surfacing insights such as a 69.6% movie share and a 2019 peak in content additions.

## 3. LinkedIn post
> 🎬 **New project: Netflix Content Analytics with Excel & Power BI**
>
> I analysed 8,800+ Netflix titles to answer one question: *what is Netflix actually investing in?*
>
> 🔧 **What I did**
> • Cleaned the raw Kaggle data in Excel: missing values, a hidden column-shift error, duplicate titles, text dates
> • Built a Data Quality Report with live formulas
> • Modelled multi-country and multi-genre titles with bridge tables in Power BI
> • Wrote DAX measures and designed a black-and-red, Netflix-style dashboard
>
> 📊 **What the data says**
> • 69.6% of the catalogue is movies, but TV's share of new additions grew from 29% (2019) to 34% (2021)
> • The US leads (3,689 titles), followed by India (1,046), and India's content is 92% movies
> • 45.5% of titles carry adult ratings, while kids' content is just 6.5%
> • 67% of TV shows have only one season on Netflix
>
> 💡 Biggest lesson: cleaning took longer than charting. One title even had an invisible non-breaking space that made a duplicate look unique!
>
> 🔗 GitHub: [your repo link]
>
> #DataAnalytics #PowerBI #Excel #DAX #DataCleaning #Netflix #PortfolioProject

## 4. Interview explanation (2-minute version)
**Situation:** "Main ek aisa project banana chahta tha jo real business question answer kare. Maine Netflix ka public dataset liya, jisme 8,807 titles aur 12 columns hain."

**Task:** "Goal tha Netflix ki content strategy samajhna: kis type ka content hai, kahan se aata hai, kis audience ke liye hai, aur time ke saath kaise badla."

**Action:**
1. "Pehle maine data profile kiya. Director 30% missing tha, country 9.4%, aur 3 rows mein duration galti se rating column mein chala gaya tha."
2. "Excel mein cleaning ki: TRIM, ek invisible CHAR(160) space, text dates ko real date banana, duration ko number aur unit mein todna. Phir 4 duplicates hataye aur ek formula-driven Data Quality Report banaya."
3. "Country aur genre columns mein ek cell mein kai values thi, isliye maine unhe bridge tables mein split kiya. Isse 'Top 10 countries' jaisi counting sahi aati hai."
4. "Power BI mein one-to-many relationships banayi, DAX measures likhe, aur slicers ke saath dashboard design kiya."

**Result:** "Dashboard se dikha ki catalogue mein 69.6% movies hain, 2019 mein sabse zyada content add hua, India ka content mostly movies hai jabki Korea aur Japan ka mostly TV, aur 67% shows sirf ek season ke hain. Har number maine Excel, Power BI aur Python teeno mein cross-check kiya."

## 5. 20 technical interview questions with answers

**Q1. Dataset mein kitne rows/columns the, aur cleaning ke baad kitne bache?**
Raw data mein 8,807 rows × 12 columns the. Cleaning ke baad 8,803 rows bache, kyunki 4 duplicate titles hataye. Derived columns jodne se columns 24 ho gaye.

**Q2. Missing values kaise handle kiye, aur kyun alag-alag tarike se?**
- Director, cast aur country ke liye "Not Available" / "Unknown" bhara, taaki rows delete na hon aur count sahi rahe.
- date_added ki 10 blank rows waise hi chhodi, kyunki date guess karna galat data banata.
- Rating ki missing values ko "Unknown" kiya.
Rule ye tha ki categorical field ko label kar do, aur jo factual date guess nahi ho sakti use blank chhod do.

**Q3. Data mein sabse tricky issue kya tha?**
Teen Louis C.K. titles ke rating column mein "74 min" likha tha aur duration blank tha, yaani data ek column shift ho gaya tha. Ise `SEARCH("min", rating)` se detect kiya, value wapas duration mein daali aur rating ko "Unknown" kiya.

**Q4. Duplicates kaise pehchaane?**
show_id sab unique the, isliye exact duplicate rows 0 thi. Phir title (case-insensitive), type, release_year aur country ka combination check kiya, to 4 duplicates mile. Ek mein title ke end mein non-breaking space tha, isliye wo alag dikhta tha. Har duplicate pair mein latest date_added wali row rakhi.

**Q5. TRIM se CHAR(160) kyun nahi hatta?**
Excel ka TRIM sirf normal space (CHAR 32) hataata hai. Non-breaking space (CHAR 160) usually web se copy kiye text mein aata hai. Iske liye pehle `SUBSTITUTE(text, CHAR(160), " ")` lagate hain, phir TRIM.

**Q6. CSV ko double-click karke kyun nahi khola?**
Excel apne aap "23:59" jaise title ko time aur "2,215" ko number bana deta. UTF-8 characters bhi bigad sakte the. Power Query (Data → From Text/CSV) se import karne par encoding (65001) aur data types humare control mein rehte hain.

**Q7. QuoteStyle.Csv kya hai?**
Do cells ke andar line break tha. `QuoteStyle.Csv` Power Query ko batata hai ki double quotes ke andar aaya line break cell ka hissa hai, nayi row nahi. Ise na lagao to 8,807 ki jagah 8,809 rows aa jaati.

**Q8. Multi-valued country/genre ko kaise analyse kiya?**
Ek title ki kai countries ho sakti hain, jaise "United States, India". Inhe split karke bridge tables banayi (show_id + ek country per row). Country table mein 10,838 rows aur Genre table mein 19,311 rows bani. Isse har country ko co-production ka credit milta hai.

**Q9. Power BI data model explain karo.**
Netflix (fact table, ek row per title) ka 1:* relationship hai Country aur Genre bridge tables se, show_id par. Cross-filter direction "Both" rakha, taaki Country slicer Netflix table ke measures ko bhi filter kare.

**Q10. Bidirectional filter ke risks kya hain?**
Isse ambiguity (ek se zyada filter path) aur performance issues ho sakte hain. Yahan ye safe hai, kyunki do bridge tables ek hi fact table se jude hain aur koi loop nahi banta. Alternative ye hai ki measure ke andar `CROSSFILTER()` use karein.

**Q11. COUNT aur DISTINCTCOUNT mein fark? Total Titles mein DISTINCTCOUNT kyun?**
COUNT har non-blank row ginta hai, jabki DISTINCTCOUNT unique values. Jab bridge table se filter lagta hai, to ek title kai baar match ho sakta hai. DISTINCTCOUNT(show_id) har title ko ek hi baar ginta hai.

**Q12. Measure aur calculated column mein fark?**
Calculated column refresh ke time row-by-row calculate hokar store hota hai, aur slicing/grouping ke kaam aata hai (jaise audience). Measure query ke time current filter context mein calculate hota hai, jaise Total Movies. KPIs ke liye measures better hain.

**Q13. CALCULATE kya karta hai?**
CALCULATE filter context badal deta hai. `CALCULATE([Total Titles], Netflix[type]="Movie")` existing filters ke upar type = Movie ka filter laga kar count karta hai.

**Q14. DIVIDE kyun, "/" kyun nahi?**
Agar denominator 0 ho (jaise filter se koi title na bache), to DIVIDE error ki jagah BLANK lautaata hai. Isliye dashboard par error nahi dikhta.

**Q15. YoY Growth measure kaise kaam karta hai?**
Pehle VAR mein current year_added store hota hai. Phir `REMOVEFILTERS(year_added)` ke saath pichle saal ka count nikalta hai, aur `DIVIDE(current − previous, previous)` se growth. Example: 2019 ka growth 2018 ke against +22.3%, aur 2020 ka −6.7%.

**Q16. Top 10 genres kaise banaya?**
Power BI mein visual-level filter → Top N → Top 10 by Total Titles. Excel mein pivot → Value Filters → Top 10, ya `TAKE(SORTBY(UNIQUE(...), COUNTIF(...), -1), 10)`.

**Q17. 2021 ka data kam kyun dikhta hai? Ise insight mein kaise treat kiya?**
Data 25 Sep 2021 tak hi hai, to 2021 partial year hai. Isliye 2021 ke absolute numbers ko 2020 se compare nahi kiya. Uski jagah share (% TV shows) compare kiya, jo partial year mein bhi valid hai.

**Q18. Map visual mein kya dikkat aa sakti hai?**
Country names ka Data Category "Country/Region" set karna padta hai, warna galat jagah plot hote hain. "Unknown" ko filter out karna padta hai. Aur Bing-based Map visuals deprecate ho rahe hain, isliye Azure Maps use kiya. Wo admin setting se enable hota hai aur Publish to web support nahi karta.

**Q19. Ye analysis business ke liye kaise useful hai?**
- India mein movies aur Korea/Japan mein TV strong hain. Ye regional content commissioning ka signal hai.
- Kids content sirf 6.5% hai. Ye family segment mein gap ho sakta hai.
- 67% shows ek season ke hain, to renewal strategy par sawaal uthta hai.
- TV share badh raha hai, jo retention ke liye series focus dikhata hai.

**Q20. Is dataset ki limitations kya hain, aur next step kya hoga?**
- Isme viewership ya revenue data nahi hai, to "popular" content nahi bata sakte, sirf catalogue ki composition.
- 2021 partial hai, country 9.4% missing hai, aur ye ek snapshot hai.
- Next step: IMDb ratings ya viewing hours ke data se join karke engagement analysis karna, aur genre co-occurrence analysis.
