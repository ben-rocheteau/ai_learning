# `build_stratified_dataset.R`

Source: [`1_Data_Cleaning/build_stratified_dataset.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/build_stratified_dataset.R)

**Step 1, alternative to [build_dataset.R](Script-build_dataset).** Builds a *stratified* clean
dataset (by star rating, by default) from one or more raw datasets, instead of a simple random
sample. By default the rows are split between strata with a **Neyman allocation** on the first
guesses of an earlier run: strata where the models' answers vary more (on the test run, 2 and 3
stars) get more rows. Each row gets a `weight`, so step 3 can still report figures for the
population.

## How to run

1. Run step 2 once on an ordinary dataset first (the pilot), e.g. the $10 test run `"test"`
   on `amazon_All_Beauty`.
2. Set the `STRAT_*` settings in `config/settings.R` (see below). Keys and the rewrite model are
   the same as for `build_dataset.R`.
3. Open `1_Data_Cleaning/build_stratified_dataset.R` and click **Source** in RStudio, or:

```bash
Rscript 1_Data_Cleaning/build_stratified_dataset.R
```

4. To use it in steps 2 and 3, set `DATASET <- STRAT_NAME` (e.g. `"beauty_stratified"`).

The script prints the allocation before rewriting, and stores it in the file and the build log.
If the rewrite stops, run it again: the sample is the same (same seed) and finished rows are kept.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `STRAT_NAME` | `"beauty_stratified"` | Name of the new dataset; must not be a raw dataset's name. |
| `STRAT_SOURCES` | `c("amazon_All_Beauty")` | One or more raw datasets to draw from, e.g. `c("amazon_All_Beauty", "amazon_Software")`. Missing ones are downloaded. |
| `STRAT_N` | `1000` | Rows in the sample. |
| `STRAT_ALLOCATION` | `"neyman"` | `"neyman"`, `"proportional"` (like a random sample), `"equal"`, or your own counts, e.g. ``c(`1` = 100, `2` = 300, `3` = 300, `4` = 150, `5` = 150)``. |
| `STRAT_MEASURE` | `"first"` | What Neyman uses from the pilot: the spread of the `"first"` guess, `"first_error"` (its squared error), `"second"` or `"second_error"`. |
| `STRAT_PILOT` | `list(run_id = "test", dataset = "amazon_All_Beauty")` | The earlier step 2 run, and the dataset it ran on. Every model's results are used. |
| `STRAT_BY` | `"rating"` | Column defining the strata. |
| `STRAT_BY_SOURCE` | `FALSE` | `TRUE`: separate strata for each source (`"amazon_Software \| 3"`); each uses the pilot's spread for its star rating. |
| `STRAT_MIN` | `30` | At least this many rows per stratum. |
| `STRAT_POOL` | `20000` | Rows read from each raw dataset to sample from. A stratum can't get more rows than the pool has. |
| `STRAT_SEED` | `42` | For the pools and the sample. |

## What it does

1. **Pools:** reads a seeded sample of `STRAT_POOL` rows from each source with
   [`load_raw_dataset`](load_raw_dataset), and cleans it with [`clean_reviews`](clean_reviews).
   Ids become `{source}:{row in the raw file}`, so they stay unique across sources.
2. **Population shares:** each pool row stands for (rows in its raw file / rows read), so a
   bigger category counts for more. A stratum's share W_h is its total.
3. **Spreads:** [`pilot_spread`](pilot_spread) computes, for each star rating, the standard
   deviation S_h of the measure in the pilot, pooling the models (square root of their average
   variance).
4. **Allocation:** [`allocate_strata`](allocate_strata) gives stratum h a share of the sample
   proportional to W_h × S_h (Neyman), keeping at least `STRAT_MIN` rows per stratum and no more
   than the pool has, then rounds so the total is exactly `STRAT_N`.
5. **Sample and weights:** draws that many rows from each stratum, and adds `source`, `stratum`
   and `weight` = W_h / (n_h / n), which averages 1.
6. **Rewrite and save:** as in [build_dataset.R](Script-build_dataset), to
   `0_Data/1_Clean_Data/{STRAT_NAME}.arrow`.

## On the test run

With the test run's first guesses, the spread is about 12 points on 1- and 5-star reviews, 19–20 on
2 and 4, and 30 on 3. With All_Beauty's star shares from that run, 1,000 rows split as:

| Stars | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Random sample | 147 | 50 | 90 | 115 | 598 |
| Neyman, first guess | 120 | 68 | 192 | 153 | 467 |

The script prints the exact split, since the shares come from the pool it reads.

## Reading the results

[analyze_results.R](Script-analyze_results) picks up the `weight` column of `DATASET`, so the
overall measures in `summary.csv` describe the population. `by_stars.csv` gives the same
measures for each star rating, unweighted (all rows in a star have the same weight); this is
where the extra 2- and 3-star rows pay off.

Neyman makes *population* averages as precise as possible for a fixed sample. If what you
want is a precise result *for each star*, an `"equal"` allocation, or your own counts, may suit
better.
