**[Home](Home)** · [Configuration](Configuration) · [All functions](Functions)

**Scripts you run**

- [build_dataset.R](Script-build_dataset) (step 1)
- [build_stratified_dataset.R](Script-build_stratified_dataset) (step 1, stratified)
- [run_prompter.R](Script-run_prompter) (step 2)
- [analyze_results.R](Script-analyze_results) (step 3)
- [setup_data.R](Script-setup_data) (bulk downloads)

**Step 1: data cleaning**

<details><summary>clean_data.R</summary>

- [File overview](File-clean_data)
- [`clean_reviews`](clean_reviews)
- [`add_rating_class`](add_rating_class)
- [`.rewrite_batch`](rewrite_batch)
- [`rewrite_reviews`](rewrite_reviews)
- [`build_dataset`](build_dataset)
- [`.rewrite_and_save`](rewrite_and_save)

</details>

<details><summary>config.R</summary>

- [File overview](File-config)
- [`amazon_url`](amazon_url)
- [`amazon_path`](amazon_path)

</details>

<details><summary>download_amazon_reviews.R</summary>

- [File overview](File-download_amazon_reviews)
- [`download_amazon`](download_amazon)
- [`amazon_status`](amazon_status)
- [`print_status_table`](print_status_table)
- [`parse_selection`](parse_selection)
- [`amazon_select`](amazon_select)
- [`download_amazon_interactive`](download_amazon_interactive)

</details>

<details><summary>download_imdb.R</summary>

- [File overview](File-download_imdb)
- [`kaggle_handle`](kaggle_handle)
- [`download_imdb`](download_imdb)

</details>

<details><summary>load_data.R</summary>

- [File overview](File-load_data)
- [`.check_file`](check_file)
- [`read_jsonl_gz`](read_jsonl_gz)
- [`sample_lines`](sample_lines)
- [`dataset_spec`](dataset_spec)
- [`raw_path`](raw_path)
- [`load_raw_dataset`](load_raw_dataset)
- [`load_amazon_reviews`](load_amazon_reviews)
- [`load_amazon_meta`](load_amazon_meta)
- [`load_imdb`](load_imdb)
- [`clean_path`](clean_path)
- [`load_clean_data`](load_clean_data)

</details>

<details><summary>stratified.R</summary>

- [File overview](File-stratified)
- [`pilot_spread`](pilot_spread)
- [`.strat_label`](strat_label)
- [`allocate_strata`](allocate_strata)
- [`build_stratified_dataset`](build_stratified_dataset)

</details>

<details><summary>utils.R</summary>

- [File overview](File-utils)
- [`%||%`](null-default-operator)
- [`check_packages`](check_packages)
- [`human_size`](human_size)
- [`remote_sizes`](remote_sizes)
- [`download_file`](download_file)
- [`can_prompt`](can_prompt)
- [`ask`](ask)
- [`parse_args`](parse_args)
- [`flag`](flag)
- [`category_arg`](category_arg)

</details>


**Step 2: AI prompter**

<details><summary>config.R</summary>

- [File overview](File-config-prompter)
- [`load_settings`](load_settings)

</details>

<details><summary>llm_call.R</summary>

- [File overview](File-llm_call)
- [`.ap_condition`](ap_condition)
- [`.ap_request`](ap_request)
- [`llm_chat`](llm_chat)

</details>

<details><summary>output.R</summary>

- [File overview](File-output)
- [`results_path`](results_path)
- [`log_path`](log_path)
- [`.ap_ipc_write`](ap_ipc_write)
- [`.ap_ipc_read`](ap_ipc_read)
- [`read_arrow`](read_arrow)
- [`write_arrow`](write_arrow)
- [`read_arrow_metadata`](read_arrow_metadata)
- [`read_results`](read_results)
- [`write_results`](write_results)
- [`.ap_transcript`](ap_transcript)
- [`.ap_log`](ap_log)
- [`.ap_format_settings`](ap_format_settings)

</details>

<details><summary>prompter.R</summary>

- [File overview](File-prompter)
- [`prompter_prompts`](prompter_prompts)
- [`.ap_placeholders`](ap_placeholders)
- [`.ap_fill`](ap_fill)
- [`.ap_msg`](ap_msg)
- [`extract_probability`](extract_probability)
- [`.ap_bind`](ap_bind)
- [`run_prompter`](run_prompter)
- [`prompt_one`](prompt_one)
- [`run_models`](run_models)
- [`.ap_run_job`](ap_run_job)

</details>

<details><summary>providers.R</summary>

- [File overview](File-providers)
- [`llm_provider`](llm_provider)
- [`.ap_effort`](ap_effort)
- [`print.llm_provider`](print_llm_provider)
- [`.ap_compact`](ap_compact)
- [`.ap_build_request`](ap_build_request)
- [`.ap_parse_response`](ap_parse_response)
- [`.ap_mock_reply`](ap_mock_reply)
- [`.ap_classify_error`](ap_classify_error)

</details>


**Step 3: analysis**

<details><summary>analysis.R</summary>

- [File overview](File-analysis)
- [`auc`](auc)
- [`.wmean`](wmean)
- [`.wmedian`](wmedian)
- [`update_weight`](update_weight)
- [`analysis_rows`](analysis_rows)
- [`summarise_model`](summarise_model)
- [`analyse_runs`](analyse_runs)
- [`.an_png`](an_png)
- [`.an_grid`](an_grid)
- [`plot_first_vs_second`](plot_first_vs_second)
- [`plot_measures`](plot_measures)
- [`plot_by_stars`](plot_by_stars)

</details>


