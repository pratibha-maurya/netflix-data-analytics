# Power BI Dashboard: step-by-step build guide (Hinglish)

> Prerequisite: `excel/Netflix_Analysis.xlsx` aapke PC par ho, jaise `C:\NetflixProject\excel\`.
> Har step ke saath **Expected** value di gayi hai. Agar aapka number match nahi karta, to aage mat badhiye.

---

## Step 1: Data import karna
1. Power BI Desktop kholiye → **Home → Get data → Excel workbook** → `Netflix_Analysis.xlsx` select kijiye.
2. Navigator mein sirf ye 3 **tables** tick kijiye (sheets nahi, table icon wale): `tblNetflix`, `tblCountry`, `tblGenre`.
3. **Transform Data** dabaiye. Isse Power Query Editor khulega.

**Sheets ki jagah table kyun?** Table mein sirf saaf data hota hai. Sheet chunne par headings, notes aur blank rows bhi saath aa jaati hain.

## Step 2: Power Query transformations
1. Left pane mein queries ka naam badaliye (query par right-click → Rename): `tblNetflix` → **Netflix**, `tblCountry` → **Country**, `tblGenre` → **Genre**.
2. **Netflix** query mein data types check kijiye. Column header ke left wala icon type batata hai:
   - `date_added` → **Date** (calendar icon)
   - `release_year`, `year_added`, `movie_minutes`, `tv_seasons`, `duration_value` → **Whole Number** (123 icon)
   - Baaki sab → **Text** (ABC icon)

   Agar koi type galat ho: column select → **Transform → Data type**.
   Poora ready-made code `powerbi/01_power_query_import.m` mein hai (**Home → Advanced Editor** mein paste kar sakte hain).
3. **Movies ke 10 blank date_added check karna:** `date_added` ke dropdown mein (null) dikhega. Inhe remove **nahi** karna hai. Ye real titles hain, sirf inki add hone ki date nahi pata.
4. **Home → Close & Apply**.

✅ **Expected rows:** Netflix = **8,803**, Country = **10,838**, Genre = **19,311**. Ye count **Table view** mein bottom-left par dikhega.

> 🎯 Interview bonus: `02_power_query_full_cleaning.m` raw CSV se **saari cleaning Power Query mein** karta hai. Interview mein bata sakte hain ki "same cleaning maine Excel aur Power Query dono mein ki, aur dono ka result 8,803 rows aaya."

## Step 3: Data model (relationships)
**Model view** (left side ka teesra icon) kholiye.
1. `Netflix[show_id]` ko drag karke `Country[show_id]` par chhodiye. Relationship **One-to-many (1:*)** banegi.
2. Isi tarah `Netflix[show_id]` → `Genre[show_id]` connect kijiye.
3. Dono relationship lines par double-click karke **Cross filter direction = Both** set kijiye → OK.

**Ye kyun?** Ek title ki kai countries aur kai genres ho sakti hain. Isliye unhe alag "bridge" tables mein rakha hai. "Both" direction ka matlab hai ki Country slicer mein India chunne par Netflix table bhi India ke titles tak filter ho jayegi.

Mental model: Netflix table ek **register** hai jisme har title ek baar aata hai. Country/Genre tables **index cards** hain jo usi register ki taraf point karte hain.

## Step 4: DAX measures
1. **Home → Enter data** → table ka naam `_Measures` rakhiye → **Load**. Ye table sirf measures rakhne ke liye hai.
2. `_Measures` select karke **Modeling → New measure** dabaiye. `powerbi/03_dax_measures.dax` se ek-ek measure paste kijiye.
3. Format set kijiye: `Movies %`, `TV Shows %`, `Single Season Shows %`, `Adult Content %`, `YoY Growth %` → **Measure tools → Format → Percentage**, 1 decimal.

| Measure | Expected (koi filter nahi) |
|---|---|
| Total Titles | 8,803 |
| Total Movies | 6,128 |
| Total TV Shows | 2,675 |
| Movies % | 69.6% |
| Total Countries | 122 |
| Total Genres | 42 |
| Avg Movie Duration (min) | 99.6 |
| Avg TV Seasons | 1.76 |
| Single Season Shows % | 67.0% |
| Adult Content % | 45.5% |

**Measure vs calculated column:** Measure har filter ke hisaab se on-the-fly calculate hota hai, jabki column har row ke liye ek baar banta hai aur store hota hai. KPIs hamesha measure se banaiye.

## Step 5: Theme (black & red)
**View → Themes → Browse for themes** → `powerbi/netflix_theme.json` select kijiye.
Page background apne aap #141414 (Netflix black) ho jayega, aur pehla data color #E50914 (Netflix red).

Canvas size: **Format page → Canvas settings → 16:9 (1280 × 720)**.

## Step 6: KPI cards
1. **Visualizations → Card** (ya naya **Card (new)**) chuniye → field mein `Total Titles` daaliye.
2. Isi tarah 5 cards aur banaiye: `Total Movies`, `Total TV Shows`, `Total Countries`, `Avg Movie Duration (min)`, `Single Season Shows %`.
3. Saare cards ko top par ek row mein lagaiye: select → **Format → Align → Distribute horizontally**.

## Step 7: Movies vs TV Shows donut
**Donut chart** → Legend: `Netflix[type]`, Values: `Total Titles`.
Format → **Slices**: Movie = #E50914, TV Show = #F5F5F1. **Detail labels → Percent of total**.
✅ Expected: Movie 69.6%, TV Show 30.4%.

## Step 8: Top 10 genres bar chart
**Clustered bar chart** → Y-axis: `Genre[genre]`, X-axis: `Total Titles`.
Filters pane → `genre` → **Filter type: Top N** → Show items **Top 10**, By value: `Total Titles` → **Apply filter**.
Sort: chart ke `…` menu → **Sort axis → Total Titles → Sort descending**.
✅ Expected top 3: International Movies 2,749 · Dramas 2,425 · Comedies 1,672.

## Step 9: Country-wise map
Microsoft purane Bing "Map / Filled map" visuals ko **Azure Maps** se replace kar raha hai, isliye **Azure Maps** visual use kijiye.
1. Data view mein `Country[country]` select kijiye → **Column tools → Data category → Country/Region**. Isse Power BI samajh jaata hai ki ye desh ke naam hain.
2. Visualizations → **Azure Maps** → Location: `Country[country]`, Size: `Total Titles`.
3. Filters pane mein `country` **is not** "Unknown" set kijiye.
4. Format → Bubble layer → Fill color #E50914. Map style: **Grayscale – dark**.

Agar Azure Maps visual dikhe hi nahi, to wo admin ya tenant setting mein band hai. Us case mein:
- **Filled map** try kijiye (agar abhi bhi available hai), ya
- **Top 10 countries bar chart** banaiye (Step 8 jaisa, `Country[country]` ke saath).

Note: Azure Maps visual "Publish to web" mein nahi chalta.

✅ Expected: United States 3,689 · India 1,046 · United Kingdom 806.

## Step 10: Year-wise release trend (line chart)
**Line chart** → X-axis: `Netflix[release_year]`, Y-axis: `Total Titles`, Legend: `Netflix[type]`.
Filters pane → `release_year` → **Advanced filter: is greater than or equal to 2000**.
X-axis → Type **Categorical** (taaki years 2,000 jaise na dikhein).
(Optional) Ek aur line chart banaiye jisme X-axis `year_added` ho. Ye dikhata hai ki Netflix par content kab **add** hua: peak 2019 = 2,014.

## Step 11: Ratings distribution
**Clustered column chart** → X-axis: `Netflix[rating]`, Y-axis: `Total Titles`, descending sort.
✅ Expected: TV-MA 3,204 sabse upar, phir TV-14 2,160.

## Step 12: Slicers
Chaar **Slicer** visuals banaiye:
| Slicer | Field | Style |
|---|---|---|
| Type | `Netflix[type]` | Tile (buttons) |
| Country | `Country[country]` | Dropdown + Search on (`…` → Search) |
| Release Year | `Netflix[release_year]` | Between (slider) |
| Rating | `Netflix[rating]` | Dropdown |

Saare slicers ko left side mein ek vertical panel mein lagaiye.
Test: Country = **India** chuniye. Total Titles **1,046** aur Movies **962** dikhne chahiye.

## Step 13: Final design (Netflix look)
- Top-left mein Text box: **NETFLIX** (Segoe UI Black, 28pt, #E50914), aur uske bagal mein "Content Analytics Dashboard".
- Ek aur Card banaiye jisme `Dashboard Subtitle` measure ho. Ye dynamic subtitle hai jo filters ke saath badalta hai.
- Saare visuals par **Format → General → Effects → Visual border** on, color #333333, rounded corners 8.
- Layout: KPI row upar → Donut + Map beech mein → Genres + Line chart → Ratings neeche.
- **View → Selection** pane se visuals ko sahi naam dijiye. Ye interview mein professional lagta hai.

## Step 14: Save & export
- **File → Save as** → `powerbi/Netflix_Dashboard.pbix`
- Screenshot ke liye: **File → Export → Export to PDF**, ya Snipping Tool (Win + Shift + S) → `images/dashboard.png` mein save kijiye.
