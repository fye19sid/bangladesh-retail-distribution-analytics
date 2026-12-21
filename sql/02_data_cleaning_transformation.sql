/*Project: Bangladesh Retail Distribution Analytics
Phase 2: Data Cleaning and Transformation
Date: 2026-12-10
*/

-- ======================================
-- SECTION 1: PRODUCT DATA TRANSFORMATION
-- ======================================

-- 53. Create cleaned product staging table
-- Purpose: Standardize product attributes
-- and numerical data types while preserving
-- original SKU-level granularity.
create table staging.product_info as
select sku_id,
	   trim(sku_name) as sku_name,
	   product_id,
	   trim(product_name) as product_name,
	   brand,
	   type,
	   packet_size,
	   price_a::numeric as price_a,
	   price_b::numeric as price_b,
	   price_c::numeric as price_c,
	   price_1::numeric as price_1,
	   price_2::numeric as price_2,
	   price_3::numeric as price_3,
	   ingredient::numeric as ingredient,
	   freq,
	   in_packet,
	   total_volume::numeric as total_volume,
	   total_price::numeric as total_price
from raw.product_info t;
-- Transformation performed:
-- Created staging.product_info from
-- raw.product_info.
-- Standardized SKU and product names
-- using TRIM().
-- Converted nine numerical attributes
-- to NUMERIC.
-- Preserved original column names,
-- SKU-level granularity, NULL values
-- and zero values.
-- The raw source table remains unchanged
-- Record integrity requires validation.

-- 54. Validate the cleaned product staging table
-- Purpose: Confirm that product transformation
-- preserves record counts, SKU-level granularity,
-- identifier integrity, attribute completeness
-- and original numerical values while ensuring
-- successful text standardization.
select count(*) as total_records,
	   count(distinct sku_id) as unique_skus,
	   count(distinct product_id) as unique_products,
	   count(sku_id) - count(distinct sku_id) as duplicate_sku_ids,
	   count(*) filter (where sku_id is null) as missing_sku_ids,
	   count(*) filter (where product_id is null) as missing_product_ids,
	   count(*) filter (where sku_name is null) as missing_sku_names,
	   count(*) filter (where product_name is null) as missing_product_names,
	   count(*) filter (where trim(sku_name) = '') as blank_sku_names,
	   count(*) filter (where trim(product_name) = '') as blank_product_names,
	   count(*) filter (where sku_name != trim(sku_name)) as untrimmed_sku_names,
	   count(*) filter (where product_name != trim(product_name)) as untrimmed_product_names,
	   count(*) filter (where ingredient is null) as missing_ingredient,
	   count(*) filter (where price_1 is null) as missing_price_1,
	   count(*) filter (where price_2 is null) as missing_price_2,
	   count(*) filter (where price_3 is null) as missing_price_3,
	   count(*) filter (where total_volume = 0) as zero_total_volume,
	   count(*) filter (where total_price = 0) as zero_total_price
from staging.product_info;
-- Findings:
-- The cleaned product staging table contains
-- 42 records, 42 unique SKUs and 24 products.
-- Original SKU-level granularity is preserved.
-- No duplicate SKU identifiers were detected.
-- No missing SKU or product identifiers exist.
-- No missing, blank or untrimmed SKU and
-- product names were identified.
-- Ingredient retains 12 missing values (28.57%).
-- Price_1 retains five missing values (11.90%).
-- Price_2 and price_3 each retain 18 missing
-- values (42.86%).
-- Total_volume and total_price each retain
-- 21 zero values (50%).
-- All 18 validation metrics reconcile with
-- the Phase 1 data quality audit.
-- Summary-level transformation integrity
-- has been successfully validated.

-- Business implications:
-- SKU identifiers remain suitable candidates
-- for establishing unique product relationships.
-- Preserved SKU-level granularity supports
-- reliable product and SKU-level reporting.
-- Standardized descriptive attributes reduce
-- the risk of inconsistent grouping.
-- Missing and zero-value counts have been
-- preserved without unsupported imputation.
-- Product attributes remain available for
-- subsequent dimensional modelling.
-- Individual numerical value preservation
-- and data type conversions require further
-- reconciliation before final approval.

-- 55. Reconcile product staging values and data types
-- Purpose: Validate the integrity of the product
-- staging table against the raw source table.
-- Confirm record-level completeness, attribute-level
-- consistency, successful text standardization and
-- numerical data type conversions.
-- Ensure that no unintended record loss, addition
-- or attribute modification has occurred during
-- the transformation process.
-- Part A: Reconcile raw and staging product records
-- Purpose: Validate record-level completeness and
-- attribute-level integrity by comparing raw and
-- staging product records using SKU identifiers.
-- Account for text standardization and numerical
-- conversions while preserving original NULL values.
-- Identify missing records and unintended attribute
-- modifications using NULL-safe comparisons.
select count(*) filter (where s.sku_id = t.sku_id) as matched_skus,
	   count(*) filter (where s.sku_id is null) as missing_from_staging,
	   count(*) filter (where t.sku_id is null) as missing_from_raw,
	   count(*) filter (where s.sku_id is not null
	   					and t.sku_id is not null
	   					and (s.sku_name is distinct from trim(t.sku_name)
	   						or s.product_id is distinct from t.product_id
	   						or s.product_name is distinct from trim(t.product_name)
	   						or s.brand is distinct from t.brand
	   						or s.type is distinct from t.type
	   						or s.packet_size is distinct from t.packet_size
	   						or s.price_a is distinct from t.price_a::numeric
	   						or s.price_b is distinct from t.price_b::numeric
	   						or s.price_c is distinct from t.price_c::numeric
	   						or s.price_1 is distinct from t.price_1::numeric
	   						or s.price_2 is distinct from t.price_2::numeric
	   						or s.price_3 is distinct from t.price_3::numeric
	   						or s.ingredient is distinct from t.ingredient::numeric
	   						or s.freq is distinct from t.freq
	   						or s.in_packet is distinct from t.in_packet
	   						or s.total_volume is distinct from t.total_volume::numeric
	   						or s.total_price is distinct from t.total_price::numeric)
	   						) as mismatched_records
from staging.product_info s
full outer join raw.product_info t
on s.sku_id = t.sku_id;
-- Part B: Validate numerical data types
-- Purpose: Confirm that all nine numerical
-- attributes have been successfully converted
-- to NUMERIC in the product staging table.
select count(*) as expected_numeric_columns,
	   count(*) filter (where data_type = 'numeric') as actual_numeric_columns
from information_schema.columns
where table_schema = 'staging'
	and table_name = 'product_info'
	and column_name in ('price_a',
						'price_b',
						'price_c',
						'price_1',
						'price_2',
						'price_3',
						'ingredient',
						'total_volume',
						'total_price');
-- Findings:
-- All 42 SKU records successfully reconcile
-- between the raw and staging product tables.
-- No records are missing from either table.
-- All 714 non-key attribute values reconcile
-- with their expected transformed values.
-- No unintended attribute modifications
-- were identified across the matched records.
-- Text standardization has been successfully
-- applied to SKU and product names.
-- All nine specified numerical attributes
-- exist in the product staging table.
-- All nine attributes have been successfully
-- converted to the NUMERIC data type.
-- Original NULL and zero values have been
-- preserved through the transformation.
-- Product transformation integrity has been
-- successfully validated.

-- Business implications:
-- Preserved SKU-level granularity supports
-- reliable product-level analysis and reporting.
-- Consistent product attributes reduce the
-- risk of inaccurate grouping and aggregation.
-- NUMERIC data types support precise decimal
-- calculations and reduce floating-point
-- arithmetic inaccuracies.
-- Preserved NULL and zero values prevent
-- unsupported assumptions about product data.
-- Successful record-level reconciliation
-- establishes confidence in the transformation
-- process without altering the raw source.
-- The validated product staging table is ready
-- for subsequent dimensional modelling and
-- integration with other business datasets.
-- Validation confirms transformation integrity,
-- not the commercial accuracy of source data.

-- ===================================
-- SECTION 2: SHOP DATA TRANSFORMATION
-- ===================================

-- 56. Create cleaned shop staging table
-- Purpose: Standardize shop attributes, remove
-- confirmed duplicate records and normalize
-- missing geographical information while
-- preserving shop-level granularity and
-- original business information.
create table staging.shop_info as
select distinct shop_code,
				nullif(trim(organizer), '') as organizer,
				nullif(trim(place_nature), '') as place_nature,
				nullif(trim(place_name), '') as place_name,
				nullif(trim(freq_type), '') as freq_type,
				nullif(trim(shop_type), '') as shop_type,
				nullif(trim(shop_style), '') as shop_style,
				nullif(trim(shop_importance), '') as shop_importance,
				nullif(trim(ss_importance), '') as ss_importance,
				visit_target,
				latitude,
				longitude,
				nullif(nullif(trim(geometry), ''), 'POINT EMPTY') as geometry,
				nullif(trim(zila), '') as zila,
				nullif(trim(upazila), '') as upazila,
				nullif(trim(division), '') as division
from raw.shop_info_with_geo siwg;
-- Transformation performed:
-- Created staging.shop_info from
-- raw.shop_info_with_geo.
-- Applied SELECT DISTINCT to remove
-- ten confirmed identical duplicate records.
-- Reduced the record count from 832,891
-- to 832,881 while retaining the original
-- number of distinct shop identifiers.
-- Standardized 12 text attributes using TRIM().
-- Applied NULLIF() to convert blank strings
-- into NULL values.
-- Applied nested NULLIF() to convert blank
-- geometry values and POINT EMPTY into NULL.
-- Retained original shop identifiers,
-- visit targets and geographical coordinates.
-- Preserved all 16 original column names
-- and existing NULL values.
-- The raw source table remains unchanged.
-- Detailed attribute completeness and
-- transformation integrity require validation.

-- 57. Validate the cleaned shop staging table
-- Purpose: Confirm successful deduplication,
-- shop identifier integrity, text standardization
-- and missing-value normalization while
-- preserving geographical information and
-- original shop-level granularity.
select count(*) as total_records,
	   count(distinct shop_code) as unique_shops,
	   count(shop_code) - count(distinct shop_code) as duplicate_shop_codes,
	   count(*) filter (where shop_code is null) as missing_shop_codes,
	   count(*) filter (where trim(shop_code) = '') as blank_shop_codes,
	   count(*) filter (where shop_code != trim(shop_code)) as untrimmed_shop_codes,
	   count(*) filter (where
	   						trim(organizer) = ''
	   						or trim(place_nature) = ''
	   						or trim(place_name) = ''
	   						or trim(freq_type) = ''
	   						or trim(shop_type) = ''
	   						or trim(shop_style) = ''
	   						or trim(shop_importance) = ''
	   						or trim(ss_importance) = ''
	   						or trim(geometry) = ''
	   						or trim(zila) = ''
	   						or trim(upazila) = ''
	   						or trim(division) = '') as records_with_blank_attributes,
	   count(*) filter (where
	   						organizer != trim(organizer)
	   						or place_nature != trim(place_nature)
	   						or place_name != trim(place_name)
	   						or freq_type != trim(freq_type)
	   						or shop_type != trim(shop_type)
	   						or shop_style != trim(shop_style)
	   						or shop_importance != trim(shop_importance)
	   						or ss_importance != trim(ss_importance)
	   						or geometry != trim(geometry)
	   						or zila != trim(zila)
	   						or upazila != trim(upazila)
	   						or division != trim(division)) as records_with_untrimmed_attributes,
	   count(*) filter (where organizer is null) as missing_organizer,
	   count(*) filter (where place_nature is null) as missing_place_nature,
	   count(*) filter (where place_name is null) as missing_place_name,
	   count(*) filter (where freq_type is null) as missing_freq_type,
	   count(*) filter (where shop_type is null) as missing_shop_type,
	   count(*) filter (where shop_style is null) as missing_shop_style,
	   count(*) filter (where shop_importance is null) as missing_shop_importance,
	   count(*) filter (where ss_importance is null) as missing_ss_importance,
	   count(*) filter (where zila is null) as missing_zila,
	   count(*) filter (where upazila is null) as missing_upazila,
	   count(*) filter (where division is null) as missing_division,
	   count(*) filter (where latitude is null) as missing_latitude,
	   count(*) filter (where longitude is null) as missing_longitude,
	   count(*) filter (where geometry is null) as missing_geometry,
	   count(*) filter (where latitude is not null
	   					and longitude is not null) as both_coordinates_present,
	   count(*) filter (where latitude is null
	   					and longitude is null) as both_coordinates_missing,
	   count(*) filter (where (latitude is null
	   					and longitude is not null)
	   					or (latitude is not null and longitude is null)) as partial_coordinates_missing,
	   count(*) filter (where geometry = 'POINT EMPTY') as empty_geometry,
	   count(*) filter (where latitude is not null
	   							and longitude is not null
	   							and geometry is null) as coordinates_present_geometry_missing,
	   count(*) filter (where latitude is null
	   							and longitude is null
	   							and geometry is not null) as coordinates_missing_geometry_present,
	   count(*) filter (where trim(visit_target) = '') as blank_visit_target,
	   count(*) filter (where visit_target is null) as missing_visit_target
from staging.shop_info;
-- Findings:
-- The cleaned shop staging table contains
-- 832,881 records and 832,881 distinct shops.
-- All ten excess duplicate records have
-- been removed.
-- No missing, blank, duplicated or untrimmed
-- shop identifiers were detected.
-- No blank or untrimmed values remain across
-- the 12 transformed text attributes.
-- Seven organizational and retail attributes
-- each contain 85,167 NULL values.
-- Place_nature contains 111,559 NULL values.
-- Zila, upazila and division each contain
-- 113,202 NULL values.
-- Latitude, longitude and geometry each
-- contain 113,064 NULL values.
-- A total of 719,817 shops contain complete
-- coordinate pairs, representing 86.42%
-- of the cleaned dataset.
-- No partially missing coordinate pairs
-- or coordinate-geometry inconsistencies
-- were detected.
-- All POINT EMPTY geometry placeholders
-- have been eliminated.
-- Visit_target retains 830,296 blank values
-- and contains no SQL NULL values.
-- Only 2,585 shops contain non-blank
-- visit_target values.
-- All 30 validation metrics reconcile
-- with their expected values.

-- Business implications:
-- Shop_code satisfies the completeness
-- and uniqueness requirements of a
-- potential primary key.
-- Deduplication prevents inflation of
-- shop counts and product targets during joins.
-- Standardized missing-value representations
-- improve filtering, aggregation and reporting.
-- Approximately 86.42% of shops can support
-- coordinate-based spatial analysis.
-- Approximately 86.41% of shops contain
-- administrative geographical classifications.
-- Shops with missing geographical information
-- remain available for non-spatial analysis.
-- Visit_target coverage remains insufficient
-- for representative commercial analysis.
-- No missing values have been imputed.
-- Record-level reconciliation against the
-- raw source remains necessary to confirm
-- complete transformation integrity.

-- 58. Reconcile shop staging values against raw source
-- Purpose: Confirm that all distinct shop records
-- and original attribute values have been preserved
-- following deduplication, text standardization
-- and missing-value normalization.
with deduplicated_raws as (
select distinct *
from raw.shop_info_with_geo siwg
)
select count(*) filter (where s.shop_code = r.shop_code) as matched_records,
	   count(*) filter (where s.shop_code is null) as missing_from_staging,
	   count(*) filter (where r.shop_code is null) as missing_from_raw,
	   count(*) filter (where s.shop_code is not null
	   						and r.shop_code is not null
	   						and (s.organizer is distinct from nullif(trim(r.organizer), '')
	   						or s.place_nature is distinct from nullif(trim(r.place_nature), '')
	   						or s.place_name is distinct from nullif(trim(r.place_name), '')
	   						or s.freq_type is distinct from nullif(trim(r.freq_type), '')
	   						or s.shop_type is distinct from nullif(trim(r.shop_type), '')
	   						or s.shop_style is distinct from nullif(trim(r.shop_style), '')
	   						or s.shop_importance is distinct from nullif(trim(r.shop_importance), '')
	   						or s.ss_importance is distinct from nullif(trim(r.ss_importance), '')
	   						or s.visit_target is distinct from r.visit_target
	   						or s.latitude is distinct from r.latitude
	   						or s.longitude is distinct from r.longitude
	   						or s.geometry is distinct from nullif(
	   														nullif(trim(r.geometry), '')
	   														, 'POINT EMPTY')
	   						or s.zila is distinct from nullif(trim(r.zila), '')
	   						or s.upazila is distinct from nullif(trim(r.upazila), '')
	   						or s.division is distinct from nullif(trim(r.division), '')
	   						)) as mismatched_records
from staging.shop_info s
full outer join deduplicated_raws r
on s.shop_code = r.shop_code;
-- Findings:
-- The deduplicated raw source and cleaned
-- staging table contain 832,881 matched shops.
-- No distinct shop records are missing
-- from either table.
-- All 15 non-identifier attributes were
-- compared using NULL-safe comparisons.
-- A total of 12,493,215 attribute values
-- were reconciled against their expected
-- transformed raw values.
-- All 12 transformed text attributes
-- match their expected standardized values.
-- Visit_target, latitude and longitude
-- retain their original values.
-- No mismatched records were detected.
-- No unintended record losses, additions
-- or attribute modifications were identified.
-- All four reconciliation metrics passed.

-- Business implications:
-- The cleaned shop staging table preserves
-- all distinct original shop information.
-- Deduplication has been completed without
-- loss of distinct business records.
-- Missing-value normalization and text
-- standardization have been implemented
-- without unintended data modifications.
-- Shop_code satisfies the completeness
-- and uniqueness requirements for use
-- as a primary key.
-- The validated shop staging table can
-- support subsequent relational modelling,
-- retail segmentation, geographical analysis
-- and product target integration.
-- The raw source remains unchanged,
-- preserving data lineage and auditability.

-- =============================================
-- SECTION 3: PRODUCT TARGET DATA TRANSFORMATION
-- =============================================

-- 59. Create cleaned product target staging table
-- Purpose: Standardize shop identifiers and
-- numerical target data types while preserving
-- original target allocations, missing values
-- and unassigned target records.
create table staging.product_target as
select nullif(trim(shop_code), '') as shop_code,
	   prod_1::numeric as prod_1,
	   prod_2::numeric as prod_2,
	   prod_3::numeric as prod_3,
	   prod_4::numeric as prod_4,
	   prod_5::numeric as prod_5,
	   prod_6::numeric as prod_6,
	   prod_7::numeric as prod_7,
	   prod_8::numeric as prod_8,
	   prod_9::numeric as prod_9,
	   prod_10::numeric as prod_10,
	   prod_11::numeric as prod_11,
	   prod_12::numeric as prod_12,
	   prod_13::numeric as prod_13,
	   prod_14::numeric as prod_14,
	   prod_15::numeric as prod_15,
	   prod_16::numeric as prod_16,
	   prod_17::numeric as prod_17,
	   "Total"::numeric as "Total"
from raw.product_target_for_shop ptfs;
-- Transformation performed:
-- Created staging.product_target from
-- raw.product_target_for_shop.
-- Applied TRIM to shop identifiers.
-- Converted blank shop identifiers to NULL.
-- Converted all 17 individual product target
-- columns and the recorded overall target
-- column to NUMERIC.
-- Preserved all 853,731 original records
-- and all 19 original columns.
-- No deduplication, filtering, imputation
-- or additional numerical rounding applied.
-- Retained the original wide-format structure.
-- The raw source table remains unchanged.

-- Business implications:
-- Standardized shop identifiers support
-- subsequent shop master integration.
-- Unassigned target records remain available
-- for aggregate commercial reporting.
-- NUMERIC conversion prevents floating-point
-- accumulation errors during aggregation.
-- Missing targets remain distinguishable
-- from explicitly recorded zero targets.
-- Extreme target allocations are retained
-- without unsupported business assumptions.
-- Recorded overall targets remain available
-- for subsequent product-level reconciliation.
-- The cleaned staging table establishes
-- the foundation for wide-to-long
-- transformation and dimensional modelling.
-- Detailed transformation integrity remains
-- subject to subsequent validation.

-- 60. Validate the cleaned product target staging table
-- Purpose: Confirm record preservation, shop
-- identifier standardization, target completeness,
-- numerical data types and aggregate target
-- reconciliation following transformation.
-- Part A: Validate record and numerical integrity
-- Purpose: Confirm record preservation, shop
-- identifier integrity, target completeness
-- and aggregate target reconciliation.
with numb_nulls as (
select *,
	   num_nulls(prod_1, prod_2, prod_3, prod_4, prod_5,
	   			 prod_6, prod_7, prod_8, prod_9, prod_10,
	  			 prod_11, prod_12, prod_13, prod_14, prod_15,
	   			 prod_16, prod_17) as missing_count
from staging.product_target)
select count(*) as total_records,
	   count(distinct shop_code) as unique_shop_codes,
	   count(*) filter (where shop_code is not null) as assigned_records,
	   count(*) filter (where shop_code is null) as unassigned_records,
	   count(shop_code) - count(distinct shop_code) as duplicate_shop_codes,
	   count(*) filter (where trim(shop_code) = '') as blank_shop_codes,
	   count(*) filter (where shop_code != trim(shop_code)) as untrimmed_shop_codes,
	   count(*) filter (where "Total" is null) as missing_total,
	   count(*) filter (where "Total" = 0) as zero_total,
	   count(*) filter (where "Total" > 0) as positive_total,
	   count(*) filter (where "Total" < 0) as negative_total,
	   count(*) filter (where missing_count = 17) as all_products_missing,
	   count(*) filter (where missing_count = 0) as all_products_present,
	   count(*) filter (where missing_count between 1 and 16) as partial_products_missing,
	   count(*) filter (where missing_count = 17
	   					and "Total" is null) as all_products_and_total_missing,
	   count(*) filter (where missing_count = 17
	   					and "Total" is not null) as all_products_missing_total_present,
	   count(*) filter (where missing_count = 0
	   					and "Total" is null) as all_products_present_total_missing,
	   round(sum("Total"), 2) as overall_target,
	   round(sum("Total") filter (where shop_code is not null), 2) as assigned_target,
	   round(sum("Total") filter (where shop_code is null), 2) as unassigned_target,
	   round(100.0*(sum("Total") filter (where shop_code is null))
	   		/(sum("Total")), 2) as unassigned_target_pct,
	   round((sum("Total")) - ((sum("Total") filter (where shop_code is not null)) 
	   							+ (sum("Total") filter (where shop_code is null))), 2) as reconciliation_difference	   
from numb_nulls;
-- Part B: Validate numerical data types
-- Purpose: Confirm that all 18 numerical
-- target columns have been successfully
-- converted to NUMERIC.
select count(*) as expected_numeric_columns,
	   count(*) filter (where data_type = 'numeric') as actual_numeric_columns
from information_schema.columns
where table_schema = 'staging'
	and table_name = 'product_target'
	and column_name in ('prod_1', 'prod_2', 'prod_3', 'prod_4', 'prod_5',
	   			 'prod_6', 'prod_7', 'prod_8', 'prod_9', 'prod_10',
	  			 'prod_11', 'prod_12', 'prod_13', 'prod_14', 'prod_15',
	   			 'prod_16', 'prod_17', 'Total');
-- Findings:
-- The cleaned product target staging table
-- contains all 853,731 original records.
-- There are 832,881 assigned records and
-- 20,850 unassigned records.
-- All non-NULL shop identifiers are unique.
-- No duplicate, blank or untrimmed shop
-- identifiers were detected.
-- 118,656 records contain missing targets.
-- 3,435 records contain zero total targets.
-- 731,640 records contain positive targets.
-- No negative overall targets were detected.
-- 735,075 records contain all 17 individual
-- product targets and their recorded total.
-- 118,656 records contain no individual
-- product targets and no recorded total.
-- No partially populated product target
-- records or completeness inconsistencies
-- were detected.
-- The overall recorded target amounts to
-- 19,496,507.56.
-- Assigned targets amount to 19,241,719.11.
-- Unassigned targets amount to 254,788.45,
-- representing 1.31% of overall targets.
-- The aggregate reconciliation difference
-- is zero at two decimal places.
-- All 18 intended numerical target columns
-- have been successfully converted to NUMERIC.
-- All 22 Part A validation metrics match
-- the established Phase 1 baselines.
-- Both Part B validation metrics passed.

-- Business implications:
-- Record counts and target completeness
-- remain consistent with the raw source.
-- Standardized shop identifiers support
-- subsequent shop master integration.
-- Unassigned targets remain identifiable
-- and available for aggregate reporting.
-- Missing targets remain distinguishable
-- from explicitly recorded zero targets.
-- Target availability can support coverage
-- reporting and analytical KPI filtering.
-- NUMERIC data types support decimal
-- arithmetic and reliable aggregation.
-- Aggregate target values reconcile with
-- the established Phase 1 baselines.
-- The staging table has passed structural,
-- completeness and aggregate validation.
-- Full source-to-staging value reconciliation
-- remains necessary before unpivoting
-- and dimensional modelling.

-- 61. Reconcile product target staging values against raw source
-- Purpose: Confirm that all original target
-- records and numerical values have been
-- preserved following shop identifier
-- standardization and numerical conversion.
with transformed_raw as (
select nullif(trim(shop_code), '') as shop_code,
	   prod_1::numeric as prod_1,
	   prod_2::numeric as prod_2,
	   prod_3::numeric as prod_3,
	   prod_4::numeric as prod_4,
	   prod_5::numeric as prod_5,
	   prod_6::numeric as prod_6,
	   prod_7::numeric as prod_7,
	   prod_8::numeric as prod_8,
	   prod_9::numeric as prod_9,
	   prod_10::numeric as prod_10,
	   prod_11::numeric as prod_11,
	   prod_12::numeric as prod_12,
	   prod_13::numeric as prod_13,
	   prod_14::numeric as prod_14,
	   prod_15::numeric as prod_15,
	   prod_16::numeric as prod_16,
	   prod_17::numeric as prod_17,
	   "Total"::numeric as "Total"
from raw.product_target_for_shop ptfs),
missing_from_staging as (
select *
from transformed_raw
except all
select *
from staging.product_target),
missing_from_raw as (
select *
from staging.product_target
except all
select *
from transformed_raw)
select (select count(*) from transformed_raw) as raw_records,
	   (select count(*) from staging.product_target) as staging_records,
	   (select count(*) from missing_from_staging) as missing_from_staging,
	   (select count(*) from missing_from_raw) as missing_from_raw;
-- Findings:
-- All 853,731 original product target records
-- have been preserved following transformation.
-- No transformed raw records are missing
-- from the staging table.
-- No staging records are missing from the
-- transformed raw dataset.
-- All 19 attributes per record reconcile
-- with the expected transformation results.
-- All 15,367,158 numerical target field
-- values, including NULLs, have been preserved
-- following numerical conversion.
-- All 20,850 unassigned target records
-- have been preserved.
-- Bidirectional EXCEPT ALL reconciliation
-- confirms that identical record occurrences
-- have been preserved without unintended
-- duplication or removal.
-- All four reconciliation metrics passed.

-- Business implications:
-- The staging table accurately represents
-- the original product target dataset
-- following the intended transformations.
-- Individual target allocations remain
-- consistent with the source data.
-- Assigned and unassigned target records
-- remain available for subsequent analysis.
-- Missing and zero targets retain their
-- original analytical distinction.
-- The staging table provides a validated
-- foundation for product target unpivoting,
-- dimensional modelling and KPI development.
-- No corrective transformation is required
-- based on the reconciliation results.

-- =======================================
-- SECTION 4: PRODUCT TARGET RESTRUCTURING
-- =======================================

-- 62. Create long-format product target staging table
-- Purpose: Transform individual product target
-- columns into rows to establish a structure
-- suitable for product-level analysis,
-- relational modelling and BI reporting.
create table staging.product_target_long as
select pt.shop_code,
	   p.product_name,
	   p.target_value
from staging.product_target pt
cross join lateral
		(values ('prod_1', pt.prod_1),
    ('prod_2', pt.prod_2),
    ('prod_3', pt.prod_3),
    ('prod_4', pt.prod_4),
    ('prod_5', pt.prod_5),
    ('prod_6', pt.prod_6),
    ('prod_7', pt.prod_7),
    ('prod_8', pt.prod_8),
    ('prod_9', pt.prod_9),
    ('prod_10', pt.prod_10),
    ('prod_11', pt.prod_11),
    ('prod_12', pt.prod_12),
    ('prod_13', pt.prod_13),
    ('prod_14', pt.prod_14),
    ('prod_15', pt.prod_15),
    ('prod_16', pt.prod_16),
    ('prod_17', pt.prod_17)
) AS p(product_name, target_value);
-- Transformation performed:
-- Created staging.product_target_long
-- from the validated wide-format
-- staging.product_target table.
-- Unpivoted all 17 individual product
-- target columns using CROSS JOIN LATERAL
-- and VALUES.
-- Each original record generates 17 rows.
-- The transformation generated 14,513,427
-- records from 853,731 original records.
-- The resulting structure contains
-- shop_code, product_name and target_value.
-- Original product labels are preserved.
-- NULL shop identifiers are retained.
-- Missing and zero target values are retained.
-- No filtering, deduplication, rounding
-- or numerical adjustments were applied.
-- The recorded overall target column
-- is excluded from the long-format table
-- but remains preserved in the wide-format
-- staging table for reconciliation.

-- Business implications:
-- The long-format structure enables
-- product-level aggregation and filtering.
-- Product targets can subsequently be
-- mapped to the product dimension.
-- Shop identifiers support integration
-- with the cleaned shop master.
-- Unassigned targets remain available
-- for aggregate reporting.
-- Missing and zero allocations remain
-- analytically distinguishable.
-- Excluding recorded overall targets
-- prevents their repeated aggregation
-- across individual product rows.
-- The restructured dataset supports
-- analytical fact table development
-- and Power BI dimensional modelling.
-- Detailed structural and numerical
-- integrity validation remains necessary.

-- 63. Validate the long-format product target staging table
-- Purpose: Confirm record expansion, product
-- coverage, identifier integrity, target
-- completeness and shop-product granularity
-- following the wide-to-long transformation.
-- Part A: Validate structural and numerical integrity
-- Purpose: Confirm expected record counts,
-- product coverage and preservation of
-- assigned, unassigned and missing targets.
select count(*) as total_records,
	   count(distinct shop_code) as unique_shop_codes,
	   count(distinct product_name) as unique_products,
	   count(*) filter (where shop_code is not null) as assigned_records,
	   count(*) filter (where shop_code is null) as unassigned_records,
	   count(*) filter (where trim(shop_code) = '') as blank_shop_codes,
	   count(*) filter (where shop_code != trim(shop_code)) as untrimmed_shop_codes,
	   count(*) filter (where product_name is null) as missing_product_names,
	   count(*) filter (where trim(product_name) = '') as blank_product_names,
	   count(*) filter (where product_name != trim(product_name)) as untrimmed_product_names,
	   count(*) filter (where target_value is null) as missing_targets,
	   count(*) filter (where target_value is not null) as populated_targets,
	   count(*) filter (where target_value = 0) as zero_targets,
	   count(*) filter (where target_value > 0) as positive_targets,
	   count(*) filter (where target_value < 0) as negative_targets,
	   round(sum(target_value), 2) as overall_target
from staging.product_target_long ptl;
-- Part B: Validate product-level record distribution
-- Purpose: Confirm consistent record expansion,
-- assigned and unassigned target coverage,
-- and target completeness across all 17 products.
select product_name,
	   count(*) as total_records,
	   count(distinct shop_code) as unique_shop_codes,
	   count(*) filter (where shop_code is not null) as assigned_records,
	   count(*) filter (where shop_code is null) as unassigned_records,
	   count(*) filter (where target_value is null) as missing_targets,
	   count(*) filter (where target_value is not null) as populated_targets,
	   count(*) filter (where target_value = 0) as zero_targets,
	   count(*) filter (where target_value > 0) as positive_targets,
	   count(*) filter (where target_value < 0) as negative_targets,
	   round(sum(target_value), 2) as total_target
from staging.product_target_long ptl
group by product_name
order by total_target desc;
-- Part C: Validate assigned shop-product granularity
-- Purpose: Confirm that every assigned shop
-- contains exactly one record for each of
-- the 17 target products, without duplicate
-- or incomplete shop-product combinations.
with shop_product_counts as (
select shop_code,
	   count(*) as total_records,
	   count(distinct product_name) as unique_products
from staging.product_target_long ptl
where shop_code is not null
group by shop_code)
select count(shop_code) as total_shops,
	   count(*) filter (where total_records = 17
	   					and unique_products = 17) as complete_shops,
	   count(*) filter (where unique_products < 17) as incomplete_shops,
	   count(*) filter (where total_records > 17) as excess_record_shops,
	   count(*) filter (where total_records > unique_products) as duplicate_product_shops,
	   min(total_records) as min_records_per_shop,
	   max(total_records) as max_records_per_shop,
	   min(unique_products) as min_products_per_shop,
	   max(unique_products) as max_products_per_shop
from shop_product_counts;
-- Findings:
-- The long-format product target table
-- contains 14,513,427 records across
-- 832,881 distinct assigned shops and
-- 17 distinct target products.
-- There are 14,158,977 assigned records
-- and 354,450 unassigned records.
-- No blank or untrimmed shop identifiers
-- were detected.
-- No missing, blank or untrimmed product
-- names were detected.
-- There are 2,017,152 missing targets
-- and 12,496,275 populated targets.
-- Missing targets represent 13.90%
-- of all individual product records.
-- There are 7,857,799 zero targets
-- and 4,638,476 positive targets.
-- No negative targets were detected.
-- Combined individual product targets
-- amount to 19,496,507.46.
-- The established difference of 0.10
-- against recorded overall targets remains
-- consistent with Phase 1 findings.
-- All 17 products contain exactly
-- 853,731 records each.
-- Each product contains 832,881 assigned
-- and 20,850 unassigned records.
-- Each product contains 118,656 missing
-- and 735,075 populated targets.
-- Product-level record counts and aggregate
-- targets reconcile with Part A results.
-- All 832,881 assigned shops contain
-- exactly 17 records representing
-- 17 distinct products.
-- No incomplete shops, excess records
-- or duplicate assigned shop-product
-- combinations were detected.
-- Minimum and maximum record counts
-- and distinct product counts per
-- assigned shop are all 17.
-- All three validation parts passed.

-- Business implications:
-- The long-format structure preserves
-- expected record expansion and target
-- completeness across all 17 products.
-- Assigned shop-product granularity
-- supports analytical fact table design.
-- Unique assigned shop-product combinations
-- reduce the risk of target duplication
-- during dimensional modelling.
-- Missing, zero and positive targets
-- remain analytically distinguishable.
-- Product allocation volume and positive
-- target coverage can support separate KPIs.
-- Unassigned targets remain available
-- for aggregate reporting but cannot
-- be attributed to individual shops.
-- Consistent product coverage supports
-- comparative product-level analysis.
-- The established overall target discrepancy
-- does not indicate a new transformation error.
-- Structural and aggregate validation
-- requirements have been satisfied.
-- Full individual target value reconciliation
-- remains necessary before proceeding
-- to dimensional modelling.

-- 64. Reconcile wide-format and long-format product target values
-- Purpose: Confirm that all individual product
-- target values and record occurrences have
-- been preserved during the wide-to-long
-- transformation, including missing targets
-- and unassigned shop records.
with expected_long as (
select pt.shop_code,
	   p.product_name,
	   p.target_value
from staging.product_target pt
cross join lateral
		(values ('prod_1', pt.prod_1),
    ('prod_2', pt.prod_2),
    ('prod_3', pt.prod_3),
    ('prod_4', pt.prod_4),
    ('prod_5', pt.prod_5),
    ('prod_6', pt.prod_6),
    ('prod_7', pt.prod_7),
    ('prod_8', pt.prod_8),
    ('prod_9', pt.prod_9),
    ('prod_10', pt.prod_10),
    ('prod_11', pt.prod_11),
    ('prod_12', pt.prod_12),
    ('prod_13', pt.prod_13),
    ('prod_14', pt.prod_14),
    ('prod_15', pt.prod_15),
    ('prod_16', pt.prod_16),
    ('prod_17', pt.prod_17)
) AS p(product_name, target_value)),
missing_long as (
select *
from expected_long
except all
select *
from staging.product_target_long),
unexpected_long as (
select *
from staging.product_target_long
except all
select *
from expected_long)
select (select count(*) from expected_long) as expected_records,
	   (select count(*) from staging.product_target_long) as actual_records,
	   (select count(*) from missing_long) as missing_long,
	   (select count(*) from unexpected_long) as unexpected_long,
	   (select round(sum(target_value), 2) from expected_long) as expected_total_target,
	   (select round(sum(target_value), 2) from staging.product_target_long) as actual_total_target;
-- Findings:
-- The expected long-format dataset contains
-- 14,513,427 records.
-- The actual long-format staging table
-- contains 14,513,427 records.
-- No expected record occurrences are
-- missing from the long-format table.
-- No unexpected record occurrences
-- were detected in the long-format table.
-- All 43,540,281 attribute values across
-- the three columns reconcile successfully
-- at the dataset level.
-- Missing targets, zero targets and
-- unassigned shop records are preserved.
-- Identical record occurrences are
-- preserved without unintended deduplication.
-- Expected and actual individual product
-- target totals both equal 19,496,507.46.
-- No new discrepancies were introduced
-- during the wide-to-long transformation.
-- Individual source-row lineage cannot
-- be established for unassigned records
-- due to the absence of unique identifiers.
-- All reconciliation requirements passed.

-- Business implications:
-- Individual product allocations remain
-- consistent with the cleaned source data.
-- Product-level reporting can proceed
-- without transformation-related distortions.
-- Missing and zero targets remain
-- analytically distinguishable.
-- Unassigned target allocations remain
-- available for separate aggregate reporting.
-- Validated shop-product granularity
-- provides a reliable foundation for
-- dimensional modelling.
-- The long-format staging table is ready
-- for analytical fact table development.
-- The wide-format staging table remains
-- available for recorded total reconciliation
-- and source-level reference.
-- Product target restructuring is complete.

-- ================================
-- SECTION 5: DIMENSIONAL MODELLING
-- ================================

-- 65. Create product dimension table
-- Purpose: Establish a unique product-level
-- dimension containing consistent descriptive
-- attributes and SKU assortment information
-- for analytical relationships and reporting.
create table analytics.dim_product as
select product_id,
	   product_name,
	   brand,
	   type,
	   count(distinct sku_id) as sku_count
from staging.product_info
group by product_id, product_name, brand, type;
-- Transformation performed:
-- Created analytics.dim_product from
-- the validated product staging table.
-- Consolidated 42 SKU-level records
-- into 24 product-level records.
-- Retained original product identifiers,
-- standardized product names, brand
-- and product type classifications.
-- Derived SKU count for each product
-- using distinct SKU identifiers.
-- Retained all 24 master products,
-- including the seven products without
-- corresponding target allocations.
-- SKU-specific attributes remain preserved
-- in the original product staging table.
-- No arbitrary numerical aggregations
-- or missing value replacements were applied.

-- Business implications:
-- Product-level granularity aligns with
-- the granularity of product target data.
-- A unique product dimension will prevent
-- target inflation during analytical joins.
-- Brand and type classifications support
-- commercial segmentation and BI filtering.
-- SKU counts support product assortment
-- and portfolio composition analysis.
-- Products without target allocations
-- remain available for portfolio reporting.
-- Absence of target allocations must not
-- be interpreted as zero targets.
-- The product dimension provides a
-- foundation for one-to-many relationships
-- with the analytical fact table.
-- Formal uniqueness, completeness and
-- reconciliation validation remain pending.

-- 66. Validate the product dimension table
-- Purpose: Confirm product-level granularity,
-- identifier uniqueness, attribute completeness,
-- SKU count reconciliation and preservation
-- of product master information before
-- enforcing analytical key constraints.
-- Part A: Validate structural and attribute integrity
-- Purpose: Confirm product identifier uniqueness,
-- descriptive attribute completeness and
-- SKU assortment reconciliation.
select count(*) as total_records,
	   count(distinct product_id) as unique_product_ids,
	   count(distinct product_name) as unique_product_names,
	   count(product_id) - count(distinct product_id) as duplicate_product_ids,
	   count(product_name) - count(distinct product_name) as duplicate_product_names,
	   count(*) filter (where product_id is null) as missing_product_ids,
	   count(*) filter (where product_name is null) as missing_product_names,
	   count(*) filter (where trim(product_name) = '') as blank_product_names,
	   count(*) filter (where product_name != trim(product_name)) as untrimmed_product_names,
	   count(*) filter (where brand is null) as missing_brands,
	   count(*) filter (where type is null) as missing_types,
	   count(*) filter (where sku_count is null) as missing_sku_counts,
	   count(*) filter (where sku_count <= 0) as invalid_sku_counts,
	   sum(sku_count) as total_skus,
	   min(sku_count) as min_sku_count,
	   max(sku_count) as max_sku_count,
	   round(avg(sku_count), 2) as avg_sku_count
from analytics.dim_product;
-- Part B: Reconcile product dimension against staging
-- Purpose: Confirm that all product identifiers,
-- descriptive attributes and individual SKU
-- counts accurately reflect the validated
-- product staging table.
with expected_product as (
select product_id,
	   product_name,
	   brand,
	   type,
	   count(distinct sku_id) as sku_count
from staging.product_info
group by product_id, product_name, brand, type)
select count(*) filter (where e.product_id = dp.product_id) as matched_records,
       count(*) filter (where e.product_id is not null
       					and dp.product_id is null) as missing_dp,
       count(*) filter (where e.product_id is null
       					and dp.product_id is not null) as unexpected_dp,
       count(*) filter (where e.product_id is not null
       					and dp.product_id is not null
       					and (e.product_name is distinct from dp.product_name
       					or e.brand is distinct from dp.brand
       					or e.type is distinct from dp.type
       					or e.sku_count is distinct from dp.sku_count)) as mismatched_records
from expected_product e
full outer join analytics.dim_product dp
on e.product_id = dp.product_id;
-- Findings:
-- The product dimension contains 24 records
-- representing 24 unique product identifiers
-- and 24 unique product names.
-- No duplicate or missing product
-- identifiers were detected.
-- No missing, blank or untrimmed
-- product names were detected.
-- No missing brand or type classifications
-- were identified.
-- No missing or invalid SKU counts
-- were detected.
-- Combined SKU counts reconcile with
-- all 42 original SKU records.
-- SKU counts range from 1 to 4
-- with an average of 1.75 per product.
-- All 24 product identifiers match
-- the expected staging aggregation.
-- No missing or unexpected product
-- records were identified.
-- All 96 non-key attribute values
-- reconcile with the expected dataset.
-- Product names, brand classifications,
-- type classifications and individual
-- SKU counts have been preserved.
-- Both validation parts passed.

-- Business implications:
-- Product-level granularity has been
-- successfully established.
-- Product identifiers satisfy primary
-- key eligibility requirements.
-- Product names satisfy uniqueness
-- and completeness requirements for
-- target relationship mapping.
-- Consistent brand and type classifications
-- support reliable commercial segmentation.
-- Validated SKU counts support product
-- assortment and portfolio analysis.
-- Unique product records prevent
-- target inflation during analytical joins.
-- All 24 master products remain available
-- for analytical reporting.
-- The product dimension is ready
-- for formal key constraint enforcement.

-- 67. Enforce product dimension constraints
-- Purpose: Establish formal primary key,
-- uniqueness, completeness and validity
-- constraints to maintain product-level
-- integrity and support reliable analytical
-- relationships.
alter table analytics.dim_product
add constraint pk_dim_product
primary key (product_id),
add constraint uq_dim_product_name
unique(product_name),
alter column product_name set not null,
alter column brand set not null,
alter column type set not null,
alter column sku_count set not null,
add constraint chk_dim_product_sku_count
check (sku_count > 0);
-- Constraints applied:
-- Established product_id as the natural
-- primary key of the product dimension.
-- Enforced product name uniqueness
-- through a UNIQUE constraint.
-- Enforced mandatory product names,
-- brand classifications, product types
-- and SKU counts through NOT NULL.
-- Established a CHECK constraint requiring
-- SKU counts to be greater than zero.
-- All seven constraint operations were
-- successfully applied.
-- No existing product values were modified.
-- Product-level granularity is now
-- formally enforced through database
-- constraints.

-- Business implications:
-- Primary key enforcement prevents
-- duplicate and missing product identifiers.
-- Product name uniqueness supports
-- reliable target-to-product mapping.
-- Mandatory descriptive attributes
-- maintain classification completeness.
-- Positive SKU count enforcement prevents
-- invalid product assortment counts.
-- Database-level constraints protect
-- the validated dimension against
-- specified future integrity violations.
-- The product dimension is ready for
-- foreign key relationships with
-- analytical fact tables.

-- 68. Create shop dimension table
-- Purpose: Establish a unique shop-level
-- dimension containing organizational,
-- retail and geographical attributes
-- for analytical relationships,
-- commercial segmentation and
-- geographical reporting.
create table analytics.dim_shop as
select shop_code,
	   organizer,
	   place_nature,
	   place_name,
	   freq_type,
	   shop_type,
	   shop_style,
	   shop_importance,
	   ss_importance,
	   latitude,
	   longitude,
	   zila,
	   upazila,
	   division
from staging.shop_info;
-- Transformation performed:
-- Created the analytical shop dimension
-- from the validated shop staging table.
-- Preserved all 832,881 unique shop records.
-- Retained 14 shop-level attributes.
-- Excluded geometry because latitude and
-- longitude support geographical mapping.
-- Excluded visit_target due to extensive
-- missing information and unconfirmed
-- business interpretation.
-- Both excluded attributes remain available
-- in the original shop staging table.
-- Preserved existing categorical values,
-- geographical information and missing values.
-- No additional deduplication, aggregation
-- or record filtering was performed.
-- Maintained one record per shop.

-- Business implications:
-- Establishes a centralized shop dimension
-- for retail distribution analysis.
-- Supports organizational segmentation,
-- shop classification and prioritization.
-- Enables geographical analysis at division,
-- district and subdistrict levels.
-- Latitude and longitude support spatial
-- visualization and geographical reporting.
-- Preservation of missing attributes
-- prevents artificial geographical and
-- commercial classifications.
-- Shop-level granularity supports future
-- one-to-many relationships with the
-- product target fact table.
-- Attribute selection reduces unnecessary
-- analytical model complexity while
-- preserving relevant business information.

-- 69. Validate and reconcile shop dimension
-- Purpose: Confirm shop-level granularity,
-- identifier integrity, attribute completeness,
-- geographical coverage and preservation
-- of validated staging information before
-- enforcing analytical key constraints.
-- Part A: Validate structural and attribute integrity
-- Purpose: Confirm shop identifier uniqueness,
-- categorical attribute completeness and
-- geographical coverage within the
-- analytical shop dimension.
select count(*) as total_records,
	   count(distinct shop_code) as unique_shop_codes,
	   count(shop_code) - count(distinct shop_code) as duplicate_shop_codes,
	   count(*) filter (where shop_code is null) as missing_shop_codes,
	   count(*) filter (where trim(shop_code) = '') as blank_shop_codes,
	   count(*) filter (where shop_code != trim(shop_code)) as untrimmed_shop_codes,
	   count(*) filter (where organizer is null) as missing_organizer,
	   count(*) filter (where place_nature is null) as missing_place_nature,
	   count(*) filter (where place_name is null) as missing_place_name,
	   count(*) filter (where freq_type is null) as missing_freq_type,
	   count(*) filter (where shop_type is null) as missing_shop_type,
	   count(*) filter (where shop_style is null) as missing_shop_style,
	   count(*) filter (where shop_importance is null) as missing_shop_importance,
	   count(*) filter (where ss_importance is null) as missing_ss_importance,
	   count(*) filter (where latitude is null) as missing_latitude,
	   count(*) filter (where longitude is null) as missing_longitude,
	   count(*) filter (where zila is null) as missing_zila,
	   count(*) filter (where upazila is null) as missing_upazila,
	   count(*) filter (where division is null) as missing_division,
	   count(*) filter (where latitude is null
	   					and longitude is null) as both_coordinates_missing,
	   count(*) filter (where (latitude is null
	   					and longitude is not null)
	   					or (latitude is not null
	   					and longitude is null)) as partial_coordinates_missing,
	   count(*) filter (where latitude is not null
	   					and longitude is not null) as both_coordinates_present
from analytics.dim_shop;
-- Part B: Reconcile shop dimension against staging
-- Purpose: Confirm that all shop identifiers
-- and retained descriptive and geographical
-- attributes accurately reflect the validated
-- shop staging table without record loss
-- or unintended attribute modification.
select count(*) filter (where s.shop_code = ds.shop_code) as matched_records,
	   count(*) filter (where s.shop_code is not null
       					and ds.shop_code is null) as missing_ds,
       count(*) filter (where s.shop_code is null
       					and ds.shop_code is not null) as unexpected_ds,
       count(*) filter (where s.shop_code is not null
       					and ds.shop_code is not null
       					and (s.organizer is distinct from ds.organizer
       					or s.place_nature is distinct from ds.place_nature
       					or s.place_name is distinct from ds.place_name
       					or s.freq_type is distinct from ds.freq_type
       					or s.shop_type is distinct from ds.shop_type
       					or s.shop_style is distinct from ds.shop_style
       					or s.shop_importance is distinct from ds.shop_importance
       					or s.ss_importance is distinct from ds.ss_importance
       					or s.latitude is distinct from ds.latitude
       					or s.longitude is distinct from ds.longitude
       					or s.zila is distinct from ds.zila
       					or s.upazila is distinct from ds.upazila
       					or s.division is distinct from ds.division)) as mismatched_records
from staging.shop_info s
full outer join analytics.dim_shop ds
on s.shop_code = ds.shop_code;
-- Findings:
-- The shop dimension contains 832,881
-- records and 832,881 unique shop identifiers.
-- No duplicate, missing, blank or untrimmed
-- shop identifiers were detected.
-- Missing categorical attribute counts
-- reconcile with the validated staging table.
-- A total of 719,817 shops (86.42%)
-- contain complete geographical coordinates.
-- The remaining 113,064 shops (13.58%)
-- contain no geographical coordinates.
-- No incomplete coordinate pairs exist.
-- Administrative geographical information
-- is missing for 113,202 shops.
-- All 832,881 shop records successfully
-- reconcile with the staging table.
-- No missing, unexpected or mismatched
-- records were detected.
-- All 10,827,453 retained non-key attribute
-- values reconcile with staging, including
-- NULL values.
-- Shop-level granularity and original
-- retained attribute values are preserved.

-- Business implications:
-- The shop dimension provides a reliable
-- foundation for retail distribution analysis.
-- Unique and complete shop identifiers
-- support primary key enforcement and
-- future analytical fact table relationships.
-- Geographical coverage supports spatial
-- analysis for approximately 86.42%
-- of the shop network.
-- Missing geographical information limits
-- location-based analysis for certain shops
-- but does not prevent their inclusion
-- in overall distribution analysis.
-- Missing categorical attributes must
-- remain distinguishable during reporting.
-- Complete reconciliation confirms that
-- dimension creation introduced no
-- unintended record or attribute changes.
-- The shop dimension is ready for
-- formal primary key enforcement.

-- 70. Enforce shop dimension constraints
-- Purpose: Establish formal shop identifier
-- integrity and geographical coordinate
-- consistency while preserving legitimate
-- missing descriptive attributes and
-- supporting analytical fact table
-- relationships.
alter table analytics.dim_shop
add constraint pk_dim_shop
primary key (shop_code),
add constraint chk_dim_shop_code
check (shop_code = trim(shop_code)
		and trim(shop_code) != ''),
add constraint chk_dim_shop_latitude
check (latitude between -90 and 90),
add constraint chk_dim_shop_longitude
check (longitude between -180 and 180),
add constraint chk_dim_shop_coordinates
check ((latitude is not null and longitude is not null)
		or (latitude is null and longitude is null));
-- Constraints applied:
-- Established shop_code as the natural
-- primary key of the shop dimension.
-- Primary key enforcement automatically
-- established a NOT NULL constraint.
-- Enforced nonblank and trimmed shop codes.
-- Enforced valid latitude and longitude ranges.
-- Enforced geographical coordinate pair
-- consistency while permitting missing pairs.
-- Five explicitly declared constraints
-- and one implicit NOT NULL constraint
-- were successfully established.
-- No existing shop records were modified
-- or removed.

-- Business implications:
-- Primary key enforcement protects
-- shop-level granularity and identifier
-- integrity.
-- Shop identifier standardization supports
-- reliable analytical table relationships.
-- Coordinate range constraints prevent
-- invalid geographical coordinate values.
-- Coordinate pair consistency prevents
-- incomplete geographical coordinate pairs.
-- Legitimate missing geographical and
-- categorical attributes remain permitted.
-- The shop dimension is ready for
-- foreign key relationships with
-- analytical fact tables.

-- 71. Create assigned product target fact table
-- Purpose: Establish a shop-product-level
-- analytical fact table containing assigned
-- product target values and corresponding
-- dimension identifiers for relational
-- modelling and business intelligence reporting.
create table analytics.fact_product_target as
select ptl.shop_code,
	   dp.product_id,
	   ptl.target_value
from staging.product_target_long ptl
inner join analytics.dim_product dp
on ptl.product_name = dp.product_name
where ptl.shop_code is not null;
-- Transformation performed:
-- Created the assigned product target
-- fact table from the validated long-format
-- product target staging table.
-- Mapped product names to their corresponding
-- product IDs through the product dimension.
-- Retained 14,158,977 assigned target records.
-- Excluded 354,450 unassigned target records
-- for separate analytical treatment.
-- Retained shop_code, product_id and
-- target_value as the three fact attributes.
-- Preserved NULL and zero target values
-- without imputation or modification.
-- No aggregation or rounding was performed.
-- Established the intended shop-product
-- granularity for analytical reporting.

-- Business implications:
-- Establishes the central fact table
-- of the analytical star schema.
-- Product identifiers support relationships
-- with the product dimension.
-- Shop identifiers support relationships
-- with the shop dimension.
-- Shop-product granularity enables detailed
-- product allocation and distribution analysis.
-- Preserved target values support accurate
-- geographical and commercial reporting.
-- Separation of unassigned targets prevents
-- incorrect shop-level attribution.
-- Distinguishing missing targets from zero
-- targets supports accurate interpretation
-- of allocation coverage.
-- The fact table provides the foundation
-- for subsequent SQL business analysis
-- and Power BI dashboard development.

-- 72. Validate and reconcile assigned product target fact table
-- Purpose: Confirm fact table granularity,
-- identifier integrity, target completeness,
-- dimensional referential integrity and
-- numerical reconciliation before enforcing
-- analytical key constraints.
-- Part A: Validate structural and numerical integrity
-- Purpose: Confirm record preservation,
-- shop-product uniqueness, identifier
-- completeness and target value distribution.
select count(*) as total_records,
	   count(distinct shop_code) as unique_shop_codes,
	   count(distinct product_id) as unique_product_ids,
	   count(distinct (shop_code, product_id)) as unique_shop_product_combinations,
	   count(*) - count(distinct (shop_code, product_id)) as duplicate_shop_product_combinations,
	   count(*) filter (where shop_code is null) as missing_shop_codes,
	   count(*) filter (where product_id is null) as missing_product_ids,
	   count(*) filter (where target_value is null) as missing_targets,
	   count(*) filter (where target_value is not null) as populated_targets,
	   count(*) filter (where target_value = 0) as zero_targets,
	   count(*) filter (where target_value > 0) as positive_targets,
	   count(*) filter (where target_value < 0) as negative_targets,
	   round(sum(target_value), 2) as total_assigned_target
from analytics.fact_product_target;
-- Part B: Validate dimensional referential integrity
-- Purpose: Confirm that every assigned fact
-- record references a valid shop and product
-- dimension record before enforcing foreign
-- key constraints.
select count(*) as total_fact_records,
	   count(*) filter (where ds.shop_code is not null) as matched_shop_records,
	   count(*) filter (where ds.shop_code is null) as unmatched_shop_records,
	   count(*) filter (where dp.product_id is not null) as matched_product_records,
	   count(*) filter (where dp.product_id is null) as unmatched_product_records,
	   count(*) filter (where ds.shop_code is not null
	   					and dp.product_id is not null) as fully_matched_records,
	   count(*) filter (where ds.shop_code is null
	   					or dp.product_id is null) as orphan_records
from analytics.fact_product_target f
left join analytics.dim_shop ds
on f.shop_code = ds.shop_code
left join analytics.dim_product dp
on f.product_id = dp.product_id;
-- Part C: Reconcile fact table against staging
-- Purpose: Confirm that all assigned shop-product
-- records and individual target values have
-- been accurately transferred from the
-- validated long-format staging table
-- without record loss, duplication or
-- unintended numerical modification.
with expected_fact as (
select ptl.shop_code,
	   dp.product_id,
	   ptl.target_value
from staging.product_target_long ptl
inner join analytics.dim_product dp
on ptl.product_name = dp.product_name
where ptl.shop_code is not null)
select count(*) filter (where e.shop_code is not null) as expected_records,
	   count(*) filter (where f.shop_code is not null) as actual_records,
	   count(*) filter (where e.shop_code is not null
	   					and f.shop_code is not null) as matched_records,
	   count(*) filter (where e.shop_code is not null
	   					and f.shop_code is null) as missing_fact,
	   count(*) filter (where e.shop_code is null
	   					and f.shop_code is not null) as unexpected_fact,
	   count(*) filter (where e.shop_code is not null
	   					and f.shop_code is not null
	   					and e.target_value is distinct from f.target_value) as mismatched_records,
	   round(sum(e.target_value), 2) as expected_total_target,
	   round(sum(f.target_value), 2) as actual_total_target,
	   round(sum(f.target_value) - sum(e.target_value), 2) as target_reconciliation_difference
from expected_fact e
full outer join analytics.fact_product_target f
on e.shop_code = f.shop_code
and e.product_id = f.product_id;
-- Findings:
-- The assigned product target fact table
-- contains 14,158,977 records across
-- 832,881 unique shops and 17 unique products.
-- All shop-product combinations are unique.
-- No duplicate combinations or missing
-- shop or product identifiers exist.
-- The fact table contains 2,017,152 missing
-- targets and 12,141,825 populated targets.
-- Populated targets consist of 7,606,998
-- zero targets and 4,534,827 positive targets.
-- No negative target values exist.
-- All fact records successfully reference
-- valid shop and product dimension records.
-- No orphan records were identified.
-- All 14,158,977 assigned staging records
-- reconcile successfully with the fact table.
-- No missing, unexpected or mismatched
-- records were identified.
-- Both staging and fact table assigned
-- target totals equal 19,241,719.01.
-- The aggregate reconciliation difference
-- is 0.00.
-- The assigned individual product target
-- total is 0.10 lower than the original
-- wide-format recorded assigned total.
-- This reflects the previously identified
-- source-level numerical discrepancy
-- rather than a transformation error.

-- Business implications:
-- Confirmed shop-product granularity supports
-- reliable product allocation analysis
-- without duplicate-driven target inflation.
-- Complete dimensional referential integrity
-- supports accurate product, retail and
-- geographical segmentation.
-- Preserved missing and zero target values
-- enable meaningful differentiation between
-- unavailable target information and
-- confirmed zero allocations.
-- Complete source-to-fact reconciliation
-- establishes confidence in the accuracy
-- of analytical target measurements.
-- Individual product target values provide
-- a consistent numerical foundation for
-- subsequent business intelligence reporting.
-- The fact table satisfies the validated
-- integrity requirements for composite
-- primary key and foreign key enforcement.

-- 73. Enforce fact table constraints
-- Purpose: Establish composite primary key,
-- foreign key relationships and numerical
-- validity constraints to maintain
-- shop-product granularity, dimensional
-- referential integrity and reliable
-- analytical target measurements.
alter table analytics.fact_product_target
add constraint pk_fact_product_target
primary key (shop_code, product_id),
add constraint fk_fact_target_shop
foreign key (shop_code)
references analytics.dim_shop (shop_code),
add constraint fk_fact_target_product
foreign key (product_id)
references analytics.dim_product (product_id),
add constraint chk_fact_target_value
check (target_value >= 0);
-- Constraints applied:
-- Established a composite primary key
-- consisting of shop_code and product_id.
-- Enforced uniqueness of every assigned
-- shop-product combination.
-- Both identifier columns are implicitly
-- subject to NOT NULL requirements.
-- Established a foreign key relationship
-- between the fact table and shop dimension.
-- Established a foreign key relationship
-- between the fact table and product dimension.
-- Applied a CHECK constraint preventing
-- negative target values.
-- Preserved legitimate NULL and zero targets.
-- Retained all 14,158,977 existing records.
-- No cascading update or deletion rules
-- were introduced.

-- Business implications:
-- Composite primary key enforcement prevents
-- duplicate-driven target inflation.
-- Foreign key enforcement prevents the
-- creation of orphan fact records.
-- Numerical constraints protect the
-- validity of analytical target measurements.
-- Preservation of missing target values
-- supports accurate allocation interpretation.
-- Database-level integrity enforcement
-- reduces the risk of future data corruption.
-- Established a formally constrained
-- relational star schema suitable for
-- SQL analysis and Power BI reporting.

-- 74. Create unassigned product target analytical table
-- Purpose: Establish a separate product-level
-- analytical table for unassigned targets,
-- preserving allocation measurements without
-- incorrectly attributing targets to individual
-- shops or geographical locations.
create table analytics.fact_unassigned_target as
select dp.product_id,
	   count(*) as total_records,
	   count(*) filter (where ptl.target_value is null) as missing_targets,
	   count(*) filter (where ptl.target_value is not null) as populated_targets,
	   count(*) filter (where ptl.target_value = 0) as zero_targets,
	   count(*) filter (where ptl.target_value > 0) as positive_targets,
	   sum(ptl.target_value) as total_unassigned_target
from staging.product_target_long ptl
inner join analytics.dim_product dp
on ptl.product_name = dp.product_name
where ptl.shop_code is null
group by dp.product_id;
-- Transformation performed:
-- Isolated unassigned product target records
-- from the validated long-format staging table.
-- Mapped product names to their corresponding
-- product IDs through the product dimension.
-- Aggregated 354,450 unassigned source records
-- into 17 product-level analytical records.
-- Calculated total, missing, populated,
-- zero and positive target record counts.
-- Calculated individual product-level
-- unassigned target totals.
-- Preserved numerical precision without rounding.
-- No missing target values were imputed.
-- No artificial shop identifiers were introduced.
-- Original record-level information remains
-- preserved in the long-format staging table.

-- Business implications:
-- Accounts for unassigned target allocations
-- without distorting shop-level analysis.
-- Supports complete product-level target
-- reporting across assigned and unassigned
-- allocations.
-- Enables measurement of unassigned target
-- proportions and allocation coverage.
-- Preserves distinctions between missing,
-- zero and positive target allocations.
-- Prevents incorrect geographical attribution
-- of unassigned product targets.
-- Product-level aggregation reduces analytical
-- table size while retaining relevant
-- numerical and completeness measurements.

-- 75. Validate and reconcile unassigned target table
-- Purpose: Confirm product-level granularity,
-- identifier integrity, target completeness,
-- dimensional referential integrity and
-- numerical reconciliation of unassigned
-- product target allocations.
-- Part A: Validate structural and numerical integrity
-- Purpose: Confirm product identifier uniqueness,
-- source record representation, target count
-- consistency and aggregate target preservation.
select count(*) as total_records,
	   count(distinct product_id) as unique_product_ids,
	   count(product_id) - count(distinct product_id) as duplicate_product_ids,
	   count(*) filter (where product_id is null) as missing_product_ids,
	   sum(total_records) as total_source_records,
	   min(total_records) as min_records_per_product,
	   max(total_records) as max_records_per_product,
	   sum(missing_targets) as total_missing_targets,
	   sum(populated_targets) as total_populated_targets,
	   sum(zero_targets) as total_zero_targets,
	   sum(positive_targets) as total_positive_targets,
	   count(*) filter (where total_records != missing_targets
	   					+ populated_targets) as inconsistent_completeness_records,
	   count(*) filter (where populated_targets != zero_targets
	   					+ positive_targets) as inconsistent_target_count_records,
	   count(*) filter (where total_records < 0
	   					or missing_targets < 0
	   					or populated_targets < 0
	   					or zero_targets < 0
	   					or positive_targets < 0) as negative_count_records,
	   count(*) filter (where total_unassigned_target is null) as missing_aggregate_targets,
	   count(*) filter (where total_unassigned_target < 0) as negative_aggregate_targets,
	   round(sum(total_unassigned_target), 2) as total_unassigned_target
from analytics.fact_unassigned_target;
-- Part B: Validate dimensional integrity and source reconciliation
-- Purpose: Confirm that all unassigned product
-- identifiers reference valid dimension records
-- and that product-level target counts and
-- aggregated target values accurately reflect
-- the validated long-format staging table.
with expected_unassigned as (
select dp.product_id,
	   count(*) as total_records,
	   count(*) filter (where ptl.target_value is null) as missing_targets,
	   count(*) filter (where ptl.target_value is not null) as populated_targets,
	   count(*) filter (where ptl.target_value = 0) as zero_targets,
	   count(*) filter (where ptl.target_value > 0) as positive_targets,
	   sum(ptl.target_value) as total_unassigned_target
from staging.product_target_long ptl
inner join analytics.dim_product dp
on ptl.product_name = dp.product_name
where ptl.shop_code is null
group by dp.product_id)
select count(*) filter (where e.product_id is not null) as expected_records,
	   count(*) filter (where f.product_id is not null) as actual_records,
	   count(*) filter (where e.product_id is not null
	   					and f.product_id is not null) as matched_records,
	   count(*) filter (where e.product_id is not null
	   					and f.product_id is null) as missing_fact,
	   count(*) filter (where e.product_id is null
	   					and f.product_id is not null) as unexpected_fact,
	   count(*) filter (where e.product_id is not null
	   					and f.product_id is not null
	   					and (e.total_records is distinct from f.total_records
	   					or e.missing_targets is distinct from f.missing_targets
	   					or e.populated_targets is distinct from f.populated_targets
	   					or e.zero_targets is distinct from f.zero_targets
	   					or e.positive_targets is distinct from f.positive_targets
	   					or e.total_unassigned_target is distinct from f.total_unassigned_target)
	   					) as mismatched_records,
	   count(*) filter (where f.product_id is not null
	   					and dp.product_id is null) as orphan_records,
	   sum(e.total_records) as expected_source_records,
	   sum(f.total_records) as actual_source_records,
	   round(sum(e.total_unassigned_target), 2) as expected_total_target,
	   round(sum(f.total_unassigned_target), 2) as actual_total_target,
	   round(sum(f.total_unassigned_target) - sum(e.total_unassigned_target), 2) as target_reconciliation_difference
from expected_unassigned e
full outer join analytics.fact_unassigned_target f
on e.product_id = f.product_id
left join analytics.dim_product dp
on f.product_id = dp.product_id;
-- Findings:
-- The unassigned target analytical table
-- contains 17 unique product-level records.
-- No duplicate or missing product identifiers
-- were identified.
-- All 354,450 unassigned source records
-- are represented in the analytical table.
-- Each product represents 20,850 source records.
-- All unassigned target values are populated.
-- The source population contains 250,801
-- zero targets and 103,649 positive targets.
-- No inconsistent target counts or negative
-- count values were identified.
-- No missing or negative aggregate target
-- values were identified.
-- All 17 product identifiers successfully
-- reference valid product dimension records.
-- No orphan records exist.
-- All six non-key attributes reconcile
-- successfully across all 17 products.
-- No missing, unexpected or mismatched
-- analytical records were identified.
-- Both staging and analytical unassigned
-- target totals equal 254,788.45.
-- The numerical reconciliation difference
-- is 0.00.
-- Unassigned targets account for approximately
-- 1.31% of the overall product target.

-- Business implications:
-- Complete representation of unassigned
-- allocations prevents understatement
-- of overall product target measurements.
-- Product-level aggregation supports efficient
-- assigned versus unassigned target analysis.
-- Preserved target counts enable accurate
-- allocation coverage and completeness analysis.
-- Separation from the assigned fact table
-- prevents incorrect shop-level and
-- geographical attribution.
-- Complete dimensional referential integrity
-- supports reliable product-level reporting.
-- Successful source reconciliation establishes
-- confidence in aggregated target measurements.
-- The analytical table satisfies the validated
-- requirements for primary key, foreign key
-- and numerical integrity constraint enforcement.

-- 76. Enforce unassigned target table constraints
-- Purpose: Establish product-level uniqueness,
-- dimensional referential integrity, numerical
-- validity and aggregate count consistency
-- to maintain reliable unassigned product
-- target measurements.
alter table analytics.fact_unassigned_target
add constraint pk_fact_unassigned_target
primary key (product_id),
add constraint fk_unassigned_target_product
foreign key (product_id)
references analytics.dim_product (product_id),
alter column total_records set not null,
alter column missing_targets set not null,
alter column populated_targets set not null,
alter column zero_targets set not null,
alter column positive_targets set not null,
add constraint chk_unassigned_total_records
check (total_records > 0),
add constraint chk_unassigned_nonnegative_counts
check (missing_targets >= 0
		and populated_targets >= 0
		and zero_targets >= 0
		and positive_targets >= 0),
add constraint chk_unassigned_completeness
check (total_records = missing_targets + populated_targets),
add constraint chk_unassigned_target_counts
check (populated_targets = zero_targets + positive_targets),
add constraint chk_unassigned_target_value
check (total_unassigned_target >= 0);
-- Constraints applied:
-- A primary key was established on product_id
-- to enforce unique product-level granularity.
-- A foreign key was established to reference
-- valid product dimension records.
-- NOT NULL constraints were applied to all
-- five source and target count columns.
-- CHECK constraints enforce positive source
-- record counts and non-negative target counts.
-- Mathematical consistency between total,
-- missing and populated records is enforced.
-- Mathematical consistency between populated,
-- zero and positive target counts is enforced.
-- Negative aggregate target values are prohibited.
-- NULL aggregate targets remain permissible
-- to accommodate missing target allocations.
-- All existing records satisfied the constraints.

-- Business implications:
-- Product-level uniqueness prevents duplicate
-- unassigned target measurements.
-- Referential integrity prevents invalid
-- product relationships.
-- Numerical constraints protect the reliability
-- of target allocation and coverage metrics.
-- Count consistency supports accurate
-- completeness and distribution analysis.
-- Separation from shop-level relationships
-- prevents incorrect geographical attribution.
-- Database-level constraints reduce the risk
-- of future analytical data inconsistencies.

-- 77. Perform final analytical model validation
-- Purpose: Validate the completed analytical
-- model by reconciling assigned and unassigned
-- target measurements, source record coverage
-- and target completeness against the validated
-- long-format staging table before proceeding
-- to business analysis.
-- Part A: Reconcile analytical target measurements
-- Purpose: Confirm complete numerical and
-- structural reconciliation between staging
-- data and the combined analytical fact tables.
with staging_summary as (
select count(*) as total_records,
	   count(*) filter (where target_value is null) as missing_targets,
	   count(*) filter (where target_value is not null) as populated_targets,
	   count(*) filter (where target_value = 0) as zero_targets,
	   count(*) filter (where target_value > 0) as positive_targets,
	   sum(target_value) as total_target
from staging.product_target_long),
assigned_summary as (
select count(*) as total_records,
	   count(*) filter (where target_value is null) as missing_targets,
	   count(*) filter (where target_value is not null) as populated_targets,
	   count(*) filter (where target_value = 0) as zero_targets,
	   count(*) filter (where target_value > 0) as positive_targets,
	   sum(target_value) as total_target
from analytics.fact_product_target),
unassigned_summary as (
select sum(total_records) as total_records,
	   sum(missing_targets) as missing_targets,
	   sum(populated_targets) as populated_targets,
	   sum(zero_targets) as zero_targets,
	   sum(positive_targets) as positive_targets,
	   sum(total_unassigned_target) as total_target
from analytics.fact_unassigned_target)
select s.total_records as staging_records,
	   a.total_records + u.total_records as analytical_records,
	   (a.total_records + u.total_records)
	   - s.total_records as record_difference,
	   s.missing_targets as staging_missing_targets,
	   a.missing_targets + u.missing_targets as analytical_missing_targets,
	   (a.missing_targets + u.missing_targets)
	   - s.missing_targets as missing_target_difference,
	   s.populated_targets as staging_populated_targets,
	   a.populated_targets + u.populated_targets as analytical_populated_targets,
	   (a.populated_targets + u.populated_targets)
	   - s.populated_targets as populated_target_difference,
	   s.zero_targets as staging_zero_targets,
	   a.zero_targets + u.zero_targets as analytical_zero_targets,
	   (a.zero_targets + u.zero_targets)
	   - s.zero_targets as zero_target_difference,
	   s.positive_targets as staging_positive_targets,
	   a.positive_targets + u.positive_targets as analytical_positive_targets,
	   (a.positive_targets + u.positive_targets)
	   - s.positive_targets as positive_target_difference,
	   round(s.total_target, 2) as staging_total_target,
	   round(a.total_target + u.total_target, 2) as analytical_total_target,
	   round((a.total_target + u.total_target)
	   - s.total_target, 2) as target_reconciliation_difference
from staging_summary s
cross join assigned_summary a
cross join unassigned_summary u;
-- Part B: Validate final dimensional model integrity
-- Purpose: Confirm analytical table availability,
-- dimensional coverage, relationship enforcement
-- and database constraint implementation before
-- proceeding to business analysis.
select table_name,
	   count(*) filter (where constraint_type = 'PRIMARY KEY') as primary_keys,
	   count(*) filter (where constraint_type = 'FOREIGN KEY') as foreign_keys,
	   count(*) filter (where constraint_type = 'UNIQUE') as unique_constraints,
	   count(*) filter (where constraint_type = 'CHECK'
	   					and constraint_name like 'chk_%') as check_constraints
from information_schema.table_constraints
where table_schema = 'analytics'
	and table_name in ('dim_product', 'dim_shop', 'fact_product_target', 'fact_unassigned_target')
group by table_name
order by table_name;
-- Findings:
-- The completed analytical model contains
-- two dimension tables and two fact tables.
-- All 14,513,427 long-format staging records
-- are represented across the analytical
-- fact tables.
-- Assigned targets represent 14,158,977
-- individual shop-product records.
-- Unassigned targets represent 354,450
-- source records aggregated into 17
-- product-level analytical records.
-- Missing, populated, zero and positive
-- target counts reconcile completely.
-- The combined analytical target value
-- equals 19,496,507.46.
-- All six reconciliation differences
-- equal zero at the required precision.
-- The previously identified 0.10 discrepancy
-- against the original recorded total
-- originates from the source data rather
-- than the analytical transformation.
-- All four analytical tables contain
-- their expected primary key constraints.
-- All three expected foreign key constraints
-- are present.
-- One unique constraint and eleven explicit
-- CHECK constraints are present.
-- All expected constraint counts reconcile.
-- The analytical model satisfies the
-- established structural, numerical and
-- relational validation requirements.

-- Business implications:
-- Complete source reconciliation establishes
-- confidence in analytical target measurements.
-- Dimensional relationships support reliable
-- product-level and shop-level reporting.
-- Shop attributes enable geographical,
-- distribution and retail segmentation analysis.
-- Separate unassigned target measurements
-- prevent incorrect geographical attribution.
-- Preservation of missing and zero targets
-- supports accurate allocation coverage analysis.
-- Database constraints protect analytical
-- integrity against future invalid records.
-- The completed dimensional model provides
-- a validated foundation for SQL business
-- analysis and Power BI reporting.

-- =======================================================
-- END OF PHASE 2
-- DATA CLEANING, TRANSFORMATION AND DIMENSIONAL MODELLING
-- =======================================================
-- Exercises completed: 53-77
-- Total exercises completed: 25
-- Staging tables: 4
-- Analytical dimension tables: 2
-- Analytical fact tables: 2
-- Unique SKUs: 42
-- Unique products: 24
-- Unique shops: 832,881
-- Products with target records: 17
-- Products without target records: 7
-- Long-format target records: 14,513,427
-- Assigned target records: 14,158,977
-- Unassigned source records: 354,450
-- Aggregated unassigned records: 17
-- Total analytical records: 14,991,899
-- Assigned target: 19,241,719.01
-- Unassigned target: 254,788.45
-- Overall analytical target: 19,496,507.46
-- Unassigned target percentage: 1.31%
-- Analytical reconciliation difference: 0.00
-- Primary key constraints: 4
-- Foreign key constraints: 3
-- Unique constraints: 1
-- Explicit CHECK constraints: 11
-- ========================================

-- Validation summary:
-- Product data transformation: PASSED
-- Shop data transformation: PASSED
-- Product target transformation: PASSED
-- Product target restructuring: PASSED
-- Structural validation: PASSED
-- Data type validation: PASSED
-- Identifier uniqueness validation: PASSED
-- Numerical validation: PASSED
-- Source reconciliation: PASSED
-- Dimensional granularity validation: PASSED
-- Referential integrity validation: PASSED
-- Constraint count validation: PASSED
-- Final analytical reconciliation: PASSED

-- Transformation and modelling decisions:
-- Preserve all original raw source tables.
-- Standardize product and SKU names.
-- Convert relevant numerical measures
-- to NUMERIC to preserve calculation precision.
-- Remove ten confirmed duplicate shop records.
-- Normalize applicable blank strings and
-- POINT EMPTY geometry values to NULL.
-- Preserve missing and zero target values
-- as distinct analytical conditions.
-- Retain the original wide-format target
-- staging table for source reconciliation.
-- Restructure seventeen product target
-- columns into long-format records.
-- Map target products through validated
-- product names and product identifiers.
-- Establish a product-level dimension
-- containing all twenty-four products.
-- Preserve products without target records
-- without generating artificial zero targets.
-- Establish a shop-level dimension
-- containing all unique shop records.
-- Exclude geometry and visit_target from
-- the analytical shop dimension while
-- preserving both in the staging table.
-- Establish an assigned target fact table
-- at individual shop-product granularity.
-- Establish a separate unassigned target
-- fact table at product-level granularity.
-- Preserve unassigned target measurements
-- without artificial geographical attribution.
-- Enforce dimensional relationships through
-- primary and foreign key constraints.
-- Enforce numerical and structural integrity
-- through UNIQUE, NOT NULL and CHECK constraints.
-- Preserve the documented 0.10 source-level
-- target discrepancy without artificial
-- adjustment or numerical manipulation.
-- Use calculated product-level target values
-- as the analytical reconciliation baseline.

-- Business implications:
-- Standardized staging tables establish
-- consistent and reliable analytical inputs.
-- Removal of confirmed duplicate shop records
-- prevents duplication of shop-level metrics.
-- Dimensional modelling supports efficient
-- product and shop-level business analysis.
-- Product attributes enable product, brand
-- and assortment segmentation.
-- Shop attributes enable geographical,
-- distribution and retail segmentation.
-- Preservation of missing and zero targets
-- supports accurate allocation coverage analysis.
-- Separate unassigned target measurements
-- prevent incorrect geographical attribution.
-- Complete analytical reconciliation establishes
-- confidence in reported target measurements.
-- Database constraints reduce the risk of
-- future structural and numerical inconsistencies.
-- The completed analytical model provides
-- a validated foundation for SQL business
-- analysis and Power BI reporting.
-- Target measurements represent allocations
-- rather than realized sales or revenue.

-- ========================================
-- Phase 2 status: COMPLETED
-- Completion date: 2026-12-14
-- Next phase: Business Analysis
-- Next script:
-- 03_business_analysis.sql
-- ========================================
	   