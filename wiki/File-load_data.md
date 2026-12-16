# `load_data.R`

Source: [`1_Data_Cleaning/1_Functions/load_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/load_data.R)

Loads raw and clean datasets into data frames, including seeded random samples.

## Functions

| Function | Description |
|---|---|
| [`.check_file`](check_file) *(internal)* | Stops with a helpful message if a data file is missing. |
| [`read_jsonl_gz`](read_jsonl_gz) *(internal)* | Reads a gzipped JSON Lines file into a data frame. |
| [`sample_lines`](sample_lines) *(internal)* | Seeded random sample of lines from a (gzipped) text file, without loading the whole file. |
| [`dataset_spec`](dataset_spec) *(internal)* | Looks up the definition in `config/datasets.R` that a dataset name uses. |
| [`raw_path`](raw_path) *(internal)* | Path of a dataset's raw file in `0_Data/0_Raw_Data/`. |
| [`load_raw_dataset`](load_raw_dataset) | Loads a dataset's raw file, optionally as a seeded random sample, with a stable `id` column. |
| [`load_amazon_reviews`](load_amazon_reviews) | Loads the first rows (or all) of one category's raw Amazon reviews file, without cleaning or sampling. |
| [`load_amazon_meta`](load_amazon_meta) | Loads one category's raw Amazon item metadata (only present if you downloaded the metadata part). |
| [`load_imdb`](load_imdb) | Loads the raw IMDB 50K movie reviews. |
| [`clean_path`](clean_path) *(internal)* | Path of a dataset's clean file. |
| [`load_clean_data`](load_clean_data) | Loads a clean dataset made by [build_dataset.R](Script-build_dataset). This is the usual input for the prompter. |
