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
| [`run_prompter`](run_prompter) | Step 2: runs the priming / prompt 1 / prompt 2 conversation over every row of a data frame and saves the replies. |
| [`prompt_one`](prompt_one) | Runs the conversation for a single observation, e.g. to test prompts. |
