---
name: pandas-pro
description: Use for pandas data cleaning, reshaping, joins, group-by, time series and memory or speed problems.
license: MIT
---

# Pandas

## pandas 3.0 (January 2026) changed behaviour

Upgrade through 2.3 first and clear its warnings.

- **Copy-on-Write is always on.** Every indexing result behaves as a copy, so chained assignment (`df[mask]["y"] = 1`, `df["a"][0] = 1`) never changes `df`; it warns, it does not raise. Write `df.loc[mask, "y"] = 1`. `SettingWithCopyWarning` is gone and defensive `.copy()` calls are unnecessary.
- **Strings default to the `str` dtype**, not `object`. `dtype == object` checks and `select_dtypes(include="object")` miss string columns; assigning a non-string into one raises. The missing value is `NaN`.
- **Datetimes are no longer nanosecond by default:** parsed strings give microsecond resolution, so integer conversions of timestamps change by a factor of 1000.
- Time zones default to `zoneinfo`; `pytz` is no longer installed.

## Traps

- Pass `validate=` to `merge` so a duplicate key fails instead of multiplying rows.
- `groupby` drops null keys unless `dropna=False`.
