library(tidyverse)
library(DBI)
library(RSQLite)

# 1. CSVデータを読み込み・クレンジング
df <- read_csv("Tokyo_20253_20262.csv.csv", locale = locale(encoding = "cp932"))

df_clean <- df %>%
  mutate(
    Price_Million = `取引価格（総額）` / 1000000,
    Area_m2 = as.numeric(`面積（㎡）`),
    Build_Year = as.numeric(str_extract(`建築年`, "\\d{4}")),
    Building_Age = 2026 - Build_Year,
    Municipality = `市区町村名`
  ) %>%
  select(Municipality, Price_Million, Area_m2, Building_Age) %>%
  drop_na()

# 2. SQLiteデータベース（tokyo_apartments.sqlite）に接続・新規作成
con <- dbConnect(RSQLite::SQLite(), "tokyo_apartments.sqlite")

# 3. データを「apartments」というテーブル名でデータベースに書き込む
dbWriteTable(con, "apartments", df_clean, overwrite = TRUE)

# 4. 確認：テーブル一覧と最初の5行を表示
print(dbListTables(con))
print(dbGetQuery(con, "SELECT * FROM apartments LIMIT 5;"))

# 5. データベース接続を閉じる
dbDisconnect(con)
