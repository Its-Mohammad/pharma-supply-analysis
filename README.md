# Iran Pharmaceutical Supply Analysis (1401–1402)

This project uses PostgreSQL and Power BI to compare pharmaceutical supply in Iran in Solar Hijri years 1401 and 1402. The [source workbook](https://infopharma.ir/wp-content/uploads/2025/04/Amarnameh-1400-1403.xlsx) was obtained from Infopharma and covers 1400–1403. Reported supply quantities and nominal rial values serve as proxies for the sales measures requested in the assignment.

## Approach

- Imported source records into a text-based staging table, then loaded three related tables: `suppliers`, `drugs`, and `supply`. Each supply record links to a drug, which links to its supplier.
- Stripped thousands separators from numeric fields and converted blanks and dashes to null before type conversion. Kept registration dates in their source text format.
- Used SQL to aggregate annual totals and select the ten suppliers with the highest 1402 supply value. Power BI shows both years for this same set of suppliers in the same order, with changes available on hover. The queries use zero when a supplier has no 1401 value in Q4 or no 1401 quantity in Q5.

## Results

| Measure | 1401 | 1402 | Change |
| --- | ---: | ---: | ---: |
| Supply value (trillion IRR, rounded) | 925 | 1,439 | +55.6% |
| Supply volume (source units) | 60,963,278,664 | 61,521,647,653 | +0.9% |

## Power BI report

Open [Pharma-Final.pbix](Pharma-Final.pbix) in Power BI Desktop, or view the screenshots.

- [Supply Overview](screenshots/supply-overview.webp) covers Q1–Q3.
- [Supplier Performance](screenshots/supplier-performance.webp) covers Q4–Q5.

## Data limitations

- **Q6–Q7 · Distributors.** The source identifies suppliers. Distributor-level results require distributor identifiers tied to the underlying records.
- **Q8–Q9 · ATC.** The supply workbook lacks ATC codes. A supplementary drug list was investigated, but a mapping validated for the 1401–1402 records was unavailable. ATC results were omitted.
- **Q10 · OTC.** The source lacks an OTC/Rx flag. To classify products, join them to an Iranian regulatory list that records dispensing status for the analysis years. Match on a stable product identifier, review ambiguous matches, retain unmatched products as unknown, and report mapping coverage alongside the OTC/Rx totals.

## Use of AI

I used ChatGPT to write the SQL statements that clean and load the data from the staging table into PostgreSQL. ChatGPT also refined the layout and visual styling of both Power BI report pages.

## Restore the database

The repository root contains [pharma_dump.sql](pharma_dump.sql), a plain-text PostgreSQL dump with the table definitions and their loaded data. Use PostgreSQL 19 to restore the dump. Run these commands from the repository root against an empty database. Create it first if needed.
Dump شامل داده‌های ۱۴۰۰ تا ۱۴۰۳ است و تحلیل روی ۱۴۰۱ و ۱۴۰۲ انجام شده.

```sh
createdb -h localhost -p 5433 -U postgres pharma
psql -X -h localhost -p 5433 -U postgres -d pharma -v ON_ERROR_STOP=1 --single-transaction -f pharma_dump.sql
```

Adjust the host and port for your installation. The dump preserves object ownership, so these commands use the original owner role, `postgres`. Enter your database password at the PostgreSQL prompt if requested. After restoring, run [questions.sql](questions.sql) if you want to reproduce the SQL results. To refresh [Pharma-Final.pbix](Pharma-Final.pbix) in Power BI Desktop, update its PostgreSQL connection to point to the restored database. The report uses `localhost:5433` and database `pharma` by default.

## Rebuild from source data

Run the setup section of [creating_database.sql](creating_database.sql) through the creation of `staging` in a fresh PostgreSQL database. Import the source CSV using the column order in the script, then run the rest of the script. The dump already contains the loaded data.
