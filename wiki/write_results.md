# `write_results`

**Main function** · defined in [output.R](File-output) ([`2_AIPrompter/1_Functions/output.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/2_AIPrompter/1_Functions/output.R#L61))

Exports results in another format, chosen by the file extension.

## Usage

```r
write_results(results, file)
```

## Arguments

| Argument | Description |
|---|---|
| `results` | Results data frame. |
| `file` | Output path; folders are created. |

## Value

`file`, invisibly.

## Details

| Extension | Format |
|---|---|
| `.csv` | spreadsheet-friendly |
| `.rds` | R's own format (exact types) |
| `.txt`, `.md` | readable transcript, one block per row |
| `.arrow`, `.feather`, `.parquet` | columnar formats for R, Python and others |

## Example

```r
res <- read_results("amazon_beauty_claude_v1")
write_results(res, "0_Data/2_Outputs/amazon_beauty_claude_v1.csv")
write_results(res, "0_Data/2_Outputs/amazon_beauty_claude_v1.txt")
```

## Related

- **Calls:** [`.ap_transcript`](ap_transcript), [`.ap_ipc_write`](ap_ipc_write)
- **Called by:** no other function (you call it directly)
