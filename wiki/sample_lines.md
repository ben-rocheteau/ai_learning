# `sample_lines`

**Internal helper** · defined in [load_data.R](File-load_data) ([`1_Data_Cleaning/1_Functions/load_data.R`](https://github.com/ben-rocheteau/ai_learning/blob/main/1_Data_Cleaning/1_Functions/load_data.R#L33))

Seeded random sample of lines from a (gzipped) text file, without loading the whole file.

## Usage

```r
sample_lines(path, n, seed, chunk = 100000L)
```

## Arguments

| Argument | Description |
|---|---|
| `path` | File to read, e.g. a `.jsonl.gz` file. |
| `n` | Number of lines to keep (all lines if the file is shorter). |
| `seed` | Random seed: the same seed and file always give the same lines. |
| `chunk` | Lines read at a time; only affects memory use. |

## Value

`list(lines, line_numbers)`: the chosen lines, in file order, and their line numbers (1 = first line).

## Details

Makes two passes over the file: the first counts the lines, the second keeps the chosen ones. Memory use stays small even for multi-GB Amazon categories.

## Example

```r
s <- sample_lines(amazon_path("All_Beauty", "reviews"), n = 100, seed = 42)
length(s$lines)
```

## Related

- **Calls:** [`.check_file`](check_file)
- **Called by:** [`load_raw_dataset`](load_raw_dataset)
