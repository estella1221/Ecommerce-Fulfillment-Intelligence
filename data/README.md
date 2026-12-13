# Source and scope

[Olist, Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle. The download step checks the ZIP SHA-256 in [run.sh](../scripts/run.sh). If Kaggle requests authentication, use its download page and extract the original CSV files under `data/raw/`. Local files bypass the ZIP checksum and still pass through header, constraint and snapshot checks.

The analysis uses customers, sellers, products, orders, items, payments and reviews. Customer state comes from the customer record. Product categories retain their Portuguese source names. Geolocation and translated labels are unnecessary for these questions.

Keep the archive, raw files and row-level exports local. See Kaggle for the dataset terms. Review comments are loaded for schema fidelity and excluded from analytical extracts.
