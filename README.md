
# Bangladesh Retail Distribution Analytics

## Project Overview

This project presents a comprehensive business intelligence and data analytics assessment of a large-scale retail distribution network in Bangladesh using PostgreSQL.

The project transforms raw product, retail outlet, geographical and target allocation data into a structured analytical model designed to support business reporting, distribution planning, market segmentation and strategic allocation investigation.

The SQL component consists of 103 documented exercises covering data quality assessment, data cleaning, transformation, dimensional modelling, business analysis and analytical reporting view development.

## Business Objectives

- Evaluate the completeness, consistency and reliability of retail distribution data.
- Assess product target allocations across geographical territories and retail segments.
- Identify product and geographical target concentration.
- Investigate product allocation coverage and potential allocation gaps.
- Compare allocation intensity and distribution coverage against national benchmarks.
- Develop a weighted prioritization framework for strategic product investigation.
- Evaluate the sensitivity and stability of investigation priorities under alternative weighting scenarios.
- Prepare a structured analytical foundation for Power BI reporting and visualization.

## Tools and Technologies

| Tool | Application |
|---|---|
| PostgreSQL | Database management, data transformation and business analysis |
| DBeaver | Database administration and SQL development |
| SQL | Data validation, dimensional modelling and analytical calculations |
| Power BI | Upcoming business intelligence reporting and visualization phase |

## Dataset Overview

The project uses three interconnected source datasets providing product information, retail outlet characteristics, geographical information and product target allocations.

### Data Source

- **Dataset:** Comprehensive Retail Network Dataset of Bangladesh
- **Contributors:** Md Mahmudul Hasan Shahin, Jannatul Ferdous Swarna and Dewan Farid
- **Institution:** United International University
- **Publisher:** Mendeley Data
- **Publication date:** 7 April 2025
- **Version:** 1
- **DOI:** 10.17632/mgzvngzng2.1
- **Licence:** [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)
- **Dataset link:** [Comprehensive Retail Network Dataset of Bangladesh](https://data.mendeley.com/datasets/mgzvngzng2/1)

### Source Files

| Source File | Records | Columns | Description |
|---|---:|---:|---|
| product_info.csv | 42 | 18 | Product identifiers, SKU attributes, brands, product types, packaging and pricing information |
| shop_info_with_geo.csv | 832,881 | 16 | Retail outlet characteristics, geographical coordinates and administrative classifications |
| product_target_for_shop.csv | 853,731 | 19 | Shop-level target allocations across 17 product columns and a recorded overall target |

### Source Data Considerations

- Source file record counts and analytical dimensions are based on inspection of the actual CSV files rather than solely on the dataset publication description.
- The product target file contains 17 individual product target columns.
- The target dataset contains 832,881 unique populated shop identifiers and 20,850 records without shop identifiers.
- The initial PostgreSQL shop table audit contained 832,891 records, including 10 excess duplicate records.
- The inspected source shop CSV contains 832,881 records. The reason for the difference between the original CSV and the initially imported PostgreSQL table has not been independently established.
- Duplicate removal during the transformation phase resulted in a shop dimension containing 832,881 unique registered retail outlets.
- The original recorded overall target exceeds the calculated product-level target by 0.10. This discrepancy was documented and preserved without artificial adjustment.

## Project Methodology

### Phase 1 — Data Ingestion and Validation

**Exercises 1–52**

This phase establishes the data quality foundation required for reliable downstream transformation and analysis.

Key activities include:

- Source table inspection and structural assessment
- Record count and data type validation
- Product and shop identifier uniqueness assessment
- Duplicate record identification
- Missing value and blank attribute assessment
- Numerical and pricing integrity analysis
- Geographical coordinate and administrative geography assessment
- Product target completeness analysis
- Assigned and unassigned target reconciliation
- Cross-table relationship and referential integrity assessment
- Identification of source data limitations and transformation requirements

**Outcome:** A documented understanding of source data structure, integrity, limitations and required transformation decisions.

### Phase 2 — Data Cleaning, Transformation and Dimensional Modelling

**Exercises 53–77**

This phase transforms the validated source data into structured staging tables and an analytical dimensional model.

Key activities include:

- Standardization of descriptive attributes
- Numerical data type conversion
- Duplicate record removal
- Normalization of blank values and empty geographical representations
- Preservation of missing and confirmed zero target values
- Wide-to-long product target transformation
- Product dimension construction
- Shop dimension construction
- Assigned product target fact table construction
- Unassigned product target fact table construction
- Implementation of primary key, foreign key, unique, NOT NULL and CHECK constraints
- Source-to-model reconciliation
- Final analytical model integrity validation

**Outcome:** A structured analytical data model supporting product, shop, geographical and retail segment analysis while preserving source-level target distinctions.

### Phase 3 — Business Analysis

**Exercises 78–103**

This phase applies analytical SQL techniques to investigate retail distribution structure, target allocation patterns and strategic investigation priorities.

Key activities include:

- Executive KPI development
- Shop target allocation and product breadth analysis
- Product, brand and product-type target contribution analysis
- Product target concentration and Pareto analysis
- Division and zila-level distribution analysis
- Geographical product specialization analysis
- Retail channel and shop importance segmentation
- Allocation intensity benchmarking
- Product allocation coverage and gap analysis
- Geographical, channel and shop importance allocation comparisons
- Weighted product investigation prioritization
- Scenario-based sensitivity and rank stability analysis
- Development of strategic investigation recommendations
- Consolidated analytical reporting view development
- Reporting view integrity and reconciliation assessment

**Outcome:** A comprehensive analytical reporting foundation containing business findings, investigation priorities and reusable reporting views for subsequent Power BI development.

## Database Architecture

The PostgreSQL database is organized into three schemas.

| Schema | Purpose |
|---|---|
| raw | Preservation of imported source data |
| staging | Data cleaning, standardization and transformation |
| analytics | Dimensional modelling, business analysis and reporting |

### Raw Schema

| Table | Description |
|---|---|
| raw.product_info | Imported product and SKU information |
| raw.shop_info_with_geo | Imported retail outlet and geographical information |
| raw.product_target_for_shop | Imported wide-format shop-level product targets |

### Staging Schema

| Table | Description |
|---|---|
| staging.product_info | Standardized product and SKU information |
| staging.shop_info | Cleaned and deduplicated retail outlet information |
| staging.product_target | Standardized wide-format product target information |
| staging.product_target_long | Transformed long-format product target records |

### Analytics Schema

| Table | Granularity | Records |
|---|---|---:|
| analytics.dim_product | Product | 24 |
| analytics.dim_shop | Registered retail outlet | 832,881 |
| analytics.fact_product_target | Shop-product allocation | 14,158,977 |
| analytics.fact_unassigned_target | Product-level unassigned allocation | 17 |

The unassigned target fact table represents 354,450 underlying source allocation records.

The combined analytical fact tables represent 14,513,427 underlying product target records.

### Dimensional Relationships

- dim_product has a one-to-many relationship with fact_product_target through product_id.
- dim_shop has a one-to-many relationship with fact_product_target through shop_code.
- dim_product has a one-to-zero-or-one relationship with fact_unassigned_target through product_id.
- Unassigned target allocations are maintained separately because they cannot be reliably attributed to individual retail outlets.

The dimensional model supports consistent analytical aggregation while reducing the risk of incorrect target attribution and duplicated measurements.

## Key Business Findings

### Product Portfolio

| Metric | Result |
|---|---:|
| Total products | 24 |
| Total SKUs | 42 |
| Total brands | 5 |
| Total product types | 9 |
| Products with positive target allocations | 17 |
| Products without target records | 7 |
| Product target coverage | 70.83% |

### Retail Distribution Network

| Metric | Result |
|---|---:|
| Registered retail outlets | 832,881 |
| Identified divisions | 8 |
| Identified zilas | 64 |
| Geocoded shops | 719,817 |
| Geographical coverage | 86.42% |
| Shops with complete administrative geography | 719,679 |
| Administrative geography coverage | 86.41% |

The retail network demonstrates broad geographical coverage, although missing geographical attributes restrict complete spatial and administrative analysis.

### Shop Target Allocation

| Metric | Result |
|---|---:|
| Shops with populated targets | 714,225 |
| Shops with positive targets | 711,045 |
| Shops with confirmed zero targets | 3,180 |
| Shops with missing targets | 118,656 |
| Shop target completeness | 85.75% |
| Positive shop target coverage | 85.37% |

The distinction between missing and confirmed zero target allocations is maintained throughout the analysis because these conditions represent different analytical and operational considerations.

### Assigned Product Allocation

| Metric | Result |
|---|---:|
| Total assigned product-shop records | 14,158,977 |
| Populated target records | 12,141,825 |
| Positive target records | 4,534,827 |
| Confirmed zero target records | 7,606,998 |
| Missing target records | 2,017,152 |
| Assigned target completeness | 85.75% |
| Positive allocation coverage | 32.03% |
| Confirmed zero allocation coverage | 53.73% |
| Missing allocation percentage | 14.25% |

Although 85.37% of registered retail outlets have at least one positive product target, positive allocations represent approximately 32.03% of assigned product-shop relationships.

This distinction highlights the difference between shop-level distribution coverage and product-level allocation breadth.

Confirmed zero allocations provide a basis for investigating product eligibility, allocation policies and distribution coverage. They do not independently establish commercially viable expansion opportunities.

### Target Allocation Summary

| Metric | Result |
|---|---:|
| Assigned target allocation | 19,241,719.01 |
| Unassigned target allocation | 254,788.45 |
| Overall calculated target allocation | 19,496,507.46 |
| Assigned target contribution | 98.69% |
| Unassigned target contribution | 1.31% |
| Original recorded overall target | 19,496,507.56 |
| Recorded versus calculated difference | 0.10 |

Target figures are reported as provided in the dataset without assigning an unverified monetary or physical measurement unit.

### Allocation Depth

| Metric | Result |
|---|---:|
| Average assigned target per registered shop | 23.10 |
| Average assigned target per positive target shop | 27.06 |
| Average positively allocated products per positive target shop | 6.38 |
| Average target per positive assigned product-shop record | 4.24 |

These metrics establish comparative benchmarks for investigating allocation breadth and intensity across products, territories and retail segments.

## Analytical Frameworks

### Target Concentration and Pareto Analysis

Cumulative target contribution analysis was applied to identify products and geographical territories accounting for a substantial proportion of overall target allocations.

This framework supports investigation into:

- Product portfolio concentration
- Geographical allocation concentration
- Dependence on core target products
- Relative contribution of smaller allocation segments

### Allocation Intensity Benchmarking

Allocation intensity indices compare target contribution against the corresponding share of registered shops or positively allocated shops.

An index of 1.00 represents alignment with the relevant benchmark.

| Allocation Intensity Index | Classification |
|---|---|
| 1.50 and above | High Allocation Intensity |
| 1.10 to below 1.50 | Above National Benchmark |
| 0.90 to below 1.10 | Near National Benchmark |
| 0.50 to below 0.90 | Below National Benchmark |
| Below 0.50 | Low Allocation Intensity |

The classifications support comparative investigation rather than direct conclusions about commercial performance.

### Product Allocation Gap Analysis

Product allocation gaps are evaluated among shops with at least one positive product target.

This establishes an analytical population of positively allocated shops while distinguishing product-specific confirmed zero allocations from missing target information.

The analysis examines allocation gaps across:

- Individual products
- Geographical divisions
- Retail channels
- Shop importance classifications

### Strategic Product Prioritization

A weighted investigation framework was developed using three normalized analytical components.

| Component | Description |
|---|---|
| Target Significance | Relative assigned target magnitude |
| Allocation Gap | Relative number of shops with confirmed zero allocation |
| Allocation Depth | Relative average target per positively allocated shop |

The baseline investigation priority score assigns the following weights:

| Component | Weight |
|---|---:|
| Target Significance | 40% |
| Allocation Gap | 40% |
| Allocation Depth | 20% |

### Scenario-Based Sensitivity Analysis

Four weighting scenarios were established to assess the stability of product investigation priorities.

| Scenario | Target Significance | Allocation Gap | Allocation Depth |
|---|---:|---:|---:|
| Baseline | 40% | 40% | 20% |
| Target-focused | 60% | 25% | 15% |
| Gap-focused | 20% | 60% | 20% |
| Depth-focused | 25% | 25% | 50% |

Product rankings were evaluated using:

- Best scenario rank
- Worst scenario rank
- Average scenario rank
- Rank variation
- Top-five scenario frequency
- Score variation
- Strategic priority classification

Four products consistently appeared within the five highest investigation ranks across all four scenarios.

| Product | Strategic Classification |
|---|---|
| prod_9 | Consistent Strategic Priority |
| prod_8 | Consistent Strategic Priority |
| prod_13 | Consistent Strategic Priority |
| prod_6 | Consistent Strategic Priority |

The sensitivity analysis provides a more comprehensive basis for investigation than relying exclusively on a single weighting configuration.

Scoring weights and classification thresholds represent analytical assumptions rather than verified company policies or statistically optimized decision parameters.

## Business Recommendations

### Product Allocation Investigation

- Investigate strategically significant products with comparatively limited allocation coverage.
- Examine product eligibility, availability, lifecycle status and allocation policy before considering distribution expansion.
- Review products demonstrating consistently high investigation priority across alternative analytical scenarios.

### Geographical Distribution

- Investigate geographical territories with below-benchmark product coverage or allocation intensity.
- Evaluate whether observed geographical differences reflect distribution policy, product suitability or data availability.
- Improve the completeness of geographical and administrative classifications.

### Retail Channel and Shop Segmentation

- Investigate variation in product allocation across retail channels and shop importance classifications.
- Review whether existing product allocation patterns align with intended retail segmentation strategies.
- Evaluate allocation depth separately from allocation coverage.

### Data Quality and Allocation Governance

- Investigate missing target information independently of confirmed zero allocations.
- Improve the attribution of unassigned target allocations.
- Maintain source-to-model reconciliation and preserve documented numerical discrepancies.
- Establish consistent definitions for product coverage, shop coverage and product-shop allocation coverage.

### Strategic Monitoring

- Protect and monitor existing allocations associated with strategically significant products.
- Use scenario-based investigation priorities to support management discussions.
- Incorporate realized sales, profitability, inventory and product eligibility information before implementing commercial decisions.

## Analytical Reporting Views

Three consolidated reporting views were developed to support standardized analytical reporting and subsequent Power BI development.

| Reporting View | Granularity | Records | Columns |
|---|---|---:|---:|
| analytics.vw_shop_allocation_summary | Shop | 832,881 | 28 |
| analytics.vw_product_allocation_summary | Product | 24 | 26 |
| analytics.vw_executive_summary | National summary | 1 | 48 |

### Shop Allocation Summary

Provides consolidated shop-level attributes and allocation metrics, including:

- Retail outlet characteristics
- Geographical information
- Product target completeness
- Positive product allocation coverage
- Confirmed zero and missing target classifications
- Total assigned shop targets
- Average target per positively allocated product
- Geographical and administrative geography status

### Product Allocation Summary

Provides consolidated product-level allocation metrics, including:

- Product, brand and product-type attributes
- SKU counts
- Assigned product allocation coverage
- Assigned and unassigned target records
- Overall product target allocations
- Allocation gaps and missing target percentages
- Average allocation depth
- Product target status

### Executive Summary

Provides a consolidated national-level reporting snapshot, including:

- Product portfolio indicators
- Retail network indicators
- Geographical coverage
- Product and shop target coverage
- Assigned and unassigned allocation metrics
- Overall target allocations
- Allocation contribution percentages
- Average allocation depth metrics

The executive summary represents a national-level snapshot. Dynamic reporting across product, geographical and retail segment filters requires measures constructed from the underlying analytical model.

## SQL Competencies Demonstrated

### Data Quality and Transformation

- Data profiling and structural validation
- Duplicate detection and removal
- Data type conversion
- Missing value and blank attribute handling
- Wide-to-long data transformation
- Source data reconciliation

### SQL Query Development

- Common table expressions (CTEs)
- Aggregate functions
- Conditional aggregation using FILTER
- INNER JOIN, LEFT JOIN and FULL OUTER JOIN
- CROSS JOIN and CROSS JOIN LATERAL
- Subqueries
- Set operations using EXCEPT ALL
- CASE expressions
- NULLIF and COALESCE
- NULL-safe comparisons using IS DISTINCT FROM

### Advanced Analytical SQL

- Window functions
- Partitioned analytical calculations
- Ranking functions
- Cumulative contribution analysis
- Pareto analysis
- Relative allocation intensity indices
- Geographical specialization indices
- Weighted scoring models
- Scenario-based sensitivity analysis
- Rank stability evaluation

### Database Modelling and Reporting

- Staging layer construction
- Dimension and fact table development
- Primary key and foreign key constraints
- UNIQUE, NOT NULL and CHECK constraints
- Analytical view development
- Reporting metric reconciliation
- Dimensional relationship assessment

## Repository Structure

| Directory or File | Description |
|---|---|
| sql/ | SQL development and analytical scripts |
| sql/01_data_ingestion_validation.sql | Phase 1: Data ingestion and validation |
| sql/02_data_cleaning_transformation.sql | Phase 2: Data cleaning, transformation and dimensional modelling |
| sql/03_business_analysis.sql | Phase 3: Business analysis and reporting view development |
| README.md | Project documentation and analytical overview |

Each SQL script contains documented exercise objectives, SQL queries, findings, business implications and applicable analytical limitations.

## Reproducing the Analysis

### Prerequisites

- PostgreSQL
- DBeaver or another PostgreSQL-compatible database interface
- Original CSV files downloaded from Mendeley Data

### Database Setup

1. Create a PostgreSQL database named bangladesh_retail_analytics.
2. Create the raw, staging and analytics schemas.
3. Download the three original CSV files from the cited Mendeley Data publication.
4. Import the files into the corresponding PostgreSQL raw tables.

| CSV File | Database Table |
|---|---|
| product_info.csv | raw.product_info |
| shop_info_with_geo.csv | raw.shop_info_with_geo |
| product_target_for_shop.csv | raw.product_target_for_shop |

5. Preserve the original column names, numerical precision, missing values and source data representations.
6. Preserve the case-sensitive Total column identifier in the product target table.
7. Ensure shop identifiers and descriptive geographical attributes are imported using appropriate text-based data types.

### Script Execution Order

1. 01_data_ingestion_validation.sql
2. 02_data_cleaning_transformation.sql
3. 03_business_analysis.sql

The first script assesses the imported source tables. The second script creates the staging and analytical model. The third script performs business analysis and establishes consolidated reporting views.

The staging and analytical table creation statements are intended for initial execution within a fresh database environment.

A fresh import of the original shop CSV may not reproduce the 10 excess duplicate records documented during the initial PostgreSQL audit. Source data must not be artificially modified to reproduce historical ingestion anomalies.

### Data Availability

The original datasets are publicly available through Mendeley Data under the CC BY 4.0 licence.

Raw and cleaned data files are not included in this repository due to their size and to avoid unnecessary duplication of the original published datasets.

The original source files can be downloaded directly from the cited dataset publication.

## Analytical Limitations

- Target allocations represent planned allocations rather than actual sales, realized revenue, achieved distribution performance or confirmed customer demand.
- Positive target allocation does not independently establish actual retail activity.
- Confirmed zero target allocations do not necessarily indicate unmet demand, lost sales or commercially viable distribution expansion opportunities.
- Missing target values represent unavailable allocation information and cannot be interpreted as confirmed zero allocations.
- Unassigned target allocations cannot be reliably attributed to individual retail outlets, geographical territories or retail segments.
- Geographical coordinate availability and administrative geography completeness do not independently establish real-world geographical accuracy.
- The dataset publication description contains differences from the product and shop counts observed in the supplied CSV files.
- The reason for the historical source-to-ingestion shop record count difference has not been independently established.
- The dataset does not establish product profitability, inventory availability, product eligibility, commercial restrictions or actual market demand.
- Weighted investigation scores represent relative analytical priorities rather than probabilities of commercial success.
- Scenario-based sensitivity analysis assesses alternative component weights but does not establish robustness against all possible normalization methods or business assumptions.
- The dataset represents a static analytical snapshot rather than a transactional or time-series reporting structure.
- Internal reconciliation establishes consistency and preservation of analytical information but does not independently establish the commercial accuracy of the original target allocation decisions.

## Project Status

| Phase | Status |
|---|---|
| Phase 1 — Data Ingestion and Validation | Completed |
| Phase 2 — Data Cleaning and Transformation | Completed |
| Phase 3 — Business Analysis | Completed |
| Phase 4 — Business Intelligence Reporting and Visualization | Upcoming |

**Project commencement:** December 6, 2026

**SQL development completed:** December 22, 2026

**Next phase:** Power BI data modelling, analytical measures, interactive dashboards and business intelligence reporting.

## Dataset Attribution

Shahin, Md Mahmudul Hasan; Swarna, Jannatul Ferdous; Farid, Dewan (2025). Comprehensive Retail Network Dataset of Bangladesh. Mendeley Data, Version 1.

DOI: [10.17632/mgzvngzng2.1](https://doi.org/10.17632/mgzvngzng2.1)

The original dataset is distributed under the Creative Commons Attribution 4.0 International licence.

The SQL transformations, analytical methodology and business findings presented in this repository constitute an independent portfolio project based on the attributed source dataset.
