# `analysis.R`

Source: [`3_Analysis/1_Functions/analysis.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/3_Analysis/1_Functions/analysis.R)

Step 3: measures how good each model's first guess is and how far its second guess moves toward what it was told; saves a summary table and charts.

## Functions

| Function | Description |
|---|---|
| [`auc`](auc) | Area under the ROC curve: how well a score ranks positives above negatives. |
| [`.wmean`](wmean) *(internal)* | Weighted mean, ignoring NAs. |
| [`.wmedian`](wmedian) *(internal)* | Weighted median, ignoring NAs. |
| [`update_weight`](update_weight) | How much of the way toward what it was told the second guess moved. |
| [`analysis_rows`](analysis_rows) | Reads one run's results and tidies them for analysis. |
| [`summarise_model`](summarise_model) | One row of measures for one model. |
| [`analyse_runs`](analyse_runs) | Analyses several runs, prints a summary and saves tables and charts. |
| [`.an_png`](an_png) *(internal)* | Opens a PNG file with the charts' shared style. |
| [`.an_grid`](an_grid) *(internal)* | Draws light grid lines. |
| [`plot_first_vs_second`](plot_first_vs_second) | Chart: each model's first guess against its second, coloured by what it was told. |
| [`plot_measures`](plot_measures) | Chart: ranking, accuracy and updating for all models side by side. |
| [`plot_by_stars`](plot_by_stars) | Chart: each model's average first guess for each star rating. |
