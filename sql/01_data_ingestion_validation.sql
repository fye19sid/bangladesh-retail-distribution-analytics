/*Project: Bangladesh Retail Distribution Analytics
Phase 1: Data Ingestion and Validation
Date: 2026-12-06
*/

-- ===========================================
-- SECTION 1: PRODUCT TABLE DATA QUALITY AUDIT
-- ===========================================

-- 1. Inspect the first 10 records of the product information dataset
-- Purpose: Understand the dataset structure and column contents.
select *
from raw.product_info t
limit 10;
-- Findings: Sample inspection with SKU-level attributes.

-- 2. Validate the total number of imported records
-- Purpose: Confirm that the record count matches the source CSV file.
SELECT COUNT(*) AS total_records
FROM raw.product_info t;
-- Finding: All 42 records were successfully imported.

-- 3. Validate product granularity
-- Purpose: Validate product granularity.
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT sku_id) AS unique_skus,
       COUNT(DISTINCT product_id) AS unique_products
FROM raw.product_info t;
-- Findings:
-- Total records: 42
-- Unique SKUs: 42
-- Unique products: 24
-- sku_id is a valid primary key candidate.
-- The dataset has SKU-level granularity.

-- 4. Analyse SKU distribution across products
-- Purpose: Identify products with the highest number of SKU variations
-- and understand the relationship between products and SKUs.
SELECT product_id,
       product_name,
       COUNT(DISTINCT sku_id) AS sku_count
FROM raw.product_info t
GROUP BY product_id, product_name
ORDER BY sku_count DESC;
-- Findings:
-- 42 distinct SKUs are distributed across 24 products.
-- The average number of SKUs per product is 1.75.
-- prod_18 has the highest SKU count with 4 variations.
-- prod_2 and prod_10 follow with 3 SKUs each.
-- 11 products have 2 SKUs each.
-- 10 products have only 1 SKU each.
-- 58.33% of products have multiple SKUs.

-- Business implications:
-- Product assortment varies across the portfolio.
-- Products with multiple SKUs require SKU-level tracking
-- for inventory and distribution analysis.
-- Product-level joins must account for the one-to-many
-- relationship to prevent duplication of target values.

-- 5. Validate product ID and product name consistency
-- Purpose: Identify product IDs associated with multiple
-- distinct product names.
SELECT product_id,
       COUNT(DISTINCT product_name) AS name_count
FROM raw.product_info t
GROUP BY product_id
HAVING COUNT(DISTINCT product_name) > 1;
-- Findings:
-- All 24 product IDs have exactly one distinct non-null product name.
-- No conflicting product names were identified.
-- The query returned zero inconsistent records.

-- Business implications:
-- Product naming is consistent across the dataset.
-- This supports reliable product-level grouping and reporting
-- without fragmentation caused by conflicting product names.

-- 6. Validate completeness of product identifiers and names
-- Purpose: Identify missing values in essential identifier
-- and descriptive fields before establishing table relationships.
SELECT COUNT(*) - COUNT(sku_id) AS missing_sku_id,
       COUNT(*) - COUNT(product_id) AS missing_product_id,
       COUNT(*) - COUNT(sku_name) AS missing_sku_name,
       COUNT(*) - COUNT(product_name) AS missing_product_name
FROM raw.product_info t;
-- Findings:
-- All 42 records contain non-NULL SKU IDs, product IDs,
-- SKU names and product names.
-- All four essential fields have 100% non-NULL completeness.

-- Business implications:
-- No records require exclusion due to missing identifiers.
-- Complete identifiers support reliable table relationships.
-- Populated descriptive fields support product-level
-- and SKU-level reporting.

-- 7. Validate descriptive fields for blank values
-- Purpose: Identify empty strings and whitespace-only
-- values that were not detected during NULL validation.
SELECT SUM(CASE WHEN TRIM(sku_name) = '' THEN 1 ELSE 0 END) AS blank_sku_names,
       SUM(CASE WHEN TRIM(product_name) = '' THEN 1 ELSE 0 END) AS blank_product_names
FROM raw.product_info t;
-- Findings:
-- No empty or space-only SKU names were identified.
-- No empty or space-only product names were identified.
-- All 42 records contain populated descriptive fields,
-- based on the NULL and blank-value checks.

-- Business implications:
-- No descriptive fields require correction due to
-- NULL, empty or space-only values.
-- Product and SKU names can be retained for reporting.

-- 8. Validate descriptive fields for unnecessary spaces
-- Purpose: Identify leading and trailing spaces that
-- could cause inconsistent grouping and text-based joins.
SELECT COUNT(*) FILTER (WHERE sku_name != TRIM(sku_name)) AS untrimmed_sku_names,
       COUNT(*) FILTER (WHERE product_name != TRIM(product_name)) AS untrimmed_product_names
FROM raw.product_info t;
-- Findings:
-- No leading or trailing ordinary spaces were identified
-- in SKU names or product names.
-- All 42 records passed the trimming validation check.

-- Business implications:
-- No trimming-related corrections are required.
-- Consistent spacing reduces the risk of inaccurate
-- text-based grouping, filtering and joins.

-- 9. Validate pricing fields for missing and invalid values
-- Purpose: Identify NULL, zero and negative prices that
-- could affect commercial analysis and reporting.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE price_a IS NULL) AS missing_price_a,
       COUNT(*) FILTER (WHERE price_a = 0) AS zero_price_a,
       COUNT(*) FILTER (WHERE price_a < 0) AS negative_price_a,
       COUNT(*) FILTER (WHERE price_b IS NULL) AS missing_price_b,
       COUNT(*) FILTER (WHERE price_b = 0) AS zero_price_b,
       COUNT(*) FILTER (WHERE price_b < 0) AS negative_price_b,
       COUNT(*) FILTER (WHERE price_c IS NULL) AS missing_price_c,
       COUNT(*) FILTER (WHERE price_c = 0) AS zero_price_c,
       COUNT(*) FILTER (WHERE price_c < 0) AS negative_price_c
FROM raw.product_info t;
-- Findings:
-- All 42 records contain non-NULL, positive values
-- across price_a, price_b and price_c.
-- No missing, zero or negative prices were identified.

-- Business implications:
-- No pricing records require correction or exclusion
-- based on the current validation criteria.
-- All three pricing fields pass basic numerical validation.
-- Commercial accuracy and pricing definitions remain unverified.

-- 10. Analyse descriptive statistics across pricing fields
-- Purpose: Understand price ranges, central tendencies
-- and variability across the three pricing fields.
SELECT MIN(price_a) AS min_price_a,
       MAX(price_a) AS max_price_a,
       ROUND((AVG(price_a))::NUMERIC, 2) AS avg_price_a,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price_a))::NUMERIC, 2) AS median_price_a,
       ROUND((STDDEV_POP(price_a))::NUMERIC, 2) AS stddev_price_a,
       MIN(price_b) AS min_price_b,
       MAX(price_b) AS max_price_b,
       ROUND((AVG(price_b))::NUMERIC, 2) AS avg_price_b,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price_b))::NUMERIC, 2) AS median_price_b,
       ROUND((STDDEV_POP(price_b))::NUMERIC, 2) AS stddev_price_b,
       MIN(price_c) AS min_price_c,
       MAX(price_c) AS max_price_c,
       ROUND((AVG(price_c))::NUMERIC, 2) AS avg_price_c,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price_c))::NUMERIC, 2) AS median_price_c,
       ROUND((STDDEV_POP(price_c))::NUMERIC, 2) AS stddev_price_c
FROM raw.product_info t;
-- Findings:
-- Average prices range from 7619.17 to 7716.67
-- across the three pricing fields.
-- Mean prices exceed median prices in all three fields,
-- suggesting potentially right-skewed distributions.
-- Standard deviations range from 3911.58 to 3965.65,
-- indicating substantial pricing variability.
-- All three pricing fields exhibit similar aggregate
-- pricing characteristics.

-- Business implications:
-- Median prices may provide a more representative
-- measure of a typical SKU price than mean prices.
-- Price variability warrants further investigation
-- into product categories and pricing segments.
-- Similar aggregate statistics warrant SKU-level
-- comparison of the three pricing fields.
-- Commercial definitions of the pricing fields
-- remain unverified.

-- 11. Validate SKU-level pricing relationships
-- Purpose: Identify systematic pricing differences
-- and inconsistencies across price_a, price_b and price_c.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE price_a < price_b) AS price_a_lt_price_b,
       COUNT(*) FILTER (WHERE price_a = price_b) AS price_a_eq_price_b,
       COUNT(*) FILTER (WHERE price_a > price_b) AS price_a_gt_price_b,
       COUNT(*) FILTER (WHERE price_b < price_c) AS price_b_lt_price_c,
       COUNT(*) FILTER (WHERE price_b = price_c) AS price_b_eq_price_c,
       COUNT(*) FILTER (WHERE price_b > price_c) AS price_b_gt_price_c,
       COUNT(*) FILTER (WHERE price_a = price_b AND price_b = price_c) AS all_equal
FROM raw.product_info t;
-- Findings:
-- Price A is lower than Price B across all 42 SKUs.
-- Price B exceeds Price C in 39 records (92.86%).
-- Price B equals Price C in 3 records (7.14%).
-- Price B is the highest or joint-highest price
-- across the entire SKU portfolio.
-- No records contain three identical prices.
-- All reconciliation checks passed.

-- Business implications:
-- The pricing fields exhibit a systematic relationship.
-- Price B may represent a higher pricing tier.
-- Further analysis is required to determine whether
-- pricing differences follow fixed amounts or percentages.
-- Commercial definitions remain unverified.

-- 12. Analyse absolute and percentage pricing differences
-- Purpose: Quantify pricing differentials and determine
-- whether pricing relationships follow a consistent structure.
WITH differences AS (
SELECT price_b - price_a AS diff_b_a,
       price_b - price_c AS diff_b_c,
       100.0 * (price_b - price_a) / price_b AS pct_diff_b_a
FROM raw.product_info t
)
SELECT ROUND((MIN(diff_b_a))::NUMERIC, 2) AS min_diff_b_a,
       ROUND((MAX(diff_b_a))::NUMERIC, 2) AS max_diff_b_a,
       ROUND((AVG(diff_b_a))::NUMERIC, 2) AS avg_diff_b_a,
       ROUND((MIN(diff_b_c))::NUMERIC, 2) AS min_diff_b_c,
       ROUND((MAX(diff_b_c))::NUMERIC, 2) AS max_diff_b_c,
       ROUND((AVG(diff_b_c))::NUMERIC, 2) AS avg_diff_b_c,
       ROUND((MIN(pct_diff_b_a))::NUMERIC, 2) AS min_pct_diff_b_a,
       ROUND((MAX(pct_diff_b_a))::NUMERIC, 2) AS max_pct_diff_b_a,
       ROUND((AVG(pct_diff_b_a))::NUMERIC, 2) AS avg_pct_diff_b_a
FROM differences;
-- Findings:
-- Absolute differences between Price B and Price A
-- range from 40.50 to 178.00, averaging 97.50.
-- Absolute differences between Price B and Price C
-- range from 0.00 to 12.00, averaging 5.56.
-- Percentage reductions from Price B to Price A
-- range from 1.08% to 1.35%, averaging 1.23%.
-- Percentage differences exhibit a narrow range
-- despite considerable absolute price variation.

-- Business implications:
-- Pricing differences do not follow a fixed
-- monetary reduction.
-- Price A appears to follow an approximately
-- proportional adjustment relative to Price B.
-- Price C remains comparatively close to Price B.
-- The commercial purpose and exact pricing
-- mechanism remain unverified.

-- 13. Analyse pricing differentials by product
-- Purpose: Identify product-level variation in
-- pricing adjustments and SKU pricing structures.
WITH product_stats AS (
SELECT product_id,
       product_name,
       sku_id,
       price_b,
       price_b - price_a AS diff_b_a,
       100.0 * (price_b - price_a) / price_b AS pct_diff_b_a
FROM raw.product_info t
)
SELECT product_id,
       product_name,
       COUNT(DISTINCT sku_id) AS sku_count,
       ROUND((AVG(price_b))::NUMERIC, 2) AS avg_price_b,
       ROUND((AVG(diff_b_a))::NUMERIC, 2) AS avg_diff_b_a,
       ROUND((MIN(pct_diff_b_a))::NUMERIC, 2) AS min_pct_diff_b_a,
       ROUND((MAX(pct_diff_b_a))::NUMERIC, 2) AS max_pct_diff_b_a,
       ROUND((AVG(pct_diff_b_a))::NUMERIC, 2) AS avg_pct_diff_b_a
FROM product_stats
GROUP BY product_id, product_name
ORDER BY avg_pct_diff_b_a DESC;
-- Findings:
-- All 24 products and 42 SKUs were successfully
-- reconciled in the grouped output.
-- Average percentage reductions range from
-- 1.08% to 1.35% across products.
-- Six distinct percentage adjustment groups
-- were identified at two-decimal precision.
-- The most common reduction is 1.23%,
-- applicable to seven products.
-- Within each product, minimum, maximum and
-- average percentage reductions are identical
-- at the reported precision.
-- Higher-priced products exhibit larger
-- absolute pricing differences.

-- Business implications:
-- Pricing adjustments appear to follow
-- consistent product-level patterns.
-- Pricing differences may be governed by
-- proportional or tier-based pricing rules.
-- Product-level pricing adjustments could
-- support future commercial segmentation.
-- Exact pricing rules and commercial definitions
-- remain unverified.

-- 14. Validate product-level attribute consistency
-- Purpose: Identify products with inconsistent
-- brand, type or ingredient classifications
-- across their associated SKUs.
SELECT product_id,
       product_name,
       COUNT(DISTINCT sku_id) AS sku_count,
       COUNT(DISTINCT brand) AS brand_count,
       COUNT(DISTINCT type) AS type_count,
       COUNT(DISTINCT ingredient) AS ingredient_count
FROM raw.product_info t
GROUP BY product_id, product_name
HAVING COUNT(DISTINCT brand) > 1 OR COUNT(DISTINCT type) > 1 OR COUNT(DISTINCT ingredient) > 1;
-- Findings:
-- 10 of 24 products (41.67%) contain multiple
-- distinct ingredient values.
-- These products collectively contain 22 of 42
-- SKUs (52.38%).
-- Each flagged product contains exactly two
-- distinct ingredient values.
-- No conflicting non-NULL brand or product type
-- values were detected.

-- Business implications:
-- Ingredient variation may represent legitimate
-- differences between SKUs of the same product.
-- Ingredient may need to be retained as a
-- SKU-level attribute in the analytical model.
-- Further investigation is required before
-- classifying these variations as data errors.
-- Attribute completeness remains unverified.

-- 15. Investigate product-level ingredient variations
-- Purpose: Identify the specific ingredient values
-- associated with products containing multiple
-- ingredient classifications.
SELECT product_id,
       product_name,
       COUNT(DISTINCT sku_id) AS sku_count,
       COUNT(DISTINCT ingredient) AS ingredient_count,
       STRING_AGG(DISTINCT ingredient::TEXT, ', ' ORDER BY ingredient::TEXT) AS ingredient_list
FROM raw.product_info t
GROUP BY product_id, product_name
HAVING COUNT(DISTINCT ingredient) > 1;
-- Findings:
-- All 10 flagged products contain two distinct
-- numerical ingredient values.
-- Ingredient values form two broad numerical
-- clusters around 95.38 and 96.04.
-- Nine products exhibit absolute ingredient
-- differences below 0.002.
-- Product prod_2 exhibits the largest absolute
-- difference of 0.046185.

-- Business implications:
-- Exact numerical comparisons may flag minor
-- variations that are not meaningful data errors.
-- Tolerance-based validation may be more
-- appropriate for numerical measurements.
-- Ingredient values should remain unchanged
-- until their business meaning is established.
-- Acceptable measurement tolerance remains unverified.

-- 16. Evaluate ingredient variation at different precisions
-- Purpose: Determine how numerical precision affects
-- the detection of product-level ingredient variations.
SELECT product_id,
       product_name,
       COUNT(DISTINCT sku_id) AS sku_count,
       COUNT(DISTINCT ingredient) AS original_ingredient_count,
       COUNT(DISTINCT ROUND(ingredient::NUMERIC, 3)) AS ingredient_count_3dp,
       COUNT(DISTINCT ROUND(ingredient::NUMERIC, 2)) AS ingredient_count_2dp,
       COUNT(DISTINCT ROUND(ingredient::NUMERIC, 1)) AS ingredient_count_1dp
FROM raw.product_info t
GROUP BY product_id, product_name
HAVING COUNT(DISTINCT ingredient) > 1;
-- Findings:
-- At original precision, 10 products exhibit
-- distinct ingredient values.
-- At three decimal places, seven products
-- retain ingredient variations.
-- At two decimal places, three products
-- retain ingredient variations.
-- At one decimal place, no products retain
-- distinct rounded ingredient values.
-- Rounding to two decimal places reduces
-- the number of flagged products by 70%.

-- Business implications:
-- Ingredient variation is sensitive to
-- numerical precision.
-- Exact equality checks may overstate
-- potential data quality concerns.
-- Numerical differences should be evaluated
-- against business-defined measurement tolerances.
-- Original ingredient values will be preserved
-- because acceptable tolerance remains unverified.

-- 17. Validate product attribute completeness
-- Purpose: Identify missing product attributes
-- that could affect commercial analysis,
-- product segmentation and data modelling.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE brand IS NULL) AS missing_brand,
       COUNT(*) FILTER (WHERE type IS NULL) AS missing_type,
       COUNT(*) FILTER (WHERE packet_size IS NULL) AS missing_packet_size,
       COUNT(*) FILTER (WHERE ingredient IS NULL) AS missing_ingredient,
       COUNT(*) FILTER (WHERE freq IS NULL) AS missing_freq,
       COUNT(*) FILTER (WHERE in_packet IS NULL) AS missing_in_packet,
       COUNT(*) FILTER (WHERE total_volume IS NULL) AS missing_total_volume,
       COUNT(*) FILTER (WHERE total_price IS NULL) AS missing_total_price
FROM raw.product_info t;
-- Findings:
-- The product table contains 42 SKU records.
-- Ingredient contains 12 missing values,
-- representing 28.57% of all SKU records.
-- The remaining seven audited attributes
-- contain no NULL values.

-- Business implications:
-- Missing ingredient values may limit
-- ingredient-based product analysis.
-- Previous ingredient consistency checks
-- excluded NULL values.
-- Missing values should not be replaced
-- without establishing their business meaning.
-- Further investigation is required to identify
-- whether missingness is product-specific.

-- 18. Investigate missing ingredient distribution
-- Purpose: Determine whether missing ingredient
-- values are concentrated within specific products.
SELECT product_id,
       product_name,
       COUNT(DISTINCT sku_id) AS sku_count,
       COUNT(*) FILTER (WHERE ingredient IS NULL) AS missing_ingredient,
       COUNT(ingredient) AS available_ingredient,
       ROUND(100.0 * COUNT(*) FILTER (WHERE ingredient IS NULL) / COUNT(*), 2) AS missing_ingredient_pct
FROM raw.product_info t
GROUP BY product_id, product_name
HAVING COUNT(*) FILTER (WHERE ingredient IS NULL) >= 1
ORDER BY missing_ingredient_pct DESC, product_id;
-- Findings:
-- 10 of 24 products (41.67%) contain missing
-- ingredient values.
-- Five products have completely missing
-- ingredient information across six SKUs.
-- Five products have partially missing
-- ingredient information across six SKUs.
-- The remaining 14 products have complete
-- ingredient information.
-- Total missing values reconcile with the
-- 12 missing records identified previously.

-- Business implications:
-- Ingredient missingness occurs at both
-- product and SKU levels.
-- Ingredient-based analysis may have
-- incomplete product coverage.
-- NULL values will be preserved because
-- their underlying cause remains unverified.
-- Imputation cannot be justified without
-- supporting business documentation.

-- 19. Validate remaining numerical attributes
-- Purpose: Identify missing, zero and negative
-- values in the remaining numerical product
-- attributes before data transformation.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE price_1 IS NULL) AS missing_price_1,
       COUNT(*) FILTER (WHERE price_1 = 0) AS zero_price_1,
       COUNT(*) FILTER (WHERE price_1 < 0) AS negative_price_1,
       COUNT(*) FILTER (WHERE price_2 IS NULL) AS missing_price_2,
       COUNT(*) FILTER (WHERE price_2 = 0) AS zero_price_2,
       COUNT(*) FILTER (WHERE price_2 < 0) AS negative_price_2,
       COUNT(*) FILTER (WHERE price_3 IS NULL) AS missing_price_3,
       COUNT(*) FILTER (WHERE price_3 = 0) AS zero_price_3,
       COUNT(*) FILTER (WHERE price_3 < 0) AS negative_price_3,
       COUNT(*) FILTER (WHERE freq = 0) AS zero_freq,
       COUNT(*) FILTER (WHERE freq < 0) AS negative_freq,
       COUNT(*) FILTER (WHERE in_packet = 0) AS zero_in_packet,
       COUNT(*) FILTER (WHERE in_packet < 0) AS negative_in_packet,
       COUNT(*) FILTER (WHERE total_volume = 0) AS zero_total_volume,
       COUNT(*) FILTER (WHERE total_volume < 0) AS negative_total_volume,
       COUNT(*) FILTER (WHERE total_price = 0) AS zero_total_price,
       COUNT(*) FILTER (WHERE total_price < 0) AS negative_total_price
FROM raw.product_info t;
-- Findings:
-- The product table contains 42 SKU records.
-- Price_1 contains five missing values (11.90%).
-- Price_2 and price_3 each contain 18 missing
-- values (42.86%).
-- Total_volume and total_price each contain
-- 21 zero values (50%).
-- No negative values were detected across
-- the seven audited numerical attributes.

-- Business implications:
-- Missing pricing values may limit pricing
-- comparisons and product-level analysis.
-- Zero volume and total price values may
-- distort commercial calculations.
-- Identical anomaly counts do not establish
-- that the same SKU records are affected.
-- Original values will be preserved until
-- their business significance is established.

-- 20. Validate relationships between numerical anomalies
-- Purpose: Determine whether missing pricing values
-- and zero volume and total price values occur
-- within the same SKU records.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE price_2 IS NULL AND price_3 IS NULL) AS both_price_2_3_missing,
       COUNT(*) FILTER (WHERE price_2 IS NULL AND price_3 IS NOT NULL) AS only_price_2_missing,
       COUNT(*) FILTER (WHERE price_3 IS NULL AND price_2 IS NOT NULL) AS only_price_3_missing,
       COUNT(*) FILTER (WHERE price_1 IS NULL AND price_2 IS NULL AND price_3 IS NULL) AS all_prices_missing,
       COUNT(*) FILTER (WHERE total_volume = 0 AND total_price = 0) AS both_volume_price_zero,
       COUNT(*) FILTER (WHERE total_volume = 0 AND total_price != 0) AS only_volume_zero,
       COUNT(*) FILTER (WHERE total_price = 0 AND total_volume != 0) AS only_price_zero
FROM raw.product_info t;
-- Findings:
-- Price_2 and price_3 are missing together
-- across 18 SKU records (42.86%).
-- Five of these records also lack price_1.
-- 24 SKUs contain all three pricing values.
-- 13 SKUs contain only price_1.
-- Total_volume and total_price are simultaneously
-- zero across 21 SKU records (50%).
-- No isolated anomalies were detected within
-- either pair of attributes.

-- Business implications:
-- Missing pricing values follow a systematic
-- pattern rather than independent missingness.
-- Zero volume and total price values suggest
-- a relationship between these attributes.
-- Business definitions must be established
-- before applying imputation or exclusion.
-- Original values will be preserved.

-- ========================================
-- SECTION 2: SHOP TABLE DATA QUALITY AUDIT
-- ========================================

-- 21. Inspect initial shop records
-- Purpose: Examine the structure and contents
-- of the imported shop dataset.
SELECT * 
FROM raw.shop_info_with_geo siwg
LIMIT 10;
-- Findings:
-- The shop table contains 16 attributes.
-- The initial 10 sampled records contain
-- distinct shop identifiers.
-- All sampled visit_target values are missing.
-- Multiple shops share identical coordinates.
-- Categorical attributes contain encoded values.
-- Geometry is represented using WKT points.

-- Business implications:
-- The dataset supports geographical and
-- shop-level segmentation.
-- Shared coordinates should not automatically
-- be treated as duplicate shop records.
-- Encoded classifications require careful
-- interpretation during business analysis.
-- Sample observations require full-table validation.

-- 22. Validate shop table granularity and identifiers
-- Purpose: Establish record count, shop identifier
-- uniqueness and potential identifier quality issues
-- before cross-table integration.
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT shop_code) AS unique_shops,
       COUNT(*) FILTER (WHERE shop_code IS NULL) AS missing_shop_codes,
       COUNT(*) FILTER (WHERE TRIM(shop_code) = '') AS blank_shop_codes,
       COUNT(*) FILTER (WHERE shop_code != TRIM(shop_code)) AS untrimmed_shop_codes,
       COUNT(shop_code) - COUNT(DISTINCT shop_code) AS duplicate_shop_codes
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- The shop table contains 832,891 records
-- and 832,881 distinct shop identifiers.
-- Ten excess duplicate shop code occurrences
-- were detected (approximately 0.0012%).
-- No missing, blank or untrimmed shop
-- identifiers were detected.

-- Business implications:
-- Shop_code currently violates the uniqueness
-- requirement of a primary key.
-- Duplicate identifiers may inflate product
-- target quantities during table joins.
-- Duplicate records must be investigated
-- before deduplication and data modelling.

-- 23. Identify duplicated shop identifiers
-- Purpose: Determine which shop identifiers
-- are duplicated and quantify their frequency
-- before investigating record-level differences.
SELECT shop_code,
       COUNT(shop_code) AS record_count,
       COUNT(shop_code)-1 AS excess_duplicates
FROM raw.shop_info_with_geo siwg
GROUP BY shop_code
HAVING COUNT(shop_code)>1
ORDER BY record_count DESC, shop_code;
-- Findings:
-- Ten distinct shop identifiers are duplicated.
-- Each affected identifier appears exactly twice.
-- Twenty records are associated with duplicated
-- shop identifiers.
-- Ten excess duplicate occurrences reconcile
-- with the previous identifier integrity check.

-- Business implications:
-- Duplicate identifiers are distributed across
-- ten shops rather than concentrated within
-- a smaller number of shops.
-- Record-level comparison is required to
-- distinguish identical duplicates from
-- conflicting shop information.

-- 24. Retrieve records with duplicated shop identifiers
-- Purpose: Examine all attributes associated with
-- duplicated shop identifiers to determine whether
-- the records are identical or conflicting.
SELECT * 
FROM raw.shop_info_with_geo siwg
WHERE shop_code IN (SELECT shop_code FROM raw.shop_info_with_geo GROUP BY shop_code HAVING COUNT(shop_code)>1)
ORDER BY shop_code;
-- Findings:
-- Twenty records associated with ten duplicated
-- shop identifiers were retrieved.
-- All ten duplicate pairs are identical across
-- the 16 exported attributes.
-- No conflicting shop information was detected.

-- Business implications:
-- Identical duplicate records can be removed
-- without losing distinct shop information.
-- SELECT DISTINCT will be used during staging
-- table creation, subject to SQL validation.
-- The expected deduplicated record count
-- is 832,881.
-- The raw table will remain unchanged.

-- 25. Validate complete record duplication
-- Purpose: Confirm the number of identical
-- full-row duplicates and establish the expected
-- record count after deduplication.
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT siwg) AS unique_records,
       COUNT(*) - COUNT(DISTINCT siwg) AS identical_duplicates
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- The raw shop table contains 832,891 records.
-- There are 832,881 distinct complete records.
-- Ten identical excess records were confirmed.
-- The distinct record count equals the distinct
-- shop identifier count.
-- No conflicting duplicate records exist.

-- Business implications:
-- Full-row deduplication can be performed
-- without losing distinct shop information.
-- SELECT DISTINCT is an appropriate
-- deduplication method for this dataset.
-- Shop_code can serve as a primary key
-- after successful deduplication.
-- The raw table will remain unchanged.

-- 26. Validate shop attribute completeness
-- Purpose: Identify missing shop attributes
-- that could affect geographical segmentation,
-- distribution analysis and commercial planning.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE organizer IS NULL) AS missing_organizer,
       COUNT(*) FILTER (WHERE place_nature IS NULL) AS missing_place_nature,
       COUNT(*) FILTER (WHERE place_name IS NULL) AS missing_place_name,
       COUNT(*) FILTER (WHERE freq_type IS NULL) AS missing_freq_type,
       COUNT(*) FILTER (WHERE shop_type IS NULL) AS missing_shop_type,
       COUNT(*) FILTER (WHERE shop_style IS NULL) AS missing_shop_style,
       COUNT(*) FILTER (WHERE shop_importance IS NULL) AS missing_shop_importance,
       COUNT(*) FILTER (WHERE ss_importance IS NULL) AS missing_ss_importance,
       COUNT(*) FILTER (WHERE visit_target IS NULL) AS missing_visit_target,
       COUNT(*) FILTER (WHERE geometry IS NULL) AS missing_geometry,
       COUNT(*) FILTER (WHERE zila IS NULL) AS missing_zila,
       COUNT(*) FILTER (WHERE upazila IS NULL) AS missing_upazila,
       COUNT(*) FILTER (WHERE division IS NULL) AS missing_division,
       COUNT(*) FILTER (WHERE latitude IS NULL) AS missing_latitude,
       COUNT(*) FILTER (WHERE longitude IS NULL) AS missing_longitude
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- The raw shop table contains 832,891 records.
-- Latitude and longitude each contain
-- 113,064 NULL values (13.57%).
-- No SQL NULL values were detected in
-- the remaining 13 inspected attributes.
-- Geometry contains no NULL values despite
-- missing latitude and longitude values.

-- Business implications:
-- Missing coordinates may limit spatial
-- mapping and location-based analysis.
-- Administrative geographical attributes
-- appear complete based on NULL checks.
-- Non-NULL attributes require further
-- validation for blanks and invalid values.
-- Missing coordinates should not be
-- imputed without supporting evidence.

-- 27. Validate geographical coordinate integrity
-- Purpose: Identify missing coordinate pairs,
-- incomplete coordinate pairs and invalid
-- geographical coordinate values.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE latitude IS NULL AND longitude IS NULL) AS both_coordinates_missing,
       COUNT(*) FILTER (WHERE latitude IS NULL AND longitude IS NOT NULL) AS only_latitude_missing,
       COUNT(*) FILTER (WHERE longitude IS NULL AND latitude IS NOT NULL) AS only_longitude_missing,
       COUNT(*) FILTER (WHERE latitude IS NOT NULL AND longitude IS NOT NULL) AS both_coordinates_present,
       COUNT(*) FILTER (WHERE latitude NOT BETWEEN -90 AND 90) AS invalid_latitude,
       COUNT(*) FILTER (WHERE longitude NOT BETWEEN -180 AND 180) AS invalid_longitude,
       COUNT(*) FILTER (WHERE latitude = 0 AND longitude = 0) AS both_zero
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- Both coordinates are missing in 113,064
-- records, representing 13.57% of the dataset.
-- The remaining 719,827 records contain
-- complete coordinate pairs.
-- No partially missing coordinate pairs exist.
-- No coordinates fall outside globally
-- acceptable numerical ranges.
-- No coordinate pairs contain (0, 0).

-- Business implications:
-- Records with complete coordinates can
-- support spatial analysis, subject to
-- further geographical validation.
-- Records with missing coordinates should
-- be retained for non-spatial analysis.
-- Missing coordinates will remain NULL.
-- Global coordinate validity does not
-- establish location accuracy within Bangladesh.

-- 28. Validate text attribute completeness
-- Purpose: Identify empty or whitespace-only
-- values that were not detected during
-- SQL NULL validation.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE TRIM(organizer) = '') AS blank_organizer,
       COUNT(*) FILTER (WHERE TRIM(place_nature) = '') AS blank_place_nature,
       COUNT(*) FILTER (WHERE TRIM(place_name) = '') AS blank_place_name,
       COUNT(*) FILTER (WHERE TRIM(freq_type) = '') AS blank_freq_type,
       COUNT(*) FILTER (WHERE TRIM(shop_type) = '') AS blank_shop_type,
       COUNT(*) FILTER (WHERE TRIM(shop_style) = '') AS blank_shop_style,
       COUNT(*) FILTER (WHERE TRIM(shop_importance) = '') AS blank_shop_importance,
       COUNT(*) FILTER (WHERE TRIM(ss_importance) = '') AS blank_ss_importance,
       COUNT(*) FILTER (WHERE TRIM(visit_target) = '') AS blank_visit_target,
       COUNT(*) FILTER (WHERE TRIM(geometry) = '') AS blank_geometry,
       COUNT(*) FILTER (WHERE TRIM(zila) = '') AS blank_zila,
       COUNT(*) FILTER (WHERE TRIM(upazila) = '') AS blank_upazila,
       COUNT(*) FILTER (WHERE TRIM(division) = '') AS blank_division
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- Seven retail and organizational attributes
-- each contain 85,167 blank values (10.23%).
-- Place_nature contains 111,559 blank values
-- (13.39%).
-- Visit_target contains 830,306 blank values
-- (99.69%), leaving only 2,585 non-blank records.
-- Division, zila and upazila each contain
-- 113,202 blank values (13.59%).
-- No blank geometry values were detected.
-- Missing information is predominantly stored
-- as blank strings rather than SQL NULL values
-- within the inspected text attributes.

-- Business implications:
-- Blank text values should be standardized
-- to NULL during staging.
-- Visit_target lacks sufficient coverage
-- for representative commercial analysis.
-- Retail and geographical segmentation
-- remain possible with incomplete coverage.
-- Missing-value patterns require cross-column
-- validation before final transformation.
-- Records should not be removed solely
-- because individual attributes are missing.

-- 29. Validate administrative geographical consistency
-- Purpose: Determine whether missing administrative
-- geographical information occurs together and
-- assess its relationship with missing coordinates.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE TRIM(zila) = '' AND TRIM(upazila) = '' AND TRIM(division) = '') AS all_admin_missing,
       COUNT(*) FILTER (WHERE TRIM(zila) != '' AND TRIM(upazila) != '' AND TRIM(division) != '') AS all_admin_present,
       COUNT(*) FILTER (WHERE (TRIM(zila) = '' OR TRIM(upazila) = '' OR TRIM(division) = '') AND NOT (TRIM(zila) = '' AND TRIM(upazila) = '' AND TRIM(division) = '')) AS partial_admin_missing,
       COUNT(*) FILTER (WHERE (TRIM(zila) = '' AND TRIM(upazila) = '' AND TRIM(division) = '') AND (latitude IS NULL AND longitude IS NULL)) AS admin_and_coordinates_missing,
       COUNT(*) FILTER (WHERE (TRIM(zila) = '' AND TRIM(upazila) = '' AND TRIM(division) = '') AND (latitude IS NOT NULL AND longitude IS NOT NULL)) AS admin_missing_coordinates_present,
       COUNT(*) FILTER (WHERE (TRIM(zila) != '' AND TRIM(upazila) != '' AND TRIM(division) != '') AND (latitude IS NULL AND longitude IS NULL)) AS admin_present_coordinates_missing
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- Administrative geographical attributes
-- are jointly missing in 113,202 records.
-- All three attributes are present in
-- 719,689 records (86.41%).
-- No partially populated administrative
-- geographical records were detected.
-- A total of 113,064 records lack both
-- administrative information and coordinates.
-- Only 138 records contain coordinates
-- without administrative information.
-- No records contain administrative
-- information without coordinates.

-- Business implications:
-- Regional distribution analysis can cover
-- 86.41% of raw shop records.
-- Spatial analysis can potentially cover
-- 86.43% of raw shop records.
-- Records lacking geographical information
-- should remain available for other analyses.
-- Missing administrative classifications
-- will not be imputed without verification.

-- 30. Investigate geometry values for missing coordinates
-- Purpose: Identify geometry representations
-- associated with missing latitude and longitude
-- and determine whether placeholder values exist.
SELECT geometry,
       COUNT(geometry) AS record_count
FROM raw.shop_info_with_geo siwg
WHERE latitude IS NULL AND longitude IS NULL
GROUP BY geometry
ORDER BY record_count DESC LIMIT 10;
-- Findings:
-- POINT EMPTY was identified as a geometry
-- representation for missing coordinates.
-- This representation contains no usable
-- spatial location despite being non-NULL
-- and non-blank.
-- All 113,064 records with missing coordinates
-- contain POINT EMPTY, confirming a consistent
-- representation of missing spatial information.

-- Business implications:
-- Conventional NULL and blank-value checks
-- do not detect empty geometry objects.
-- POINT EMPTY should be standardized to
-- NULL during staging.
-- Affected records should remain available
-- for non-spatial commercial analysis.

-- 31. Validate Bangladesh geographical boundaries
-- Purpose: Identify potential geographical
-- outliers and inconsistencies between populated
-- coordinates and empty geometry representations.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE latitude IS NOT NULL AND longitude IS NOT NULL) AS both_coordinates_present,
       COUNT(*) FILTER (WHERE latitude NOT BETWEEN 20.5 AND 26.7) AS outside_latitude,
       COUNT(*) FILTER (WHERE longitude NOT BETWEEN 88.0 AND 92.7) AS outside_longitude,
       COUNT(*) FILTER (WHERE (latitude NOT BETWEEN 20.5 AND 26.7) OR (longitude NOT BETWEEN 88.0 AND 92.7)) AS outside_either,
       COUNT(*) FILTER (WHERE latitude BETWEEN 20.5 AND 26.7 AND longitude BETWEEN 88.0 AND 92.7) AS within_both,
       COUNT(*) FILTER (WHERE (latitude IS NOT NULL AND longitude IS NOT NULL) AND geometry = 'POINT EMPTY') AS present_coordinates_empty_geometry
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- All 719,827 populated coordinate pairs
-- fall within the approximate geographical
-- bounding box of Bangladesh.
-- No geographical outliers were detected.
-- No populated coordinate pairs are
-- associated with POINT EMPTY geometry.

-- Business implications:
-- Populated coordinates can be retained
-- for preliminary spatial analysis.
-- No coordinate records require exclusion
-- based on bounding-box validation.
-- Missing spatial information should be
-- standardized to NULL during staging.
-- Bounding-box validation does not confirm
-- precise national boundary membership.

-- 32. Examine administrative geographical distribution
-- Purpose: Identify recorded divisions and assess
-- regional shop coverage and administrative
-- classification consistency.
SELECT division,
       COUNT(DISTINCT zila) AS unique_zilas,
       COUNT(DISTINCT upazila) AS unique_upazilas,
       COUNT(DISTINCT shop_code) AS unique_shops
FROM raw.shop_info_with_geo siwg
WHERE TRIM(division) != ''
GROUP BY division
ORDER BY unique_shops DESC;
-- Findings:
-- All eight divisions and 64 distinct
-- district classifications are represented.
-- A total of 719,679 distinct shops contain
-- administrative geographical information.
-- Dhaka has the largest registered retail
-- presence with 220,775 shops (30.68%).
-- Dhaka and Chittagong collectively account
-- for 48.57% of geographically classified shops.
-- Barisal has the smallest registered retail
-- presence with 35,700 shops.
-- All ten excess duplicate records occur
-- within geographically classified records.

-- Business implications:
-- The dataset supports nationwide regional
-- retail distribution analysis.
-- Dhaka and Chittagong represent the largest
-- concentrations of registered retail outlets.
-- Regional shop counts can support commercial
-- planning and target allocation analysis.
-- Shop concentration does not independently
-- establish sales performance or market demand.
-- Division naming should be standardized
-- during data transformation.

-- 33. Profile retail segmentation attributes
-- Purpose: Establish the cardinality of
-- categorical shop attributes and assess
-- their suitability for commercial segmentation.
SELECT COUNT(DISTINCT shop_code) AS total_shops,
       COUNT(DISTINCT organizer) FILTER (WHERE TRIM(organizer) != '') AS unique_organizers,
       COUNT(DISTINCT place_nature) FILTER (WHERE TRIM(place_nature) != '') AS unique_place_natures,
       COUNT(DISTINCT place_name) FILTER (WHERE TRIM(place_name) != '') AS unique_place_names,
       COUNT(DISTINCT freq_type) FILTER (WHERE TRIM(freq_type) != '') AS unique_freq_types,
       COUNT(DISTINCT shop_type) FILTER (WHERE TRIM(shop_type) != '') AS unique_shop_types,
       COUNT(DISTINCT shop_style) FILTER (WHERE TRIM(shop_style) != '') AS unique_shop_styles,
       COUNT(DISTINCT shop_importance) FILTER (WHERE TRIM(shop_importance) != '') AS unique_shop_importance,
       COUNT(DISTINCT ss_importance) FILTER (WHERE TRIM(ss_importance) != '') AS unique_ss_importance
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- The dataset contains 832,881 distinct shops.
-- Organizer contains 62 distinct non-blank values.
-- Place_nature contains 10 distinct values.
-- Place_name contains 86,217 distinct values.
-- Freq_type contains 1,277 distinct values.
-- Shop_type contains 12 distinct values.
-- Shop_style and shop_importance each
-- contain three distinct values.
-- SS_importance contains seven distinct values.

-- Business implications:
-- Low-cardinality attributes are suitable
-- candidates for retail segmentation and
-- dashboard filtering.
-- High-cardinality attributes are better
-- suited to detailed analysis and search.
-- Freq_type requires further investigation
-- before inclusion in commercial analysis.
-- Original category values should be preserved
-- until their business meanings are established.

-- 34. Investigate frequency type classifications
-- Purpose: Examine the most frequently occurring
-- frequency type values and identify potential
-- classification or formatting inconsistencies.
SELECT freq_type,
       COUNT(DISTINCT shop_code) AS unique_shops,
       LENGTH(freq_type) AS value_length
FROM raw.shop_info_with_geo siwg
WHERE TRIM(freq_type) != ''
GROUP BY freq_type
ORDER BY unique_shops DESC LIMIT 20;
-- Findings:
-- All 20 most frequently occurring frequency
-- classifications follow the freq_XXX format.
-- All inspected values contain eight characters.
-- Shop counts range from 2,505 to 2,783
-- across the 20 inspected classifications.
-- The values appear to represent encoded
-- operational classifications.

-- Business implications:
-- Frequency classifications should be preserved
-- in their original form during transformation.
-- Numerical suffixes should not be interpreted
-- as measurable visit frequencies.
-- Freq_type will be excluded from primary
-- dashboard segmentation until its business
-- definition is established.
-- Findings are limited to the top 20 values.

-- 35. Validate categorical text standardization
-- Purpose: Identify leading and trailing spaces
-- that may create inconsistent classifications
-- during aggregation and data modelling.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE organizer != TRIM(organizer)) AS untrimmed_organizer,
       COUNT(*) FILTER (WHERE place_nature != TRIM(place_nature)) AS untrimmed_place_nature,
       COUNT(*) FILTER (WHERE place_name != TRIM(place_name)) AS untrimmed_place_name,
       COUNT(*) FILTER (WHERE freq_type != TRIM(freq_type)) AS untrimmed_freq_type,
       COUNT(*) FILTER (WHERE shop_type != TRIM(shop_type)) AS untrimmed_shop_type,
       COUNT(*) FILTER (WHERE shop_style != TRIM(shop_style)) AS untrimmed_shop_style,
       COUNT(*) FILTER (WHERE shop_importance != TRIM(shop_importance)) AS untrimmed_shop_importance,
       COUNT(*) FILTER (WHERE ss_importance != TRIM(ss_importance)) AS untrimmed_ss_importance,
       COUNT(*) FILTER (WHERE zila != TRIM(zila)) AS untrimmed_zila,
       COUNT(*) FILTER (WHERE upazila != TRIM(upazila)) AS untrimmed_upazila,
       COUNT(*) FILTER (WHERE division != TRIM(division)) AS untrimmed_division
FROM raw.shop_info_with_geo siwg;
-- Findings:
-- No leading or trailing spaces were detected
-- across the 11 categorical attributes.
-- All untrimmed record counts returned zero.

-- Business implications:
-- No category fragmentation caused by ordinary
-- leading or trailing spaces was identified.
-- TRIM will still be applied during staging
-- as a preventive standardization measure.
-- Empty strings will be converted to NULL.
-- Capitalization and spelling inconsistencies
-- are not assessed by this validation.

-- ==================================================
-- SECTION 3: PRODUCT TARGET TABLE DATA QUALITY AUDIT
-- ==================================================

-- 36. Inspect product target table structure
-- Purpose: Examine the imported dataset,
-- identify its structure, and establish
-- the basis for target data quality validation.
SELECT * 
FROM raw.product_target_for_shop ptfs
LIMIT 10;
-- Findings:
-- The target table contains 19 columns:
-- one shop identifier, 17 product target
-- columns and one total target column.
-- All 10 inspected shop codes are distinct.
-- No missing or negative values were observed
-- within the sample.
-- Zero and fractional target values are present.
-- The dataset follows a wide-format structure.

-- Business implications:
-- Shop_code is a potential relationship key.
-- Product target columns require unpivoting
-- for relational data modelling.
-- Product coverage must be reconciled
-- against the product master.
-- Total target calculations require validation.
-- Target units and business definitions
-- remain unverified.

-- 37. Validate target table granularity
-- and shop identifier integrity
-- Purpose: Establish record count, identifier
-- completeness and potential duplication
-- before cross-table relationship validation.
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT shop_code) AS unique_shops,
       COUNT(*) FILTER (WHERE shop_code IS NULL) AS missing_shop_codes,
       COUNT(*) FILTER (WHERE TRIM(shop_code) = '') AS blank_shop_codes,
       COUNT(*) FILTER (WHERE shop_code != TRIM(shop_code)) AS untrimmed_shop_codes,
       COUNT(shop_code) - COUNT(DISTINCT shop_code) AS duplicate_shop_codes
FROM raw.product_target_for_shop ptfs;
-- Findings:
-- The target table contains 853,731 records.
-- There are 832,882 distinct non-NULL shop codes.
-- No NULL or untrimmed shop codes were detected.
-- There are 20,850 blank shop codes,
-- representing approximately 2.44% of records.
-- Blank strings account for the additional
-- distinct identifier and all 20,849 excess
-- duplicate identifier occurrences.
-- There are 832,881 distinct non-blank
-- shop codes with no excess duplication.

-- Business implications:
-- Non-blank shop codes are unique within
-- the product target table.
-- Blank identifiers cannot reliably establish
-- relationships with the shop master.
-- Blank-identifier records require further
-- investigation before exclusion.
-- Cross-table identifier matching is required
-- to confirm referential integrity.

-- 38. Investigate blank shop identifier records
-- Purpose: Determine whether records without
-- valid shop identifiers contain populated
-- product target information.
SELECT COUNT(*) AS blank_shop_records,
       COUNT(*) FILTER (WHERE "Total" IS NULL) AS missing_total,
       COUNT(*) FILTER (WHERE "Total" = 0) AS zero_total,
       COUNT(*) FILTER (WHERE "Total" > 0) AS positive_total,
       COUNT(*) FILTER (WHERE "Total" < 0) AS negative_total,
       ROUND((SUM("Total"))::NUMERIC, 2) AS sum_total
FROM raw.product_target_for_shop ptfs
WHERE TRIM(shop_code) = '';
-- Findings:
-- 20,850 records contain blank shop identifiers.
-- 20,595 records contain positive total targets,
-- representing 98.78% of blank-identifier records.
-- 255 records contain zero total targets.
-- No NULL or negative total targets were detected.
-- The combined total target value is 254,788.
-- Average target per blank-identifier record
-- is approximately 12.22.

-- Business implications:
-- Blank-identifier records contain commercially
-- relevant target information.
-- Excluding these records would reduce the
-- reported aggregate target value.
-- These records cannot be reliably attributed
-- to individual shops or geographical regions.
-- Preserve unassigned targets separately
-- from shop-level analysis.
-- Target measurement units remain unverified.

-- 39. Quantify unassigned target contribution
-- Purpose: Measure the proportion of aggregate
-- product targets associated with records
-- lacking valid shop identifiers.
WITH targets AS (
SELECT COUNT(*) AS total_records,
       (SUM("Total"))::NUMERIC AS overall_target,
       (SUM("Total") FILTER (WHERE TRIM(shop_code) != ''))::NUMERIC AS assigned_target,
       (SUM("Total") FILTER (WHERE TRIM(shop_code) = '' OR shop_code IS NULL))::NUMERIC AS unassigned_target
FROM raw.product_target_for_shop ptfs
)
SELECT total_records,
       ROUND(overall_target, 2) AS overall_target,
       ROUND(assigned_target, 2) AS assigned_target,
       ROUND(unassigned_target, 2) AS unassigned_target,
       ROUND(100.0 * unassigned_target / overall_target, 2) AS unassigned_target_pct
FROM targets;
-- Findings:
-- The target table contains 853,731 records.
-- The reported overall target is 19,497,000.
-- Assigned targets amount to 19,242,200.
-- Unassigned targets amount to 254,788,
-- representing 1.31% of overall targets.
-- Unassigned records represent 2.44%
-- of total records.
-- Average assigned target per record is 23.10,
-- compared with 12.22 for unassigned records.
-- A reconciliation discrepancy of 12 exists
-- between overall and combined target values.
-- The cause requires numerical validation.

-- Business implications:
-- Record-level missingness exceeds the
-- proportional impact on aggregate targets.
-- Excluding unassigned records would
-- understate reported aggregate targets.
-- Unassigned targets should remain visible
-- in overall reporting but be excluded
-- from shop-level and geographical analysis.
-- Assigned status currently indicates
-- identifier presence, not verified matching.

-- 40. Investigate target numerical precision
-- Purpose: Identify the stored numerical
-- data type and assess the impact of casting
-- before versus after aggregation.
SELECT PG_TYPEOF(MIN("Total")) AS total_data_type,
       PG_TYPEOF(SUM("Total")) AS sum_data_type,
       ROUND((SUM("Total"))::NUMERIC, 2) AS sum_cast_after,
       ROUND(SUM("Total"::NUMERIC), 2) AS sum_cast_before
FROM raw.product_target_for_shop ptfs;
-- Findings:
-- The Total column uses the REAL data type.
-- SUM(Total) also returns the REAL data type.
-- Casting after aggregation produces
-- a total of 19,497,000.00.
-- Casting before aggregation produces
-- a total of 19,496,507.56.
-- The numerical difference is 492.44,
-- representing approximately 0.00253%.

-- Business implications:
-- Single-precision floating-point aggregation
-- introduces numerical discrepancies.
-- Target values should be converted to NUMERIC
-- before aggregation in the analytical layer.
-- Casting after aggregation cannot reverse
-- accumulated floating-point errors.
-- Precision lost during ingestion may not
-- be recoverable through casting alone.
-- Aggregate target reconciliation must be
-- repeated using decimal arithmetic.

-- 41. Reconcile targets using decimal arithmetic
-- Purpose: Validate aggregate target consistency
-- after eliminating floating-point accumulation
-- errors through pre-aggregation casting.
WITH targets AS (
SELECT COUNT(*) AS total_records,
       SUM("Total"::NUMERIC) AS overall_target,
       SUM("Total"::NUMERIC) FILTER (WHERE TRIM(shop_code) != '') AS assigned_target,
       SUM("Total"::NUMERIC) FILTER (WHERE TRIM(shop_code) = '' OR shop_code IS NULL) AS unassigned_target
FROM raw.product_target_for_shop ptfs
)
SELECT total_records,
       ROUND(overall_target, 2) AS overall_target,
       ROUND(assigned_target, 2) AS assigned_target,
       ROUND(unassigned_target, 2) AS unassigned_target,
       ROUND(100.0 * unassigned_target / overall_target, 2) AS unassigned_target_pct,
       ROUND(overall_target - (assigned_target + unassigned_target), 2) AS reconciliation_difference
FROM targets;
-- Findings:
-- Pre-aggregation casting to NUMERIC produces
-- an overall target of 19,496,507.56.
-- Assigned targets amount to 19,241,719.11.
-- Unassigned targets amount to 254,788.45,
-- representing 1.31% of overall targets.
-- The reconciliation difference is zero
-- at two decimal places.
-- The previously observed floating-point
-- reconciliation discrepancy is resolved.

-- Business implications:
-- Target values should be converted to NUMERIC
-- before aggregation.
-- The reconciled overall target establishes
-- a provisional baseline for data transformation
-- and dashboard validation.
-- Unassigned targets must remain separately
-- identifiable in aggregate reporting.
-- Original source precision and product-level
-- target consistency require further validation.

-- 42. Validate overall target numerical integrity
-- Purpose: Identify missing, zero and negative
-- total targets and establish the statistical
-- distribution of total target values.
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE "Total" IS NULL) AS missing_total,
       COUNT(*) FILTER (WHERE "Total" = 0) AS zero_total,
       COUNT(*) FILTER (WHERE "Total" < 0) AS negative_total,
       COUNT(*) FILTER (WHERE "Total" > 0) AS positive_total,
       ROUND((MIN("Total"))::NUMERIC, 2) AS min_target,
       ROUND((MAX("Total"))::NUMERIC, 2) AS max_target,
       ROUND((AVG("Total"::NUMERIC))::NUMERIC, 2) AS avg_target,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY "Total"))::NUMERIC, 2) AS median_target,
       ROUND((STDDEV_POP("Total"::NUMERIC))::NUMERIC, 2) AS stddev_target
FROM raw.product_target_for_shop ptfs;
-- Findings:
-- The target table contains 853,731 records.
-- 118,656 total targets are missing,
-- representing approximately 13.90%.
-- 3,435 records contain zero targets.
-- 731,640 records contain positive targets.
-- No negative targets were detected.
-- The minimum target is 0.00 and the
-- maximum target is 91,282.90.
-- The mean target is 26.52, compared
-- with a median of 13.25.
-- Population standard deviation is 256.63.
-- The coefficient of variation is 967.68%.

-- Business implications:
-- Missing targets must remain distinct
-- from explicitly recorded zero targets.
-- Mean and median differences suggest
-- a potentially right-skewed distribution.
-- High variability and extreme values
-- require further investigation.
-- Median may provide a more representative
-- measure of a typical target record.
-- Extreme values must not be removed
-- without sufficient business justification.

-- 43. Profile total target distribution
-- Purpose: Examine target percentiles
-- and assess the concentration of extreme
-- values within the overall distribution.
SELECT COUNT("Total") AS populated_targets,
       ROUND((PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY "Total"))::NUMERIC, 2) AS p25_target,
       ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY "Total"))::NUMERIC, 2) AS p50_target,
       ROUND((PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY "Total"))::NUMERIC, 2) AS p75_target,
       ROUND((PERCENTILE_CONT(0.9) WITHIN GROUP (ORDER BY "Total"))::NUMERIC, 2) AS p90_target,
       ROUND((PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY "Total"))::NUMERIC, 2) AS p95_target,
       ROUND((PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY "Total"))::NUMERIC, 2) AS p99_target
FROM raw.product_target_for_shop ptfs;
-- Findings:
-- 735,075 records contain populated targets.
-- The 25th percentile is 8.17.
-- The median is 13.25.
-- The 75th percentile is 22.96.
-- The 90th percentile is 42.73.
-- The 95th percentile is 66.85.
-- The 99th percentile is 191.12.
-- The interquartile range is 14.79.
-- Target values increase substantially
-- towards the upper tail.

-- Business implications:
-- Median and percentile measurements
-- should supplement average targets.
-- Extreme target values may disproportionately
-- influence aggregate commercial indicators.
-- Upper-tail records require investigation
-- before any exclusion or adjustment.
-- Statistical outliers are not necessarily
-- data quality errors.

-- 44. Quantify upper-tail target concentration
-- Purpose: Assess the contribution of extreme
-- target records to overall target volume
-- and identify potential KPI distortion.
WITH stats AS (
SELECT COUNT("Total") AS populated_targets,
       SUM("Total"::NUMERIC) AS overall_target,
       COUNT(*) FILTER (WHERE "Total"::NUMERIC > 66.85) AS above_p95_count,
       SUM("Total"::NUMERIC) FILTER (WHERE "Total"::NUMERIC > 66.85) AS above_p95_sum,
       COUNT(*) FILTER (WHERE "Total"::NUMERIC > 191.12) AS above_p99_count,
       SUM("Total"::NUMERIC) FILTER (WHERE "Total"::NUMERIC > 191.12) AS above_p99_sum,
       MAX("Total")::NUMERIC AS max_target
FROM raw.product_target_for_shop ptfs
)
SELECT populated_targets,
       ROUND(overall_target, 2) AS overall_target,
       above_p95_count,
       ROUND(above_p95_sum, 2) AS above_p95_sum,
       ROUND(100.0 * above_p95_sum / overall_target, 2) AS above_p95_pct,
       above_p99_count,
       ROUND(above_p99_sum, 2) AS above_p99_sum,
       ROUND(100.0 * above_p99_sum / overall_target, 2) AS above_p99_pct,
       ROUND(100.0 * max_target / overall_target, 2) AS max_target_pct
FROM stats;
-- Findings:
-- 36,751 records exceed the P95 threshold,
-- contributing 8,048,583.49 in target volume
-- and 41.28% of the overall target.
-- 7,351 records exceed the P99 threshold,
-- contributing 5,006,115.03 in target volume
-- and 25.68% of the overall target.
-- The largest individual target contributes
-- approximately 0.47% of the overall target.
-- Target volume is substantially concentrated
-- within a small proportion of records.

-- Business implications:
-- Aggregate targets and average target KPIs
-- are sensitive to upper-tail observations.
-- High-target records may warrant commercial
-- prioritization, subject to validation.
-- Median and percentile metrics should
-- supplement average target measurements.
-- Extreme targets must not be excluded
-- solely because of statistical concentration.

-- 45. Investigate highest individual targets
-- Purpose: Examine extreme target records
-- and determine whether they contain valid
-- shop identifiers and product allocations.
SELECT *,
       ROUND(100.0 * ("Total"::NUMERIC / 19496507.56), 4) AS target_contribution_pct
FROM raw.product_target_for_shop ptfs
WHERE "Total" IS NOT NULL
ORDER BY "Total" DESC LIMIT 20;
-- Findings:
-- The 20 highest-target records contain
-- distinct and nonblank shop identifiers.
-- Their combined target is 680,009.86,
-- representing 3.49% of the overall target.
-- Product prod_8 contributes 58.43%
-- of the combined top-20 target.
-- Product prod_8 is the largest allocation
-- in 12 of the 20 records.
-- All 20 recorded totals reconcile with
-- their individual product allocations
-- at two decimal places.

-- Business implications:
-- Extreme targets exhibit substantial
-- product-level concentration.
-- No arithmetic inconsistencies were
-- identified within the examined records.
-- Extreme records should be retained.
-- Shop identifier validity and commercial
-- justification require further validation.

-- 46. Unpivot individual product targets
-- Purpose: Transform wide product target
-- columns into a long analytical structure
-- for product-level data quality validation.
SELECT ptfs.shop_code, p.product_name, p.target_value
FROM raw.product_target_for_shop ptfs
CROSS JOIN LATERAL (VALUES
    ('prod_1', ptfs.prod_1),
    ('prod_2', ptfs.prod_2),
    ('prod_3', ptfs.prod_3),
    ('prod_4', ptfs.prod_4),
    ('prod_5', ptfs.prod_5),
    ('prod_6', ptfs.prod_6),
    ('prod_7', ptfs.prod_7),
    ('prod_8', ptfs.prod_8),
    ('prod_9', ptfs.prod_9),
    ('prod_10', ptfs.prod_10),
    ('prod_11', ptfs.prod_11),
    ('prod_12', ptfs.prod_12),
    ('prod_13', ptfs.prod_13),
    ('prod_14', ptfs.prod_14),
    ('prod_15', ptfs.prod_15),
    ('prod_16', ptfs.prod_16),
    ('prod_17', ptfs.prod_17)
) AS p(product_name, target_value)
LIMIT 34;
-- Findings:
-- The unpivoted sample contains 34 records
-- across two distinct shop identifiers.
-- Each shop contains 17 product records.
-- The sample contains 25 zero targets
-- and nine positive targets.
-- All 17 product labels are retained.
-- The wide-to-long transformation
-- operates correctly within the sample.

-- Business implications:
-- The long-format structure enables
-- product-level aggregation and filtering.
-- It supports dimensional modelling
-- and product master relationships.
-- Zero and missing target values must
-- remain distinguishable.
-- Full-dataset integrity remains subject
-- to further validation.

-- 47. Validate individual product targets
-- Purpose: Assess product-level completeness,
-- numerical validity, target distribution
-- and contribution across all 17 products.
WITH product_targets AS (
SELECT ptfs.shop_code, p.product_name, p.target_value
FROM raw.product_target_for_shop ptfs
CROSS JOIN LATERAL (VALUES
    ('prod_1', ptfs.prod_1),
    ('prod_2', ptfs.prod_2),
    ('prod_3', ptfs.prod_3),
    ('prod_4', ptfs.prod_4),
    ('prod_5', ptfs.prod_5),
    ('prod_6', ptfs.prod_6),
    ('prod_7', ptfs.prod_7),
    ('prod_8', ptfs.prod_8),
    ('prod_9', ptfs.prod_9),
    ('prod_10', ptfs.prod_10),
    ('prod_11', ptfs.prod_11),
    ('prod_12', ptfs.prod_12),
    ('prod_13', ptfs.prod_13),
    ('prod_14', ptfs.prod_14),
    ('prod_15', ptfs.prod_15),
    ('prod_16', ptfs.prod_16),
    ('prod_17', ptfs.prod_17)
) AS p(product_name, target_value)
)
SELECT product_name,
       COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE target_value IS NULL) AS missing_targets,
       COUNT(*) FILTER (WHERE target_value = 0) AS zero_targets,
       COUNT(*) FILTER (WHERE target_value < 0) AS negative_targets,
       COUNT(*) FILTER (WHERE target_value > 0) AS positive_targets,
       ROUND(MIN(target_value::NUMERIC), 2) AS min_target,
       ROUND(MAX(target_value::NUMERIC), 2) AS max_target,
       ROUND(AVG(target_value::NUMERIC), 2) AS avg_target,
       ROUND(SUM(target_value::NUMERIC), 2) AS total_target
FROM product_targets
GROUP BY product_name
ORDER BY total_target DESC NULLS LAST;
-- Findings:
-- All 17 products contain 853,731 records.
-- Each product contains 118,656 missing
-- targets, representing 13.90% of records.
-- No negative product targets were detected.
-- Product prod_8 has the highest target
-- volume at 7,015,192.64.
-- Products prod_3 and prod_10 have the
-- broadest positive target coverage.
-- Product prod_6 has only 58 positive
-- target records and a total of 49.04.
-- Combined product targets amount to
-- 19,496,507.46, differing from the
-- recorded overall target by 0.10.

-- Business implications:
-- Target volume and allocation coverage
-- should be treated as separate KPIs.
-- Missing targets must remain distinct
-- from explicitly recorded zero targets.
-- Product-level concentration supports
-- commercial portfolio analysis.
-- Row-level reconciliation is required
-- before confirming target integrity.
-- Low-allocation products should not
-- be excluded without business justification.

-- 48. Validate row-level target completeness
-- Purpose: Determine whether missing product
-- targets and missing overall targets occur
-- consistently within the same records.
WITH target_completeness AS (
SELECT "Total" AS total_target,
       NUM_NULLS(prod_1, prod_2, prod_3, prod_4, prod_5, prod_6, prod_7, prod_8, prod_9, prod_10, prod_11, prod_12, prod_13, prod_14, prod_15, prod_16, prod_17) AS missing_product_count
FROM raw.product_target_for_shop ptfs
)
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE missing_product_count = 17) AS all_products_missing,
       COUNT(*) FILTER (WHERE missing_product_count = 0) AS all_products_present,
       COUNT(*) FILTER (WHERE missing_product_count BETWEEN 1 AND 16) AS partial_products_missing,
       COUNT(*) FILTER (WHERE total_target IS NULL AND missing_product_count = 17) AS all_products_and_total_missing,
       COUNT(*) FILTER (WHERE total_target IS NOT NULL AND missing_product_count = 17) AS all_products_missing_total_present,
       COUNT(*) FILTER (WHERE total_target IS NULL AND missing_product_count = 0) AS all_products_present_total_missing
FROM target_completeness;
-- Findings:
-- 735,075 records contain all 17 product
-- targets and their corresponding total.
-- 118,656 records contain no product
-- targets and no overall target.
-- Missing targets represent 13.90%
-- of the original dataset.
-- No partially populated product records
-- or completeness inconsistencies exist.
-- Missing targets occur systematically
-- at the original record level.

-- Business implications:
-- Missing allocations must remain distinct
-- from explicitly recorded zero allocations.
-- A target availability flag can support
-- completeness reporting and KPI filtering.
-- Missing records should remain available
-- for shop coverage and data quality analysis.
-- The business cause of missing allocations
-- remains unconfirmed.

-- 49. Reconcile individual product targets
-- with recorded overall targets
-- Purpose: Identify row-level discrepancies
-- between combined product allocations
-- and recorded overall target values.
WITH target_reconciliation AS (
SELECT shop_code,
       "Total"::NUMERIC AS recorded_total,
       (prod_1::NUMERIC + prod_2::NUMERIC + prod_3::NUMERIC + prod_4::NUMERIC + prod_5::NUMERIC + prod_6::NUMERIC + prod_7::NUMERIC + prod_8::NUMERIC + prod_9::NUMERIC + prod_10::NUMERIC + prod_11::NUMERIC + prod_12::NUMERIC + prod_13::NUMERIC + prod_14::NUMERIC + prod_15::NUMERIC + prod_16::NUMERIC + prod_17::NUMERIC) AS calculated_total,
       "Total"::NUMERIC - (prod_1::NUMERIC + prod_2::NUMERIC + prod_3::NUMERIC + prod_4::NUMERIC + prod_5::NUMERIC + prod_6::NUMERIC + prod_7::NUMERIC + prod_8::NUMERIC + prod_9::NUMERIC + prod_10::NUMERIC + prod_11::NUMERIC + prod_12::NUMERIC + prod_13::NUMERIC + prod_14::NUMERIC + prod_15::NUMERIC + prod_16::NUMERIC + prod_17::NUMERIC) AS target_difference
FROM raw.product_target_for_shop ptfs
)
SELECT COUNT(*) AS total_records,
       COUNT(*) FILTER (WHERE recorded_total IS NULL) AS missing_total_records,
       COUNT(*) FILTER (WHERE recorded_total IS NOT NULL) AS populated_total_records,
       COUNT(*) FILTER (WHERE target_difference = 0) AS exact_matches,
       COUNT(*) FILTER (WHERE ABS(target_difference) > 0 AND ABS(target_difference) <= 0.01) AS within_tolerance,
       COUNT(*) FILTER (WHERE ABS(target_difference) > 0.01) AS outside_tolerance,
       ROUND(MAX(ABS(target_difference)), 6) AS max_absolute_difference,
       ROUND(AVG(ABS(target_difference)), 6) AS avg_absolute_difference,
       ROUND(SUM(target_difference), 6) AS net_difference
FROM target_reconciliation;
-- Findings:
-- Of 735,075 populated target records,
-- 735,002 reconcile exactly with their
-- combined individual product allocations.
-- 27 records contain nonzero discrepancies
-- within the provisional 0.01 tolerance.
-- 46 records exceed this tolerance.
-- The exact reconciliation rate is 99.9901%.
-- The maximum absolute discrepancy is 0.08.
-- The average absolute discrepancy is
-- 0.000003.
-- The aggregate signed discrepancy is 0.10,
-- confirming the previous reconciliation.

-- Business implications:
-- Individual product allocations demonstrate
-- a high degree of numerical consistency
-- with recorded overall targets.
-- Minor discrepancies do not justify
-- record exclusion or manual adjustment.
-- Recorded totals should be preserved
-- for reconciliation purposes.
-- Product-level targets can support
-- analytical fact table construction.
-- The precise cause of discrepancies
-- remains unconfirmed.

-- ============================================================
-- SECTION 4: CROSS-TABLE INTEGRITY AND RELATIONSHIP VALIDATION
-- ============================================================

-- 50. Validate shop identifier relationships
-- Purpose: Establish referential integrity
-- between the shop master and target tables
-- and identify unmatched shop identifiers.
WITH shop_master AS (
 SELECT DISTINCT shop_code FROM raw.shop_info_with_geo siwg WHERE shop_code IS NOT NULL AND TRIM(shop_code) != ''
), target_shops AS (
 SELECT DISTINCT shop_code FROM raw.product_target_for_shop ptfs WHERE shop_code IS NOT NULL AND TRIM(shop_code) != ''
)
SELECT COUNT(*) AS total_unique_shop_codes,
       COUNT(s.shop_code) AS master_shop_count,
       COUNT(t.shop_code) AS target_shop_count,
       COUNT(*) FILTER (WHERE s.shop_code IS NOT NULL AND t.shop_code IS NOT NULL) AS matched_shops,
       COUNT(*) FILTER (WHERE s.shop_code IS NOT NULL AND t.shop_code IS NULL) AS master_only_shops,
       COUNT(*) FILTER (WHERE s.shop_code IS NULL AND t.shop_code IS NOT NULL) AS target_only_shops
FROM shop_master s
FULL OUTER JOIN target_shops t ON s.shop_code = t.shop_code;
-- Findings:
-- Both source tables contain 832,881
-- distinct nonblank shop identifiers.
-- All valid identifiers match across
-- the two tables.
-- No unmatched valid shop identifiers
-- were identified in either table.
-- The identifier match rate is 100%.

-- Business implications:
-- Referential integrity is established
-- for all valid shop identifiers.
-- Shop-level targets can be associated
-- with geographical and retail attributes.
-- Deduplication of the shop master is
-- required to prevent target inflation.
-- Blank target identifiers must remain
-- separate from shop-level analysis.
-- Matching identifiers do not guarantee
-- that target values are populated.

-- 51. Validate product name uniqueness
-- Purpose: Determine whether product names
-- uniquely identify products and can support
-- relationships with product target data.
SELECT product_name,
       COUNT(DISTINCT product_id) AS unique_product_ids,
       COUNT(DISTINCT sku_id) AS unique_skus,
       MIN(product_id) AS min_product_id,
       MAX(product_id) AS max_product_id
FROM raw.product_info t
GROUP BY product_name
ORDER BY unique_product_ids DESC, product_name;
-- Findings:
-- All 24 distinct product names correspond
-- to exactly one product ID.
-- No ambiguous product names were identified.
-- The product master contains 42 unique SKUs
-- across 24 products.
-- 14 products contain multiple SKUs.
-- Product name suffixes do not necessarily
-- correspond to their actual product IDs.

-- Business implications:
-- Product name is a valid candidate for
-- product-level relationship mapping.
-- Direct joins to the SKU-level product
-- master could inflate target values.
-- A product-level dimension containing
-- one record per product is required.
-- Product IDs must be retrieved through
-- product name mapping rather than inferred
-- from numerical suffixes.

-- 52. Validate product target relationships
-- Purpose: Identify matched and unmatched
-- products between the product master
-- and product target data.
WITH product_master AS (
 SELECT DISTINCT product_name, product_id FROM raw.product_info t
), target_products AS (
 SELECT * FROM (VALUES ('prod_1'), ('prod_2'), ('prod_3'), ('prod_4'), ('prod_5'), ('prod_6'), ('prod_7'), ('prod_8'), ('prod_9'), ('prod_10'), ('prod_11'), ('prod_12'), ('prod_13'), ('prod_14'), ('prod_15'), ('prod_16'), ('prod_17')) AS v(product_name)
)
SELECT COALESCE(m.product_name, t.product_name) AS product_name,
       m.product_id,
       t.product_name AS target_product_name,
       CASE WHEN m.product_name IS NOT NULL AND t.product_name IS NOT NULL THEN 'Matched'
            WHEN m.product_name IS NOT NULL AND t.product_name IS NULL THEN 'Master only'
            ELSE 'Target only' END AS mapping_status
FROM product_master m
FULL OUTER JOIN target_products t ON m.product_name = t.product_name;
-- Findings:
-- All 17 target product names match
-- corresponding product master records.
-- Seven products exist exclusively
-- in the product master.
-- No unmatched target products exist.
-- Target product mapping rate is 100%.
-- Product master coverage is 70.83%.

-- Business implications:
-- Product targets can be mapped to
-- their corresponding product IDs.
-- All 24 products should be retained
-- in the product dimension.
-- Products without corresponding target
-- columns must not be assigned zero targets.
-- Product names provide a structurally
-- valid mapping attribute.
-- The business reason for the seven
-- excluded products remains unconfirmed.

-- ========================================
-- END OF PHASE 1
-- DATA INGESTION AND VALIDATION
-- ========================================
-- Exercises completed: 1-52
-- Total exercises completed: 52
-- Raw source tables: 3
-- Raw product records: 42
-- Unique SKUs: 42
-- Unique products: 24
-- Raw shop records: 832,891
-- Unique shops: 832,881
-- Excess duplicate shop records: 10
-- Raw product target records: 853,731
-- Assigned target records: 832,881
-- Unassigned target records: 20,850
-- Target product columns: 17
-- Products without target records: 7
-- Overall recorded target: 19,496,507.56
-- Assigned recorded target: 19,241,719.11
-- Unassigned recorded target: 254,788.45
-- Unassigned target percentage: 1.31%
-- Calculated product target: 19,496,507.46
-- Recorded versus calculated difference: 0.10
-- ========================================

-- Validation summary:
-- Source data ingestion: COMPLETED
-- Structural validation: COMPLETED
-- Data type assessment: COMPLETED
-- Identifier uniqueness assessment: COMPLETED
-- Duplicate record assessment: COMPLETED
-- Missing value assessment: COMPLETED
-- Numerical validation: COMPLETED
-- Geographical data assessment: COMPLETED
-- Product target reconciliation: COMPLETED
-- Cross-table relationship validation: COMPLETED
-- Data quality issue identification: COMPLETED
-- Staging requirements established: COMPLETED

-- Staging and transformation decisions:
-- Preserve all original raw source tables.
-- Trim product and SKU names.
-- Cast numerical measures to NUMERIC
-- to preserve calculation precision.
-- Remove confirmed identical shop duplicates
-- while preserving unique shop records.
-- Normalize blank strings and POINT EMPTY
-- values to NULL where applicable.
-- Preserve missing and zero target values
-- as separate analytical conditions.
-- Retain unassigned target records without
-- artificial shop or geographical attribution.
-- Restructure product target columns into
-- long-format product-level records.
-- Map target products using product_name
-- rather than assumed product identifiers.
-- Preserve the original recorded Total
-- for source-level reconciliation.
-- Retain the documented 0.10 source-level
-- target discrepancy without artificial
-- adjustment or numerical manipulation.

-- Business implications:
-- Comprehensive source validation establishes
-- a reliable foundation for data transformation.
-- Identified data quality limitations inform
-- subsequent cleaning and modelling decisions.
-- Preservation of raw data supports
-- traceability and reproducibility.
-- Validated product and shop relationships
-- support subsequent dimensional modelling.
-- Documented numerical discrepancies prevent
-- misinterpretation of analytical results.
-- Established staging requirements support
-- consistent and controlled data transformation.

-- ===================================================================
-- Phase 1 status: COMPLETED
-- Completion date: 2026-12-09
-- Next phase: Data Cleaning, Transformation and Dimensional Modelling
-- Next script:
-- 02_data_cleaning_transformation.sql
-- ===================================================================
