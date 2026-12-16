# Iran Pharmaceutical Supply Analysis (1401–1402)

I used PostgreSQL and Power BI to look at how Iran’s pharmaceutical supply changed between 1401 and 1402 in the Solar Hijri calendar. The assignment asked about sales, so I used reported supply quantities and nominal rial values as proxies. [Infopharma’s source workbook covers 1400–1403.](https://infopharma.ir/wp-content/uploads/2025/04/Amarnameh-1400-1403.xlsx)

## How I worked with the data

I imported the source data into a staging table as text. Before converting the numeric fields, I removed thousands separators and treated blanks and dashes as missing values. I kept registration dates in the format used by the source.

I loaded the cleaned data into three related tables. Each row in `supply` points to a record in `drugs`, which in turn points to a record in `suppliers`.

I used SQL to calculate yearly totals and identify the ten suppliers with the highest supply value in 1402. The report compares those same suppliers in the same order across both years. Hover over the charts to see the change. Q4 uses zero when a supplier has no recorded supply value in 1401. Q5 does the same for missing 1401 quantities.

## Results

| Measure | 1401 | 1402 | Change |
| --- | ---: | ---: | ---: |
| Supply value (trillion IRR, rounded) | 925 | 1,439 | +55.6% |
| Supply volume (source units) | 60,963,278,664 | 61,521,647,653 | +0.9% |

## Power BI report

Open the report in Power BI Desktop or use the screenshots to see each page. [Download Pharma-Final.pbix](Pharma-Final.pbix)

- Q1–Q3 cover the year-to-year totals and changes. [Supply Overview screenshot](screenshots/supply-overview.webp)
- Q4–Q5 show value and volume for those ten suppliers. [Supplier Performance screenshot](screenshots/supplier-performance.webp)

## Data limitations

- **Q6–Q7 · Distributors.** The workbook identifies suppliers. A distributor breakdown would need distributor IDs that can be linked to the supply records.
- **Q8–Q9 · ATC.** The workbook leaves out ATC codes. An ATC breakdown needs a verified match to a separate drug list. I reviewed one list and couldn’t verify a match for the 1401–1402 records.
- **Q10 · OTC.** The workbook leaves out dispensing status. To compare OTC and prescription-only products, match the records to an Iranian regulatory list that covers the analysis years. Use a stable product ID, review unclear matches, and keep unmatched records marked as unknown. Include the share of records you were able to match when reporting the totals.

## Use of AI

I used ChatGPT to write the SQL statements that clean and load the data from the staging table into PostgreSQL. ChatGPT also refined the layout and visual styling of both Power BI report pages.

## Restore the database

The table definitions and their data are in the plain SQL dump. [pharma_dump.sql](pharma_dump.sql)

Dump شامل داده‌های ۱۴۰۰ تا ۱۴۰۳ است و تحلیل روی ۱۴۰۱ و ۱۴۰۲ انجام شده.

Use PostgreSQL 19 and run these commands from the repository root. If you already have an empty `pharma` database, skip the first command.

```sh
createdb -h localhost -p 5433 -U postgres pharma
psql -X -h localhost -p 5433 -U postgres -d pharma -v ON_ERROR_STOP=1 --single-transaction -f pharma_dump.sql
```

Change the host and port to match your setup. The commands use `postgres` because that role owns the objects in the dump. Enter your database password at the PostgreSQL prompt if asked.

Once the restore finishes, you can rerun the analysis queries. [questions.sql](questions.sql)

To refresh the report, update its PostgreSQL connection in Power BI Desktop. By default, it points to `localhost:5433` and the `pharma` database.

## Rebuild from source data

Start with a fresh PostgreSQL database and run the setup script through the creation of `staging`. Import the source CSV using the column order in the script, then run the rest of the script. You can skip these steps if you restored the dump. [creating_database.sql](creating_database.sql)
