import pandas as pd, numpy as np, json, sys
src, out = sys.argv[1], sys.argv[2]
raw = pd.read_csv(src, dtype=str, keep_default_na=False)
df = raw.copy()
log = []
# 1 trim + nbsp
for c in df.columns:
    df[c] = df[c].str.replace(' ',' ',regex=False).str.replace(r'\s+',' ',regex=True).str.strip()
df = df.replace('', np.nan)
df['release_year'] = df.release_year.astype(int)
# 2 shifted rating->duration
bad = df.rating.str.contains(' min', na=False)
log.append(('Rating contained duration (shifted)', int(bad.sum()), ', '.join(df.loc[bad,'show_id'])))
df.loc[bad,'duration'] = df.loc[bad,'rating']; df.loc[bad,'rating'] = np.nan
# 3 duplicates: same title (case-insens), type, release_year, country -> keep latest date_added
df['date_added_dt'] = pd.to_datetime(df.date_added, format='%B %d, %Y')
key = [df.title.str.lower(), df.type, df.release_year, df.country.fillna('')]
df['_k'] = df.title.str.lower()+'|'+df.type+'|'+df.release_year.astype(str)+'|'+df.country.fillna('')
df = df.sort_values(['_k','date_added_dt','show_id'], ascending=[True,False,True])
dups = df[df.duplicated('_k')]
log.append(('Duplicate titles removed (kept latest date_added)', len(dups), ', '.join(dups.show_id)))
df = df.drop_duplicates('_k').drop(columns='_k')
df['_n'] = df.show_id.str[1:].astype(int); df = df.sort_values('_n').drop(columns='_n').reset_index(drop=True)
# 4 country commas
df['country'] = df.country.str.strip(', ').str.replace(r'\s*,\s*',', ',regex=True)
# 5 fill missing
for c,v in [('director','Not Available'),('cast','Not Available'),('country','Unknown'),('rating','Unknown')]:
    df[c] = df[c].fillna(v)
df['primary_country'] = df.country.str.split(',').str[0].str.strip()
df['primary_genre'] = df.listed_in.str.split(',').str[0].str.strip()
# dates
df['year_added'] = df.date_added_dt.dt.year.astype('Int64')
df['month_added'] = df.date_added_dt.dt.strftime('%B')
df['month_num_added'] = df.date_added_dt.dt.month.astype('Int64')
df['years_to_netflix'] = (df.year_added - df.release_year).astype('Int64')
# duration split
df['duration_value'] = df.duration.str.extract(r'(\d+)')[0].astype(int)
df['duration_unit'] = np.where(df.type=='Movie','Minutes','Seasons')
df['movie_minutes'] = np.where(df.type=='Movie', df.duration_value, np.nan)
df['tv_seasons'] = np.where(df.type=='TV Show', df.duration_value, np.nan)
grp = {'TV-Y':'Kids','TV-G':'Kids','G':'Kids','TV-Y7':'Older Kids','TV-Y7-FV':'Older Kids','PG':'Older Kids','TV-PG':'Older Kids',
       'PG-13':'Teens','TV-14':'Teens','R':'Adults','NC-17':'Adults','TV-MA':'Adults','NR':'Not Rated','UR':'Not Rated','Unknown':'Not Rated'}
df['audience'] = df.rating.map(grp)
assert df.audience.notna().all()
def bucket(m):
    if pd.isna(m): return None
    return 'Under 60 min' if m<60 else '60-89 min' if m<90 else '90-119 min' if m<120 else '120-149 min' if m<150 else '150+ min'
df['movie_length_group'] = df.movie_minutes.map(bucket)
df['date_added'] = df.date_added_dt.dt.date
df = df.drop(columns='date_added_dt')
cols = ['show_id','type','title','director','cast','country','primary_country','date_added','year_added','month_added','month_num_added',
 'release_year','years_to_netflix','rating','audience','duration','duration_value','duration_unit','movie_minutes','tv_seasons','movie_length_group',
 'listed_in','primary_genre','description']
df = df[cols]
df.to_csv(f'{out}/netflix_cleaned.csv', index=False)
# bridges
cb = df[['show_id','country']].assign(country=df.country.str.split(',')).explode('country'); cb['country']=cb.country.str.strip()
cb.to_csv(f'{out}/netflix_country_bridge.csv', index=False)
gb = df[['show_id','listed_in']].assign(genre=df.listed_in.str.split(',')).explode('genre')[['show_id','genre']]; gb['genre']=gb.genre.str.strip()
gb.to_csv(f'{out}/netflix_genre_bridge.csv', index=False)
pd.DataFrame(log, columns=['issue','rows','ids']).to_csv(f'{out}/cleaning_log.csv', index=False)
print(log); print(df.shape, cb.shape, gb.shape)
print(df.isna().sum()[df.isna().sum()>0])
