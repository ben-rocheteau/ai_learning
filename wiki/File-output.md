# `output.R`

Source: [`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R)

Reading and writing `.arrow` files, results, exports and logs.

## Functions

| Function | Description |
|---|---|
| [`results_path`](results_path) *(internal)* | Path of a run's results file. |
| [`log_path`](log_path) *(internal)* | Path of a run's log file. |
| [`.ap_ipc_write`](ap_ipc_write) *(internal)* | Writes an `.arrow` file with whichever function the installed `arrow` version provides. |
| [`.ap_ipc_read`](ap_ipc_read) *(internal)* | Reads an `.arrow` file with whichever function the installed `arrow` version provides. |
| [`read_arrow`](read_arrow) | Reads any `.arrow` file into a data frame. |
| [`write_arrow`](write_arrow) | Saves a data frame as a compressed `.arrow` file, with optional settings stored inside it. |
| [`read_arrow_metadata`](read_arrow_metadata) | Reads the settings stored in an `.arrow` file by [`write_arrow`](write_arrow). |
| [`read_results`](read_results) | Loads the results of a run. |
| [`write_results`](write_results) | Exports results in another format, chosen by the file extension. |
| [`.ap_transcript`](ap_transcript) *(internal)* | Formats results as a readable transcript. |
| [`.ap_log`](ap_log) *(internal)* | Appends time-stamped lines to a log file. |
| [`.ap_format_settings`](ap_format_settings) *(internal)* | Formats a list of settings as readable `name: value` lines for the logs. |
