# `build_dataset.R`

Source: [`1_Data_Cleaning/build_dataset.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/build_dataset.R)

**Step 1.** Builds one clean dataset: downloads the raw data, takes a seeded sample, cleans it, has
an LLM rewrite each review into `transformed_review`, and saves the result for step 2.

## How to run

1. Set `GEMINI_API_KEY` in `config/api_keys.env` (see [Configuration](Configuration#api-keys)).
2. Set `DATASET` in `config/settings.R` (created from the template on the first run; see
   [Configuration](Configuration#your-settings)).
3. Open `1_Data_Cleaning/build_dataset.R` and click **Source** in RStudio. Don't edit the script.

From a terminal (from any folder), optionally with another settings file:

```bash
Rscript 1_Data_Cleaning/build_dataset.R
```

```bash
Rscript 1_Data_Cleaning/build_dataset.R config/settings_big.R
```

To look at the result afterwards: `View(clean)`, or later `View(load_clean_data("amazon_All_Beauty"))`.

If it stops (quota, rate limits, Ctrl+C), run it again: rows already rewritten with the same
settings are kept, and only the rest are sent.

## Settings

In `config/settings.R`:

| Setting | Default | Meaning |
|---|---|---|
| `DATASET` | `"amazon_All_Beauty"` | `"imdb"` or any `"amazon_<Category>"`. |
| `N_ROWS` | `NULL` | Sample size; `NULL` uses the dataset's `n_rows` in `config/datasets.R` (1,000). Changing it rebuilds the dataset with a different sample. |
| `REWRITER` | Gemini `gemini-flash-lite-latest`, temperature 0, seed 42, 8,192 max tokens | Model that rewrites the reviews. `llm_provider("mock")` is a free dry run; `NULL` skips the rewrite. |
| `REWRITE_INSTRUCTIONS` | paraphrase, same meaning, sentiment, facts and length | What the model does to each review. |
| `BATCH_SIZE` | `20` | Reviews per request. |

Columns kept, the high-rating rule, sample size and seed are set per dataset in
[`config/datasets.R`](Configuration#datasets).

## What it does

1. **Download:** if `0_Data/0_Raw_Data/` doesn't have the raw file yet, downloads it
   ([`download_amazon`](download_amazon), reviews only, or [`download_imdb`](download_imdb)).
2. **Sample:** reads a seeded random sample with [`load_raw_dataset`](load_raw_dataset). Each row
   gets an `id`: its position in the raw file, so it stays the same however you sample.
3. **Clean:** [`clean_reviews`](clean_reviews) keeps and renames the configured columns, strips HTML,
   and drops empty or duplicate reviews and missing ratings. It adds `rating_class`: `"high"` when the
   rating is above 2.5 stars (3, 4 or 5; positive for IMDB), otherwise `"low"`. The sample is then
   trimmed to `n_rows`.
4. **Rewrite:** [`rewrite_reviews`](rewrite_reviews) sends `BATCH_SIZE` reviews per request and asks
   for a JSON reply. Batches with a bad reply are split in half and retried. Progress is saved after
   every request to `0_Data/1_Clean_Data/{dataset}_rewrite_progress.arrow`.
5. **Save:** `0_Data/1_Clean_Data/{dataset}.arrow`, with the dataset, sample size, seed, model and
   instructions stored in the file ([`read_arrow_metadata`](read_arrow_metadata) reads them).

## Files produced

| File | Contents |
|---|---|
| `0_Data/0_Raw_Data/{dataset}.{csv,jsonl.gz}` | Raw download. |
| `0_Data/1_Clean_Data/{dataset}.arrow` | Clean dataset: `id`, the kept columns, `transformed_review`. |
| `0_Data/1_Clean_Data/{dataset}_rewrite_progress.arrow` | Only while a rewrite is unfinished. |
| `0_Data/3_Logs/log_build_{dataset}.txt` | Settings, token counts, and why it stopped if it did. |

## Cost

The rewrite is one request per `BATCH_SIZE` reviews: about 50 requests for the default 1,000 rows.
With Gemini Flash-Lite this usually fits in the free tier, or costs a few cents on a paid plan.
Larger samples or categories cost proportionally more; check current
[prices](https://ai.google.dev/gemini-api/docs/pricing) and
[rate limits](https://ai.google.dev/gemini-api/docs/rate-limits).

## How it finds the repo

Like [setup_data.R](Script-setup_data#how-it-finds-the-repo). It loads the helpers from both
`1_Data_Cleaning/1_Functions/` and `2_AIPrompter/1_Functions/`, since the rewrite uses the LLM code.
