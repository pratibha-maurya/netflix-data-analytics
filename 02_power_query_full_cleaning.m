// =====================================================================
// OPTION B (advanced / interview bonus): do ALL cleaning in Power Query
// starting from the RAW csv. Home > Get data > Blank query >
// Advanced Editor > paste. Name the query "Netflix".
// =====================================================================
let
    Source   = Csv.Document(File.Contents("C:\NetflixProject\data\raw\netflix_titles.csv"),
                 [Delimiter=",", Columns=12, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),   // Csv keeps quoted line breaks inside one cell
    Headers  = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),

    // 1. Trim every text column and remove non-breaking spaces (char 160)
    Trimmed  = Table.TransformColumns(Headers,
                 List.Transform(Table.ColumnNames(Headers),
                   (c) => {c, each Text.Trim(Text.Replace(_, Character.FromNumber(160), " ")), type text})),

    // 2. Empty text -> null
    Nulls    = Table.ReplaceValue(Trimmed, "", null, Replacer.ReplaceValue, Table.ColumnNames(Trimmed)),

    // 3. Fix 3 rows where duration was typed in the rating column
    FixDur   = Table.AddColumn(Nulls, "duration_fix",
                 each if [rating] <> null and Text.Contains([rating], "min") then [rating] else [duration], type text),
    FixRat   = Table.AddColumn(FixDur, "rating_fix",
                 each if [rating] = null or Text.Contains([rating], "min") then "Unknown" else [rating], type text),
    DropOld  = Table.RemoveColumns(FixRat, {"duration", "rating"}),
    Renamed  = Table.RenameColumns(DropOld, {{"duration_fix", "duration"}, {"rating_fix", "rating"}}),

    // 4. Data types: text date -> real date, release_year -> number
    Dates    = Table.TransformColumns(Renamed, {{"date_added",
                 each if _ = null then null else Date.FromText(_, [Format="MMMM d, yyyy", Culture="en-US"]), type nullable date}}),
    Years    = Table.TransformColumnTypes(Dates, {{"release_year", Int64.Type}}),

    // 5. Remove duplicate titles (same title/type/year/country) keeping the latest date_added
    WithKey  = Table.AddColumn(Years, "dup_key", each Text.Lower([title]) & "|" & [type] & "|" &
                 Text.From([release_year]) & "|" & (if [country] = null then "" else [country]), type text),
    Sorted   = Table.Buffer(Table.Sort(WithKey, {{"dup_key", Order.Ascending}, {"date_added", Order.Descending}})),
    Dedup    = Table.RemoveColumns(Table.Distinct(Sorted, {"dup_key"}), {"dup_key"}),

    // 6. Country: drop stray commas, fill blanks
    Country  = Table.TransformColumns(Dedup, {{"country", each if _ = null then "Unknown" else Text.Trim(_, {",", " "}), type text}}),
    Fill     = Table.ReplaceValue(Country, null, "Not Available", Replacer.ReplaceValue, {"director", "cast"}),

    // 7. Derived columns
    YearAdd  = Table.AddColumn(Fill, "year_added", each if [date_added] = null then null else Date.Year([date_added]), Int64.Type),
    DurVal   = Table.AddColumn(YearAdd, "duration_value", each Number.From(Text.BeforeDelimiter([duration], " ")), Int64.Type),
    MovieMin = Table.AddColumn(DurVal, "movie_minutes", each if [type] = "Movie" then [duration_value] else null, Int64.Type),
    Seasons  = Table.AddColumn(MovieMin, "tv_seasons", each if [type] = "TV Show" then [duration_value] else null, Int64.Type),
    Audience = Table.AddColumn(Seasons, "audience", each
                 if List.Contains({"TV-Y","TV-G","G"}, [rating]) then "Kids"
                 else if List.Contains({"TV-Y7","TV-Y7-FV","PG","TV-PG"}, [rating]) then "Older Kids"
                 else if List.Contains({"PG-13","TV-14"}, [rating]) then "Teens"
                 else if List.Contains({"R","NC-17","TV-MA"}, [rating]) then "Adults"
                 else "Not Rated", type text)
in
    Audience
// Expected result: 8,803 rows.

// ---- Query: Country (bridge) — Home > New Source > Blank query ----
// let
//     Source   = Netflix,
//     Keep     = Table.SelectColumns(Source, {"show_id", "country"}),
//     ToList   = Table.TransformColumns(Keep, {{"country", each List.Transform(Text.Split(_, ","), Text.Trim)}}),
//     Expanded = Table.ExpandListColumn(ToList, "country")
// in
//     Expanded
// Expected result: 10,838 rows.

// ---- Query: Genre (bridge) ----
// let
//     Source   = Netflix,
//     Keep     = Table.SelectColumns(Source, {"show_id", "listed_in"}),
//     ToList   = Table.TransformColumns(Keep, {{"listed_in", each List.Transform(Text.Split(_, ","), Text.Trim)}}),
//     Expanded = Table.ExpandListColumn(ToList, "listed_in"),
//     Renamed  = Table.RenameColumns(Expanded, {{"listed_in", "genre"}})
// in
//     Renamed
// Expected result: 19,311 rows.
