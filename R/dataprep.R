# combines PNRM, WIA10, and CVC datasets for wrapped dataset to use

# prnm_albums_voted = NA_integer_,
# prnm_pct_up = NA_real_,
# prnm_pct_up_majority_up = NA_real_,
# prnm_pct_down_majority_down = NA_real_,
# prnm_pct_agreement = NA_real_,
# prnm_submitted = NA_integer_,
# prnm_submitted_voted = NA_integer_,
# prnm_submission_votes = NA_integer_,
# prnm_submission_pct_up = NA_real_,


library(tidyverse)
library(tidylog)
library(janitor)
library(naniar)
library(scales)
#library(googlesheets4)

### WIA10 ----
 # 24 wia10 albums in 2026

# selection stats
wia10_selections <- readRDS("~/Data/r/WiM/data/wia10_picks_by_discorder.rds")
glimpse(wia10_selections)

wia10_raters <- readRDS("~/Data/r/WiM/data/wia10_raters_2026.rds") |>
  mutate(Discorder = str_to_lower(Discorder))
glimpse(wia10_raters)

wia10_scores_max <- wia10_raters |>
  select(Discorder, rating, score_n) |>
  filter(!is.na(rating)) |>
  group_by(Discorder) |>
  mutate(max_score = ifelse(score_n == max(score_n), 1, 0)) |>
  ungroup() |>
  distinct(Discorder, rating, .keep_all = TRUE) |>
  filter(max_score == 1)

wia10_scores_n <- wia10_raters |>
  select(Discorder, rating, score_n) |>
  filter(!is.na(rating)) |>
  distinct(Discorder, rating, .keep_all = TRUE) |>
  pivot_wider(
    names_from = rating,
    values_from = score_n,
    names_prefix = "wia10_",
    names_sort = TRUE,
    values_fill = 0)

glimpse(wia10_scores_n)

wia10_scores_pct <- wia10_raters |>
  select(Discorder, rating, pct_rating) |>
  filter(!is.na(rating)) |>
  distinct(Discorder, rating, .keep_all = TRUE) |>
  pivot_wider(
    names_from = rating,
    values_from = pct_rating,
    names_prefix = "wia10_pct_",
    names_sort = TRUE,
    values_fill = 0)

glimpse(wia10_scores_pct)

wia10_data <- wia10_raters |>
  select(Discorder, wia10_total_reviews = total_reviews,
    wia10_avg_score = avg_score) |>
  distinct(Discorder, .keep_all = TRUE) |>
  left_join(wia10_scores_n) |>
  left_join(wia10_scores_pct) |>
  full_join(wia10_selections) |>
  as_tibble() |>
  mutate(Discorder = str_trim(Discorder)) |>
  mutate(Discorder = case_when(
    Discorder == "eliasnohra" ~ "elias",
    Discorder == "lawman" ~ "councillor lawman",
    Discorder == "chrisfletch" ~ "chris fletch",
    TRUE ~ Discorder)) |>
  arrange(Discorder)


glimpse(wia10_data)

### pnrm ----

# 52 selections
pnrm_selections_all <- readRDS("~/Data/r/WiM/data/pnrm_selections_all.rds")

pnrm_selections <- readRDS("~/Data/r/WiM/data/pnrm_selections_all.rds") |>
  filter(pnrm_year == 2026) |>
  select(pnrm_number:result) |>
  group_by(user) |>
  mutate(pnrm_selections = n()) |>
  mutate(pnrm_total_yes = sum(yes)) |>
  mutate(pnrm_total_votes = sum(total_yn)) |>
  mutate(pnrm_pct_yes = pnrm_total_yes / pnrm_total_votes) |>
  mutate(pnrm_win_pct_avg = mean(win_pct)) |>
  mutate(
    pnrm_result_yes = sum(result == "Yes"),
    pnrm_result_no = sum(result == "No")
  ) |>
  ungroup() |>
  select(Discorder = selected_by, pnrm_selections, pnrm_result_yes, pnrm_result_no,
    pnrm_total_votes, pnrm_total_yes, pnrm_pct_yes, pnrm_win_pct_avg) |>
  mutate(Discorder = str_to_lower(Discorder)) |>
  distinct(Discorder, .keep_all = TRUE)

glimpse(pnrm_selections)

pnrm_votes <-  readRDS("~/Data/r/WiM/data/pnrm_votes_all.rds") |>
  filter(pnrm_week > 104) |>
  select(Discorder = voter, pnrm_week, vote) |>
  group_by(Discorder) |>
  summarise(
    pnrm_votes_yes = sum(vote == "Y"),
    pnrm_votes_no = sum(vote == "N"),
    pnrm_votes_null = sum(vote == "NULL")) |>
  ungroup() |>
  mutate(pnrm_votes_total = pnrm_votes_yes + pnrm_votes_no) |>
  mutate(pnrm_pct_yes_votes = pnrm_votes_yes / pnrm_votes_total) |>
  mutate(pnrm_pct_voted = pnrm_votes_total / 52) |>
  mutate(Discorder = str_to_lower(Discorder)) |>
  select(Discorder, pnrm_votes_total, pnrm_pct_voted,
    pnrm_votes_yes, pnrm_votes_no, pnrm_pct_yes_votes) |>
  filter_out(Discorder == "grave")

glimpse(pnrm_votes)

pnrm_data <- pnrm_votes |>
  full_join(pnrm_selections) |>
  mutate(across(pnrm_votes_total:pnrm_win_pct_avg, ~replace_na_with(.x, 0))) |>
  mutate(Discorder = str_trim(Discorder)) |>
  mutate(Discorder = case_when(
    Discorder == "eliasnohra" ~ "elias",
    Discorder == "imitation of stipe" ~ "imitation",
    Discorder == "streetspirit" ~ "streetspirit76",
    TRUE ~Discorder)) |>
  arrange(Discorder)

glimpse(pnrm_data)

### cvc ----

cvc_1 <-  readRDS("~/Data/r/WiM/data/cvc_2026.rds")

glimpse(cvc_1)

cvc_1 |>
  count(finalists)

cvc_data <- cvc_1 |>
  select(Discorder = picker) |>
  mutate(Discorder = str_trim(Discorder)) |>
  group_by(Discorder) |>
  mutate(cvc_songs_submitted = n()) |>
  ungroup() |>
left_join(
  cvc_1 |>
    select(Discorder = picker, finalists) |>
    mutate(finalists = replace_na_with(finalists, "")) |>
    group_by(Discorder) |>
    summarise(
      cvc_winner = sum(finalists == "Winner"),
      cvc_runnerup = sum(finalists == "Runner Up") ) |>
    ungrosup()) |>
  distinct(Discorder, .keep_all = TRUE) |>
  arrange(Discorder) |>
  mutate(Discorder = ifelse(
    Discorder == "seph", "sephfromabove", Discorder))

glimpse(cvc_data)

## number of discord posts
 # imitation first day with new account was october 17, day 290
 # so 365-290 = post days, extrapolate from there for full year
discord_posts <- readxl::read_excel("data/userdata.xlsx",
  sheet = "discord_posts", na = "0") |>
  mutate(posts =  replace_na_with(posts, 0)) |>
  mutate(posts_per_day = posts / 365) |>
  mutate(posts_per_day = ifelse(
    Discorder == "imitation", posts / 76, posts_per_day)) |>
  mutate(posts = ifelse(
    Discorder == "imitation", round(posts_per_day * 365, 0), posts))

glimpse(discord_posts)

## final dataset
wrapped_df <- pnrm_data |>
  mutate(Discorder = str_trim(Discorder)) |>
  full_join(wia10_data) |>
  full_join(cvc_data) |>
  arrange(Discorder) |>
  mutate(across(pnrm_votes_total:cvc_runnerup, ~replace_na_with(.x, 0))) |>
  full_join(discord_posts) |>
  # filter to users with activity
  filter(Discorder %in%
      c("adam m", "alexcornetto", "ben.collins", "bennybradd", "beth gripps", "councillor lawman",
        "david", "elias", "fast tracker", "flint", "fremchen", "grace", "greg_l", "grumphicks",
        "hcd199", "imitation", "inkwisitive", "james", "jesper", "jilly", "john", "johnjutt37",
        "josh", "lucy", "madi", "mark", "martin giles", "marya", "mat", "mbce493", "mentaljargon",
        "mr. meow-meow", "oscar", "paul", "rossi", "seph", "sephfromabove", "skwiggo", "smabby",
        "snappy", "steve", "streetspirit76", "syduck", "tiresias", "vaughanography")) |>
  # get rid of spaces in usernames for URL stability
  mutate(Discorder = case_when(
    Discorder == 'adam m' ~ 'adam_m',
    Discorder == 'beth gripps' ~ 'beth_gripps',
    Discorder == 'councillor lawman' ~ 'councillor_lawman',
    Discorder == 'fast tracker' ~ 'fast_tracker',
    Discorder == 'martin giles' ~ 'martin_giles',
    Discorder == 'mr. meow-meow' ~ 'mr_meow_meow',
    TRUE ~ Discorder)) |>
  # display names in wrapped html
  mutate(display_name = case_when(
    Discorder == 'adam_m' ~ 'Adam',
    Discorder == 'alexcornetto' ~ 'Alex',
    Discorder == 'ben.collins' ~ 'Ben',
    Discorder == 'bennybradd' ~ 'Benny',
    Discorder == 'beth_gripps' ~ 'Beth',
    Discorder == 'councillor_lawman' ~ 'Councillor Lawman',
    Discorder == 'david' ~ 'David',
    Discorder == 'elias' ~ 'Elias',
    Discorder == 'fast_tracker' ~ 'Nathan',
    Discorder == 'flint' ~ 'Flint',
    Discorder == 'fremchen' ~ 'Fremchen',
    Discorder == 'grace' ~ 'Grace',
    Discorder == 'greg_l' ~ 'Greg',
    Discorder == 'grumphicks' ~ 'Grumphicks',
    Discorder == 'hcd199' ~ 'hcd199',
    Discorder == 'imitation' ~ 'Imitation/Luke…',
    Discorder == 'inkwisitive' ~ 'Iinkwisitive',
    Discorder == 'james' ~ 'James',
    Discorder == 'jesper' ~ 'Jesper',
    Discorder == 'jilly' ~ 'Jilly',
    Discorder == 'john' ~ 'John',
    Discorder == 'johnjutt37' ~ 'John',
    Discorder == 'josh' ~ 'Josh',
    Discorder == 'lucy' ~ 'Lucy',
    Discorder == 'madi' ~ 'Madi',
    Discorder == 'mark' ~ 'Mark',
    Discorder == 'martin_giles' ~ 'Martin',
    Discorder == 'marya' ~ 'Marya',
    Discorder == 'mat' ~ 'Mat',
    Discorder == 'mbce493' ~ 'mbce493',
    Discorder == 'mentaljargon' ~ 'MJ',
    Discorder == 'mr_meow_meow' ~ 'mr. meow-meow',
    Discorder == 'oscar' ~ 'Oscar',
    Discorder == 'paul' ~ 'Paul',
    Discorder == 'rossi' ~ 'Rossi',
    Discorder == 'sephfromabove' ~ 'Seph',
    Discorder == 'skwiggo' ~ 'Skwiggo',
    Discorder == 'smabby' ~ 'Smabby',
    Discorder == 'snappy' ~ 'Snappy',
    Discorder == 'steve' ~ 'Steve',
    Discorder == 'streetspirit76' ~ 'streetspirit76',
    Discorder == 'syduck' ~ 'Syduck',
    Discorder == 'tiresias' ~ 'Tiresias',
    Discorder == 'vaughanography' ~ 'Vaughan/PG',
    TRUE ~ Discorder))

glimpse(wrapped_df)
names(wrapped_df)

saveRDS(wrapped_df, "data/wrapped_df.rds")

# test df for prototyping
wrapped_df_test <- wrapped_df |>
  filter(Discorder %in% c("jesper", "marya", "greg_l"))

glimpse(wrapped_df_test)

saveRDS(wrapped_df_test, "data/wrapped_df_test.rds")

source("scripts/render_reports.R")

# c("adam m", "alexcornetto", "ben.collins", "bennybradd", "beth gripps", "councillor lawman",
#   "david", "elias", "fast tracker", "flint", "fremchen", "grace", "greg_l", "grumphicks",
#   "hcd199", "imitation", "inkwisitive", "james", "jesper", "jilly", "john", "johnjutt37",
#   "josh", "lucy", "madi", "mark", "martin giles", "marya", "mat", "mbce493", "mentaljargon",
#   "mr. meow-meow", "oscar", "paul", "rossi", "seph", "sephfromabove", "skwiggo", "smabby",
#   "snappy", "steve", "streetspirit76", "syduck", "tiresias", "vaughanography")

wrapped_df |>
  select(Discorder) |>
  write_csv("data/usernames.csv")
