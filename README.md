# E-Commerce Sales & Customer Analytics

Raw messy data → Python audit and cleaning → PostgreSQL → SQL analysis → Power BI dashboard.
Data synthetic hai (practice/portfolio ke liye).

## Folder
| Path | Kya hai |
|---|---|
| BRD.md | Requirements aur business questions |
| data/raw, data/cleaned | Ganda aur saaf data |
| notebooks/audit_and_cleaning.ipynb | Audit, cleaning, validation, database load |
| reports/ | Audit reports (before / after) |
| sql/01_schema.sql, 02_business_questions.sql | Tables aur 15 solutions |
| powerbi/ECommerce.pbip | Dashboard project (3 pages) |
| INSIGHTS.md | Main findings |

## Kaise chalayein
1. **pgAdmin 4:** `CREATE DATABASE ecommerce_db;`
2. **Jupyter:** `pip install pandas sqlalchemy psycopg2-binary`, phir `notebooks/audit_and_cleaning.ipynb` ko Run All. Password puchega.
3. **pgAdmin 4:** `sql/02_business_questions.sql` kholo; pehle `CREATE VIEW` chalao, phir ek-ek query.
4. **Power BI Desktop (latest):**
   - File > Options > Preview features mein, agar dikhein, to ye on karo: Power BI Project (.pbip), TMDL format, enhanced report format (PBIR). Phir restart.
   - `powerbi/ECommerce.pbip` kholo.
   - Server/database alag ho to Transform data > Edit parameters.
   - **Refresh** dabao (pehli baar visuals khali dikhenge). Database login do; encryption warning aaye to local server ke liye unencrypted allow karo.
   - File > Save as > `.pbix`.

## Dashboard check (bina kisi slicer ke)
Revenue ₹3,59,47,355 | Profit ₹1,21,64,745 | Delivered Orders 7,688 | AOV ₹4,676 | Repeat Rate 80.95%
(Number format ki grouping tumhare system settings par alag dikh sakti hai.)
