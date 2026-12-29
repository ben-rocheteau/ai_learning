# `prompter.R`

Source: [`2_AIPrompter/1_Functions/prompter.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/prompter.R)

Step 2: the priming / prompt 1 / prompt 2 workflow over a data frame, in single or batch mode.

## Functions

| Function | Description |
|---|---|
| [`prompter_prompts`](prompter_prompts) | Bundles the priming message and the two per-row prompts. |
| [`.ap_placeholders`](ap_placeholders) *(internal)* | Lists the `[column]` placeholders in a prompt. |
| [`.ap_fill`](ap_fill) *(internal)* | Replaces each `[column]` in a prompt with that column's value for one row. |
| [`.ap_msg`](ap_msg) *(internal)* | Creates one conversation message. |
| [`extract_probability`](extract_probability) | Pulls a probability out of each reply: the first number from 0 to 100. |
| [`.ap_bind`](ap_bind) *(internal)* | Stacks two data frames even when their columns differ. |
| [`run_prompter`](run_prompter) | Step 2: runs the priming / prompt 1 / prompt 2 conversation over every row of a data frame and saves the replies. |
| [`prompt_one`](prompt_one) | Runs the conversation for a single observation, e.g. to test prompts. |
| [`run_models`](run_models) | Runs the same rows and prompts on several models, one after another or all at once, one run each. |
| [`.ap_run_job`](ap_run_job) *(internal)* | Runs one model's share of [`run_models`](run_models). |
