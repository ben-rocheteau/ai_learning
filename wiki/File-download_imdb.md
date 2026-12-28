# `download_imdb.R`

Source: [`1_Data_Cleaning/1_Functions/download_imdb.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/download_imdb.R)

Downloads the IMDB 50K movie reviews dataset from Kaggle.

## Functions

| Function | Description |
|---|---|
| [`kaggle_handle`](kaggle_handle) *(internal)* | Creates a `curl` handle carrying your Kaggle credentials, if any are set. |
| [`download_imdb`](download_imdb) | Downloads the IMDB 50K movie reviews from Kaggle to `0_Data/0_Raw_Data/imdb.csv`. |
