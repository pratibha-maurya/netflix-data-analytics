// =====================================================================
// OPTION A (recommended for beginners): import the CLEANED Excel tables
// Power BI: Home > Get data > Excel workbook > Netflix_Analysis.xlsx
// Tick: tblNetflix, tblCountry, tblGenre  > Transform Data
// The M code Power BI generates will look like the block below.
// Change the file path to where YOU saved the workbook.
// =====================================================================

// ---- Query: Netflix  (fact table, 1 row per title) ----
let
    Source      = Excel.Workbook(File.Contents("C:\NetflixProject\excel\Netflix_Analysis.xlsx"), null, true),
    tbl         = Source{[Item="tblNetflix", Kind="Table"]}[Data],
    Typed       = Table.TransformColumnTypes(tbl, {
                    {"show_id", type text}, {"type", type text}, {"title", type text},
                    {"director", type text}, {"cast", type text}, {"country", type text},
                    {"primary_country", type text}, {"date_added", type date},
                    {"year_added", Int64.Type}, {"month_added", type text}, {"month_num_added", Int64.Type},
                    {"release_year", Int64.Type}, {"years_to_netflix", Int64.Type},
                    {"rating", type text}, {"audience", type text}, {"duration", type text},
                    {"duration_value", Int64.Type}, {"duration_unit", type text},
                    {"movie_minutes", Int64.Type}, {"tv_seasons", Int64.Type},
                    {"movie_length_group", type text}, {"listed_in", type text},
                    {"primary_genre", type text}, {"description", type text}})
in
    Typed

// ---- Query: Country  (bridge table, 1 row per title per country) ----
let
    Source = Excel.Workbook(File.Contents("C:\NetflixProject\excel\Netflix_Analysis.xlsx"), null, true),
    tbl    = Source{[Item="tblCountry", Kind="Table"]}[Data],
    Typed  = Table.TransformColumnTypes(tbl, {{"show_id", type text}, {"country", type text}})
in
    Typed

// ---- Query: Genre  (bridge table, 1 row per title per genre) ----
let
    Source = Excel.Workbook(File.Contents("C:\NetflixProject\excel\Netflix_Analysis.xlsx"), null, true),
    tbl    = Source{[Item="tblGenre", Kind="Table"]}[Data],
    Typed  = Table.TransformColumnTypes(tbl, {{"show_id", type text}, {"genre", type text}})
in
    Typed
