/*Project: Bangladesh Retail Distribution Analytics
Phase 3: Business Analysis
Date: 2026-12-14
*/

-- ===============================================
-- SECTION 1: EXECUTIVE KPIS AND BUSINESS OVERVIEW
-- ===============================================

-- 78. Establish executive-level business KPIs
-- Purpose: Quantify the overall retail distribution
-- network, product portfolio, target allocations
-- and allocation coverage to establish baseline
-- business performance indicators for executive
-- reporting and Power BI dashboard development.
with product_summary as (
select count(*) as total_products,
	   sum(sku_count) as total_skus,
	   count(distinct brand) as total_brands,
	   count(distinct type) as total_product_types
from analytics.dim_product)
, shop_summary as (
select count(*) as total_shops,
	   count(distinct division) as total_divisions,
	   count(distinct zila) as total_zilas,
	   count(*) filter (where latitude is not null
	   					and longitude is not null) as geocoded_shops
from analytics.dim_shop)
, assigned_summary as (
select sum(target_value) as assigned_target,
	   count(distinct product_id) as products_with_targets,
	   count(distinct shop_code) filter (where target_value > 0) as shops_with_positive_targets,
	   count(distinct shop_code) filter (where target_value is not null) as shops_with_populated_targets
from analytics.fact_product_target)
, unassigned_summary as (
select sum(total_unassigned_target) as unassigned_target
from analytics.fact_unassigned_target)
select total_products,
	   total_skus,
	   total_brands,
	   total_product_types,
	   products_with_targets,
	   total_products - products_with_targets as products_without_targets,
	   round(100.0*products_with_targets/nullif(total_products, 0), 2) as product_target_coverage_pct,
	   total_shops,
	   total_divisions,
	   total_zilas,
	   geocoded_shops,
	   round(100.0*geocoded_shops/nullif(total_shops, 0), 2) as geographical_coverage_pct,
	   shops_with_populated_targets,
	   shops_with_positive_targets,
	   round(100.0*shops_with_positive_targets/nullif(total_shops, 0), 2) as shop_target_coverage_pct,
	   round(assigned_target, 2) as assigned_target, 
	   round(unassigned_target, 2) as unassigned_target,
	   round(assigned_target + unassigned_target, 2) as overall_target,
	   round(100.0*unassigned_target/nullif((assigned_target + unassigned_target), 0), 2) as unassigned_target_pct,
	   round(assigned_target/nullif(shops_with_positive_targets, 0), 2) as avg_target_per_positive_shop
from product_summary p
cross join shop_summary
cross join assigned_summary
cross join unassigned_summary;
-- Findings:
-- The retail distribution network comprises
-- 832,881 unique shops across 8 divisions
-- and 64 zilas.
-- The product portfolio comprises 24 products,
-- 42 SKUs, 5 brands and 9 product types.
-- Seventeen products are represented in
-- target records, accounting for 70.83%
-- of the overall product portfolio.
-- Seven products have no target records.
-- A total of 719,817 shops have valid
-- geographical coordinates, representing
-- 86.42% of the distribution network.
-- A total of 714,225 shops have populated
-- target records.
-- A total of 711,045 shops have at least
-- one positive product target, representing
-- 85.37% of the distribution network.
-- A total of 3,180 shops have populated
-- targets but no positive target allocations.
-- A total of 118,656 shops have missing
-- target allocations.
-- Overall planned target allocation amounts
-- to 19,496,507.46.
-- Assigned target allocation amounts to
-- 19,241,719.01, representing 98.69%
-- of the overall planned target.
-- Unassigned target allocation amounts to
-- 254,788.45, representing 1.31%
-- of the overall planned target.
-- Average assigned target per shop with
-- positive allocations amounts to 27.06.

-- Business implications:
-- The distribution network demonstrates
-- nationwide administrative coverage.
-- Geographical coordinate availability
-- supports location-based distribution
-- analysis for 86.42% of the network.
-- Missing coordinates for 113,064 shops
-- limit complete spatial analysis.
-- Products without target records require
-- further investigation to establish their
-- commercial status and allocation relevance.
-- Positive target coverage of 85.37%
-- establishes a baseline for evaluating
-- distribution allocation reach.
-- Shops with missing targets represent
-- a potential allocation visibility gap
-- requiring further investigation.
-- Shops with zero-only targets should be
-- evaluated separately from shops with
-- missing target information.
-- Unassigned targets represent an allocation
-- attribution gap that limits complete
-- shop-level and geographical reporting.
-- Average target per positive shop provides
-- a baseline for subsequent product,
-- geographical and retail segment comparisons.
-- These executive KPIs establish the
-- foundation for management reporting
-- and Power BI dashboard development.
-- Target allocations must not be interpreted
-- as actual sales, revenue or achieved
-- commercial performance.

-- 79. Analyze shop target allocation coverage
-- and completeness
-- Purpose: Segment the retail distribution
-- network according to target allocation status
-- to identify positive allocation coverage,
-- zero allocation segments and missing target
-- information across identifiable shops.
with shop_target_summary as (
select shop_code,
	   count(*) as total_product_records,
	   count(*) filter (where target_value is not null) as populated_targets,
	   count(*) filter (where target_value > 0) as positive_targets,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code)
, shop_classification as (
select *,
		case
			when populated_targets = 0 then 'Missing Targets'
			when positive_targets > 0 then 'Positive Allocation'
			else 'Zero Allocation'
		end as allocation_status		
from shop_target_summary)
, allocation_summary as (
select allocation_status,
	   count(shop_code) as total_shops,
	   sum(total_shop_target) as total_target,
	   avg(total_shop_target) as avg_target_per_shop,
	   avg(positive_targets) as avg_positive_products_per_shop
from shop_classification
group by allocation_status)
select allocation_status,
	   total_shops,
	   round(
	   100.0*total_shops
	   /nullif(sum(total_shops) over (), 0), 2) as shop_share_pct,
	   round(total_target, 2) as total_target,
	   round(
	   100.0*total_target
	   /nullif(sum(total_target) over (), 0), 2) as target_share_pct,
	   round(avg_target_per_shop, 2) as avg_target_per_shop,
	   round(avg_positive_products_per_shop, 2) as avg_positive_products_per_shop
from allocation_summary
order by total_shops desc;
-- Findings:
-- The retail distribution network is divided
-- into three distinct allocation segments.
-- Positive Allocation comprises 711,045 shops,
-- representing 85.37% of the retail network.
-- Missing Targets comprises 118,656 shops,
-- representing 14.25% of the retail network.
-- Zero Allocation comprises 3,180 shops,
-- representing 0.38% of the retail network.
-- The Positive Allocation segment accounts
-- for 100% of the assigned target value
-- amounting to 19,241,719.01.
-- Average target allocation per positively
-- allocated shop amounts to 27.06.
-- Positively allocated shops receive targets
-- for an average of 6.38 products out of
-- the 17 products represented in target records.
-- Zero Allocation shops have an explicitly
-- recorded target value of zero.
-- Missing Targets shops have no recorded
-- numerical target allocations.
-- All three segments reconcile with the
-- executive KPIs established in Exercise 78.

-- Business implications:
-- Positive allocation coverage of 85.37%
-- establishes the baseline for evaluating
-- target allocation reach across the network.
-- Missing target information for 118,656
-- shops represents a significant allocation
-- visibility gap requiring investigation.
-- Shops with zero allocations should be
-- investigated separately from shops with
-- missing target information.
-- An average of 6.38 positively targeted
-- products per positively allocated shop
-- indicates selective product allocation
-- across the distribution network.
-- Further product and shop segmentation
-- analysis is required to determine whether
-- broader product allocation is commercially
-- appropriate.
-- The three allocation classifications
-- provide a standardized segmentation
-- framework for subsequent business analysis
-- and Power BI reporting.
-- Missing or zero allocations do not
-- necessarily indicate commercial inactivity.
-- Target allocations do not represent
-- actual sales or achieved performance.

-- 80. Analyze product allocation breadth
-- across the retail network
-- Purpose: Evaluate the distribution of
-- positively targeted products across shops
-- to identify allocation breadth, assortment
-- concentration and potential opportunities
-- for broader product distribution.
with shop_product_breadth as (
select shop_code,
	   count(*) filter (where target_value > 0) as positive_products,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code
having count(*) filter (where target_value > 0) > 0)
, breadth_summary as (
select positive_products,
	   count(shop_code) as total_shops,
	   sum(total_shop_target) as total_target,
	   avg(total_shop_target) as avg_target_per_shop
from shop_product_breadth
group by positive_products)
select positive_products,
	   round(100.0*positive_products
	   /nullif(
	   (select count(distinct product_id)
	   	from analytics.fact_product_target), 0), 2) as product_breadth_pct,
	   total_shops,
	   round(
	   100.0*total_shops
	   /nullif(sum(total_shops) over (), 0), 2) as shop_share_pct,
	   round(total_target, 2) as total_target,
	   round(
	   100.0*total_target
	   /nullif(sum(total_target) over (), 0), 2) as target_share_pct,
	   round(avg_target_per_shop, 2) as avg_target_per_shop
from breadth_summary
order by positive_products;
-- Findings:
-- Positively allocated shops are distributed
-- across fifteen product allocation breadth
-- segments, ranging from one to fifteen
-- positively targeted products.
-- No shop receives positive target allocations
-- for sixteen or seventeen products.
-- Maximum observed product allocation breadth
-- amounts to 88.24% of the seventeen products
-- represented in the target programme.
-- The weighted average allocation breadth
-- amounts to 6.38 products per positive shop.
-- The six-product segment is the largest,
-- comprising 132,278 shops and representing
-- 18.60% of positively allocated shops.
-- The six-product segment also accounts for
-- the largest individual target contribution,
-- amounting to 2,680,426.41 or 13.93%
-- of the overall assigned target.
-- Average target allocation generally increases
-- as product allocation breadth increases.
-- The single-product segment comprises
-- 7,199 shops with an average target of 7.80.
-- The fifteen-product segment comprises
-- 356 shops with an average target of 232.11.
-- The fifteen-product segment represents
-- 0.05% of positively allocated shops but
-- accounts for 0.43% of assigned targets.
-- Average target per shop decreases slightly
-- between the twelve-product and thirteen-
-- product segments before increasing again.
-- All breadth segments reconcile to 711,045
-- positively allocated shops and an assigned
-- target value of 19,241,719.01.
-- Combined target contribution percentages
-- amount to 100.02% due to final rounding.

-- Business implications:
-- Product allocation is selective rather than
-- uniformly distributed across the network.
-- The concentration of shops around moderate
-- allocation breadth indicates differentiated
-- product allocation strategies.
-- Broader product allocation is generally
-- associated with higher average target values.
-- Shops with broader allocations may represent
-- commercially prioritized distribution outlets.
-- Narrow allocation segments may represent
-- potential product expansion opportunities,
-- subject to shop suitability and demand.
-- High-breadth segments warrant further
-- investigation to identify their geographical,
-- retail and commercial characteristics.
-- Product allocation breadth provides a useful
-- measurement for distribution segmentation
-- and comparative business analysis.
-- The relationship between allocation breadth
-- and target value does not establish causation.
-- Planned product allocations do not establish
-- actual product availability, sales performance
-- or realized commercial demand.
	   
-- ============================================
-- SECTION 2: PRODUCT AND BRAND TARGET ANALYSIS
-- ============================================

-- 81. Analyze product-level target allocation
-- and contribution
-- Purpose: Evaluate individual product target
-- allocations, distribution coverage and
-- contribution to overall planned targets
-- to identify commercially prioritized
-- products and allocation concentration.
with assigned_product_summary as (
select product_id,
	   count(shop_code) as total_shops,
	   count(*) filter (where target_value is not null) as populated_shops,
	   count(*) filter (where target_value > 0) as positive_shops,
	   count(*) filter (where target_value = 0) as zero_target_shops,
	   count(*) filter (where target_value is null) as missing_target_shops,
	   sum(target_value) as assigned_target
from analytics.fact_product_target
group by product_id)
, product_summary as (
select dp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   dp.sku_count,
	   a.total_shops,
	   a.populated_shops,
	   a.positive_shops,
	   a.zero_target_shops,
	   a.missing_target_shops,
	   a.assigned_target,
	   f.total_unassigned_target as unassigned_target,
	   a.assigned_target + f.total_unassigned_target as overall_target
from analytics.dim_product dp
left join assigned_product_summary a
on dp.product_id = a.product_id
left join analytics.fact_unassigned_target f
on dp.product_id = f.product_id)
select product_id,
	   product_name,
	   brand,
	   type,
	   sku_count,
	   total_shops,
	   populated_shops,
	   positive_shops,
	   zero_target_shops,
	   missing_target_shops,
	   round(100.0*positive_shops/nullif(total_shops, 0), 2) as shop_coverage_pct,
	   round(assigned_target, 2) as assigned_target,
	   round(unassigned_target, 2) as unassigned_target,
	   round(overall_target, 2) as overall_target,
       round(100.0*overall_target/nullif(sum(overall_target) over(), 0), 2) as target_contribution_pct,
       round(100.0*unassigned_target/nullif(overall_target, 0), 2) as unassigned_target_pct,
       round(assigned_target/nullif(positive_shops, 0), 2) as avg_target_per_positive_shop,
       case
        when overall_target is not null
        then rank() over (order by overall_target desc nulls last)
        else null
       end as target_rank
from product_summary
order by overall_target desc nulls last;
-- Findings:
-- All twenty-four products are retained
-- in the product-level analytical output.
-- Seventeen products have target records
-- and receive target allocation rankings.
-- Seven products representing eleven SKUs
-- have no target records and remain unranked.
-- prod_8 ranks first with an overall target
-- of 7,015,192.64, representing 35.98%
-- of the overall planned target.
-- The three highest-ranked products belong
-- to brand_4 and collectively account for
-- 54.96% of the overall planned target.
-- The five highest-ranked products account
-- for 71.34% of overall planned targets.
-- prod_3 has the broadest positive allocation
-- coverage, comprising 644,385 shops and
-- representing 77.37% of the retail network.
-- prod_10 has the second-highest coverage
-- at 77.34%, comprising 644,117 shops.
-- prod_8 has the highest average target per
-- positive shop, amounting to 14.23.
-- prod_9 has relatively narrow shop coverage
-- of 14.52% but a comparatively high average
-- target per positive shop of 12.62.
-- prod_6 ranks last among targeted products,
-- with an overall target of 49.04 and
-- positive allocations across only 58 shops.
-- prod_17 has the highest proportion of
-- unassigned targets at 3.56%.
-- prod_8 has the largest absolute unassigned
-- target value, amounting to 101,123.94.
-- All product-level target measurements
-- reconcile with the overall analytical
-- target value of 19,496,507.46.
-- Combined product target contribution
-- percentages amount to 100.00%.

-- Business implications:
-- Planned target allocations demonstrate
-- significant product-level concentration.
-- The dominance of prod_8 indicates a
-- substantial allocation priority within
-- the existing target programme.
-- Concentration among the highest-ranked
-- products warrants further investigation
-- into brand-level allocation strategies.
-- Product distribution reach and allocation
-- intensity represent distinct commercial
-- dimensions requiring separate evaluation.
-- Products with broad coverage and relatively
-- low average allocations may follow a
-- different distribution strategy from
-- products with narrow coverage and high
-- average allocations.
-- Products with limited positive allocation
-- coverage warrant investigation into their
-- commercial relevance and distribution
-- suitability.
-- Products without target records require
-- clarification of their commercial status
-- before allocation recommendations are made.
-- Products with high unassigned target values
-- or percentages warrant investigation into
-- allocation attribution gaps.
-- Product rankings, coverage percentages
-- and allocation intensity provide essential
-- measurements for comparative analysis
-- and Power BI dashboard development.
-- Planned target concentration does not
-- establish actual sales concentration,
-- profitability or consumer demand.

-- 82. Analyze brand-level target allocation
-- and contribution
-- Purpose: Evaluate brand-level portfolio size,
-- distribution coverage, target allocation and
-- allocation intensity to identify commercially
-- prioritized brands and brand-level concentration.
with brand_portfolio as (
select brand,
	   count(product_id) as total_products,
	   sum(sku_count) as total_skus,
	   count(distinct type) as total_product_types
from analytics.dim_product
group by brand)
, assigned_brand_summary as (
select dp.brand,
	   count(distinct f.product_id) as products_with_targets,
	   count(distinct f.shop_code) as total_shops,
	   count(distinct f.shop_code) filter (where target_value is not null) as populated_shops,
	   count(distinct f.shop_code) filter (where target_value > 0) as positive_shops,
	   count(f.product_id) filter (where target_value > 0) as positive_product_records,
	   sum(f.target_value) as assigned_target
from analytics.dim_product dp
inner join analytics.fact_product_target f
on dp.product_id = f.product_id
group by brand)
, unassigned_summary as (
select dp.brand,
	   sum(u.total_unassigned_target) as unassigned_target
from analytics.dim_product dp
inner join analytics.fact_unassigned_target u
on dp.product_id = u.product_id
group by brand)
, brand_summary as (
select b.*,
	   coalesce(a.products_with_targets, 0) as products_with_targets,
	   b.total_products - coalesce(a.products_with_targets, 0) as products_without_targets,
	   a.assigned_target + ua.unassigned_target as overall_target,
	   a.total_shops,
	   a.populated_shops,
	   a.positive_shops,
	   a.positive_product_records,
	   a.assigned_target,
	   ua.unassigned_target
from brand_portfolio b
left join assigned_brand_summary a
on b.brand = a.brand
left join unassigned_summary ua
on b.brand = ua.brand)
select brand,
	   total_products,
	   total_skus,
	   total_product_types,
	   products_with_targets,
	   products_without_targets,
	   round(100.0*products_with_targets/nullif(total_products, 0), 2) as product_target_coverage_pct,
	   total_shops,
	   populated_shops,
	   positive_shops,
	   round(100.0*positive_shops/nullif(total_shops, 0), 2) as shop_coverage_pct,
	   positive_product_records,
	   round(positive_product_records::numeric/nullif(positive_shops, 0), 2) as avg_positive_products_per_shop,
	   round(assigned_target, 2) as assigned_target,
	   round(unassigned_target, 2) as unassigned_target,
	   round(overall_target, 2) as overall_target,
	   round(100.0*overall_target/nullif(sum(overall_target) over (), 0), 2) as target_contribution_pct,
	   round(100.0*unassigned_target/nullif(overall_target, 0), 2) as unassigned_target_pct,
	   round(assigned_target/nullif(positive_shops, 0), 2) as avg_target_per_positive_shop,
	   round(overall_target/nullif(products_with_targets, 0), 2) as avg_target_per_targeted_product,
	   case
	   	when overall_target is not null
	   	then rank() over (order by overall_target desc nulls last)
	   	else null
	   end as target_rank
from brand_summary
order by overall_target desc nulls last;
-- Findings:
-- All five brands are retained in the
-- brand-level analytical output.
-- The combined brand portfolios comprise
-- twenty-four products and forty-two SKUs.
-- Seventeen products have target records,
-- while seven products have no target records.
-- brand_4 ranks first with an overall target
-- of 12,285,854.85, representing 63.02%
-- of the overall planned target.
-- brand_4 and brand_2 have identical product
-- portfolio sizes and product target coverage
-- of 57.14%, despite substantial differences
-- in their overall target allocations.
-- brand_5 and brand_3 have complete product
-- target coverage of 100%.
-- brand_1 has product target coverage of 80%.
-- brand_4 has the highest positive shop
-- coverage of 84.90%, comprising 707,134 shops.
-- brand_4 also has the highest average target
-- per positive shop, amounting to 17.11.
-- brand_2 has the highest number of positive
-- shop-product records at 1,210,244.
-- brand_2 has the highest average number of
-- positively allocated products per positive
-- shop, amounting to 1.82.
-- brand_5 ranks fourth in overall target
-- allocation but second in average target
-- per positive shop, amounting to 3.26.
-- brand_4 has the highest average overall
-- target per targeted product, amounting
-- to 3,071,463.71.
-- brand_4 has the largest absolute unassigned
-- target value of 185,436.80 and the highest
-- unassigned target percentage of 1.51%.
-- All brand-level target values reconcile
-- with the overall analytical target value
-- of 19,496,507.46.
-- Combined target contribution percentages
-- amount to 100.01% due to rounding.

-- Business implications:
-- Planned target allocations demonstrate
-- substantial brand-level concentration,
-- with brand_4 receiving more than three
-- fifths of the overall planned target.
-- This concentration warrants investigation
-- into allocation dependencies and potential
-- risks associated with reliance on one brand.
-- Brand portfolio size alone does not explain
-- commercial allocation priorities.
-- Product target coverage, distribution reach,
-- product breadth and allocation intensity
-- should be evaluated as separate commercial
-- dimensions.
-- The relatively high product breadth of
-- brand_2 indicates broader allocation across
-- its targeted products within positive shops.
-- The allocation intensity of brand_4 indicates
-- substantially higher planned targets per
-- positively allocated shop.
-- Complete product target coverage does not
-- necessarily translate into higher overall
-- brand target allocations.
-- Products without target records require
-- clarification of their commercial status
-- before allocation recommendations are made.
-- The concentration of unassigned targets
-- within brand_4 warrants investigation into
-- target attribution and allocation processes.
-- Brand-level KPIs provide a foundation for
-- commercial prioritization, geographical
-- analysis and Power BI dashboard development.
-- Planned target allocations do not establish
-- actual sales, profitability, market share
-- or consumer demand.

-- 83. Analyze product-type target allocation
-- and contribution
-- Purpose: Evaluate target allocation,
-- portfolio coverage, distribution reach
-- and allocation intensity across product
-- types to identify category-level
-- commercial priorities.
with type_portfolio as (
select type,
	   count(product_id) as total_products,
	   sum(sku_count) as total_skus,
	   count(distinct brand) as total_brands
from analytics.dim_product
group by type)
, assigned_type_summary as (
select dp.type,
	   count(distinct f.product_id) as products_with_targets,
	   count(distinct brand) as brands_with_targets,
	   count(distinct f.shop_code) as total_shops,
	   count(distinct f.shop_code) filter (where target_value is not null) as populated_shops,
	   count(distinct f.shop_code) filter (where target_value > 0) as positive_shops,
	   count(f.product_id) filter (where target_value > 0) as positive_product_records,
	   sum(f.target_value) as assigned_target
from analytics.dim_product dp
inner join analytics.fact_product_target f
on dp.product_id = f.product_id
group by type)
, unassigned_type_summary as (
select dp.type,
	   sum(u.total_unassigned_target) as unassigned_target
from analytics.dim_product dp
inner join analytics.fact_unassigned_target u
on dp.product_id = u.product_id
group by type)
, type_summary as (
select t.*,
	   coalesce(a.products_with_targets, 0) as products_with_targets,
	   t.total_products - coalesce(a.products_with_targets, 0) as products_without_targets,
	   coalesce(a.brands_with_targets, 0) as brands_with_targets,
	   t.total_brands - coalesce(a.brands_with_targets, 0) as brands_without_targets,
	   a.assigned_target + ua.unassigned_target as overall_target,
	   a.total_shops,
	   a.populated_shops,
	   a.positive_shops,
	   a.positive_product_records,
	   a.assigned_target,
	   ua.unassigned_target
from type_portfolio t
left join assigned_type_summary a
on t.type = a.type
left join unassigned_type_summary ua
on t.type = ua.type)
select type,
	   total_products,
	   total_skus,
	   total_brands,
	   products_with_targets,
	   products_without_targets,
	   round(100.0*products_with_targets/nullif(total_products, 0), 2) as product_target_coverage_pct,
	   brands_with_targets,
	   brands_without_targets,
	   round(100.0*brands_with_targets/nullif(total_brands, 0), 2) as brand_target_coverage_pct,
	   total_shops,
	   populated_shops,
	   positive_shops,
	   round(100.0*positive_shops/nullif(total_shops, 0), 2) as shop_coverage_pct,
	   positive_product_records,
	   round(positive_product_records::numeric/nullif(positive_shops, 0), 2) as avg_positive_products_per_shop,
	   round(assigned_target, 2) as assigned_target,
	   round(unassigned_target, 2) as unassigned_target,
	   round(overall_target, 2) as overall_target,
	   round(100.0*overall_target/nullif(sum(overall_target) over (), 0), 2) as target_contribution_pct,
	   round(100.0*unassigned_target/nullif(overall_target, 0), 2) as unassigned_target_pct,
	   round(assigned_target/nullif(positive_shops, 0), 2) as avg_target_per_positive_shop,
	   round(overall_target/nullif(products_with_targets, 0), 2) as avg_target_per_targeted_product,
	   case
	   	when overall_target is not null
	   	then rank() over (order by overall_target desc nulls last)
	   	else null
	   end as target_rank
from type_summary
order by overall_target desc nulls last;
-- Findings:
-- All nine product types are retained
-- in the category-level analytical output.
-- Eight product types have target records
-- and receive target allocation rankings.
-- type_9 contains two products and two SKUs
-- without target records and remains unranked.
-- The combined product-type portfolios
-- comprise twenty-four products and forty-two
-- SKUs, of which seventeen products have
-- target records.
-- Each product type belongs to exactly one
-- brand within the current dataset.
-- Brand target coverage is therefore 100%
-- for eight product types and 0% for type_9.
-- type_6 ranks first with an overall target
-- of 8,586,296.15, representing 44.04%
-- of the overall planned target.
-- The three highest-ranked product types
-- collectively account for 64.23% of the
-- overall planned target.
-- type_6 has the highest average target per
-- positive shop, amounting to 14.09.
-- type_6 also has the highest average target
-- per targeted product at 4,293,148.08.
-- type_2 has the highest positive shop
-- coverage of 79.41%, comprising 661,422 shops.
-- type_2 has the highest number of positive
-- shop-product records at 1,131,849.
-- type_2 also has the highest average number
-- of positively allocated products per
-- positive shop, amounting to 1.71.
-- type_7 has relatively narrow shop coverage
-- of 21.85% but the second-highest average
-- target per positive shop at 10.61.
-- type_8, type_4 and type_3 have complete
-- product target coverage of 100%.
-- Despite complete product target coverage,
-- type_3 ranks last among targeted categories,
-- with an overall target of 60,327.39.
-- type_6 has the largest absolute unassigned
-- target value of 146,989.96 and the highest
-- unassigned target percentage of 1.71%.
-- All category-level target values reconcile
-- with the overall analytical target value
-- of 19,496,507.46.
-- Combined target contribution percentages
-- amount to 100.01% due to rounding.

-- Business implications:
-- Planned target allocations demonstrate
-- substantial product-type concentration,
-- with type_6 receiving more than two fifths
-- of the overall planned target.
-- Category portfolio size alone does not
-- explain planned allocation priorities.
-- The allocation intensity of type_6
-- indicates comparatively high planned
-- targets per positively allocated shop.
-- The broad distribution coverage of type_2
-- indicates extensive participation within
-- the existing retail target programme.
-- Categories with narrow distribution reach
-- and high allocation intensity may follow
-- different allocation strategies from
-- broadly distributed categories.
-- Complete product target coverage does not
-- necessarily translate into high overall
-- category target allocations.
-- The absence of target records for type_9
-- warrants clarification of its commercial
-- status and eligibility for allocation.
-- The concentration of unassigned targets
-- within type_6 warrants investigation into
-- target attribution processes.
-- The one-brand-per-category structure limits
-- the analytical usefulness of cross-brand
-- comparisons within individual categories.
-- Product-type KPIs provide a foundation
-- for geographical analysis, commercial
-- prioritization and Power BI reporting.
-- Planned target allocations do not establish
-- actual sales, profitability, market share
-- or consumer demand.

-- 84. Analyze product target concentration
-- using cumulative contribution and Pareto analysis
-- Purpose: Evaluate the concentration of planned
-- targets across individual products and identify
-- the minimum number of products accounting for
-- approximately 80% of overall planned targets.
with assigned_product_summary as (
select product_id,
	   sum(target_value) as assigned_target
from analytics.fact_product_target
group by product_id)
, product_summary as (
select dp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   ap.assigned_target,
	   ut.total_unassigned_target as unassigned_target,
	   ap.assigned_target + ut.total_unassigned_target as overall_target
from analytics.dim_product dp
left join assigned_product_summary ap
on dp.product_id = ap.product_id
left join analytics.fact_unassigned_target ut
on dp.product_id = ut.product_id
where ap.assigned_target + ut.total_unassigned_target is not null)
, product_contribution as (
select *,
	   rank() over (order by overall_target desc nulls last) as target_rank,
	   100.0*overall_target/nullif(sum(overall_target) over (), 0) as target_contribution_pct,
	   sum(overall_target) over (
	   order by overall_target desc, product_id
	   rows between unbounded preceding and current row) as cumulative_target,
	   100.0*(sum(overall_target) over (
	   order by overall_target desc, product_id
	   rows between unbounded preceding and current row))
	   /nullif(sum(overall_target) over (), 0) as cumulative_target_pct,
	   100.0*count(*) over (
	   order by overall_target desc, product_id
	   rows between unbounded preceding and current row)
	   /nullif(count(*) over (), 0) as cumulative_product_pct
from product_summary)
select pc.product_id,
	   pc.product_name,
	   pc.brand,
	   pc.type,
	   round(pc.assigned_target, 2) as assigned_target,
	   round(pc.unassigned_target, 2) as unassigned_target,
	   round(pc.overall_target, 2) as overall_target,
	   pc.target_rank,
	   round(pc.target_contribution_pct, 2) as target_contribution_pct,
	   round(pc.cumulative_target, 2) as cumulative_target,
	   round(pc.cumulative_target_pct, 2) as cumulative_target_pct,
	   round(pc.cumulative_product_pct, 2) as cumulative_product_pct,
	   case
	   	when pc.cumulative_target_pct - pc.target_contribution_pct < 80
	   	then 'Core Target Products'
	   	else 'Remaining Target Products'
	   end as pareto_classification
from product_contribution pc
order by pc.overall_target desc, pc.product_id;
-- Findings:
-- Seventeen products participating in the
-- target programme are included in the
-- cumulative contribution analysis.
-- Seven products are classified as core
-- target products, while ten products are
-- classified as remaining target products.
-- The seven core products represent 41.18%
-- of targeted products and account for
-- 85.65% of overall planned targets.
-- The combined overall target of the core
-- products amounts to 16,698,624.95.
-- The remaining ten products represent
-- 58.82% of targeted products and account
-- for 14.35% of overall planned targets,
-- amounting to 2,797,882.51.
-- The three highest-ranked products account
-- for 54.96% of overall planned targets.
-- The five highest-ranked products account
-- for 71.34% of overall planned targets.
-- The six highest-ranked products account
-- for 78.71% of overall planned targets.
-- prod_5 is the seventh-ranked product
-- and causes cumulative target contribution
-- to exceed the 80% analytical threshold.
-- Four of the seven core target products
-- belong to brand_4.
-- All targeted products belonging to brand_4
-- are classified as core target products.
-- No products belonging to brand_5 are
-- classified as core target products.
-- The portfolio demonstrates substantial
-- target concentration but does not follow
-- a strict 80/20 distribution.
-- All cumulative target values reconcile
-- with the overall analytical target value
-- of 19,496,507.46.
-- Final cumulative target and product
-- percentages both reach 100%.

-- Business implications:
-- A relatively small subset of targeted
-- products accounts for the majority of
-- overall planned target allocations.
-- Core target products warrant prioritized
-- monitoring within the distribution and
-- target management processes.
-- The concentration of core products within
-- brand_4 indicates substantial planned
-- allocation dependency on that brand.
-- Remaining target products should be
-- evaluated according to their commercial
-- roles and strategic relevance rather
-- than target contribution alone.
-- Low target contribution does not
-- necessarily justify product removal
-- or reduced distribution coverage.
-- Pareto classification provides a basis
-- for subsequent geographical analysis,
-- retail segmentation and commercial
-- prioritization.
-- Cumulative contribution analysis provides
-- an important visualization opportunity
-- for the Power BI dashboard.
-- The 80% threshold is an analytical
-- benchmark rather than an established
-- company allocation policy.
-- Planned target concentration does not
-- establish actual sales concentration,
-- profitability or consumer demand.

-- =======================================
-- SECTION 3: GEOGRAPHICAL TARGET ANALYSIS
-- =======================================

-- 85. Analyze division-level retail distribution
-- and target allocation
-- Purpose: Evaluate geographical distribution,
-- retail network coverage, target allocation
-- and allocation intensity across administrative
-- divisions to identify regional commercial
-- priorities and geographical attribution gaps.
with shop_target_summary as (
select shop_code,
	   count(product_id) filter (where target_value is not null) as populated_products,
	   count(product_id) filter (where target_value > 0) as positive_products,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code)
, shop_geo_summary as (
select d.shop_code,
	   coalesce(d.division, 'Unknown Division') as division,
	   d.zila,
	   d.upazila,
	   d.latitude,
	   d.longitude,
	   s.populated_products,
	   s.positive_products,
	   s.total_shop_target
from analytics.dim_shop d
left join shop_target_summary s
on d.shop_code = s.shop_code)
, division_summary as (
select division,
	   count(distinct zila) as total_zilas,
	   count(distinct (zila, upazila)) filter (where zila is not null
	   					and upazila is not null) as total_upazilas,
	   count(shop_code) as total_shops,
	   count(*) filter (where latitude is not null
	   					and longitude is not null) as geocoded_shops,
	   count(*) filter (where populated_products > 0) as populated_shops,
	   count(*) filter (where positive_products > 0) as positive_shops,
	   count(*) filter (where populated_products > 0
	   					and positive_products = 0) as zero_target_shops,
	   count(*) filter (where coalesce(populated_products, 0) = 0) as missing_target_shops,
	   sum(positive_products) as positive_product_records,
	   sum(total_shop_target) as assigned_target
from shop_geo_summary
group by division)
select ds.division,
	   ds.total_zilas,
	   ds.total_upazilas,
	   ds.total_shops,
	   round(100.0*ds.total_shops/nullif(sum(ds.total_shops) over (), 0), 2) as shop_share_pct,
	   ds.geocoded_shops,
	   round(100.0*ds.geocoded_shops/nullif(ds.total_shops, 0), 2) as geocoded_shop_pct,
	   ds.populated_shops,
	   ds.positive_shops,
	   ds.zero_target_shops,
	   ds.missing_target_shops,
	   round(100.0*ds.positive_shops/nullif(ds.total_shops, 0), 2) as shop_target_coverage_pct,
	   ds.positive_product_records,
	   round(ds.positive_product_records::numeric/nullif(ds.positive_shops, 0), 2) as avg_positive_products_per_shop,
	   round(ds.assigned_target, 2) as assigned_target,
	   round(100.0*ds.assigned_target/nullif(sum(ds.assigned_target) over (), 0), 2) as target_contribution_pct,
	   round(ds.assigned_target/nullif(ds.positive_shops, 0), 2) as avg_target_per_positive_shop,
	   round(ds.assigned_target/nullif(ds.total_shops, 0), 2) as avg_target_per_registered_shop,
	   round((ds.assigned_target/nullif(sum(ds.assigned_target) over (), 0))
	   /nullif(ds.total_shops::numeric/nullif(sum(ds.total_shops) over (), 0), 0), 2) as allocation_intensity_index,
	   case
	   	when ds.assigned_target is not null
	   	then rank() over (order by ds.assigned_target desc nulls last)
	   	else null
	   end as target_rank
from division_summary ds
order by ds.assigned_target desc nulls last;
-- Findings:
-- The retail network covers eight known
-- administrative divisions, 64 zilas and
-- 532 distinct zila-upazila combinations.
-- An additional unknown division group
-- contains shops without administrative
-- geographical attribution.
-- All 832,881 registered shops and assigned
-- targets amounting to 19,241,719.01
-- reconcile with the executive-level KPIs.
-- Dhaka contains the largest retail network
-- of 220,775 shops, representing 26.51%
-- of registered shops.
-- Dhaka receives the highest assigned
-- target of 7,519,782.31, representing
-- 39.08% of total assigned targets.
-- Dhaka, Chittagong and Rajshahi collectively
-- account for approximately 63.28% of
-- total assigned targets.
-- Dhaka records the highest allocation
-- intensity index of 1.47, followed by
-- Sylhet at 1.19.
-- These are the only two known divisions
-- with allocation intensity indices
-- exceeding the proportional benchmark
-- of 1.00.
-- Rajshahi records an allocation intensity
-- index of 0.99, indicating approximately
-- proportional target allocation.
-- Sylhet records the highest positive
-- target coverage of 94.36%, followed
-- by Mymensingh at 93.19%.
-- Dhaka records the highest average
-- positive product breadth of 8.49 and
-- average target per positive shop of 37.85.
-- Rangpur records the lowest positive
-- target coverage of 69.95%, average
-- positive product breadth of 4.34 and
-- allocation intensity index of 0.64
-- among known divisions.
-- All shops within known administrative
-- divisions have populated geographical
-- coordinates.
-- The unknown division group contains
-- 113,202 shops, representing 13.59%
-- of the registered retail network.
-- This group accounts for 1,519,320.46
-- in assigned targets, representing
-- 7.90% of total assigned targets.
-- Only 138 shops within the unknown
-- division group have geographical
-- coordinates.
-- The unknown division group contains
-- 2,861 zero-target shops, representing
-- 89.97% of all zero-target shops.
-- All shop allocation classifications
-- reconcile across geographical groups.
-- Combined target contribution amounts
-- to 100.02% due to presentation rounding.

-- Business implications:
-- Dhaka represents the primary geographical
-- priority in terms of retail network size,
-- planned target allocation and allocation
-- intensity.
-- Sylhet demonstrates comparatively strong
-- target coverage and allocation intensity
-- despite its smaller retail network.
-- Rangpur warrants further investigation
-- into target coverage, product allocation
-- breadth and regional commercial potential.
-- Lower allocation intensity does not
-- independently establish insufficient
-- allocation or commercial underperformance.
-- Missing geographical attribution limits
-- regional visibility over a material
-- portion of the retail network and
-- assigned targets.
-- The concentration of zero-target shops
-- within the unknown division group warrants
-- further data quality and allocation review.
-- Shops with coordinates but missing
-- administrative information may be
-- candidates for geographical enrichment.
-- Division-level analysis establishes
-- a foundation for more granular
-- zila-level geographical analysis.
-- Allocation intensity provides a normalized
-- measure for comparing geographical
-- groups with different retail network sizes.
-- Geographical target allocation does not
-- establish actual sales performance,
-- profitability or regional market demand.

-- 86. Analyze zila-level target concentration
-- and geographical allocation priorities
-- Purpose: Evaluate district-level retail
-- coverage, target concentration and allocation
-- intensity to identify national and regional
-- commercial priorities.
with shop_target_summary as (
select shop_code,
	   count(product_id) filter (where target_value is not null) as populated_products,
	   count(product_id) filter (where target_value > 0) as positive_products,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code)
, shop_geo_summary as (
select d.shop_code,
	   coalesce(d.division, 'Unknown Division') as division,
	   coalesce(d.zila, 'Unknown Zila') as zila,
	   d.upazila,
	   d.latitude,
	   d.longitude,
	   s.populated_products,
	   s.positive_products,
	   s.total_shop_target
from analytics.dim_shop d
left join shop_target_summary s
on d.shop_code = s.shop_code)
, zila_summary as (
select division,
	   zila,
	   count(distinct upazila) as total_upazilas,
	   count(shop_code) as total_shops,
	   count(*) filter (where latitude is not null
	   					and longitude is not null) as geocoded_shops,
	   count(*) filter (where populated_products > 0) as populated_shops,
	   count(*) filter (where positive_products > 0) as positive_shops,
	   count(*) filter (where populated_products > 0
	   					and positive_products = 0) as zero_target_shops,
	   count(*) filter (where coalesce(populated_products, 0) = 0) as missing_target_shops,
	   sum(positive_products) as positive_product_records,
	   sum(total_shop_target) as assigned_target
from shop_geo_summary
group by division, zila)
, zila_contribution as (
select z.*,
	   100.0*z.total_shops/nullif(sum(z.total_shops) over (), 0) as national_shop_share_pct,
	   100.0*z.total_shops/nullif(sum(z.total_shops) over (partition by division), 0) as division_shop_share_pct,
	   100.0*z.assigned_target/nullif(sum(z.assigned_target) over (), 0) as national_target_contribution_pct,
	   100.0*z.assigned_target/nullif(sum(z.assigned_target) over 
	   							(partition by division), 0) as division_target_contribution_pct,
	   100.0*(sum(z.assigned_target) over (
	   order by z.assigned_target desc nulls last, division, zila
	   rows between unbounded preceding and current row))
	   /nullif(sum(z.assigned_target) over (), 0) as cumulative_target_pct,
	   case
	   	when z.assigned_target is not null
	   	then rank() over (order by z.assigned_target desc nulls last)
	   	else null
	   end as national_target_rank,
	   case
	   	when z.assigned_target is not null
	   	then rank() over (partition by division
	   					   order by z.assigned_target desc nulls last)
	   	else null
	   end as division_target_rank
from zila_summary z)
select c.division,
	   c.zila,
	   c.total_upazilas,
	   c.total_shops,
	   round(c.national_shop_share_pct, 2) as national_shop_share_pct,
	   round(c.division_shop_share_pct, 2) as division_shop_share_pct,
	   c.geocoded_shops,
	   round(100.0*c.geocoded_shops/nullif(c.total_shops, 0), 2) as geocoded_shop_pct,
	   c.populated_shops,
	   c.positive_shops,
	   c.zero_target_shops,
	   c.missing_target_shops,
	   round(100.0*c.positive_shops/nullif(c.total_shops, 0), 2) as shop_target_coverage_pct,
	   c.positive_product_records,
	   round(c.positive_product_records::numeric/nullif(c.positive_shops, 0), 2) as avg_positive_products_per_shop,
	   round(c.assigned_target, 2) as assigned_target,
	   round(c.national_target_contribution_pct, 2) as national_target_contribution_pct,
	   round(c.division_target_contribution_pct, 2) as division_target_contribution_pct,
	   round(c.assigned_target/nullif(c.positive_shops, 0), 2) as avg_target_per_positive_shop,
	   round(c.assigned_target/nullif(c.total_shops, 0), 2) as avg_target_per_registered_shop,
	   round(c.national_target_contribution_pct
	   /nullif(c.national_shop_share_pct, 0), 2) as national_allocation_intensity_index,
	   round(c.cumulative_target_pct, 2) as cumulative_target_pct,
	   c.national_target_rank,
	   c.division_target_rank,
	   case
		when c.division = 'Unknown Division'
		  or c.zila = 'Unknown Zila'
		  then 'Unknown Geography'
		when c.assigned_target is null
		  then null
	   	when c.cumulative_target_pct - c.national_target_contribution_pct < 80
	   	  then 'Core Target Zilas'
	   	  else 'Remaining Target Zilas'
	   end as pareto_classification
from zila_contribution c
order by c.assigned_target desc nulls last, division, zila;
-- Findings:
-- The geographical analysis covers 64 known
-- zilas across eight administrative divisions
-- and one unknown geographical group.
-- All 832,881 registered shops and assigned
-- targets amounting to 19,241,719.01
-- reconcile with the national analytical
-- totals established in preceding exercises.
-- Dhaka zila receives the highest assigned
-- target of 3,513,075.40, representing
-- 18.26% of national assigned targets and
-- 46.72% of Dhaka division's assigned targets.
-- Dhaka zila contains 81,357 registered
-- shops, representing 9.77% of the
-- national retail network.
-- Dhaka records the highest national
-- allocation intensity index of 1.87.
-- Dhaka also records an average positive
-- product breadth of 10.14 and an average
-- target per positive shop of 48.94.
-- Gazipur and Chittagong are the next
-- highest-ranked known zilas in terms
-- of national assigned targets.
-- The unknown geographical group ranks
-- second nationally and accounts for
-- 7.90% of national assigned targets.
-- Khagrachhari records the highest
-- positive target coverage of 100%.
-- Satkhira records the lowest positive
-- target coverage of 36.93%.
-- Twenty-nine known zilas are classified
-- as core target zilas, representing
-- 45.31% of known zilas.
-- These zilas contain 500,876 shops and
-- assigned targets of 13,974,498.26,
-- representing approximately 72.63%
-- of national assigned targets.
-- Thirty-five zilas are classified as
-- remaining target zilas, accounting
-- for 3,747,900.29 in assigned targets.
-- The unknown geographical group retains
-- its separate classification while
-- contributing to national cumulative
-- target calculations.
-- Cox's Bazar is the threshold-crossing
-- zila, increasing cumulative national
-- target contribution from 79.57%
-- to 80.52%.
-- National and division-level rankings
-- have been successfully established.
-- Division-specific shop and target
-- contribution percentages reconcile
-- to approximately 100% within each
-- geographical group.
-- Final cumulative national target
-- contribution reaches 100%.

-- Business implications:
-- Dhaka zila represents a major priority
-- for geographical distribution planning
-- and target allocation monitoring.
-- National and division-level rankings
-- enable commercial priorities to be
-- evaluated at different geographical
-- levels simultaneously.
-- Core target zilas provide a focused
-- geographical segment for distribution
-- planning and allocation monitoring.
-- The unknown geographical group represents
-- a material limitation in geographical
-- attribution and regional reporting.
-- The substantial target allocation within
-- this group warrants further investigation
-- into geographical data completeness.
-- Differences in positive target coverage
-- warrant investigation into regional
-- distribution and allocation practices.
-- Satkhira represents a potential priority
-- for further target coverage assessment.
-- Allocation intensity enables comparisons
-- between zilas with different retail
-- network sizes.
-- Lower allocation intensity does not
-- independently establish commercial
-- underperformance or insufficient demand.
-- Geographical Pareto analysis supports
-- resource prioritization and management
-- reporting.
-- National and division-specific metrics
-- provide a foundation for geographical
-- drill-down analysis in Power BI.
-- The 80% Pareto threshold represents
-- an analytical benchmark rather than
-- an established company policy.
-- Planned target allocation does not
-- establish actual sales performance,
-- profitability or market demand.

-- 87. Analyze geographical product concentration
-- and regional product allocation priorities
-- Purpose: Evaluate product-level target
-- allocation across divisions, identify regional
-- product priorities and assess geographical
-- differences in product coverage and concentration.
with regional_product_summary as (
select coalesce(ds.division, 'Unknown Division') as division,
	   fp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   count(fp.shop_code) as total_shops,
	   count(*) filter (where fp.target_value is not null) as populated_shops,
	   count(*) filter (where fp.target_value > 0) as positive_shops,
	   count(*) filter (where fp.target_value = 0) as zero_target_shops,
	   count(*) filter (where fp.target_value is null) as missing_target_shops,
	   sum(fp.target_value) as assigned_target
from analytics.fact_product_target fp
inner join analytics.dim_product dp
on fp.product_id = dp.product_id
inner join analytics.dim_shop ds
on fp.shop_code = ds.shop_code
group by coalesce(ds.division, 'Unknown Division'), fp.product_id, dp.product_name, dp.brand, dp.type)
, regional_product_contribution as (
select *,
	   100.0*assigned_target/nullif(sum(assigned_target) 
	   							over (partition by division), 0) as division_product_contribution_pct,
	   100.0*assigned_target/nullif(sum(assigned_target) 
	   							over (partition by product_id), 0) as national_product_distribution_pct,
	   100.0*sum(assigned_target) over (partition by product_id)
	   							/nullif(sum(assigned_target) 
	   							over (), 0) as national_product_contribution_pct,
	   (assigned_target*sum(assigned_target) over ())
	   /nullif(
	   	(sum(assigned_target) over (partition by division))
	   	*(sum(assigned_target) over (partition by product_id)), 0) as regional_product_specialization_index,
	   case
	   	when assigned_target is not null
	   	then rank() over (partition by division
	   						order by assigned_target desc nulls last)
	   end as division_product_rank,
	   case
	   	when assigned_target is not null
	   	then rank() over (partition by product_id
	   						order by assigned_target desc nulls last)
	   end as product_division_rank	   
from regional_product_summary)
select c.division, 
	   c.product_id, 
	   c.product_name, 
	   c.brand, 
	   c.type,
	   c.total_shops,
	   c.populated_shops,
	   c.positive_shops,
	   c.zero_target_shops,
	   c.missing_target_shops,
	   round(100.0*c.positive_shops/nullif(c.total_shops, 0), 2) as shop_target_coverage_pct,
	   round(c.assigned_target, 2) as assigned_target,
	   round(c.division_product_contribution_pct, 2) as division_product_contribution_pct,
	   round(c.national_product_distribution_pct, 2) as national_product_distribution_pct,
	   round(c.national_product_contribution_pct, 2) as national_product_contribution_pct,
	   round(c.assigned_target/nullif(c.positive_shops, 0), 2) as avg_target_per_positive_shop,
	   round(c.assigned_target/nullif(c.total_shops, 0), 2) as avg_target_per_registered_shop,
	   round(c.regional_product_specialization_index, 2) as regional_product_specialization_index,
	   case
	   	when c.regional_product_specialization_index is null then null
	   	when c.regional_product_specialization_index >= 1.50 then 'High Concentration'
	   	when c.regional_product_specialization_index >= 1.10 then 'Above National Benchmark'
	   	when c.regional_product_specialization_index >= 0.90 then 'Near National Benchmark'
	   	when c.regional_product_specialization_index >= 0.50 then 'Below National Benchmark'
	   	else 'Low Concentration'
	   end as specialization_classification,
	   c.division_product_rank,
	   c.product_division_rank	   
from regional_product_contribution c
order by division, c.assigned_target desc nulls last, product_id;
-- Findings:
-- The analysis establishes 153 division-product
-- combinations across eight known divisions,
-- one unknown division group and 17 targeted
-- products.
-- All 14,158,977 assigned shop-product records
-- and assigned targets of 19,241,719.01
-- reconcile with the analytical data model.
-- The analysis contains 12,141,825 populated
-- target records, comprising 4,534,827 positive
-- and 7,606,998 zero-target records.
-- A further 2,017,152 records contain missing
-- target values.
-- All shop-product record classifications
-- reconcile without discrepancies.
-- Each geographical group contains 17 products,
-- and each product appears across nine
-- geographical groups.
-- Seven products without assigned target
-- records are correctly excluded from the
-- geographical product analysis.
-- Product 8 receives the highest national
-- assigned target of 6,914,068.70,
-- representing 35.93% of national assigned
-- targets.
-- Product 8 ranks first in five of the eight
-- known divisions, namely Dhaka, Khulna,
-- Rajshahi, Rangpur and Sylhet.
-- Product 8 also ranks first within the
-- unknown division group.
-- Product 13 ranks first in Barisal,
-- accounting for 82.26% of division targets.
-- Product 9 ranks first in Chittagong,
-- accounting for 38.90% of division targets.
-- Product 7 ranks first in Mymensingh,
-- accounting for 40.27% of division targets.
-- Barisal records the highest single-product
-- contribution to its division target portfolio,
-- followed by Rangpur at 79.99% and
-- Rajshahi at 73.01%.
-- Dhaka records the lowest leading-product
-- contribution among known divisions,
-- with product 8 accounting for 29.11%
-- of its assigned targets.
-- Barisal's product 13 records the highest
-- regional product specialization index
-- of 8.20, indicating a relative target
-- concentration 8.20 times its national
-- benchmark.
-- Sylhet's product 4 and Chittagong's
-- product 9 record specialization indices
-- of 5.80 and 4.91 respectively.
-- Mymensingh demonstrates substantial
-- relative concentration in products 7
-- and 15, with specialization indices
-- of 4.48 and 3.19 respectively.
-- Dhaka receives the largest absolute
-- allocation for product 8, amounting
-- to 2,188,821.29, but records a
-- specialization index of 0.81.
-- Rangpur records the highest specialization
-- index for product 8 at 2.23, despite
-- receiving a smaller absolute allocation
-- than Dhaka.
-- Barisal's product 6 records a specialization
-- index of 3.10 despite receiving an
-- assigned target of only 5.48.
-- Twenty-seven division-product combinations
-- are classified as High Concentration,
-- accounting for 8,252,507.69 in assigned
-- targets, or 42.89% of national assigned
-- targets.
-- Thirteen combinations are classified as
-- Above National Benchmark, accounting
-- for 4,412,298.70 in assigned targets,
-- or 22.93% of national assigned targets.
-- Eleven combinations are classified as
-- Near National Benchmark, accounting
-- for 12.78% of national assigned targets.
-- Thirty-two combinations are classified
-- as Below National Benchmark, accounting
-- for 19.08% of national assigned targets.
-- Seventy combinations are classified as
-- Low Concentration, accounting for only
-- 2.32% of national assigned targets.
-- High and above-benchmark combinations
-- collectively represent 26.14% of all
-- division-product combinations but account
-- for 65.82% of national assigned targets.
-- The unknown division group retains
-- assigned targets of 1,519,320.46,
-- representing 7.90% of national assigned
-- targets.
-- Division product contribution percentages
-- reconcile to approximately 100% within
-- each geographical group.
-- National product distribution percentages
-- reconcile to approximately 100% across
-- geographical groups for each product.
-- National product contribution percentages
-- remain consistent across geographical
-- groups for each respective product.
-- All regional product specialization indices
-- and corresponding classifications pass
-- independent recalculation and validation.
-- Division product rankings and product
-- division rankings correctly restart within
-- their respective partitions.
-- Division-level assigned target totals
-- reconcile with all nine geographical
-- groups established in Exercise 85.
-- Division-product records aggregated by
-- product_id reconcile with the product-level
-- results established in Exercise 81.
-- All 17 targeted products reconcile across
-- total shops, populated shops, positive
-- shops, zero-target shops, missing-target
-- shops and assigned target values.
-- All 102 product-level metric comparisons
-- pass without discrepancies at the
-- exported numerical precision.
-- Cross-exercise reconciliation confirms
-- that geographical product aggregation
-- preserves established national, division
-- and product-level assigned target totals.


-- Business implications:
-- Regional product allocation priorities
-- differ substantially across divisions,
-- indicating the importance of geographically
-- differentiated distribution planning.
-- Product 8 represents a major national
-- distribution planning and target allocation
-- monitoring priority.
-- Regional product portfolio composition
-- should be considered alongside national
-- product allocation priorities.
-- Barisal's substantial concentration in
-- product 13 warrants monitoring of planned
-- product allocation dependency.
-- Rangpur and Rajshahi also demonstrate
-- substantial planned allocation concentration
-- in product 8.
-- Dhaka's comparatively lower leading-product
-- contribution indicates a less concentrated
-- planned target portfolio with respect
-- to its leading product.
-- Division product contribution percentages
-- enable identification of the most important
-- products within each geographical market.
-- National product distribution percentages
-- enable identification of the geographical
-- allocation priorities of individual products.
-- National product contribution percentages
-- establish a consistent national benchmark
-- for regional product concentration analysis.
-- Regional product specialization indices
-- enable relative product concentration
-- comparisons across geographical groups
-- with different overall allocation sizes.
-- Absolute assigned target values and
-- relative specialization indices should
-- be evaluated jointly when establishing
-- commercial and distribution priorities.
-- Dhaka and Rangpur's contrasting product 8
-- allocations demonstrate the distinction
-- between absolute allocation size and
-- relative geographical specialization.
-- High specialization does not necessarily
-- indicate substantial absolute target
-- allocation or commercial significance.
-- Barisal's product 6 demonstrates the
-- importance of evaluating absolute target
-- values alongside specialization indices.
-- High and above-benchmark combinations
-- provide a focused segment for regional
-- target allocation monitoring and further
-- commercial investigation.
-- Low specialization does not independently
-- indicate insufficient allocation,
-- inadequate distribution or commercial
-- underperformance.
-- Product-level shop coverage and average
-- target allocation metrics provide
-- complementary measures for evaluating
-- regional distribution priorities.
-- Specialization classifications enable
-- consistent categorical segmentation
-- of regional product allocation patterns.
-- These classifications support filtering,
-- conditional formatting, geographical
-- product concentration heatmaps and
-- comparative matrix reporting in Power BI.
-- Independent division and product rankings
-- support geographical and product-level
-- prioritization within management reports.
-- Shop counts aggregated across products
-- represent shop-product combinations
-- rather than unique registered shops.
-- National product contribution percentages
-- must not be summed across repeated
-- geographical product records.
-- Unknown division records must remain
-- separately identifiable to prevent
-- misleading geographical attribution.
-- Unassigned product targets are excluded
-- from geographical analysis because they
-- cannot be reliably attributed to
-- individual geographical groups.
-- Specialization classifications are based
-- on unrounded index values to preserve
-- analytical precision.
-- Specialization classification thresholds
-- represent analytical conventions rather
-- than statistically validated benchmarks
-- or established company policies.
-- Cross-exercise reconciliation strengthens
-- confidence in the consistency of the
-- analytical model and its suitability
-- for subsequent business intelligence
-- reporting.
-- Planned target allocation and relative
-- product concentration do not establish
-- actual sales performance, profitability,
-- consumer demand or market potential.

-- ===============================================
-- SECTION 4: RETAIL NETWORK AND SHOP SEGMENTATION
-- ===============================================

-- 88. Analyze shop-type target allocation
-- and retail channel priorities
-- Purpose: Evaluate retail network composition,
-- target coverage, product allocation breadth
-- and allocation intensity across shop types
-- to identify retail channel priorities.
with shop_target_summary as (
select shop_code,
	   count(product_id) filter (where target_value is not null) as populated_products,
	   count(product_id) filter (where target_value > 0) as positive_products,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code)
, shop_type_summary as (
select coalesce(ds.shop_type, 'Unknown Shop Type') as shop_type,
	   count(ds.shop_code) as total_shops,
	   count(*) filter (where st.populated_products > 0) as populated_shops,
	   count(*) filter (where st.positive_products > 0) as positive_shops,
	   count(*) filter (where st.populated_products > 0
	   					and st.positive_products = 0) as zero_target_shops,
	   count(*) filter (where coalesce(st.populated_products, 0) = 0) as missing_target_shops,
	   sum(st.total_shop_target) as assigned_target,
	   sum(st.positive_products) as positive_product_records
from analytics.dim_shop ds
left join shop_target_summary st
on ds.shop_code = st.shop_code
group by coalesce(ds.shop_type, 'Unknown Shop Type'))
, shop_type_contribution as (
select ts.*,
	   100.0*ts.total_shops/nullif(sum(ts.total_shops) over (), 0) as shop_share_pct,
	   100.0*ts.assigned_target/nullif(sum(ts.assigned_target) over (), 0) as target_contribution_pct,
	   (ts.assigned_target*sum(ts.total_shops) over ())
	   /nullif(ts.total_shops*sum(ts.assigned_target) over (), 0) as allocation_intensity_index,
	   case
	   	when ts.assigned_target is not null
	   	then rank() over (order by ts.assigned_target desc nulls last)
	   end as target_rank,
	   rank() over (order by ts.total_shops desc) as shop_rank	 
from shop_type_summary ts)
select c.shop_type,
	   c.total_shops,
	   round(c.shop_share_pct, 2) as shop_share_pct,
	   c.populated_shops,
	   c.positive_shops,
	   c.zero_target_shops,
	   c.missing_target_shops,
	   round(100.0*c.populated_shops/nullif(c.total_shops, 0), 2) as populated_target_coverage_pct,
	   round(100.0*c.positive_shops/nullif(c.total_shops, 0), 2) as shop_target_coverage_pct,
	   round(100.0*c.zero_target_shops/nullif(c.total_shops, 0), 2) as zero_target_shop_pct,
	   round(100.0*c.missing_target_shops/nullif(c.total_shops, 0), 2) as missing_target_shop_pct,
	   c.positive_product_records,
	   round(c.positive_product_records::numeric/nullif(c.positive_shops, 0), 2) as avg_positive_products_per_shop,
	   round(c.assigned_target, 2) as assigned_target,
	   round(c.target_contribution_pct, 2) as target_contribution_pct,
	   round(c.assigned_target/nullif(c.positive_shops, 0), 2) as avg_target_per_positive_shop,
	   round(c.assigned_target/nullif(c.total_shops, 0), 2) as avg_target_per_registered_shop,
	   round(c.target_contribution_pct - c.shop_share_pct, 2) as allocation_share_gap_pp,
	   round(c.allocation_intensity_index, 2) as allocation_intensity_index,
	   case
	   	when c.allocation_intensity_index is null then null
	   	when c.allocation_intensity_index >= 1.50 then 'High Allocation Intensity'
	   	when c.allocation_intensity_index >= 1.10 then 'Above National Benchmark'
	   	when c.allocation_intensity_index >= 0.90 then 'Near National Benchmark'
	   	when c.allocation_intensity_index >= 0.50 then 'Below National Benchmark'
	   	else 'Low Allocation Intensity'
	   end as allocation_intensity_classification,
	   c.target_rank,
	   c.shop_rank
from shop_type_contribution c
order by c.assigned_target desc nulls last, c.shop_type;
-- Findings:
-- The analysis identifies 13 retail shop-type
-- groups, comprising 12 known shop types
-- and one unknown shop-type group.
-- All 832,881 registered shops and assigned
-- targets of 19,241,719.01 reconcile with
-- the established analytical data model.
-- The retail network contains 714,225 shops
-- with populated targets, comprising
-- 711,045 positive-target shops and
-- 3,180 zero-target shops.
-- A further 118,656 shops contain missing
-- target information.
-- All 4,534,827 positive shop-product
-- records reconcile with previous analyses.
-- Shop type shpt_6 represents the largest
-- retail channel, containing 385,533 shops,
-- or 46.29% of the registered network.
-- Shop type shpt_6 also receives the highest
-- assigned target of 7,666,318.84,
-- representing 39.84% of national targets.
-- Shop type shpt_5 ranks second in both
-- registered shops and assigned targets.
-- Shop types shpt_6 and shpt_5 collectively
-- represent 72.89% of registered shops
-- and 63.26% of national assigned targets.
-- Both are classified as Below National
-- Benchmark in allocation intensity.
-- The four highest-ranked shop types by
-- assigned target account for 96.31%
-- of national assigned targets.
-- Shop type shpt_12 records the highest
-- allocation intensity index of 10.77.
-- Despite representing only 1.31% of
-- registered shops, shpt_12 receives
-- 14.11% of national assigned targets.
-- Shop type shpt_12 records the largest
-- positive allocation share gap of
-- 12.80 percentage points.
-- Shop type shpt_12 ranks sixth by
-- registered shops but fourth by
-- assigned target allocation.
-- Shop type shpt_12 records the highest
-- average target per positive shop
-- of 258.07 and average target per
-- registered shop of 248.82.
-- Shop type shpt_12 also records the
-- highest positive target coverage
-- among shop types at 96.42%.
-- Shop type shpt_7 records an allocation
-- intensity index of 1.64 and a positive
-- allocation share gap of 7.37
-- percentage points.
-- Shop types shpt_7 and shpt_12 are
-- classified as High Allocation Intensity.
-- These two shop types collectively
-- represent 12.89% of registered shops
-- but receive 33.06% of national
-- assigned targets.
-- Shop type shpt_4 records an allocation
-- intensity index of 1.02 and is
-- classified as Near National Benchmark.
-- Three shop types are classified as
-- Below National Benchmark and four
-- as Low Allocation Intensity.
-- No shop types fall within the
-- Above National Benchmark classification.
-- Shop type shpt_5 records the highest
-- average positive product breadth
-- of 6.96 products per positive shop.
-- Shop types shpt_8, shpt_9 and shpt_11
-- demonstrate substantially lower
-- positive target coverage than the
-- major retail channels.
-- Shop types shpt_1, shpt_2 and shpt_3
-- collectively contain 1,041 registered
-- shops with entirely missing targets.
-- These three shop types retain NULL
-- assigned targets, target rankings,
-- allocation intensity indices and
-- allocation intensity classifications.
-- The unknown shop-type group contains
-- 85,167 registered shops, representing
-- 10.23% of the retail network.
-- Of these shops, 85,163 contain missing
-- targets and only four contain
-- positive target allocations.
-- The unknown shop-type group accounts
-- for 71.77% of all shops with missing
-- targets nationally.
-- Its four positive-target shops receive
-- combined assigned targets of 62.91.
-- The unknown shop-type group's missing
-- target percentage rounds to 100.00%,
-- despite four shops containing targets.
-- Combined shop share and target
-- contribution percentages reconcile
-- within presentation-rounding tolerance.
-- The combined non-NULL allocation share
-- gap equals 0.13 percentage points.
-- This residual primarily results from
-- the exclusion of three shop types
-- with entirely missing targets from
-- the allocation share gap calculation.
-- All shop-level classification counts,
-- calculated metrics, allocation intensity
-- classifications and independent ranking
-- systems pass execution validation.


-- Business implications:
-- The retail network demonstrates
-- substantial concentration across
-- a limited number of shop types.
-- Shop types shpt_6 and shpt_5 represent
-- major distribution planning priorities
-- due to their extensive retail presence
-- and substantial absolute target values.
-- Below-benchmark allocation intensity
-- does not diminish the importance of
-- these channels within the overall
-- distribution network.
-- Shop type shpt_12 represents a major
-- allocation monitoring priority due
-- to its exceptionally high assigned
-- target intensity.
-- Further commercial investigation is
-- required to establish the underlying
-- reasons for the disproportionately
-- high target allocation of shpt_12.
-- Shop types shpt_7 and shpt_12 warrant
-- particular attention in retail channel
-- allocation planning due to their
-- substantial relative target intensity.
-- Shop type shpt_4 provides an example
-- of target allocation broadly proportional
-- to retail network representation.
-- Allocation intensity indices enable
-- comparisons between retail channels
-- of substantially different sizes.
-- Allocation share gaps provide a
-- complementary percentage-point measure
-- of differences between retail network
-- representation and target contribution.
-- Absolute target values, allocation
-- intensity and allocation share gaps
-- should be evaluated jointly when
-- establishing retail channel priorities.
-- Independent shop and target rankings
-- enable identification of differences
-- between retail network size and
-- planned allocation importance.
-- Positive target coverage and product
-- allocation breadth provide complementary
-- measures of planned distribution reach
-- across retail channels.
-- Retail channels with substantially
-- lower positive target coverage warrant
-- investigation of allocation practices
-- and target data completeness.
-- Shop types with entirely missing
-- targets require further investigation
-- before commercial conclusions can
-- be established.
-- Missing targets must remain distinct
-- from confirmed zero target allocations.
-- The substantial overlap between unknown
-- shop classifications and missing targets
-- identifies a major data quality issue
-- requiring further investigation.
-- Improving shop-type classification
-- completeness would strengthen retail
-- segmentation and distribution reporting.
-- The observed relationship between
-- missing shop classifications and
-- missing targets does not independently
-- establish causation.
-- Unknown shop-type records must remain
-- separately identifiable in business
-- intelligence reports.
-- Rounded percentages should be
-- interpreted alongside absolute counts,
-- particularly for very small allocations
-- and near-complete missingness.
-- NULL allocation gaps must not be
-- interpreted as zero percentage-point
-- differences.
-- Retail channel classifications support
-- categorical filtering, comparative
-- visualizations, conditional formatting
-- and allocation monitoring in Power BI.
-- Shop-type codes must not be assigned
-- commercial meanings without a verified
-- source classification dictionary.
-- Allocation intensity thresholds represent
-- analytical conventions rather than
-- statistically validated benchmarks
-- or established company policies.
-- Above-benchmark allocation does not
-- independently establish over-allocation.
-- Below-benchmark allocation does not
-- independently establish under-allocation.
-- Planned target allocation does not
-- establish actual sales, profitability,
-- consumer demand, distribution efficiency
-- or retail channel performance.

-- 89. Analyze shop importance and strategic
-- retail allocation priorities
-- Purpose: Evaluate target allocation,
-- product breadth, target coverage and
-- allocation intensity across shop importance
-- classifications to assess strategic retail
-- distribution priorities.
with shop_target_summary as (
select shop_code,
	   count(product_id) filter (where target_value is not null) as populated_products,
	   count(product_id) filter (where target_value > 0) as positive_products,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code)
, shop_importance_summary as (
select coalesce(ds.shop_importance, 'Unknown Shop Importance') as shop_importance,
	   count(ds.shop_code) as total_shops,
	   count(*) filter (where st.populated_products > 0) as populated_shops,
	   count(*) filter (where st.positive_products > 0) as positive_shops,
	   count(*) filter (where st.populated_products > 0
	   					and st.positive_products = 0) as zero_target_shops,
	   count(*) filter (where coalesce(st.populated_products, 0) = 0) as missing_target_shops,
	   sum(st.total_shop_target) as assigned_target,
	   sum(st.positive_products) as positive_product_records
from analytics.dim_shop ds
left join shop_target_summary st
on ds.shop_code = st.shop_code
group by coalesce(ds.shop_importance, 'Unknown Shop Importance'))
, shop_importance_contribution as (
select sis.*,
	   100.0*sis.total_shops/nullif(sum(sis.total_shops) over (), 0) as shop_share_pct,
	   100.0*sis.assigned_target/nullif(sum(sis.assigned_target) over (), 0) as target_contribution_pct,
	   100.0*sis.positive_shops/nullif(sum(sis.positive_shops) over (), 0) as positive_shop_contribution_pct,
	   (sis.assigned_target*sum(sis.total_shops) over ())
	   /nullif(sis.total_shops*sum(sis.assigned_target) over (), 0) as allocation_intensity_index,
	   (sis.assigned_target*sum(sis.positive_shops) over ())
	   /nullif(sis.positive_shops*sum(sis.assigned_target) over (), 0) as positive_shop_allocation_intensity_index,
	   case
	   	when sis.assigned_target is not null
	   	then rank() over (order by sis.assigned_target desc nulls last)
	   end as target_rank,
	   rank() over (order by sis.total_shops desc) as shop_rank	 
from shop_importance_summary sis)
select c.shop_importance,
	   c.total_shops,
	   round(c.shop_share_pct, 2) as shop_share_pct,
	   c.populated_shops,
	   c.positive_shops,
	   c.zero_target_shops,
	   c.missing_target_shops,
	   round(100.0*c.populated_shops/nullif(c.total_shops, 0), 2) as populated_target_coverage_pct,
	   round(100.0*c.positive_shops/nullif(c.total_shops, 0), 2) as shop_target_coverage_pct,
	   round(100.0*c.zero_target_shops/nullif(c.total_shops, 0), 2) as zero_target_shop_pct,
	   round(100.0*c.missing_target_shops/nullif(c.total_shops, 0), 2) as missing_target_shop_pct,
	   round(c.positive_shop_contribution_pct, 2) as positive_shop_contribution_pct,
	   c.positive_product_records,
	   round(c.positive_product_records::numeric/nullif(c.positive_shops, 0), 2) as avg_positive_products_per_shop,
	   round(c.assigned_target, 2) as assigned_target,
	   round(c.target_contribution_pct, 2) as target_contribution_pct,
	   round(c.assigned_target/nullif(c.positive_shops, 0), 2) as avg_target_per_positive_shop,
	   round(c.assigned_target/nullif(c.total_shops, 0), 2) as avg_target_per_registered_shop,
	   round(c.target_contribution_pct - c.shop_share_pct, 2) as allocation_share_gap_pp,
	   round(c.allocation_intensity_index, 2) as allocation_intensity_index,
	   round(c.positive_shop_allocation_intensity_index, 2) as positive_shop_allocation_intensity_index,
	   case
	   	when c.allocation_intensity_index is null then null
	   	when c.allocation_intensity_index >= 1.50 then 'High Allocation Intensity'
	   	when c.allocation_intensity_index >= 1.10 then 'Above National Benchmark'
	   	when c.allocation_intensity_index >= 0.90 then 'Near National Benchmark'
	   	when c.allocation_intensity_index >= 0.50 then 'Below National Benchmark'
	   	else 'Low Allocation Intensity'
	   end as allocation_intensity_classification,
	   c.target_rank,
	   c.shop_rank
from shop_importance_contribution c
order by c.assigned_target desc nulls last, c.shop_importance;
-- Findings:
-- The analysis identifies four shop
-- importance classifications, comprising
-- three known classifications and one
-- unknown importance group.
-- All 832,881 registered shops and assigned
-- targets of 19,241,719.01 reconcile with
-- the established analytical data model.
-- All shop target classifications and
-- 4,534,827 positive product records
-- reconcile with previous analyses.
-- Importance group shpi_2 contains
-- 666,001 registered shops, representing
-- 79.96% of the national retail network.
-- Importance group shpi_2 receives the
-- highest assigned target of 11,419,859.45,
-- representing 59.35% of national
-- assigned targets.
-- Despite its substantial absolute target
-- allocation, shpi_2 records a registered-
-- shop allocation intensity index of 0.74
-- and a positive-shop allocation intensity
-- index of 0.67.
-- Importance group shpi_2 is classified
-- as Below National Benchmark.
-- Importance group shpi_2 records the
-- largest negative allocation share gap
-- of 20.61 percentage points.
-- Importance group shpi_3 contains
-- 13,528 registered shops, representing
-- only 1.62% of the national network.
-- Despite ranking fourth by registered
-- shops, shpi_3 ranks second by assigned
-- target, receiving 4,208,152.79,
-- or 21.87% of national assigned targets.
-- Importance group shpi_3 records the
-- highest registered-shop allocation
-- intensity index of 13.46 and the
-- highest positive-shop allocation
-- intensity index of 12.56.
-- Importance group shpi_3 also records
-- the largest positive allocation share
-- gap of 20.25 percentage points.
-- Importance group shpi_3 receives an
-- average target of 339.81 per positive
-- shop and 311.07 per registered shop.
-- Both measures substantially exceed
-- their respective national benchmarks
-- of 27.06 and 23.10.
-- Importance group shpi_1 contains
-- 68,185 registered shops, representing
-- 8.19% of the national retail network.
-- Importance group shpi_1 receives
-- 3,613,643.86 in assigned targets,
-- representing 18.78% of national
-- assigned targets.
-- Importance group shpi_1 records a
-- registered-shop allocation intensity
-- index of 2.29 and a positive-shop
-- allocation intensity index of 2.02.
-- Importance group shpi_1 records the
-- highest positive target coverage
-- of 97.18% and the highest average
-- positive product breadth of 8.15
-- products per positive shop.
-- Importance groups shpi_1 and shpi_3
-- are classified as High Allocation
-- Intensity.
-- These two groups collectively contain
-- 81,713 registered shops, representing
-- 9.81% of the national retail network.
-- However, they collectively receive
-- 7,821,796.65 in assigned targets,
-- representing 40.65% of national
-- assigned targets.
-- All three known importance groups
-- demonstrate positive target coverage
-- exceeding 90%.
-- The unknown importance group contains
-- 85,167 registered shops, representing
-- 10.23% of the national retail network.
-- Of these shops, 85,163 contain missing
-- targets and four contain positive
-- target allocations.
-- The unknown importance group accounts
-- for 71.77% of all shops with missing
-- targets nationally.
-- Its four positive-target shops contain
-- 18 positive product records and receive
-- combined assigned targets of 62.91.
-- The unknown importance group records
-- a registered-shop allocation intensity
-- index that rounds to 0.00, compared
-- with a positive-shop allocation
-- intensity index of 0.58.
-- This difference reflects the extremely
-- low positive target coverage of the
-- unknown importance group.
-- The unknown importance group is
-- classified as Low Allocation Intensity.
-- No importance groups fall within the
-- Above National Benchmark or Near
-- National Benchmark classifications.
-- Combined shop share, positive shop
-- contribution and target contribution
-- percentages each reconcile to 100.00%.
-- Combined allocation share gaps
-- reconcile to 0.00 percentage points.
-- All calculated metrics, classification
-- counts, allocation intensity indices
-- and ranking systems pass independent
-- execution validation.


-- Business implications:
-- Recorded shop importance classifications
-- demonstrate substantial differences
-- in planned target allocation.
-- Importance group shpi_2 represents
-- the primary retail network coverage
-- and absolute allocation priority.
-- Its below-benchmark allocation intensity
-- should be interpreted alongside its
-- substantial network representation
-- and absolute assigned target value.
-- Importance group shpi_3 represents
-- a major allocation monitoring priority
-- due to its exceptionally high target
-- allocation relative to both registered
-- and positive-target shop populations.
-- The high allocation intensity of shpi_3
-- persists when the benchmark population
-- excludes shops without positive targets.
-- This indicates that its allocation
-- concentration is not solely attributable
-- to differences in target coverage.
-- Further commercial investigation is
-- required to establish the underlying
-- reasons for its substantial average
-- target allocation.
-- Importance group shpi_1 demonstrates
-- comparatively broad planned product
-- distribution and high target coverage.
-- Importance group shpi_1 therefore
-- warrants attention in product assortment
-- and distribution coverage planning.
-- The concentration of 40.65% of assigned
-- targets across importance groups
-- representing only 9.81% of registered
-- shops demonstrates substantial
-- differentiation in allocation strategy.
-- Retail importance groups should be
-- evaluated using multiple complementary
-- measures rather than absolute assigned
-- target values alone.
-- Registered-shop allocation intensity
-- measures allocation relative to the
-- entire registered retail population.
-- Positive-shop allocation intensity
-- measures allocation relative to shops
-- receiving positive target allocations.
-- Comparing both indices helps distinguish
-- differences in target coverage from
-- differences in allocation depth among
-- positive-target shops.
-- Product breadth, target coverage and
-- average assigned targets provide
-- complementary measures of planned
-- retail distribution characteristics.
-- The unknown importance group demonstrates
-- a substantial overlap between missing
-- importance classifications and missing
-- target information.
-- This identifies a data quality priority
-- requiring further investigation without
-- independently establishing causation.
-- Improving shop importance classification
-- completeness would strengthen strategic
-- retail segmentation and allocation
-- reporting.
-- Unknown importance classifications
-- should remain separately identifiable
-- within business intelligence reports.
-- Rounded zero percentages and indices
-- must not automatically be interpreted
-- as complete absence of allocation.
-- Shop importance codes must not be
-- interpreted as an ascending or descending
-- hierarchy without a verified source
-- classification dictionary.
-- Allocation intensity thresholds represent
-- analytical conventions rather than
-- statistically validated benchmarks
-- or established company policies.
-- High allocation intensity does not
-- independently establish over-allocation.
-- Low allocation intensity does not
-- independently establish under-allocation.
-- The calculated metrics support retail
-- segmentation, comparative benchmarking,
-- conditional formatting and strategic
-- allocation monitoring in Power BI.
-- Planned target allocation does not
-- establish actual sales, profitability,
-- consumer demand, distribution efficiency
-- or commercial performance.

-- 90. Analyze shop type and shop importance
-- interaction to identify priority retail segments
-- Purpose: Evaluate target allocation, coverage,
-- product breadth and allocation intensity
-- across combined shop type and importance
-- classifications to identify strategic
-- retail distribution segments.
with shop_target_summary as (
select shop_code,
	   count(product_id) filter (where target_value is not null) as populated_products,
	   count(product_id) filter (where target_value > 0) as positive_products,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code)
, retail_segment_summary as (
select coalesce(ds.shop_type, 'Unknown Shop Type') as shop_type,
	   coalesce(ds.shop_importance, 'Unknown Shop Importance') as shop_importance,
	   count(ds.shop_code) as total_shops,
	   count(*) filter (where st.populated_products > 0) as populated_shops,
	   count(*) filter (where st.positive_products > 0) as positive_shops,
	   count(*) filter (where st.populated_products > 0
	   					and st.positive_products = 0) as zero_target_shops,
	   count(*) filter (where coalesce(st.populated_products, 0) = 0) as missing_target_shops,
	   sum(st.total_shop_target) as assigned_target,
	   sum(st.positive_products) as positive_product_records
from analytics.dim_shop ds
left join shop_target_summary st
on ds.shop_code = st.shop_code
group by coalesce(ds.shop_type, 'Unknown Shop Type'), coalesce(ds.shop_importance, 'Unknown Shop Importance'))
, retail_segment_contribution as (
select rs.*,
	   100.0*rs.total_shops/nullif(sum(rs.total_shops) over (), 0) as national_shop_share_pct,
	   100.0*rs.total_shops/nullif(sum(rs.total_shops) over 
	   									(partition by rs.shop_type), 0) as shop_type_shop_share_pct,
	   100.0*rs.positive_shops/nullif(sum(rs.positive_shops) over (), 0) as national_positive_shop_share_pct,
	   100.0*rs.assigned_target/nullif(sum(rs.assigned_target) over (), 0) as national_target_contribution_pct,
	   100.0*rs.assigned_target/nullif(sum(rs.assigned_target) over 
	   										(partition by rs.shop_type), 0) as shop_type_target_contribution_pct,
	   100.0*rs.assigned_target/nullif(sum(rs.assigned_target) over 
	   									(partition by rs.shop_importance), 0) as importance_target_contribution_pct,
	   (rs.assigned_target*sum(rs.total_shops) over ())
	   /nullif(rs.total_shops*sum(rs.assigned_target) over (), 0) as national_allocation_intensity_index,
	   (rs.assigned_target*sum(rs.positive_shops) over ())
	   /nullif(rs.positive_shops*sum(rs.assigned_target) over (), 0) as positive_shop_allocation_intensity_index,
	   (rs.assigned_target*sum(rs.total_shops) over (partition by rs.shop_type))
	   /nullif(rs.total_shops*sum(rs.assigned_target) over (partition by rs.shop_type), 0) 
	   																	as shop_type_allocation_intensity_index,
	   case
	   	when rs.assigned_target is not null
	   	then rank() over (order by rs.assigned_target desc nulls last)
	   end as national_target_rank,	
	   case
	   	when rs.assigned_target is not null
	   	then rank() over (partition by rs.shop_type order by rs.assigned_target desc nulls last)
	   end as shop_type_target_rank,
	   case
	   	when rs.assigned_target is not null
	   	then rank() over (partition by rs.shop_importance order by rs.assigned_target desc nulls last)
	   end as importance_target_rank
from retail_segment_summary rs)
select c.shop_type,
	   c.shop_importance,
	   c.total_shops,
	   round(c.national_shop_share_pct, 2) as national_shop_share_pct,
	   round(c.shop_type_shop_share_pct, 2) as shop_type_shop_share_pct,
	   c.populated_shops,
	   c.positive_shops,
	   c.zero_target_shops,
	   c.missing_target_shops,
	   round(100.0*c.populated_shops/nullif(c.total_shops, 0), 2) as populated_target_coverage_pct,
	   round(100.0*c.positive_shops/nullif(c.total_shops, 0), 2) as shop_target_coverage_pct,
	   round(100.0*c.zero_target_shops/nullif(c.total_shops, 0), 2) as zero_target_shop_pct,
	   round(100.0*c.missing_target_shops/nullif(c.total_shops, 0), 2) as missing_target_shop_pct,
	   round(c.national_positive_shop_share_pct, 2) as national_positive_shop_share_pct,
	   c.positive_product_records,
	   round(c.positive_product_records::numeric/nullif(c.positive_shops, 0), 2) as avg_positive_products_per_shop,
	   round(c.assigned_target, 2) as assigned_target,
	   round(c.national_target_contribution_pct, 2) as national_target_contribution_pct,
	   round(c.shop_type_target_contribution_pct, 2) as shop_type_target_contribution_pct,
	   round(c.importance_target_contribution_pct, 2) as importance_target_contribution_pct,
	   round(c.assigned_target/nullif(c.positive_shops, 0), 2) as avg_target_per_positive_shop,
	   round(c.assigned_target/nullif(c.total_shops, 0), 2) as avg_target_per_registered_shop,
	   round(c.national_target_contribution_pct - c.national_shop_share_pct, 2) as national_allocation_share_gap_pp,
	   round(c.national_allocation_intensity_index, 2) as national_allocation_intensity_index,
	   round(c.positive_shop_allocation_intensity_index, 2) as positive_shop_allocation_intensity_index,
	   round(c.shop_type_allocation_intensity_index, 2) as shop_type_allocation_intensity_index,
	   case
	   	when c.national_allocation_intensity_index is null then null
	   	when c.national_allocation_intensity_index >= 1.50 then 'High Allocation Intensity'
	   	when c.national_allocation_intensity_index >= 1.10 then 'Above National Benchmark'
	   	when c.national_allocation_intensity_index >= 0.90 then 'Near National Benchmark'
	   	when c.national_allocation_intensity_index >= 0.50 then 'Below National Benchmark'
	   	else 'Low Allocation Intensity'
	   end as allocation_intensity_classification,
	   c.national_target_rank,
	   c.shop_type_target_rank,
	   c.importance_target_rank
from retail_segment_contribution c
order by c.assigned_target desc nulls last, c.shop_type, c.shop_importance;
-- Findings:
-- The analysis identifies 33 observed
-- combinations of shop type and shop
-- importance classifications.
-- Of these, 25 retail segments receive
-- positive target allocations and eight
-- contain entirely missing targets.
-- All 832,881 registered shops and assigned
-- targets of 19,241,719.01 reconcile with
-- the established analytical data model.
-- All shop target classification counts
-- and 4,534,827 positive product records
-- reconcile with previous analyses.
-- Aggregated retail segment results
-- reconcile with all 13 shop-type groups
-- from Exercise 88 and all four shop
-- importance groups from Exercise 89.
-- No record duplication, record loss
-- or target inflation is identified.
-- The shpt_6 and shpi_2 combination
-- represents the largest retail segment
-- by both registered shops and assigned
-- target allocation.
-- This segment contains 351,637 shops
-- and receives assigned targets of
-- 5,669,299.29, representing 29.46%
-- of national assigned targets.
-- The shpt_5 and shpi_2 combination
-- ranks second by assigned target,
-- receiving 3,502,708.22, representing
-- 18.20% of national assigned targets.
-- The two highest-ranked segments
-- collectively account for 47.67%
-- of national assigned targets.
-- Both segments are classified as
-- Below National Benchmark in national
-- allocation intensity.
-- The eight highest-ranked retail
-- segments collectively receive assigned
-- targets of 18,016,383.56, representing
-- 93.63% of national assigned targets.
-- Ten retail segments are classified
-- as High Allocation Intensity.
-- These segments collectively contain
-- 82,115 registered shops, representing
-- 9.86% of the national retail network.
-- However, they collectively receive
-- assigned targets of 7,941,892.99,
-- representing 41.27% of national
-- assigned targets.
-- The shpt_7 and shpi_3 combination
-- records the highest national allocation
-- intensity index of 24.94.
-- This segment also records the highest
-- within-shop-type allocation intensity
-- index of 15.24.
-- It contains 2,090 registered shops
-- and receives assigned targets of
-- 1,204,340.09.
-- Its positive-shop allocation intensity
-- index of 22.89 confirms substantial
-- allocation depth among positive shops.
-- The shpt_4 and shpi_3 combination
-- records the highest positive-shop
-- allocation intensity index of 62.84.
-- Only 29 of its 147 registered shops
-- receive positive target allocations.
-- These shops receive an average target
-- of 1,700.41 per positive shop.
-- This segment records positive target
-- coverage of 19.73% and missing target
-- coverage of 80.27%.
-- The shpt_12 and shpi_3 combination
-- ranks third nationally by assigned
-- target, receiving 2,576,356.41.
-- This segment represents 1.05% of
-- registered shops but receives 13.39%
-- of national assigned targets.
-- It accounts for 94.91% of assigned
-- targets within shop type shpt_12
-- and 61.22% of assigned targets within
-- importance group shpi_3.
-- Its national allocation intensity
-- index is 12.74, compared with a
-- within-shop-type index of 1.18.
-- The shpt_12 and shpi_2 combination
-- records a national allocation intensity
-- index of 2.93 but a within-shop-type
-- allocation intensity index of 0.27.
-- This demonstrates that above-benchmark
-- national allocation can coexist with
-- below-benchmark allocation within
-- an individual retail channel.
-- The shpt_6 and shpi_3 combination
-- records a national allocation intensity
-- index of 8.68 and a within-shop-type
-- allocation intensity index of 10.08.
-- Importance group shpi_3 demonstrates
-- substantial allocation intensity
-- variation across individual shop types.
-- One segment is classified as Above
-- National Benchmark, five as Below
-- National Benchmark and nine as
-- Low Allocation Intensity.
-- No segments fall within the Near
-- National Benchmark classification.
-- The shpt_10 and shpi_1 combination
-- displays a national allocation
-- intensity index of 1.50 after rounding.
-- Its unrounded index remains below
-- 1.50 and is correctly classified
-- as Above National Benchmark.
-- Eight retail segments collectively
-- contain 1,392 registered shops with
-- entirely missing target information.
-- These segments retain NULL assigned
-- targets, allocation intensity indices
-- and target rankings.
-- Shop type shpt_12 contains an entirely
-- missing target segment associated
-- with importance group shpi_1,
-- despite its substantial overall
-- target allocation.
-- Shop type shpt_8 receives positive
-- allocations exclusively within
-- importance group shpi_2.
-- The combined unknown classification
-- segment contains 85,167 registered
-- shops with both unknown shop type
-- and unknown shop importance.
-- Of these, 85,163 contain missing
-- targets and four receive positive
-- target allocations totaling 62.91.
-- The combined unknown segment accounts
-- for 71.77% of all shops with missing
-- targets nationally.
-- Combined national shop share equals
-- 99.99%, national positive shop share
-- equals 99.98% and national target
-- contribution equals 100.00%.
-- These percentages reconcile within
-- presentation-rounding tolerance.
-- The combined non-NULL national
-- allocation share gap equals 0.17
-- percentage points, primarily due
-- to the exclusion of segments with
-- entirely missing targets.
-- All contribution calculations,
-- allocation intensity indices,
-- classifications and ranking systems
-- pass independent execution validation.


-- Business implications:
-- Combined retail segmentation provides
-- greater analytical detail than
-- independent shop-type and shop
-- importance classifications.
-- The retail network demonstrates
-- substantial target concentration
-- across a limited number of combined
-- retail segments.
-- The shpt_6 and shpi_2 combination
-- and the shpt_5 and shpi_2 combination
-- represent major distribution planning
-- priorities due to their substantial
-- absolute assigned targets and
-- extensive retail network presence.
-- Below-benchmark allocation intensity
-- does not diminish the importance
-- of these high-volume segments.
-- The shpt_7 and shpi_3 combination
-- represents a major allocation monitoring
-- priority due to its substantial
-- national, positive-shop and within-type
-- allocation intensity.
-- The shpt_4 and shpi_3 combination
-- warrants investigation due to its
-- exceptionally high allocation depth
-- among a small positive-target population
-- and substantial missing target coverage.
-- High allocation depth among a small
-- number of shops should be interpreted
-- alongside target coverage and the
-- underlying population size.
-- The shpt_12 and shpi_3 combination
-- represents a substantial concentration
-- of planned targets within both its
-- retail channel and importance group.
-- The shpt_12 and shpi_2 combination
-- demonstrates why national benchmarks
-- alone may provide an incomplete
-- understanding of retail prioritization.
-- National allocation intensity measures
-- allocation relative to the entire
-- registered retail network.
-- Positive-shop allocation intensity
-- measures allocation relative to shops
-- receiving positive targets.
-- Within-shop-type allocation intensity
-- measures allocation relative to
-- other importance classifications
-- within the same retail channel.
-- Comparing all three indices enables
-- differentiation between retail channel
-- prioritization, within-channel importance
-- prioritization and allocation depth.
-- Absolute assigned targets, target
-- coverage, product breadth and allocation
-- intensity should be evaluated jointly
-- when establishing retail priorities.
-- Independent ranking systems enable
-- identification of nationally important
-- segments and segments that dominate
-- individual retail classifications.
-- Combined retail segmentation reveals
-- missing target patterns concealed
-- within broader classification groups.
-- Entirely missing segments within
-- otherwise high-allocation retail
-- channels warrant targeted investigation.
-- Missing targets must remain distinct
-- from confirmed zero allocations.
-- The complete overlap between unknown
-- shop type and unknown shop importance
-- identifies a shared classification
-- data quality issue.
-- Improving classification completeness
-- would strengthen multidimensional
-- retail segmentation and allocation
-- reporting.
-- The overlap between missing retail
-- classifications and missing targets
-- does not independently establish
-- a causal relationship.
-- Classification thresholds must be
-- applied to unrounded analytical
-- metrics rather than displayed values.
-- Shop type and importance codes must
-- not be assigned commercial meanings
-- or hierarchical interpretations without
-- a verified classification dictionary.
-- The analytical results support
-- multidimensional filtering, drill-down
-- analysis, matrix visualizations,
-- comparative benchmarking and retail
-- segment monitoring in Power BI.
-- Allocation intensity thresholds
-- represent analytical conventions
-- rather than established company policies
-- or statistically validated benchmarks.
-- High allocation intensity does not
-- independently establish over-allocation.
-- Low allocation intensity does not
-- independently establish under-allocation.
-- Planned target allocation does not
-- establish actual sales, profitability,
-- consumer demand, distribution efficiency
-- or commercial performance.

-- ======================================================
-- SECTION 5: TARGET ALLOCATION COVERAGE AND GAP ANALYSIS
-- ======================================================

-- 91. Analyze product-level allocation gaps
-- within the active retail network
-- Purpose: Identify product allocation gaps
-- among shops receiving positive targets
-- for other products and distinguish
-- potential distribution coverage opportunities
-- from missing target information.
with active_shops as (
select shop_code,
	   count(product_id) filter (where target_value > 0) as positive_products
from analytics.fact_product_target
group by shop_code
having count(product_id) filter (where target_value > 0) > 0)
, product_allocation_summary as (
select fp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   count(fp.shop_code) as active_shops,
	   count(*) filter (where fp.target_value > 0) as positive_target_shops,
	   count(*) filter (where fp.target_value = 0) as zero_target_shops,
	   count(*) filter (where fp.target_value is null) as missing_target_shops,
	   sum(fp.target_value) as assigned_target
from analytics.fact_product_target fp
inner join active_shops a
on fp.shop_code = a.shop_code
inner join analytics.dim_product dp
on fp.product_id = dp.product_id
group by fp.product_id, dp.product_name, dp.brand, dp.type)
, product_allocation_metrics as (
select pa.*,
	   100.0*pa.positive_target_shops/nullif(pa.active_shops, 0) as active_shop_coverage_pct,
	   100.0*pa.zero_target_shops/nullif(pa.active_shops, 0) as allocation_gap_pct,
	   100.0*pa.missing_target_shops/nullif(pa.active_shops, 0) as missing_target_pct,
	   100.0*pa.assigned_target/nullif(sum(pa.assigned_target) over (), 0) as target_contribution_pct,
	   rank() over (order by pa.positive_target_shops desc) as coverage_rank,
	   rank() over (order by pa.zero_target_shops desc) as allocation_gap_rank,
	   case
	   	when pa.assigned_target is not null
	   	then rank() over (order by pa.assigned_target desc nulls last)
	   end as target_rank	   
from product_allocation_summary pa)
select m.product_id,
	   m.product_name,
	   m.brand,
	   m.type,
	   m.active_shops,
	   m.positive_target_shops,
	   m.zero_target_shops,
	   m.missing_target_shops,
	   round(m.active_shop_coverage_pct, 2) as active_shop_coverage_pct,
	   round(m.allocation_gap_pct, 2) as allocation_gap_pct,
	   round(m.missing_target_pct, 2) as missing_target_pct,
	   round(m.assigned_target, 2) as assigned_target,
	   round(m.target_contribution_pct, 2) as target_contribution_pct,
	   round(m.assigned_target/nullif(m.positive_target_shops, 0), 2) as avg_target_per_positive_shop,
	   round(m.assigned_target/nullif(m.active_shops, 0), 2) as avg_target_per_active_shop,
	   case
	   	when m.allocation_gap_pct is null then null
	   	when m.allocation_gap_pct >= 90 then 'Very High Allocation Gap'
	   	when m.allocation_gap_pct >= 70 then 'High Allocation Gap'
	   	when m.allocation_gap_pct >= 40 then 'Moderate Allocation Gap'
	   	when m.allocation_gap_pct >= 10 then 'Low Allocation Gap'
	   	else 'Minimal Allocation Gap'
	   end as allocation_gap_classification,
	   m.coverage_rank,
	   m.allocation_gap_rank,
	   m.target_rank
from product_allocation_metrics m
order by m.zero_target_shops desc, m.assigned_target desc nulls last, m.product_id;
-- Findings:
-- The analysis identifies 711,045 active
-- target shops receiving at least one
-- positive product target.
-- The active target population contains
-- 12,087,765 shop-product records across
-- 17 targeted products.
-- Of these, 4,534,827 records receive
-- positive targets and 7,552,938
-- contain confirmed zero targets.
-- No missing product targets exist
-- within the active target population.
-- All assigned targets of 19,241,719.01
-- are retained within this population.
-- Product-level positive target counts,
-- assigned targets and average targets
-- per positive shop reconcile with
-- Exercise 81 for all 17 products.
-- Positive allocations represent 37.51%
-- of active shop-product combinations.
-- Confirmed zero allocations represent
-- the remaining 62.49%.
-- Active target shops receive positive
-- allocations for an average of 6.38
-- products out of 17 targeted products.
-- An average of 10.62 products per
-- active shop receive zero allocations.
-- Three products are classified as
-- Very High Allocation Gap, six as
-- High Allocation Gap, two as Moderate
-- Allocation Gap, four as Low Allocation
-- Gap and two as Minimal Allocation Gap.
-- Nine of the 17 targeted products
-- record allocation gaps of at least 70%.
-- Product prod_6 records the highest
-- allocation gap of 99.99%, with only
-- 58 positive target shops and
-- 710,987 zero-target shops.
-- Products prod_14 and prod_11 record
-- allocation gaps of 97.90% and
-- 93.73%, respectively.
-- These three products collectively
-- receive assigned targets of 47,809.09,
-- representing approximately 0.25%
-- of national assigned targets.
-- Products prod_13, prod_7 and prod_9
-- combine substantial assigned targets
-- with extensive allocation gaps.
-- These products record allocation gaps
-- of 74.40%, 68.37% and 83.00%,
-- respectively.
-- They collectively receive assigned
-- targets of 5,186,349.35, representing
-- 26.95% of national assigned targets.
-- They collectively contain 1,605,313
-- zero-target shop-product records.
-- All three products belong to brand_4.
-- Product prod_8 remains the highest
-- ranked product by assigned target,
-- receiving 6,914,068.70, representing
-- 35.93% of national assigned targets.
-- It records active shop coverage of
-- 68.34%, an allocation gap of 31.66%
-- and 225,084 zero-target shops.
-- Product prod_8 also records the
-- highest average target per positive
-- shop of 14.23.
-- Products prod_3 and prod_10 record
-- the highest active shop coverage
-- percentages of 90.63% and 90.59%,
-- respectively.
-- Both products are classified as
-- Minimal Allocation Gap.
-- Their average targets per positive
-- shop are 2.20 and 2.49, respectively.
-- Products with the widest allocation
-- coverage do not necessarily receive
-- the highest allocation per shop.
-- Coverage and allocation gap rankings
-- are inversely related because all
-- products share the same active shop
-- population and contain no missing
-- target records.
-- Combined national target contribution
-- equals 99.99% due to rounding.
-- All population counts, contribution
-- calculations, allocation gap metrics,
-- classifications and rankings pass
-- independent execution validation.


-- Business implications:
-- Restricting product coverage analysis
-- to active target shops provides a
-- more focused allocation benchmark
-- than the entire registered network.
-- Confirmed zero allocations within
-- this population identify potential
-- areas for further commercial and
-- distribution planning investigation.
-- The absence of missing target records
-- enables allocation gaps to be
-- distinguished from missing target
-- information within this population.
-- Products with extensive allocation
-- gaps should not automatically be
-- prioritized for target expansion.
-- Limited product allocation may reflect
-- specialized distribution strategies,
-- product eligibility requirements,
-- regional preferences or other
-- commercial considerations.
-- Products prod_13, prod_7 and prod_9
-- represent relevant candidates for
-- further allocation coverage analysis
-- due to their substantial existing
-- assigned targets and extensive
-- zero-target populations.
-- Their shared brand classification
-- supports further investigation of
-- brand-level distribution strategies
-- and product allocation patterns.
-- Product prod_8 represents a major
-- allocation monitoring priority due
-- to its substantial target contribution,
-- broad allocation coverage and high
-- average allocation per positive shop.
-- Its remaining zero-target population
-- may warrant further segmentation
-- and commercial eligibility analysis.
-- Products prod_3 and prod_10 demonstrate
-- extensive allocation breadth but
-- comparatively lower allocation depth.
-- Allocation breadth and depth should
-- therefore be evaluated independently
-- when assessing product distribution
-- strategies and planning priorities.
-- Allocation gap analysis should be
-- combined with geographical and retail
-- segmentation to identify more specific
-- populations for further investigation.
-- Combined zero-target product records
-- must not be interpreted as distinct
-- shops because individual shops may
-- have zero allocations across multiple products.
-- Allocation gap classifications support
-- comparative product monitoring and
-- prioritization in Power BI.
-- Classification thresholds represent
-- analytical conventions rather than
-- established company policies or
-- statistically validated benchmarks.
-- Active target shops represent shops
-- receiving positive planned targets
-- rather than verified commercially
-- active retail outlets.
-- Confirmed zero allocation does not
-- establish unmet consumer demand,
-- product availability gaps, lost sales
-- or commercial underperformance.
-- Target expansion decisions require
-- additional evidence concerning sales,
-- demand, inventory, profitability,
-- distribution capacity and product
-- eligibility.

-- 92. Analyze geographical product allocation
-- gaps within the active retail network
-- Purpose: Evaluate division-level product
-- allocation coverage and confirmed zero
-- allocations against national product
-- benchmarks to identify geographical
-- distribution coverage priorities.
with active_shops as (
select shop_code,
	   count(product_id) filter (where target_value > 0) as positive_products
from analytics.fact_product_target
group by shop_code
having count(product_id) filter (where target_value > 0) > 0)
, regional_allocation_summary as (
select coalesce(ds.division, 'Unknown Division') as division,
       fp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   count(fp.shop_code) as active_shops,
	   count(*) filter (where fp.target_value > 0) as positive_target_shops,
	   count(*) filter (where fp.target_value = 0) as zero_target_shops,
	   count(*) filter (where fp.target_value is null) as missing_target_shops,
	   sum(fp.target_value) as assigned_target
from analytics.fact_product_target fp
inner join active_shops a
on fp.shop_code = a.shop_code
inner join analytics.dim_product dp
on fp.product_id = dp.product_id
inner join analytics.dim_shop ds
on fp.shop_code = ds.shop_code
group by coalesce(ds.division, 'Unknown Division'), fp.product_id, dp.product_name, dp.brand, dp.type)
, regional_allocation_metrics as (
select ra.*,
	   100.0*ra.positive_target_shops/nullif(ra.active_shops, 0) as regional_coverage_pct,
	   100.0*ra.zero_target_shops/nullif(ra.active_shops, 0) as regional_allocation_gap_pct,
	   100.0*ra.missing_target_shops/nullif(ra.active_shops, 0) as regional_missing_target_pct,
	   100.0*sum(ra.positive_target_shops) over (partition by ra.product_id)
	   			/nullif(sum(ra.active_shops) over (partition by ra.product_id), 0) as national_product_coverage_pct,
	   100.0*sum(ra.zero_target_shops) over (partition by ra.product_id)
	   			/nullif(sum(ra.active_shops) over (partition by ra.product_id), 0) as national_product_gap_pct,
	   100.0*ra.zero_target_shops
	   		/nullif(sum(ra.zero_target_shops) over (partition by ra.product_id), 0) as product_gap_distribution_pct,
	   100.0*ra.assigned_target
	   		/nullif(sum(ra.assigned_target) over (partition by ra.product_id), 0) as product_target_distribution_pct,
	   (ra.positive_target_shops*sum(ra.active_shops) over (partition by ra.product_id))
	   /nullif(ra.active_shops*sum(ra.positive_target_shops) 
	   								over (partition by ra.product_id), 0) as regional_coverage_index,
	   rank() over (partition by ra.division order by ra.zero_target_shops desc) as division_gap_rank,
	   rank() over (partition by ra.product_id order by ra.zero_target_shops desc) as product_division_gap_rank	   
from regional_allocation_summary ra)
select m.division,
       m.product_id,
	   m.product_name,
	   m.brand,
	   m.type,
	   m.active_shops,
	   m.positive_target_shops,
	   m.zero_target_shops,
	   m.missing_target_shops,
	   round(m.regional_coverage_pct, 2) as regional_coverage_pct,
	   round(m.regional_allocation_gap_pct, 2) as regional_allocation_gap_pct,
	   round(m.regional_missing_target_pct, 2) as regional_missing_target_pct,
	   round(m.national_product_coverage_pct, 2) as national_product_coverage_pct,
	   round(m.national_product_gap_pct, 2) as national_product_gap_pct,
	   round(m.regional_coverage_pct - m.national_product_coverage_pct, 2) as coverage_gap_pp,
	   round(m.product_gap_distribution_pct, 2) as product_gap_distribution_pct,
	   round(m.assigned_target, 2) as assigned_target,
	   round(m.product_target_distribution_pct, 2) as product_target_distribution_pct,
	   round(m.assigned_target/nullif(m.positive_target_shops, 0), 2) as avg_target_per_positive_shop,
	   round(m.assigned_target/nullif(m.active_shops, 0), 2) as avg_target_per_active_shop,
	   round(m.regional_coverage_index, 2) as regional_coverage_index,
	   case
	   	when m.regional_coverage_index is null then null
	   	when m.regional_coverage_index >= 1.50 then 'High Relative Coverage'
	   	when m.regional_coverage_index >= 1.10 then 'Above National Coverage'
	   	when m.regional_coverage_index >= 0.90 then 'Near National Coverage'
	   	when m.regional_coverage_index >= 0.50 then 'Below National Coverage'
	   	else 'Low Relative Coverage'
	   end as regional_coverage_classification,
	   case
	   	when m.regional_allocation_gap_pct is null then null
	   	when m.regional_allocation_gap_pct >= 90 then 'Very High Allocation Gap'
	   	when m.regional_allocation_gap_pct >= 70 then 'High Allocation Gap'
	   	when m.regional_allocation_gap_pct >= 40 then 'Moderate Allocation Gap'
	   	when m.regional_allocation_gap_pct >= 10 then 'Low Allocation Gap'
	   	else 'Minimal Allocation Gap'
	   end as regional_allocation_gap_classification,
	   m.division_gap_rank,
	   m.product_division_gap_rank
from regional_allocation_metrics m
order by m.division, m.zero_target_shops desc, m.assigned_target desc nulls last, m.product_id;
-- Findings:
-- The analysis identifies 153 regional
-- product combinations across nine
-- division groups and 17 targeted
-- products within the active network.
-- The analytical population contains
-- 711,045 active target shops and
-- 12,087,765 shop-product records.
-- Of these, 4,534,827 records receive
-- positive targets and 7,552,938
-- contain confirmed zero targets.
-- No missing product targets exist
-- within the active target population.
-- Total assigned targets amount to
-- 19,241,719.01.
-- All relevant population counts and
-- assigned targets reconcile with
-- Exercises 85, 87 and 91.
-- Dhaka contains the largest absolute
-- allocation gap population, with
-- 1,690,247 zero-target records.
-- Chittagong follows with 1,216,303
-- zero-target records.
-- The unknown division population
-- contains 1,103,107 zero-target
-- records across 97,777 active shops.
-- Dhaka demonstrates the strongest
-- overall product allocation breadth,
-- despite containing the largest
-- absolute allocation gap population.
-- Rangpur demonstrates the lowest
-- overall product allocation breadth.
-- Of the 153 regional product
-- combinations, 65 are classified
-- as Very High Allocation Gap,
-- 24 as High Allocation Gap,
-- 22 as Moderate Allocation Gap,
-- 24 as Low Allocation Gap and
-- 18 as Minimal Allocation Gap.
-- A total of 89 regional product
-- combinations record allocation
-- gaps of at least 70%.
-- Regional coverage classifications
-- identify 18 combinations with High
-- Relative Coverage, 23 with Above
-- National Coverage, 22 with Near
-- National Coverage, 30 with Below
-- National Coverage and 60 with
-- Low Relative Coverage.
-- The five largest absolute product
-- allocation gaps occur in Dhaka.
-- Product prod_9 records a confirmed
-- allocation gap of 100% in Dhaka,
-- covering all 198,652 active shops.
-- Product prod_14 records 186,181
-- zero-target shops in Dhaka despite
-- exceeding its national coverage
-- benchmark by 4.17 percentage points.
-- This demonstrates the influence
-- of regional population size on
-- absolute allocation gap counts.
-- Barisal accounts for three of the
-- five largest negative differences
-- against national product coverage.
-- Product prod_5 in Barisal records
-- the largest negative coverage gap
-- of 72.91 percentage points.
-- Product prod_15 in Barisal follows
-- with a negative coverage gap of
-- 63.40 percentage points.
-- Product prod_8 demonstrates
-- substantial geographical variation
-- in allocation coverage.
-- Its national coverage is 68.34%,
-- compared with 99.73% in Rajshahi,
-- 99.06% in Sylhet and 98.19%
-- in Rangpur.
-- Conversely, its regional coverage
-- is 13.30% in Chittagong, 15.36%
-- in Barisal and 20.12% in Mymensingh.
-- These three divisions collectively
-- contain 157,368 zero-target shops
-- for product prod_8.
-- Product prod_9 records no positive
-- allocations in Dhaka, Barisal,
-- Rajshahi or Sylhet.
-- Its coverage in Chittagong reaches
-- 72.66%, with a regional coverage
-- index of 4.27.
-- Product prod_13 records coverage
-- of 99.92% in Barisal, compared
-- with national coverage of 25.60%.
-- Its regional coverage index in
-- Barisal is 3.90.
-- Product prod_13 demonstrates
-- negligible allocation coverage in
-- Rangpur, Khulna, Rajshahi and Sylhet.
-- These results demonstrate substantial
-- geographical differences in product
-- allocation strategies.
-- Product gap and target distribution
-- percentages reconcile to approximately
-- 100% for each targeted product.
-- Minor percentage differences result
-- from final output rounding.
-- All cross-exercise reconciliations,
-- derived metrics, classifications
-- and rankings pass independent
-- execution validation.


-- Business implications:
-- Geographical product allocation
-- analysis provides a more detailed
-- basis for distribution planning
-- than national product coverage
-- analysis alone.
-- Absolute allocation gap counts
-- identify the scale of confirmed
-- zero-target populations.
-- Relative coverage indices identify
-- geographical differences against
-- product-specific national benchmarks.
-- Both measures should be evaluated
-- together when establishing further
-- commercial investigation priorities.
-- Large retail populations may produce
-- extensive absolute allocation gaps
-- even when regional product coverage
-- exceeds national benchmarks.
-- Dhaka demonstrates this distinction
-- through its substantial zero-target
-- population and comparatively strong
-- overall allocation breadth.
-- Barisal warrants further product-level
-- investigation due to its substantial
-- negative coverage differences across
-- several nationally allocated products.
-- Product prod_8 warrants particular
-- investigation in Chittagong,
-- Mymensingh and Barisal due to its
-- substantial national target
-- contribution and comparatively low
-- regional allocation coverage.
-- Product prod_9 demonstrates strong
-- geographical concentration in
-- Chittagong and limited or absent
-- allocation in several other divisions.
-- Product prod_13 demonstrates strong
-- allocation coverage in Barisal and
-- Dhaka but negligible coverage in
-- several other divisions.
-- Such patterns may reflect deliberate
-- regional distribution strategies,
-- product eligibility requirements
-- or geographical demand differences.
-- Additional commercial evidence is
-- required to establish the underlying
-- causes of these allocation patterns.
-- The unknown division population
-- remains relevant to national product
-- benchmarks and allocation totals.
-- However, its missing geographical
-- classification limits location-specific
-- distribution planning.
-- Improving geographical classification
-- would strengthen regional allocation
-- monitoring and decision-making.
-- Regional coverage indices and
-- percentage-point differences support
-- geographical product benchmarking
-- and comparative Power BI reporting.
-- Allocation gap classifications
-- support the identification of
-- regional product combinations
-- requiring further investigation.
-- Classification thresholds represent
-- analytical conventions rather than
-- established company policies or
-- statistically validated benchmarks.
-- Combined zero-target records across
-- multiple products must not be
-- interpreted as distinct shops.
-- Active target shops represent shops
-- receiving positive planned targets
-- rather than verified commercially
-- active retail outlets.
-- Confirmed zero allocation does not
-- establish unmet demand, lost sales,
-- product availability gaps or
-- commercial underperformance.
-- Regional target expansion decisions
-- require additional evidence concerning
-- sales, consumer demand, inventory,
-- profitability, distribution capacity
-- and product eligibility.

-- 93. Analyze product allocation gaps
-- across retail shop types
-- Purpose: Evaluate product allocation
-- coverage and confirmed zero allocations
-- across retail channels against national
-- product benchmarks to identify retail
-- channel distribution priorities.
with active_shops as (
select shop_code,
	   count(product_id) filter (where target_value > 0) as positive_products
from analytics.fact_product_target
group by shop_code
having count(product_id) filter (where target_value > 0) > 0)
, channel_allocation_summary as (
select coalesce(ds.shop_type, 'Unknown Shop Type') as shop_type,
       fp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   count(fp.shop_code) as active_shops,
	   count(*) filter (where fp.target_value > 0) as positive_target_shops,
	   count(*) filter (where fp.target_value = 0) as zero_target_shops,
	   count(*) filter (where fp.target_value is null) as missing_target_shops,
	   sum(fp.target_value) as assigned_target
from analytics.fact_product_target fp
inner join active_shops a
on fp.shop_code = a.shop_code
inner join analytics.dim_product dp
on fp.product_id = dp.product_id
inner join analytics.dim_shop ds
on fp.shop_code = ds.shop_code
group by coalesce(ds.shop_type, 'Unknown Shop Type'), fp.product_id, dp.product_name, dp.brand, dp.type)
, channel_allocation_metrics as (
select ca.*,
	   100.0*ca.positive_target_shops/nullif(ca.active_shops, 0) as channel_coverage_pct,
	   100.0*ca.zero_target_shops/nullif(ca.active_shops, 0) as channel_allocation_gap_pct,
	   100.0*ca.missing_target_shops/nullif(ca.active_shops, 0) as channel_missing_target_pct,
	   100.0*sum(ca.positive_target_shops) over (partition by ca.product_id)
	   			/nullif(sum(ca.active_shops) over (partition by ca.product_id), 0) as national_product_coverage_pct,
	   100.0*sum(ca.zero_target_shops) over (partition by ca.product_id)
	   			/nullif(sum(ca.active_shops) over (partition by ca.product_id), 0) as national_product_gap_pct,
	   100.0*ca.zero_target_shops
	   		/nullif(sum(ca.zero_target_shops) over (partition by ca.product_id), 0) as product_gap_distribution_pct,
	   100.0*ca.assigned_target
	   		/nullif(sum(ca.assigned_target) over (partition by ca.product_id), 0) as product_target_distribution_pct,
	   (ca.positive_target_shops*sum(ca.active_shops) over (partition by ca.product_id))
	   /nullif(ca.active_shops*sum(ca.positive_target_shops) 
	   								over (partition by ca.product_id), 0) as channel_coverage_index,
	   rank() over (partition by ca.shop_type order by ca.zero_target_shops desc) as channel_gap_rank,
	   rank() over (partition by ca.product_id order by ca.zero_target_shops desc) as product_channel_gap_rank	   
from channel_allocation_summary ca)
select m.shop_type,
       m.product_id,
	   m.product_name,
	   m.brand,
	   m.type,
	   m.active_shops,
	   m.positive_target_shops,
	   m.zero_target_shops,
	   m.missing_target_shops,
	   round(m.channel_coverage_pct, 2) as channel_coverage_pct,
	   round(m.channel_allocation_gap_pct, 2) as channel_allocation_gap_pct,
	   round(m.channel_missing_target_pct, 2) as channel_missing_target_pct,
	   round(m.national_product_coverage_pct, 2) as national_product_coverage_pct,
	   round(m.national_product_gap_pct, 2) as national_product_gap_pct,
	   round(m.channel_coverage_pct - m.national_product_coverage_pct, 2) as coverage_gap_pp,
	   round(m.product_gap_distribution_pct, 2) as product_gap_distribution_pct,
	   round(m.assigned_target, 2) as assigned_target,
	   round(m.product_target_distribution_pct, 2) as product_target_distribution_pct,
	   round(m.assigned_target/nullif(m.positive_target_shops, 0), 2) as avg_target_per_positive_shop,
	   round(m.assigned_target/nullif(m.active_shops, 0), 2) as avg_target_per_active_shop,
	   round(m.channel_coverage_index, 2) as channel_coverage_index,
	   case
	   	when m.channel_coverage_index is null then null
	   	when m.channel_coverage_index >= 1.50 then 'High Relative Coverage'
	   	when m.channel_coverage_index >= 1.10 then 'Above National Coverage'
	   	when m.channel_coverage_index >= 0.90 then 'Near National Coverage'
	   	when m.channel_coverage_index >= 0.50 then 'Below National Coverage'
	   	else 'Low Relative Coverage'
	   end as channel_coverage_classification,
	   case
	   	when m.channel_allocation_gap_pct is null then null
	   	when m.channel_allocation_gap_pct >= 90 then 'Very High Allocation Gap'
	   	when m.channel_allocation_gap_pct >= 70 then 'High Allocation Gap'
	   	when m.channel_allocation_gap_pct >= 40 then 'Moderate Allocation Gap'
	   	when m.channel_allocation_gap_pct >= 10 then 'Low Allocation Gap'
	   	else 'Minimal Allocation Gap'
	   end as channel_allocation_gap_classification,
	   m.channel_gap_rank,
	   m.product_channel_gap_rank
from channel_allocation_metrics m
order by m.shop_type, m.zero_target_shops desc, m.assigned_target desc nulls last, m.product_id;
-- Findings:
-- The analysis identifies 170 retail
-- channel-product combinations across
-- 10 active shop type classifications
-- and 17 targeted products.
-- The analytical population contains
-- 711,045 active target shops and
-- 12,087,765 shop-product records.
-- Of these, 4,534,827 records receive
-- positive targets and 7,552,938
-- contain confirmed zero targets.
-- No missing product targets exist
-- within the active target population.
-- Total assigned targets amount to
-- 19,241,719.01.
-- All relevant population counts and
-- assigned targets reconcile with
-- Exercises 88, 91 and 92.
-- Shop type shpt_6 contains the largest
-- active retail population of 370,745
-- shops and the largest allocation gap
-- population of 4,128,555 records.
-- It accounts for 52.14% of national
-- active shops and 54.66% of national
-- zero-target records.
-- Shop type shpt_5 follows with
-- 2,101,398 zero-target records.
-- Shop type shpt_7 contains 930,385
-- zero-target records.
-- Shop type shpt_6 receives positive
-- allocations for an average of 5.86
-- products per active shop, compared
-- with the national average of 6.38.
-- Of the 170 channel-product
-- combinations, 43 are classified
-- as Very High Allocation Gap,
-- 50 as High Allocation Gap,
-- 27 as Moderate Allocation Gap,
-- 32 as Low Allocation Gap and
-- 18 as Minimal Allocation Gap.
-- A total of 93 combinations record
-- allocation gaps of at least 70%,
-- representing 54.71% of all
-- channel-product combinations.
-- Channel coverage classifications
-- identify 21 combinations with High
-- Relative Coverage, 31 with Above
-- National Coverage, 54 with Near
-- National Coverage, 35 with Below
-- National Coverage and 29 with
-- Low Relative Coverage.
-- The five largest absolute product
-- allocation gaps occur within
-- shop type shpt_6.
-- Product prod_6 records the largest
-- absolute allocation gap of 370,718
-- zero-target shops within shpt_6.
-- Products prod_14 and prod_11 follow
-- with 368,585 and 362,739 zero-target
-- shops, respectively.
-- Among channels containing more than
-- 10,000 active shops, four of the five
-- largest negative product coverage
-- differences occur within shpt_6.
-- Product prod_13 records coverage
-- of 14.90% within shpt_6, compared
-- with national coverage of 25.60%.
-- Its unrounded coverage difference
-- rounds to -10.69 percentage points.
-- It contains 315,487 zero-target
-- shops within this channel.
-- Products prod_16, prod_2 and prod_12
-- also demonstrate substantial negative
-- coverage differences within shpt_6.
-- Product prod_8 receives assigned
-- targets of 2,973,837.11 within
-- shpt_6 and contains 118,112
-- zero-target shops.
-- However, its channel coverage of
-- 68.14% remains close to its
-- national coverage of 68.34%.
-- This demonstrates the distinction
-- between absolute allocation gaps
-- and relative coverage differences.
-- The unknown shop type classification
-- contains only four active shops.
-- Shop types shpt_8, shpt_9 and
-- shpt_11 each contain fewer than
-- 30 active target shops.
-- Extreme coverage differences within
-- these channels must be interpreted
-- alongside their small populations.
-- Product gap and target distribution
-- percentages reconcile to approximately
-- 100% for each targeted product.
-- Minor percentage differences result
-- from final output rounding.
-- All 2,920 independent numerical
-- and cross-exercise comparisons
-- pass execution validation.


-- Business implications:
-- Retail channel allocation analysis
-- provides an additional dimension
-- for evaluating product distribution
-- planning and allocation coverage.
-- Absolute allocation gaps identify
-- the scale of confirmed zero-target
-- populations within retail channels.
-- Relative coverage indices identify
-- differences against product-specific
-- national allocation benchmarks.
-- Both measures should be evaluated
-- alongside existing assigned targets
-- and retail population sizes.
-- Shop type shpt_6 represents a major
-- allocation monitoring priority due
-- to its substantial active retail
-- population and comparatively narrow
-- product allocation breadth.
-- Products prod_13, prod_16, prod_2
-- and prod_12 warrant further
-- investigation within this channel
-- due to their negative coverage
-- differences against national
-- product benchmarks.
-- Product prod_8 demonstrates that
-- extensive absolute allocation gaps
-- may exist even when channel coverage
-- remains close to national benchmarks.
-- Small retail channel populations
-- may generate extreme relative
-- coverage indices without representing
-- substantial commercial opportunities.
-- Population size should therefore
-- be considered when interpreting
-- allocation gap classifications.
-- The 10,000-shop screening threshold
-- used in the findings represents an
-- analytical convention rather than
-- an established company policy.
-- Retail channel analysis should be
-- combined with geographical and
-- shop importance segmentation to
-- establish more specific commercial
-- investigation priorities.
-- Channel coverage indices and
-- allocation gap classifications
-- support comparative Power BI
-- reporting and distribution planning.
-- Classification thresholds represent
-- analytical conventions rather than
-- established company policies or
-- statistically validated benchmarks.
-- Coded shop type classifications
-- cannot be interpreted as specific
-- retail formats without a verified
-- data dictionary.
-- Combined zero-target records across
-- multiple products must not be
-- interpreted as distinct shops.
-- Active target shops represent shops
-- receiving positive planned targets
-- rather than verified commercially
-- active retail outlets.
-- Confirmed zero allocation does not
-- establish unmet demand, lost sales,
-- product availability gaps or
-- commercial underperformance.
-- Retail channel expansion decisions
-- require additional evidence concerning
-- sales, consumer demand, inventory,
-- profitability, distribution capacity
-- and product eligibility.

-- 94. Analyze product allocation gaps
-- across shop importance classifications
-- Purpose: Evaluate product allocation
-- coverage and confirmed zero allocations
-- across shop importance classifications
-- against national product benchmarks
-- to identify retail prioritization
-- and distribution coverage opportunities.
with active_shops as (
select shop_code,
	   count(product_id) filter (where target_value > 0) as positive_products
from analytics.fact_product_target
group by shop_code
having count(product_id) filter (where target_value > 0) > 0)
, importance_allocation_summary as (
select coalesce(ds.shop_importance, 'Unknown Shop Importance') as shop_importance,
       fp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   count(fp.shop_code) as active_shops,
	   count(*) filter (where fp.target_value > 0) as positive_target_shops,
	   count(*) filter (where fp.target_value = 0) as zero_target_shops,
	   count(*) filter (where fp.target_value is null) as missing_target_shops,
	   sum(fp.target_value) as assigned_target
from analytics.fact_product_target fp
inner join active_shops a
on fp.shop_code = a.shop_code
inner join analytics.dim_product dp
on fp.product_id = dp.product_id
inner join analytics.dim_shop ds
on fp.shop_code = ds.shop_code
group by coalesce(ds.shop_importance, 'Unknown Shop Importance'), fp.product_id, dp.product_name, dp.brand, dp.type)
, importance_allocation_metrics as (
select ia.*,
	   100.0*ia.positive_target_shops/nullif(ia.active_shops, 0) as importance_coverage_pct,
	   100.0*ia.zero_target_shops/nullif(ia.active_shops, 0) as importance_allocation_gap_pct,
	   100.0*ia.missing_target_shops/nullif(ia.active_shops, 0) as importance_missing_target_pct,
	   100.0*sum(ia.positive_target_shops) over (partition by ia.product_id)
	   			/nullif(sum(ia.active_shops) over (partition by ia.product_id), 0) as national_product_coverage_pct,
	   100.0*sum(ia.zero_target_shops) over (partition by ia.product_id)
	   			/nullif(sum(ia.active_shops) over (partition by ia.product_id), 0) as national_product_gap_pct,
	   100.0*ia.zero_target_shops
	   		/nullif(sum(ia.zero_target_shops) over (partition by ia.product_id), 0) as product_gap_distribution_pct,
	   100.0*ia.assigned_target
	   		/nullif(sum(ia.assigned_target) over (partition by ia.product_id), 0) as product_target_distribution_pct,
	   (ia.positive_target_shops*sum(ia.active_shops) over (partition by ia.product_id))
	   /nullif(ia.active_shops*sum(ia.positive_target_shops) 
	   								over (partition by ia.product_id), 0) as importance_coverage_index,
	   rank() over (partition by ia.shop_importance order by ia.zero_target_shops desc) as importance_gap_rank,
	   rank() over (partition by ia.product_id order by ia.zero_target_shops desc) as product_importance_gap_rank	   
from importance_allocation_summary ia)
select m.shop_importance,
       m.product_id,
	   m.product_name,
	   m.brand,
	   m.type,
	   m.active_shops,
	   m.positive_target_shops,
	   m.zero_target_shops,
	   m.missing_target_shops,
	   round(m.importance_coverage_pct, 2) as importance_coverage_pct,
	   round(m.importance_allocation_gap_pct, 2) as importance_allocation_gap_pct,
	   round(m.importance_missing_target_pct, 2) as importance_missing_target_pct,
	   round(m.national_product_coverage_pct, 2) as national_product_coverage_pct,
	   round(m.national_product_gap_pct, 2) as national_product_gap_pct,
	   round(m.importance_coverage_pct - m.national_product_coverage_pct, 2) as coverage_gap_pp,
	   round(m.product_gap_distribution_pct, 2) as product_gap_distribution_pct,
	   round(m.assigned_target, 2) as assigned_target,
	   round(m.product_target_distribution_pct, 2) as product_target_distribution_pct,
	   round(m.assigned_target/nullif(m.positive_target_shops, 0), 2) as avg_target_per_positive_shop,
	   round(m.assigned_target/nullif(m.active_shops, 0), 2) as avg_target_per_active_shop,
	   round(m.importance_coverage_index, 2) as importance_coverage_index,
	   case
	   	when m.importance_coverage_index is null then null
	   	when m.importance_coverage_index >= 1.50 then 'High Relative Coverage'
	   	when m.importance_coverage_index >= 1.10 then 'Above National Coverage'
	   	when m.importance_coverage_index >= 0.90 then 'Near National Coverage'
	   	when m.importance_coverage_index >= 0.50 then 'Below National Coverage'
	   	else 'Low Relative Coverage'
	   end as importance_coverage_classification,
	   case
	   	when m.importance_allocation_gap_pct is null then null
	   	when m.importance_allocation_gap_pct >= 90 then 'Very High Allocation Gap'
	   	when m.importance_allocation_gap_pct >= 70 then 'High Allocation Gap'
	   	when m.importance_allocation_gap_pct >= 40 then 'Moderate Allocation Gap'
	   	when m.importance_allocation_gap_pct >= 10 then 'Low Allocation Gap'
	   	else 'Minimal Allocation Gap'
	   end as importance_allocation_gap_classification,
	   m.importance_gap_rank,
	   m.product_importance_gap_rank
from importance_allocation_metrics m
order by m.shop_importance, m.zero_target_shops desc, m.assigned_target desc nulls last, m.product_id;
-- Findings:
-- The analysis identifies 68 product
-- and shop importance combinations
-- across four importance groups and
-- 17 targeted products.
-- The analytical population contains
-- 711,045 active target shops and
-- 12,087,765 shop-product records.
-- Of these, 4,534,827 records receive
-- positive targets and 7,552,938
-- contain confirmed zero targets.
-- No missing product targets exist
-- within the active target population.
-- Total assigned targets amount to
-- 19,241,719.01.
-- Shop importance-level population
-- counts and assigned targets
-- reconcile with Exercise 89.
-- National product-level population
-- counts and assigned targets
-- reconcile with Exercises 91, 92
-- and 93.
-- Shop importance group shpi_2
-- contains 632,398 active shops and
-- 6,843,463 zero-target records.
-- It accounts for 88.94% of national
-- active shops and 90.61% of national
-- zero-target records.
-- Shop importance group shpi_1
-- contains 586,109 zero-target records
-- across 66,259 active shops.
-- Shop importance group shpi_3
-- contains 123,316 zero-target records
-- across 12,384 active shops.
-- The unknown importance group
-- contains only four active shops
-- and 50 zero-target records.
-- Of the 68 product and importance
-- combinations, 20 are classified
-- as Very High Allocation Gap,
-- 16 as High Allocation Gap,
-- 11 as Moderate Allocation Gap,
-- 14 as Low Allocation Gap and
-- 7 as Minimal Allocation Gap.
-- A total of 36 combinations record
-- allocation gaps of at least 70%,
-- representing 52.94% of all
-- product and importance combinations.
-- Importance coverage classifications
-- identify 14 combinations with High
-- Relative Coverage, 13 with Above
-- National Coverage, 22 with Near
-- National Coverage, 8 with Below
-- National Coverage and 11 with
-- Low Relative Coverage.
-- The five largest absolute product
-- allocation gaps occur within
-- importance group shpi_2.
-- Product prod_6 records the largest
-- absolute allocation gap of 632,359
-- zero-target shops within shpi_2.
-- Products prod_14 and prod_11 follow
-- with 623,061 and 600,013 zero-target
-- shops, respectively.
-- Among known importance groups,
-- four of the five largest negative
-- product coverage differences
-- occur within shpi_2.
-- Product prod_2 records coverage
-- of 21.73% within shpi_2, compared
-- with national coverage of 25.08%.
-- Its coverage difference is
-- -3.35 percentage points.
-- Product prod_9 records coverage
-- of 13.74% within shpi_3, compared
-- with national coverage of 17.00%.
-- Its unrounded coverage difference
-- rounds to -3.27 percentage points.
-- Products prod_12, prod_1 and prod_16
-- also demonstrate negative coverage
-- differences within shpi_2.
-- Product prod_8 demonstrates
-- differences in allocation breadth
-- and allocation depth across
-- shop importance classifications.
-- Its coverage reaches 75.59%
-- within shpi_3, compared with
-- 71.14% within shpi_1 and
-- 67.91% within shpi_2.
-- Product prod_8 receives assigned
-- targets of 1,805,905.62 within
-- shpi_3, compared with 1,023,467.66
-- within shpi_1.
-- This occurs despite shpi_3
-- containing substantially fewer
-- active shops than shpi_1.
-- Product gap and target distribution
-- percentages reconcile to approximately
-- 100% for each targeted product.
-- Minor percentage differences result
-- from final output rounding.
-- All 1,355 independent numerical
-- and cross-exercise comparisons
-- pass execution validation.


-- Business implications:
-- Shop importance allocation analysis
-- provides product-level insight into
-- the distribution patterns identified
-- in the aggregate importance analysis.
-- Absolute allocation gaps identify
-- the scale of confirmed zero-target
-- populations within importance groups.
-- Relative coverage indices identify
-- differences against product-specific
-- national allocation benchmarks.
-- Importance group shpi_2 represents
-- a major allocation monitoring
-- priority due to its extensive
-- active retail population.
-- Its concentration of zero-target
-- records reflects both population
-- size and narrower allocation breadth.
-- Products prod_2, prod_12, prod_1
-- and prod_16 warrant further
-- investigation within shpi_2 due
-- to their negative coverage
-- differences against national
-- product benchmarks.
-- Product prod_9 warrants further
-- investigation within shpi_3 due
-- to its comparatively low coverage.
-- Product prod_8 demonstrates that
-- allocation breadth and allocation
-- depth should be evaluated separately.
-- The substantial assigned targets
-- within shpi_3 indicate greater
-- allocation depth for this product
-- despite a smaller retail population.
-- These differences may reflect
-- deliberate retail prioritization,
-- distribution capacity or product
-- eligibility requirements.
-- Additional commercial evidence
-- is required to establish their
-- underlying causes.
-- The unknown importance group
-- contains a very small active
-- retail population.
-- Its coverage percentages and
-- relative indices should therefore
-- be interpreted with caution.
-- Importance classifications should
-- be evaluated alongside geographical
-- and retail channel allocation
-- patterns when establishing business
-- investigation priorities.
-- Importance coverage indices and
-- allocation gap classifications
-- support comparative Power BI
-- reporting and distribution planning.
-- Classification thresholds represent
-- analytical conventions rather than
-- established company policies or
-- statistically validated benchmarks.
-- Coded importance classifications
-- cannot be interpreted as an ordered
-- hierarchy without a verified
-- data dictionary.
-- Combined zero-target records across
-- multiple products must not be
-- interpreted as distinct shops.
-- Active target shops represent shops
-- receiving positive planned targets
-- rather than verified commercially
-- active retail outlets.
-- Confirmed zero allocation does not
-- establish unmet demand, lost sales,
-- product availability gaps or
-- commercial underperformance.
-- Retail prioritization decisions
-- require additional evidence concerning
-- sales, consumer demand, inventory,
-- profitability, distribution capacity
-- and product eligibility.

-- ================================================================
-- SECTION 6: BUSINESS PRIORITIZATION AND STRATEGIC RECOMMENDATIONS
-- ================================================================

-- 95. Identify and prioritize product
-- allocation investigation opportunities
-- Purpose: Combine product target
-- contribution, allocation gap size
-- and existing allocation intensity
-- to establish relative commercial
-- investigation priorities across
-- the active retail network.
with active_shops as (
select shop_code,
	   count(product_id) filter (where target_value > 0) as positive_products
from analytics.fact_product_target
group by shop_code
having count(product_id) filter (where target_value > 0) > 0)
, product_allocation_summary as (
select fp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   count(fp.shop_code) as active_shops,
	   count(*) filter (where fp.target_value > 0) as positive_target_shops,
	   count(*) filter (where fp.target_value = 0) as zero_target_shops,
	   count(*) filter (where fp.target_value is null) as missing_target_shops,
	   sum(fp.target_value) as assigned_target
from analytics.fact_product_target fp
inner join active_shops a
on fp.shop_code = a.shop_code
inner join analytics.dim_product dp
on fp.product_id = dp.product_id
group by fp.product_id, dp.product_name, dp.brand, dp.type)
, product_allocation_metrics as (
select pas.*,
	   100.0*pas.positive_target_shops/nullif(pas.active_shops, 0) as product_coverage_pct,
	   100.0*pas.zero_target_shops/nullif(pas.active_shops, 0) as allocation_gap_pct,
	   100.0*pas.assigned_target
	   		/nullif(sum(pas.assigned_target) over (), 0) as target_contribution_pct,
	   100.0*pas.zero_target_shops
	   		/nullif(sum(pas.zero_target_shops) over (), 0) as gap_contribution_pct,
	   pas.assigned_target/nullif(pas.positive_target_shops, 0) as avg_target_per_positive_shop,
	   pas.assigned_target/nullif(pas.active_shops, 0) as avg_target_per_active_shop
from product_allocation_summary pas)
, product_priority_components as (
select pam.*,
	   100.0*pam.assigned_target/nullif(max(pam.assigned_target) over (), 0) as target_significance_score,
	   100.0*pam.zero_target_shops/nullif(max(pam.zero_target_shops) over (), 0) as allocation_gap_score,
	   100.0*pam.avg_target_per_positive_shop/nullif(max(pam.avg_target_per_positive_shop) over (), 
	   																		0) as allocation_depth_score
from product_allocation_metrics pam)
, product_priority_scores as (
select pac.*,
	   (pac.target_significance_score*0.40)
	   + (pac.allocation_gap_score*0.40)
	   + (pac.allocation_depth_score*0.20) as investigation_priority_score
from product_priority_components pac)	   
select pps.product_id,
	   pps.product_name,
	   pps.brand,
	   pps.type,
	   pps.active_shops,
	   pps.positive_target_shops,
	   pps.zero_target_shops,
	   pps.missing_target_shops,
	   round(pps.product_coverage_pct, 2) as product_coverage_pct,
	   round(pps.allocation_gap_pct, 2) as allocation_gap_pct,
	   round(pps.assigned_target, 2) as assigned_target,
	   round(pps.target_contribution_pct, 2) as target_contribution_pct,
	   round(pps.gap_contribution_pct, 2) as gap_contribution_pct,
	   round(pps.avg_target_per_positive_shop, 2) as avg_target_per_positive_shop,
	   round(pps.avg_target_per_active_shop, 2) as avg_target_per_active_shop,
	   round(pps.target_significance_score, 2) as target_significance_score,
	   round(pps.allocation_gap_score, 2) as allocation_gap_score,
	   round(pps.allocation_depth_score, 2) as allocation_depth_score,
	   round(pps.investigation_priority_score, 2) as investigation_priority_score,
	   case
	   	when pps.investigation_priority_score is null then null
	   	when pps.investigation_priority_score >= 75 then 'Very High Priority'
	   	when pps.investigation_priority_score >= 60 then 'High Priority'
	   	when pps.investigation_priority_score >= 40 then 'Moderate Priority'
	   	when pps.investigation_priority_score >= 20 then 'Low Priority'
	   	else 'Very Low Priority'
	   end as investigation_priority_classification,
	   rank() over (order by pps.assigned_target desc nulls last) as target_rank,
	   rank() over (order by pps.zero_target_shops desc nulls last) as allocation_gap_rank,
	   rank() over (order by pps.avg_target_per_positive_shop desc nulls last) as allocation_depth_rank,
	   rank() over (order by pps.investigation_priority_score desc nulls last) as investigation_priority_rank
from product_priority_scores pps
order by pps.investigation_priority_score desc nulls last, pps.assigned_target desc nulls last, pps.product_id;
-- Findings:
-- The analysis evaluates 17 targeted
-- products across 711,045 active
-- target shops.
-- The analytical population contains
-- 12,087,765 shop-product records,
-- comprising 4,534,827 positive
-- target records and 7,552,938
-- confirmed zero-target records.
-- No missing product targets exist
-- within the active target population.
-- Total assigned targets amount to
-- 19,241,719.01.
-- Product-level population counts
-- and assigned targets reconcile
-- with Exercises 91, 92, 93 and 94.
-- Three independently normalized
-- scoring components measure target
-- significance, allocation gap size
-- and existing allocation depth.
-- The composite investigation priority
-- score applies weights of 40%, 40%
-- and 20% to these components,
-- respectively.
-- Investigation priority scores range
-- from 15.05 to 72.66.
-- One product is classified as
-- High Priority, four as Moderate
-- Priority, nine as Low Priority
-- and three as Very Low Priority.
-- No product reaches the Very High
-- Priority classification threshold.
-- Product prod_8 ranks first with
-- an investigation priority score
-- of 72.66.
-- It ranks first in assigned target
-- magnitude and allocation depth,
-- despite ranking fourteenth in
-- absolute allocation gap size.
-- Product prod_8 contributes 35.93%
-- of national assigned targets and
-- contains 225,084 zero-target shops.
-- Products prod_9, prod_13 and prod_7
-- rank second, third and fourth
-- with investigation priority scores
-- of 59.76, 55.84 and 48.18,
-- respectively.
-- The four highest-ranked products
-- belong to brand_4 and collectively
-- account for 62.89% of national
-- assigned targets.
-- Product prod_6 ranks fifth with
-- an investigation priority score
-- of 41.19.
-- It contains 710,987 zero-target
-- shops but receives assigned targets
-- of only 49.04 across 58 positive
-- target shops.
-- Its normalized allocation gap
-- score contributes 40 points
-- to its composite priority score.
-- This demonstrates the influence
-- of the allocation gap component
-- on the additive scoring model.
-- Products prod_10 and prod_3 record
-- allocation coverage of 90.59%
-- and 90.63%, respectively.
-- Despite ranking fourth and sixth
-- in assigned target magnitude,
-- they rank sixteenth and seventeenth
-- in investigation priority.
-- Product prod_8 establishes the
-- maximum normalization benchmarks
-- for target significance and
-- allocation depth.
-- Product prod_6 establishes the
-- maximum normalization benchmark
-- for allocation gap size.
-- All normalized component scores,
-- weighted composite scores,
-- classifications and rankings
-- reconcile with independent
-- numerical calculations.
-- All 612 row-level and cross-exercise
-- numerical comparisons pass
-- execution validation.


-- Business implications:
-- Weighted multi-criteria scoring
-- provides a structured framework
-- for prioritizing product allocation
-- investigations beyond absolute
-- allocation gap size alone.
-- Product prod_8 represents the
-- highest relative investigation
-- priority under the selected
-- weighting methodology.
-- Its existing target significance,
-- allocation depth and remaining
-- zero-target population warrant
-- further commercial investigation.
-- Products prod_9, prod_13 and prod_7
-- also warrant investigation due
-- to their combined allocation gaps
-- and existing target significance.
-- The concentration of the four
-- highest-ranked products within
-- brand_4 supports coordinated
-- brand-level investigation.
-- Product prod_6 requires a different
-- investigation approach due to
-- its negligible existing allocation
-- and extensive zero-target population.
-- Product eligibility, lifecycle
-- status and deliberate allocation
-- restrictions should be investigated
-- before considering expansion.
-- Lower investigation priority scores
-- for established products do not
-- imply lower commercial importance
-- or poor business performance.
-- They indicate lower relative
-- allocation gap investigation
-- priority under the selected model.
-- Maximum-based normalization is
-- sensitive to extreme underlying
-- product values.
-- Assigned target magnitude and
-- allocation depth are related
-- indicators and may jointly favour
-- products with established allocation
-- strength.
-- The additive scoring methodology
-- permits a strong individual score
-- to compensate for weak scores
-- in other components.
-- Alternative weighting scenarios
-- should therefore be evaluated
-- through sensitivity analysis
-- before adopting the rankings
-- for strategic decision-making.
-- Scoring weights and classification
-- thresholds represent analysis-defined
-- assumptions rather than verified
-- company policies or statistically
-- optimized decision parameters.
-- Investigation priority scores
-- represent relative analytical
-- priorities rather than probabilities
-- of commercial success.
-- Confirmed zero allocation does
-- not establish unmet demand,
-- lost sales or distribution failure.
-- Commercial expansion decisions
-- require additional evidence
-- concerning sales, consumer demand,
-- profitability, inventory, product
-- eligibility and distribution capacity.
-- The composite scoring framework
-- provides a reproducible foundation
-- for strategic investigation
-- reporting in Power BI.

-- 96. Evaluate product investigation
-- priority sensitivity under alternative
-- weighting scenarios
-- Purpose: Assess the stability of
-- product investigation priorities
-- under alternative scoring assumptions
-- and identify products whose rankings
-- are sensitive to changes in strategic
-- business emphasis.
with active_shops as (
select shop_code,
	   count(product_id) filter (where target_value > 0) as positive_products
from analytics.fact_product_target
group by shop_code
having count(product_id) filter (where target_value > 0) > 0)
, product_allocation_summary as (
select fp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   count(fp.shop_code) as active_shops,
	   count(*) filter (where fp.target_value > 0) as positive_target_shops,
	   count(*) filter (where fp.target_value = 0) as zero_target_shops,
	   count(*) filter (where fp.target_value is null) as missing_target_shops,
	   sum(fp.target_value) as assigned_target
from analytics.fact_product_target fp
inner join active_shops a
on fp.shop_code = a.shop_code
inner join analytics.dim_product dp
on fp.product_id = dp.product_id
group by fp.product_id, dp.product_name, dp.brand, dp.type)
, product_allocation_metrics as (
select pas.*,
	   100.0*pas.positive_target_shops/nullif(pas.active_shops, 0) as product_coverage_pct,
	   100.0*pas.zero_target_shops/nullif(pas.active_shops, 0) as allocation_gap_pct,
	   100.0*pas.assigned_target
	   		/nullif(sum(pas.assigned_target) over (), 0) as target_contribution_pct,
	   100.0*pas.zero_target_shops
	   		/nullif(sum(pas.zero_target_shops) over (), 0) as gap_contribution_pct,
	   pas.assigned_target/nullif(pas.positive_target_shops, 0) as avg_target_per_positive_shop,
	   pas.assigned_target/nullif(pas.active_shops, 0) as avg_target_per_active_shop
from product_allocation_summary pas)
, product_priority_components as (
select pam.*,
	   100.0*pam.assigned_target/nullif(max(pam.assigned_target) over (), 0) as target_significance_score,
	   100.0*pam.zero_target_shops/nullif(max(pam.zero_target_shops) over (), 0) as allocation_gap_score,
	   100.0*pam.avg_target_per_positive_shop/nullif(max(pam.avg_target_per_positive_shop) over (), 
	   																		0) as allocation_depth_score
from product_allocation_metrics pam)
, product_scenario_scores as (
select pac.*,
	   (pac.target_significance_score*0.40)
	   + (pac.allocation_gap_score*0.40)
	   + (pac.allocation_depth_score*0.20) as baseline_priority_score,
	   (pac.target_significance_score*0.60)
	   + (pac.allocation_gap_score*0.25)
	   + (pac.allocation_depth_score*0.15) as target_focused_score,
	   (pac.target_significance_score*0.20)
	   + (pac.allocation_gap_score*0.60)
	   + (pac.allocation_depth_score*0.20) as gap_focused_score,
	   (pac.target_significance_score*0.25)
	   + (pac.allocation_gap_score*0.25)
	   + (pac.allocation_depth_score*0.50) as depth_focused_score
from product_priority_components pac)
, product_scenario_rankings as (
select pss.*,
	   rank() over (order by pss.baseline_priority_score desc nulls last) as baseline_priority_rank,
	   rank() over (order by pss.target_focused_score desc nulls last) as target_focused_rank,
	   rank() over (order by pss.gap_focused_score desc nulls last) as gap_focused_rank,
	   rank() over (order by pss.depth_focused_score desc nulls last) as depth_focused_rank
from product_scenario_scores pss)
, product_rank_stability as (
select psr.*,
	   least(psr.baseline_priority_rank, psr.target_focused_rank,
	   			psr.gap_focused_rank, psr.depth_focused_rank) as best_scenario_rank,
	   greatest(psr.baseline_priority_rank, psr.target_focused_rank,
	   			psr.gap_focused_rank, psr.depth_focused_rank) as worst_scenario_rank,
	   (psr.baseline_priority_rank + psr.target_focused_rank
	   	+ psr.gap_focused_rank + psr.depth_focused_rank)/4.0 as avg_scenario_rank,
	   	(case when psr.baseline_priority_rank <= 5 then 1 else 0 end)
	   	+ (case when psr.target_focused_rank <= 5 then 1 else 0 end)
	   	+ (case when psr.gap_focused_rank <= 5 then 1 else 0 end)
	   	+ (case when psr.depth_focused_rank <= 5 then 1 else 0 end) as top_5_scenario_count,
	   	greatest(psr.baseline_priority_score, psr.target_focused_score,
	   			psr.gap_focused_score, psr.depth_focused_score) as highest_scenario_score,
	    least(psr.baseline_priority_score, psr.target_focused_score,
	   			psr.gap_focused_score, psr.depth_focused_score) as lowest_scenario_score  	
from product_scenario_rankings psr)
select ps.product_id,
	   ps.product_name,
	   ps.brand,
	   ps.type,
	   ps.active_shops,
	   ps.positive_target_shops,
	   ps.zero_target_shops,
	   ps.missing_target_shops,
	   round(ps.product_coverage_pct, 2) as product_coverage_pct,
	   round(ps.allocation_gap_pct, 2) as allocation_gap_pct,
	   round(ps.assigned_target, 2) as assigned_target,
	   round(ps.target_contribution_pct, 2) as target_contribution_pct,
	   round(ps.gap_contribution_pct, 2) as gap_contribution_pct,
	   round(ps.avg_target_per_positive_shop, 2) as avg_target_per_positive_shop,
	   round(ps.avg_target_per_active_shop, 2) as avg_target_per_active_shop,
	   round(ps.target_significance_score, 2) as target_significance_score,
	   round(ps.allocation_gap_score, 2) as allocation_gap_score,
	   round(ps.allocation_depth_score, 2) as allocation_depth_score,
	   round(ps.baseline_priority_score, 2) as baseline_priority_score,
	   round(ps.target_focused_score, 2) as target_focused_score,
	   round(ps.gap_focused_score, 2) as gap_focused_score,
	   round(ps.depth_focused_score, 2) as depth_focused_score,
	   ps.baseline_priority_rank,
	   ps.target_focused_rank,
	   ps.gap_focused_rank,
	   ps.depth_focused_rank,
	   ps.best_scenario_rank,
	   ps.worst_scenario_rank,
	   round(ps.avg_scenario_rank, 2) as avg_scenario_rank,
	   ps.worst_scenario_rank - ps.best_scenario_rank as rank_variation,
	   ps.top_5_scenario_count,
	   round(ps.highest_scenario_score, 2) as highest_scenario_score,
	   round(ps.lowest_scenario_score, 2) as lowest_scenario_score,
	   round(ps.highest_scenario_score - ps.lowest_scenario_score, 2) as score_variation,
	   case
	   	when (ps.worst_scenario_rank - ps.best_scenario_rank) is null then null
	   	when (ps.worst_scenario_rank - ps.best_scenario_rank) = 0 then 'Completely Stable'
	   	when (ps.worst_scenario_rank - ps.best_scenario_rank) between 1 and 2 then 'Highly Stable'
	   	when (ps.worst_scenario_rank - ps.best_scenario_rank) between 3 and 5 then 'Moderately Stable'
	   	when (ps.worst_scenario_rank - ps.best_scenario_rank) between 6 and 9 then 'Sensitive'
	   	else 'Highly Sensitive'
	   end as rank_stability_classification,
	   case
	   	when ps.top_5_scenario_count = 0 then 'Lower Relative Priority'
	   	when ps.top_5_scenario_count = 1 then 'Scenario-Specific Priority'
	   	when ps.top_5_scenario_count = 2 then 'Conditional Strategic Priority'
	   	when ps.top_5_scenario_count = 3 then 'Strong Strategic Priority'
	   	when ps.top_5_scenario_count = 4 then 'Consistent Strategic Priority'
	   end as strategic_priority_classification	   
from product_rank_stability ps
order by ps.top_5_scenario_count desc, ps.avg_scenario_rank asc nulls last, 
		 ps.baseline_priority_rank asc nulls last, ps.product_id;
-- Findings:
-- The sensitivity analysis evaluated 17 products
-- across four alternative weighting scenarios,
-- covering target significance, allocation gaps
-- and allocation depth.
-- All baseline priority scores and rankings
-- reconcile with Exercise 95.
-- Four products (23.53%) were classified as
-- Consistent Strategic Priorities:
-- prod_9, prod_8, prod_13 and prod_6.
-- prod_9 achieved the strongest average scenario
-- rank of 1.75, maintaining a position between
-- first and second across all four scenarios.
-- prod_8 ranked first under the baseline,
-- target-focused and depth-focused scenarios,
-- but fifth under the gap-focused scenario.
-- prod_13 consistently maintained a top-three
-- ranking, with an average scenario rank of 2.75.
-- prod_6 maintained a top-five position across
-- all scenarios despite receiving positive
-- allocations in only 58 active shops.
-- It recorded the largest score variation
-- of 35.30 points.
-- prod_7 was classified as a Strong Strategic
-- Priority, appearing in the top five under
-- three of the four weighting scenarios.
-- prod_14 was classified as a Scenario-Specific
-- Priority, entering the top five exclusively
-- under the gap-focused scenario.
-- Eleven products were classified as Lower
-- Relative Priorities.
-- One product demonstrated complete ranking
-- stability, eleven demonstrated high stability
-- and five demonstrated moderate stability.
-- prod_4 maintained eighth position across
-- all four scenarios.
-- No product demonstrated sensitive or highly
-- sensitive ranking behaviour under the
-- selected weighting assumptions.

-- Business Implications:
-- Consistently high-ranking products provide
-- a more defensible starting point for commercial
-- investigation than products prioritized under
-- a single weighting methodology.
-- prod_9, prod_8 and prod_13 represent relatively
-- robust investigation priorities across
-- alternative commercial objectives.
-- Despite its consistent priority classification,
-- prod_6 requires investigation into product
-- eligibility, availability, lifecycle status
-- and allocation policy before any distribution
-- expansion is considered.
-- prod_7 represents a secondary investigation
-- priority supported by multiple strategic
-- weighting scenarios.
-- prod_14 warrants targeted investigation when
-- allocation gap reduction is a primary objective.
-- Rank stability and score stability should be
-- assessed independently because substantial
-- score changes may not materially alter a
-- product's relative priority.

-- Analytical Limitations:
-- Scenario weights and classification thresholds
-- are analysis-defined assumptions rather than
-- verified company policies.
-- Sensitivity testing evaluates changes in
-- component weights but does not establish
-- robustness against alternative normalization
-- methods or product eligibility criteria.
-- Zero allocations do not independently establish
-- unmet demand, lost sales or commercially viable
-- distribution expansion opportunities.
-- Actual sales, profitability, inventory,
-- product eligibility and market demand data
-- are required before implementation decisions
-- can be justified.

-- 97. Develop actionable product
-- investigation recommendations
-- Purpose: Translate product allocation
-- characteristics, commercial significance
-- and strategic priority stability into
-- actionable investigation recommendations
-- for the active retail network.
with active_shops as (
select shop_code,
	   count(product_id) filter (where target_value > 0) as positive_products
from analytics.fact_product_target
group by shop_code
having count(product_id) filter (where target_value > 0) > 0)
, product_allocation_summary as (
select fp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   count(fp.shop_code) as active_shops,
	   count(*) filter (where fp.target_value > 0) as positive_target_shops,
	   count(*) filter (where fp.target_value = 0) as zero_target_shops,
	   count(*) filter (where fp.target_value is null) as missing_target_shops,
	   sum(fp.target_value) as assigned_target
from analytics.fact_product_target fp
inner join active_shops a
on fp.shop_code = a.shop_code
inner join analytics.dim_product dp
on fp.product_id = dp.product_id
group by fp.product_id, dp.product_name, dp.brand, dp.type)
, product_allocation_metrics as (
select pas.*,
	   100.0*pas.positive_target_shops/nullif(pas.active_shops, 0) as product_coverage_pct,
	   100.0*pas.zero_target_shops/nullif(pas.active_shops, 0) as allocation_gap_pct,
	   100.0*pas.assigned_target
	   		/nullif(sum(pas.assigned_target) over (), 0) as target_contribution_pct,
	   100.0*pas.zero_target_shops
	   		/nullif(sum(pas.zero_target_shops) over (), 0) as gap_contribution_pct,
	   pas.assigned_target/nullif(pas.positive_target_shops, 0) as avg_target_per_positive_shop,
	   pas.assigned_target/nullif(pas.active_shops, 0) as avg_target_per_active_shop
from product_allocation_summary pas)
, product_priority_components as (
select pam.*,
	   100.0*pam.assigned_target/nullif(max(pam.assigned_target) over (), 0) as target_significance_score,
	   100.0*pam.zero_target_shops/nullif(max(pam.zero_target_shops) over (), 0) as allocation_gap_score,
	   100.0*pam.avg_target_per_positive_shop/nullif(max(pam.avg_target_per_positive_shop) over (), 
	   																		0) as allocation_depth_score
from product_allocation_metrics pam)
, product_scenario_scores as (
select pac.*,
	   (pac.target_significance_score*0.40)
	   + (pac.allocation_gap_score*0.40)
	   + (pac.allocation_depth_score*0.20) as baseline_priority_score,
	   (pac.target_significance_score*0.60)
	   + (pac.allocation_gap_score*0.25)
	   + (pac.allocation_depth_score*0.15) as target_focused_score,
	   (pac.target_significance_score*0.20)
	   + (pac.allocation_gap_score*0.60)
	   + (pac.allocation_depth_score*0.20) as gap_focused_score,
	   (pac.target_significance_score*0.25)
	   + (pac.allocation_gap_score*0.25)
	   + (pac.allocation_depth_score*0.50) as depth_focused_score
from product_priority_components pac)
, product_scenario_rankings as (
select pss.*,
	   rank() over (order by pss.baseline_priority_score desc nulls last) as baseline_priority_rank,
	   rank() over (order by pss.target_focused_score desc nulls last) as target_focused_rank,
	   rank() over (order by pss.gap_focused_score desc nulls last) as gap_focused_rank,
	   rank() over (order by pss.depth_focused_score desc nulls last) as depth_focused_rank
from product_scenario_scores pss)
, product_rank_stability as (
select psr.*,
	   least(psr.baseline_priority_rank, psr.target_focused_rank,
	   			psr.gap_focused_rank, psr.depth_focused_rank) as best_scenario_rank,
	   greatest(psr.baseline_priority_rank, psr.target_focused_rank,
	   			psr.gap_focused_rank, psr.depth_focused_rank) as worst_scenario_rank,
	   (psr.baseline_priority_rank + psr.target_focused_rank
	   	+ psr.gap_focused_rank + psr.depth_focused_rank)/4.0 as avg_scenario_rank,
	   	(case when psr.baseline_priority_rank <= 5 then 1 else 0 end)
	   	+ (case when psr.target_focused_rank <= 5 then 1 else 0 end)
	   	+ (case when psr.gap_focused_rank <= 5 then 1 else 0 end)
	   	+ (case when psr.depth_focused_rank <= 5 then 1 else 0 end) as top_5_scenario_count,
	   	greatest(psr.baseline_priority_score, psr.target_focused_score,
	   			psr.gap_focused_score, psr.depth_focused_score) as highest_scenario_score,
	    least(psr.baseline_priority_score, psr.target_focused_score,
	   			psr.gap_focused_score, psr.depth_focused_score) as lowest_scenario_score  	
from product_scenario_rankings psr)
, product_investigation_profiles as (
select ps.*,
	   case
		when ps.target_significance_score is null then null
	   	when ps.target_significance_score >= 75 then 'Very High Target Significance'
	   	when ps.target_significance_score >= 40 then 'High Target Significance'
	   	when ps.target_significance_score >= 15 then 'Moderate Target Significance'
	   	else 'Low Target Significance'
	   end as target_significance_classification,
	   case
		when ps.product_coverage_pct is null then null
	   	when ps.product_coverage_pct < 1 then 'Extremely Limited Coverage'
	   	when ps.product_coverage_pct < 10 then 'Very Low Coverage'
	   	when ps.product_coverage_pct < 30 then 'Low Coverage'
	   	when ps.product_coverage_pct < 60 then 'Moderate Coverage'
	   	else 'Broad Coverage'
	   	end as allocation_coverage_classification,
	   	case
		when ps.allocation_depth_score is null then null
	   	when ps.allocation_depth_score >= 75 then 'Very High Allocation Depth'
	   	when ps.allocation_depth_score >= 40 then 'High Allocation Depth'
	   	when ps.allocation_depth_score >= 15 then 'Moderate Allocation Depth'
	   	when ps.allocation_depth_score < 15 then 'Low Allocation Depth'
	   	end as allocation_depth_classification,
	   	case
	   	when ps.top_5_scenario_count = 0 then 'Lower Relative Priority'
	   	when ps.top_5_scenario_count = 1 then 'Scenario-Specific Priority'
	   	when ps.top_5_scenario_count = 2 then 'Conditional Strategic Priority'
	   	when ps.top_5_scenario_count = 3 then 'Strong Strategic Priority'
	   	when ps.top_5_scenario_count = 4 then 'Consistent Strategic Priority'
	   end as strategic_priority_classification
from product_rank_stability ps)
, product_investigation_recommendations as (
select pip.*,
	   case
	   	when pip.product_coverage_pct < 1 then 'Investigate Product Eligibility and Lifecycle'
	   	when pip.top_5_scenario_count >= 3
	   		and pip.allocation_gap_pct >= 70 then 'Investigate Distribution Coverage'
	    when pip.top_5_scenario_count >= 3
	   		and pip.allocation_depth_score >= 40 then 'Investigate Allocation Intensity'
	   	when pip.top_5_scenario_count >= 3 then 'Review Strategic Allocation'
	   	when pip.top_5_scenario_count >= 1
	   		and pip.allocation_gap_pct >= 70 then 'Conduct Targeted Coverage Investigation'
	   	when pip.target_significance_score >= 40 then 'Protect and Monitor Existing Allocation'
	   	else 'Routine Allocation Monitoring'
	   end as recommended_investigation,
	   case
	   	when pip.top_5_scenario_count = 0 then 'Routine Monitoring'
	   	when pip.top_5_scenario_count = 1 then 'Conditional Investigation'
	   	when pip.top_5_scenario_count = 2 then 'Medium Priority Investigation'
	   	when pip.top_5_scenario_count = 3 then 'High Priority Investigation'
	   	when pip.top_5_scenario_count = 4 then 'Immediate Investigation'
	   end as investigation_urgency	   
from product_investigation_profiles pip)
select pir.product_id,
	   pir.product_name,
	   pir.brand,
	   pir.type,
	   pir.active_shops,
	   pir.positive_target_shops,
	   pir.zero_target_shops,
	   round(pir.product_coverage_pct, 2) as product_coverage_pct,
	   round(pir.allocation_gap_pct, 2) as allocation_gap_pct,
	   round(pir.assigned_target, 2) as assigned_target,
	   round(pir.target_contribution_pct, 2) as target_contribution_pct,
	   round(pir.gap_contribution_pct, 2) as gap_contribution_pct,
	   round(pir.avg_target_per_positive_shop, 2) as avg_target_per_positive_shop,
	   round(pir.avg_target_per_active_shop, 2) as avg_target_per_active_shop,
	   round(pir.target_significance_score, 2) as target_significance_score,
	   round(pir.allocation_gap_score, 2) as allocation_gap_score,
	   round(pir.allocation_depth_score, 2) as allocation_depth_score,
	   round(pir.baseline_priority_score, 2) as baseline_priority_score,
	   pir.baseline_priority_rank,
	   round(pir.avg_scenario_rank, 2) as avg_scenario_rank,
	   pir.worst_scenario_rank - pir.best_scenario_rank as rank_variation,
	   pir.top_5_scenario_count,
	   round(pir.highest_scenario_score - pir.lowest_scenario_score, 2) as score_variation,
	   pir.target_significance_classification,
	   pir.allocation_coverage_classification,
	   pir.allocation_depth_classification,
	   pir.strategic_priority_classification,
	   pir.recommended_investigation,
	   pir.investigation_urgency
from product_investigation_recommendations pir
order by pir.top_5_scenario_count desc, pir.avg_scenario_rank asc nulls last, 
		 pir.assigned_target desc nulls last, pir.product_id;
-- Findings:
-- The investigation framework classified all
-- 17 targeted products according to commercial
-- significance, allocation coverage, allocation
-- depth and strategic priority stability.
-- Six products were assigned specific
-- investigation recommendations, while eleven
-- products were assigned routine allocation
-- monitoring.
-- Four products were classified as requiring
-- Immediate Investigation:
-- prod_9, prod_8, prod_13 and prod_6.
-- These four products collectively account for
-- approximately 53.89% of the national
-- assigned target.
-- prod_9 and prod_13 were recommended for
-- distribution coverage investigation.
-- Their allocation gaps were 83.00% and
-- 74.40%, respectively.
-- prod_8 and prod_7 were recommended for
-- allocation intensity investigation.
-- Their normalized allocation depth scores
-- were 100.00 and 54.08, respectively.
-- prod_8 was classified as requiring Immediate
-- Investigation, while prod_7 was classified
-- as requiring High Priority Investigation.
-- prod_6 was recommended for product eligibility
-- and lifecycle investigation due to its
-- extremely limited allocation coverage.
-- Only 58 active shops received positive
-- allocations, representing approximately
-- 0.01% of the active retail network.
-- prod_14 was recommended for targeted coverage
-- investigation under conditional urgency,
-- reflecting its 97.90% allocation gap and
-- scenario-specific strategic priority.
-- Eleven products were assigned routine
-- allocation monitoring.

-- Business Implications:
-- Commercial investigation resources can be
-- prioritized according to both the nature
-- of the allocation issue and the stability
-- of the product's strategic priority.
-- For prod_9 and prod_13, regional and retail
-- segment allocation gaps should be examined
-- to identify potentially underserved
-- eligible shops.
-- For prod_8 and prod_7, existing allocation
-- intensity should be evaluated against shop
-- capacity, actual demand and sales performance.
-- The substantial target contribution of
-- prod_8 makes the protection and effectiveness
-- of its existing allocation commercially significant.
-- For prod_6, product availability, lifecycle
-- status, eligibility restrictions and
-- allocation policies must be investigated
-- before considering distribution expansion.
-- For prod_14, targeted investigation should
-- establish whether its extensive allocation
-- gap reflects commercial opportunity or
-- deliberate distribution restrictions.
-- Routine monitoring classifications indicate
-- lower relative investigation priority,
-- rather than an absence of commercial value
-- or potential allocation opportunities.

-- Analytical Limitations:
-- Recommendation thresholds, scenario weights
-- and urgency classifications are analysis-defined
-- decision-support assumptions.
-- Investigation urgency does not represent
-- verified operational urgency or authorization
-- for immediate commercial intervention.
-- The dataset contains target allocations
-- rather than actual sales performance.
-- Product eligibility, actual demand, inventory,
-- profitability and distribution capacity
-- must be established before implementing
-- commercial recommendations.

-- ============================================================
-- SECTION 7: ANALYTICAL CONSOLIDATION AND POWER BI PREPARATION
-- ============================================================

-- 98. Create a consolidated shop-level
-- analytical reporting view
-- Purpose: Consolidate retail network attributes,
-- target allocation status, product allocation
-- breadth and shop-level target metrics into
-- a reusable reporting view for Power BI.
create or replace view analytics.vw_shop_allocation_summary as
with shop_target_summary as (
select shop_code,
	   count(product_id) as total_products,
	   count(*) filter (where target_value is not null) as populated_products,
	   count(*) filter (where target_value > 0) as positive_products,
	   count(*) filter (where target_value = 0) as zero_target_products,
	   count(*) filter (where target_value is null) as missing_target_products,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code)
select ds.shop_code,
	   ds.organizer,
	   ds.place_nature,
	   ds.place_name,
	   ds.freq_type,
	   ds.shop_type,
	   ds.shop_style,
	   ds.shop_importance,
	   ds.ss_importance,
	   ds.latitude,
	   ds.longitude,
	   ds.zila,
	   ds.upazila,
	   ds.division,
       coalesce(st.total_products, 0) as total_products,
       coalesce(st.populated_products, 0) as populated_products,
       coalesce(st.positive_products, 0) as positive_products,
       coalesce(st.zero_target_products, 0) as zero_target_products,
       coalesce(st.missing_target_products, 0) as missing_target_products,
       st.total_shop_target,
       100.0*st.populated_products/nullif(st.total_products, 0) as product_target_completeness_pct,
       100.0*st.positive_products/nullif(st.total_products, 0) as product_allocation_coverage_pct,
       100.0*st.zero_target_products/nullif(st.total_products, 0) as product_allocation_gap_pct,
       100.0*st.missing_target_products/nullif(st.total_products, 0) as product_missing_target_pct,
       st.total_shop_target/nullif(st.positive_products, 0) as avg_target_per_positive_product,
       case
       	when st.positive_products > 0 then 'Positive Target'
       	when st.populated_products > 0 then 'Zero Target'
       	else 'Missing Target'
       end as shop_target_status,
       case
       	when ds.latitude is not null
       		and ds.longitude is not null then 'Geocoded'
       	else 'Not Geocoded'
       end as geographical_status,
       case
       	when ds.division is not null
       		and ds.zila is not null 
       		and ds.upazila is not null then 'Complete Administrative Geography'
       	else 'Incomplete Administrative Geography'
       end as administrative_geography_status       
from analytics.dim_shop ds
left join shop_target_summary st
on ds.shop_code = st.shop_code;
-- Findings:
-- A consolidated shop-level analytical reporting
-- view was created within the analytics schema.
-- The view is designed to maintain one record
-- per registered shop while retaining all 14
-- original shop dimension attributes.
-- Product-level target records are aggregated
-- into shop-level allocation metrics, including
-- target completeness, allocation coverage,
-- allocation gaps and allocation breadth.
-- NULL and zero target values remain distinct
-- to preserve the difference between missing
-- target information and confirmed zero allocations.
-- Geographical coordinate completeness and
-- administrative geographical completeness
-- are classified independently.
-- All continuous numerical metrics retain
-- their underlying calculation precision.

-- Technical Implications:
-- The reporting view establishes a reusable
-- analytical foundation for Power BI reporting
-- and subsequent shop-level business analysis.
-- Explicit column selection establishes a
-- controlled reporting schema and reduces
-- dependency on future structural changes
-- to the underlying dimension table.
-- Shop-level aggregation reduces the number
-- of records required for reporting that does
-- not require individual product-level detail.
-- Centralized metric calculations improve
-- analytical consistency and reduce duplication
-- of SQL aggregation logic.
-- The LEFT JOIN preserves the complete
-- registered retail network independently
-- of target allocation status.

-- Analytical Limitations:
-- A standard PostgreSQL view stores the query
-- definition rather than materialized results.
-- The underlying aggregation is evaluated
-- when the view is queried, subject to
-- PostgreSQL query optimization.
-- Shop-level aggregation does not preserve
-- individual product-level allocation detail.
-- Unassigned targets are excluded because
-- they cannot be attributed to registered shops.
-- Percentage and average metrics must not be
-- aggregated indiscriminately in Power BI.
-- Appropriate weighted measures must be used
-- when reporting across multiple shops.

-- 99. Validate the consolidated shop-level
-- analytical reporting view
-- Purpose: Verify structural integrity,
-- numerical accuracy, allocation status
-- classifications and reconciliation with
-- the underlying analytical tables before
-- integration into Power BI.
-- Part A: Validate shop-level granularity,
-- record completeness and aggregate
-- target allocation metrics.
select count(*) as total_records,
	   count(distinct shop_code) as unique_shop_codes,
	   count(shop_code) - count(distinct shop_code) as duplicate_shop_codes,
	   count(*) filter (where shop_code is null) as missing_shop_codes,
	   count(*) filter (where trim(shop_code) = '') as blank_shop_codes,
	   count(*) filter (where shop_code != trim(shop_code)) as untrimmed_shop_codes,
	   count(*) filter (where total_products = 0) as shops_without_product_records,
	   count(*) filter (where total_products != 17) as shops_with_incorrect_product_count,
	   sum(total_products) as total_product_records,
	   sum(populated_products) as populated_product_records,
	   sum(positive_products) as positive_product_records,
	   sum(zero_target_products) as zero_target_product_records,
	   sum(missing_target_products) as missing_product_records,
	   round(sum(total_shop_target), 2) as total_assigned_target,
	   count(*) filter (where shop_target_status = 'Positive Target') as positive_target_shops,
	   count(*) filter (where shop_target_status = 'Zero Target') as zero_target_shops,
	   count(*) filter (where shop_target_status = 'Missing Target') as missing_target_shops,
	   count(*) filter (where shop_target_status is null) as missing_target_status,
	   count(*) filter (where total_shop_target < 0) as negative_shop_targets
from analytics.vw_shop_allocation_summary;
-- Part B: Validate shop-level allocation
-- metric consistency, derived calculations
-- and target status classification accuracy.
select count(*) filter (where total_products 
							!= (populated_products + missing_target_products)
							) as inconsistent_total_product_counts,
	   count(*) filter (where populated_products 
							!= (positive_products + zero_target_products)
							) as inconsistent_populated_product_counts,
	   count(*) filter (where total_products < 0
	   					or populated_products < 0
	   					or positive_products < 0
	   					or zero_target_products < 0
	   					or missing_target_products < 0) as negative_product_counts,
	   count(*) filter (where 100.0*populated_products/nullif(total_products, 0)
	   					 is distinct from product_target_completeness_pct) as incorrect_completeness_pct,
	   count(*) filter (where 100.0*positive_products/nullif(total_products, 0)
	   					 is distinct from product_allocation_coverage_pct) as incorrect_coverage_pct,
	   count(*) filter (where 100.0*zero_target_products/nullif(total_products, 0)
	   					 is distinct from product_allocation_gap_pct) as incorrect_gap_pct,
	   count(*) filter (where 100.0*missing_target_products/nullif(total_products, 0) 
	   					 is distinct from product_missing_target_pct) as incorrect_missing_target_pct,
	   count(*) filter (where total_shop_target/nullif(positive_products, 0) 
	   					 is distinct from avg_target_per_positive_product 
	   					 								) as incorrect_avg_target_per_positive_product,
	   count(*) filter (where product_target_completeness_pct not between 0 and 100
	   					or product_allocation_coverage_pct not between 0 and 100
	   					or product_allocation_gap_pct not between 0 and 100
	   					or product_missing_target_pct not between 0 and 100
	   													) as invalid_percentage_ranges,
	   count(*) filter (where abs(product_target_completeness_pct
	   					- (product_allocation_coverage_pct + product_allocation_gap_pct)) > 0.000001
	   													) as inconsistent_completeness_pct,
	   count(*) filter (where abs(100.0 - (product_allocation_coverage_pct + product_allocation_gap_pct
	   										+ product_missing_target_pct)) > 0.000001
	   													) as inconsistent_total_percentage,
	   count(*) filter (where shop_target_status = 'Positive Target'
	   					and (positive_products = 0
	   						or total_shop_target <= 0
	   						or total_shop_target is null)) as incorrect_positive_target_status,
	   count(*) filter (where shop_target_status = 'Zero Target'
	   					and (positive_products != 0
	   						or populated_products = 0
	   						or total_shop_target is distinct from 0)) as incorrect_zero_target_status,
	   count(*) filter (where shop_target_status = 'Missing Target'
	   					and (populated_products != 0
	   						or total_shop_target is not null)) as incorrect_missing_target_status,
	   count(*) filter (where (case
       							when positive_products > 0 then 'Positive Target'
       							when populated_products > 0 then 'Zero Target'
       						  else 'Missing Target'
                             end) is distinct from shop_target_status) as incorrect_status_classification
from analytics.vw_shop_allocation_summary;
-- Part C: Validate geographical coordinate
-- completeness, administrative geography
-- completeness and geographical status
-- classification accuracy.
select count(*) filter (where latitude is not null
						 and longitude is not null) as geocoded_shops,
	   count(*) filter (where latitude is null
						 and longitude is null) as non_geocoded_shops,
	   count(*) filter (where (latitude is not null
						 and longitude is null)
						 or (latitude is null
						 and longitude is not null)) as partial_coordinate_shops,
	   count(*) filter (where latitude not between -90 and 90) as invalid_latitude,
	   count(*) filter (where longitude not between -180 and 180) as invalid_longitude,
	   count(*) filter (where division is null) as missing_division,
	   count(*) filter (where zila is null) as missing_zila,
	   count(*) filter (where upazila is null) as missing_upazila,
	   count(*) filter (where division is not null
	   					and zila is not null and upazila is not null) as complete_administrative_geography,
	   count(*) filter (where division is null
	   					or zila is null or upazila is null) as incomplete_administrative_geography,
	   count(*) filter (where (latitude is not null
						 and longitude is not null) and (division is null
	   					or zila is null or upazila is null)) as geocoded_shops_without_complete_admin,
	   count(*) filter (where (latitude is null
						 and longitude is null) and (division is not null
	   					and zila is not null and upazila is not null) 
	   														) as non_geocoded_shops_with_complete_admin,
	   count(*) filter (where geographical_status is null) as missing_geographical_status,
	   count(*) filter (where administrative_geography_status is null) as missing_administrative_geography_status,
	   count(*) filter (where (case
       						    when latitude is not null
       							and longitude is not null then 'Geocoded'
       							else 'Not Geocoded'
       							end) is distinct from geographical_status) as incorrect_geographical_status,
       count(*) filter (where (case
       					   		when division is not null
       					 		and zila is not null 
       							and upazila is not null then 'Complete Administrative Geography'
       							else 'Incomplete Administrative Geography'
       							end) is distinct from administrative_geography_status
       														) as incorrect_administrative_geography_status	   
from analytics.vw_shop_allocation_summary;
-- Part D: Reconcile the consolidated
-- shop-level reporting view with the
-- underlying shop dimension and product
-- target fact table to verify complete
-- record and attribute preservation.
with expected_shop_targets as (
select shop_code,
	   count(product_id) as total_products,
	   count(*) filter (where target_value is not null) as populated_products,
	   count(*) filter (where target_value > 0) as positive_products,
	   count(*) filter (where target_value = 0) as zero_target_products,
	   count(*) filter (where target_value is null) as missing_target_products,
	   sum(target_value) as total_shop_target
from analytics.fact_product_target
group by shop_code)
, expected_shop_summary as (
select ds.shop_code,
	   ds.organizer,
	   ds.place_nature,
	   ds.place_name,
	   ds.freq_type,
	   ds.shop_type,
	   ds.shop_style,
	   ds.shop_importance,
	   ds.ss_importance,
	   ds.latitude,
	   ds.longitude,
	   ds.zila,
	   ds.upazila,
	   ds.division,
       coalesce(e.total_products, 0) as total_products,
       coalesce(e.populated_products, 0) as populated_products,
       coalesce(e.positive_products, 0) as positive_products,
       coalesce(e.zero_target_products, 0) as zero_target_products,
       coalesce(e.missing_target_products, 0) as missing_target_products,
       e.total_shop_target
from analytics.dim_shop ds
left join expected_shop_targets e
on ds.shop_code = e.shop_code)
select count(*) filter (where es.shop_code is not null and v.shop_code is not null) as matched_shops,
	   count(*) filter (where es.shop_code is not null and v.shop_code is null) as missing_from_view,
	   count(*) filter (where es.shop_code is null and v.shop_code is not null) as missing_from_expected,
	   count(*) filter (where (es.shop_code is not null and v.shop_code is not null)
	   					 and (es.organizer is distinct from v.organizer
	  					   or es.place_nature is distinct from v.place_nature
	   				       or es.place_name is distinct from v.place_name
	                       or es.freq_type is distinct from v.freq_type
	   					   or es.shop_type is distinct from v.shop_type
	   	                   or es.shop_style is distinct from v.shop_style
	                       or es.shop_importance is distinct from v.shop_importance
	  					   or es.ss_importance is distinct from v.ss_importance
	  	                   or es.latitude is distinct from v.latitude
	   					   or es.longitude is distinct from v.longitude
	   					   or es.zila is distinct from v.zila
	   	                   or es.upazila is distinct from v.upazila
	   	                   or es.division is distinct from v.division)) as mismatched_shop_attributes,
	   count(*) filter (where es.shop_code is not null and v.shop_code is not null
	   					 and es.total_products is distinct from v.total_products) as mismatched_total_products,
	   count(*) filter (where es.shop_code is not null and v.shop_code is not null
	   					 and es.populated_products is distinct from v.populated_products
	   					 											   ) as mismatched_populated_products,
	   count(*) filter (where es.shop_code is not null and v.shop_code is not null
	   					 and es.positive_products is distinct from v.positive_products
	   					 											   ) as mismatched_positive_products,
	   count(*) filter (where es.shop_code is not null and v.shop_code is not null
	   					 and es.zero_target_products is distinct from v.zero_target_products
	   					 											   ) as mismatched_zero_target_products,
	   count(*) filter (where es.shop_code is not null and v.shop_code is not null
	   					 and es.missing_target_products is distinct from v.missing_target_products
	   					 											   ) as mismatched_missing_target_products,
	   count(*) filter (where es.shop_code is not null and v.shop_code is not null
	   					 and es.total_shop_target is distinct from v.total_shop_target
	   					 											   ) as mismatched_total_shop_target,
	   sum(es.total_products) as expected_product_records,
	   sum(v.total_products) as view_product_records,
	   round(sum(es.total_shop_target), 2) as expected_assigned_target,
	   round(sum(v.total_shop_target), 2) as view_assigned_target,
	   round(sum(es.total_shop_target) - sum(v.total_shop_target), 2) as assigned_target_difference
from expected_shop_summary es
full outer join analytics.vw_shop_allocation_summary v
on es.shop_code = v.shop_code;
-- Findings:
-- The consolidated shop-level reporting view
-- contains 832,881 records representing
-- 832,881 unique registered shops.
-- No duplicate, missing, blank or untrimmed
-- shop codes were identified.
-- Every registered shop contains exactly 17
-- product target records, resulting in
-- 14,158,977 underlying product records.
-- Of these records, 12,141,825 contain
-- populated targets and 2,017,152 contain
-- missing targets.
-- Populated product records consist of
-- 4,534,827 positive allocations and
-- 7,606,998 confirmed zero allocations.
-- The total assigned target of 19,241,719.01
-- reconciles with the underlying analytical
-- product target fact table.
-- The registered retail network consists of
-- 711,045 positive-target shops, 3,180
-- zero-target shops and 118,656 missing-target
-- shops.
-- No negative shop targets or missing target
-- status classifications were identified.
-- All shop-level product count reconciliation
-- identities were satisfied.
-- All derived allocation percentages and
-- average target calculations were consistent
-- with their underlying numerical components.
-- No invalid percentage ranges, inconsistent
-- percentage totals or incorrect allocation
-- status classifications were identified.
-- Geographical coordinates are available for
-- 719,817 shops, while 113,064 shops lack
-- both geographical coordinates.
-- No partial coordinate records or invalid
-- latitude and longitude values were identified.
-- Complete administrative geographical
-- information is available for 719,679 shops,
-- while 113,202 shops lack complete
-- administrative geographical information.
-- A total of 138 shops contain geographical
-- coordinates but lack complete administrative
-- geographical information.
-- No shops without geographical coordinates
-- contain complete administrative geographical
-- information.
-- No missing or incorrect geographical and
-- administrative status classifications were
-- identified.
-- Independent reconstruction of the expected
-- shop-level dataset reconciled with all
-- 832,881 reporting view records.
-- No shops were missing from either dataset.
-- No discrepancies were identified across
-- the 13 non-key shop dimension attributes,
-- five product count metrics or total
-- shop target values.
-- The expected and actual product record
-- totals both equal 14,158,977.
-- The expected and actual assigned target
-- totals both equal 19,241,719.01, resulting
-- in an aggregate target difference of 0.00.

-- Technical Implications:
-- The reporting view preserves the complete
-- registered retail network at its intended
-- shop-level granularity without introducing
-- duplicate records or excluding shops.
-- All underlying shop dimension attributes
-- and aggregated product target metrics
-- reconcile with their analytical sources.
-- NULL-safe comparisons confirm that missing
-- attribute values and missing target values
-- have been preserved during consolidation.
-- The distinction between positive, zero and
-- missing allocations remains consistent
-- throughout the reporting structure.
-- Derived allocation metrics have been
-- validated against their underlying counts
-- and target values at individual shop level.
-- Geographical coordinate completeness and
-- administrative geographical completeness
-- have been independently validated.
-- The reporting view establishes a consistent
-- and reusable source for shop-level
-- analytical reporting in Power BI.
-- Centralized metric definitions reduce
-- duplication of aggregation and classification
-- logic across subsequent reporting processes.
-- The validated shop-level granularity
-- supports reliable aggregation across
-- geographical and retail network attributes.
-- Numerical reconciliation establishes
-- consistency between the reporting view
-- and the underlying analytical data model.

-- Business Implications:
-- The validated reporting view provides a
-- reliable foundation for monitoring retail
-- network coverage, target allocation breadth
-- and shop-level allocation intensity.
-- Positive-target, zero-target and missing-target
-- shops can be distinguished consistently,
-- supporting separate commercial and data
-- quality investigation processes.
-- Retail network coverage and target allocation
-- can be evaluated across geographical areas,
-- shop types, shop importance classifications
-- and other available retail attributes.
-- The identification of 118,656 shops with
-- missing targets supports investigation into
-- target data completeness without incorrectly
-- treating these shops as confirmed zero
-- allocation locations.
-- The distinction between geographical
-- coordinate availability and administrative
-- geographical completeness supports more
-- accurate geographical reporting.
-- The 138 geocoded shops without complete
-- administrative information represent a
-- potential geographical enrichment opportunity.
-- Consistent reporting metrics support
-- comparative evaluation of retail segments
-- and geographical allocation patterns.
-- The consolidated view provides a validated
-- foundation for translating the preceding
-- SQL-based business analysis into interactive
-- Power BI reporting.

-- Analytical Limitations:
-- The reporting view represents target
-- allocations rather than actual sales,
-- revenue, demand or commercial performance.
-- Positive-target classifications indicate
-- assigned allocations and do not establish
-- actual commercial activity.
-- Zero-target classifications do not establish
-- unmet demand or commercially viable
-- expansion opportunities.
-- Missing targets cannot be interpreted as
-- confirmed zero allocations.
-- Geographical coordinate completeness and
-- valid numerical coordinate ranges do not
-- independently establish real-world
-- geographical accuracy.
-- Missing administrative geographical
-- information limits the completeness of
-- geographical segmentation.
-- The reporting view excludes unassigned
-- targets because these allocations cannot
-- be attributed to individual registered shops.
-- Shop-level aggregation does not retain
-- individual product-level allocation detail.
-- Product-specific analysis therefore requires
-- access to the underlying product target
-- fact table or an appropriate product-level
-- reporting structure.
-- Shop-level percentages and averages are
-- non-additive metrics and must not be summed
-- across reporting dimensions.
-- Aggregated Power BI measures must use
-- appropriate numerator and denominator
-- calculations to preserve analytical accuracy.
-- A standard PostgreSQL view does not store
-- materialized analytical results.
-- Reconciliation confirms consistency with
-- the analytical source tables but does not
-- independently establish the commercial
-- accuracy of the original source data.

-- 100. Create a consolidated product-level
-- analytical reporting view
-- Purpose: Consolidate product attributes,
-- retail network coverage, target allocation
-- breadth, assigned and unassigned targets
-- and product-level allocation metrics into
-- a reusable reporting view for Power BI.
create or replace view analytics.vw_product_allocation_summary as
with product_target_summary as (
select product_id,
	   count(shop_code) as total_shops,
	   count(*) filter (where target_value is not null) as populated_target_shops,
	   count(*) filter (where target_value > 0) as positive_target_shops,
	   count(*) filter (where target_value = 0) as zero_target_shops,
	   count(*) filter (where target_value is null) as missing_target_shops,
	   sum(target_value) as assigned_target
from analytics.fact_product_target
group by product_id)
select dp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   dp.sku_count,
	   coalesce(pt.total_shops, 0) as total_shops,
	   coalesce(pt.populated_target_shops, 0) as populated_target_shops,
	   coalesce(pt.positive_target_shops, 0) as positive_target_shops,
	   coalesce(pt.zero_target_shops, 0) as zero_target_shops,
	   coalesce(pt.missing_target_shops, 0) as missing_target_shops,
	   pt.assigned_target,
	   coalesce(ut.total_records, 0) as unassigned_records,
	   coalesce(ut.populated_targets, 0) as populated_unassigned_records,
	   coalesce(ut.positive_targets, 0) as positive_unassigned_records,
	   coalesce(ut.zero_targets, 0) as zero_unassigned_records,
	   coalesce(ut.missing_targets, 0) as missing_unassigned_records,
	   ut.total_unassigned_target as unassigned_target,
	   case when pt.assigned_target is null
		   	and ut.total_unassigned_target is null then null
		   	else coalesce(pt.assigned_target, 0) + coalesce(ut.total_unassigned_target, 0) end as overall_target,
	   100.0*pt.populated_target_shops/nullif(pt.total_shops, 0) as target_completeness_pct,
       100.0*pt.positive_target_shops/nullif(pt.total_shops, 0) as product_coverage_pct,
       100.0*pt.zero_target_shops/nullif(pt.total_shops, 0) as allocation_gap_pct,
       100.0*pt.missing_target_shops/nullif(pt.total_shops, 0) as missing_target_pct,
       100.0*ut.total_unassigned_target/nullif((case when pt.assigned_target is null
		   									and ut.total_unassigned_target is null then null
		   									else coalesce(pt.assigned_target, 0) 
		   								+ coalesce(ut.total_unassigned_target, 0) end), 0) as unassigned_target_pct,
       pt.assigned_target/nullif(pt.positive_target_shops, 0) as avg_target_per_positive_shop,
       pt.assigned_target/nullif(pt.total_shops, 0) as avg_target_per_registered_shop,
       case when pt.assigned_target > 0
       		  or ut.total_unassigned_target > 0 then 'Positive Target'
       		when pt.assigned_target is not null
       		  or ut.total_unassigned_target is not null then 'Zero Target'
       		else 'Missing Target' end as product_target_status       
from analytics.dim_product dp
left join product_target_summary pt
on dp.product_id = pt.product_id
left join analytics.fact_unassigned_target ut
on dp.product_id = ut.product_id;
-- Findings:
-- A consolidated product-level analytical
-- reporting view was created containing
-- 24 product records and 26 columns.
-- The reporting structure incorporates
-- product attributes, assigned target
-- metrics, unassigned target metrics,
-- consolidated allocation metrics and
-- product target status classifications.
-- All 24 products are retained within
-- the reporting structure, including
-- products without corresponding target
-- records.
-- Assigned and unassigned target metrics
-- are maintained separately while also
-- contributing to consolidated overall
-- target calculations.
-- Products without corresponding target
-- records retain zero record counts and
-- NULL target values.
-- Derived allocation percentages and
-- average target calculations distinguish
-- unavailable metrics from confirmed
-- zero allocations.

-- Technical Implications:
-- Product-level granularity is established
-- through aggregation of the assigned
-- product target fact table by product ID.
-- The product dimension serves as the
-- primary reporting source to preserve
-- the complete product portfolio.
-- LEFT JOIN operations consolidate assigned
-- and unassigned target information without
-- excluding products lacking target records.
-- COALESCE is applied selectively to record
-- counts while preserving NULL target values.
-- Conditional overall target calculations
-- accommodate products containing assigned
-- targets, unassigned targets or both.
-- NULLIF prevents division by zero while
-- preserving undefined analytical metrics.
-- Numerical precision is retained throughout
-- the reporting structure without premature
-- rounding of calculated metrics.
-- Centralized allocation calculations and
-- status classifications establish consistent
-- metric definitions for subsequent reporting.
-- The product-level reporting view complements
-- the consolidated shop-level reporting view
-- and supports the existing analytical
-- data model.

-- Business Implications:
-- The consolidated reporting structure
-- supports comparative analysis across
-- products, brands and product types.
-- Assigned and unassigned target metrics
-- provide visibility into the distribution
-- and attribution of planned allocations.
-- Product coverage and allocation gap
-- metrics support investigation of retail
-- distribution patterns across the
-- registered shop network.
-- Target completeness metrics support
-- identification of product-level target
-- data availability and potential data
-- quality concerns.
-- Average target metrics provide measures
-- of allocation intensity across registered
-- shops and positive-target shops.
-- Product target classifications distinguish
-- positive allocations, confirmed zero
-- allocations and missing target information.
-- Retention of the complete product portfolio
-- supports investigation of products without
-- corresponding target records.
-- The consolidated reporting structure
-- provides a foundation for product portfolio,
-- brand and product type reporting in Power BI.

-- Analytical Limitations:
-- Target allocations represent planned
-- distribution rather than actual sales,
-- revenue, demand or commercial performance.
-- Product coverage percentages measure
-- positive target allocations rather than
-- confirmed physical product availability.
-- Zero target allocations do not independently
-- establish unmet demand or commercially
-- viable distribution opportunities.
-- Products without target records cannot
-- automatically be classified as inactive,
-- discontinued or commercially unsuccessful.
-- Product eligibility and lifecycle information
-- are not available within the reporting structure.
-- Unassigned targets cannot be attributed
-- to individual shops or geographical areas.
-- Overall target calculations incorporate
-- available target components and may not
-- represent complete allocations when one
-- component contains missing information.
-- Product-level aggregation does not retain
-- individual shop or geographical allocation details.
-- Product-specific geographical and retail
-- segmentation analysis requires access
-- to the underlying analytical fact table.
-- Product-level shop counts represent
-- product-shop relationships and cannot
-- be summed to determine unique shops
-- across multiple products.
-- Derived percentages and averages are
-- non-additive metrics and require appropriate
-- numerator and denominator calculations
-- when aggregated across brands, product
-- types or the complete product portfolio.

-- 101. Validate the consolidated product-level
-- analytical reporting view
-- Purpose: Verify structural integrity,
-- numerical accuracy, allocation metric
-- consistency, target status classifications
-- and reconciliation with the underlying
-- analytical tables before integration
-- into Power BI.
-- Part A: Validate product-level granularity,
-- product portfolio completeness and aggregate
-- assigned and unassigned target metrics.
select count(*) as total_records,
	   count(distinct product_id) as unique_products,
	   count(product_id) - count(distinct product_id) as duplicate_product_ids,
	   count(*) filter (where product_id is null) as missing_product_ids,
	   count(*) filter (where product_name is null) as missing_product_names,
	   count(*) filter (where brand is null) as missing_brands,
	   count(*) filter (where type is null) as missing_product_types,
	   sum(sku_count) as total_skus,
	   count(*) filter (where sku_count is null or sku_count <= 0) as invalid_sku_counts,
	   count(*) filter (where total_shops > 0) as products_with_assigned_records,
	   count(*) filter (where total_shops = 0) as products_without_assigned_records,
	   count(*) filter (where unassigned_records > 0) as products_with_unassigned_records,
	   count(*) filter (where unassigned_records = 0) as products_without_unassigned_records,
	   count(*) filter (where total_shops not in (0, 832881)) as products_with_incorrect_shop_count,
	   count(*) filter (where unassigned_records not in (0, 20850)) as products_with_incorrect_unassigned_count,
	   sum(total_shops) as total_assigned_records,
	   sum(populated_target_shops) as populated_assigned_records,
	   sum(positive_target_shops) as positive_assigned_records,
	   sum(zero_target_shops) as zero_assigned_records,
	   sum(missing_target_shops) as missing_assigned_records,
	   round(sum(assigned_target), 2) as total_assigned_target,
	   sum(unassigned_records) as total_unassigned_records,
	   sum(populated_unassigned_records) as populated_unassigned_records,
	   sum(positive_unassigned_records) as positive_unassigned_records,
	   sum(zero_unassigned_records) as zero_unassigned_records,
	   sum(missing_unassigned_records) as missing_unassigned_records,
	   round(sum(unassigned_target), 2) as total_unassigned_target,
	   round(sum(overall_target), 2) as overall_target,
	   round(sum(overall_target) - (sum(assigned_target) + sum(unassigned_target)), 2) as overall_target_difference,
	   count(*) filter (where product_target_status = 'Positive Target') as positive_target_products,
	   count(*) filter (where product_target_status = 'Zero Target') as zero_target_products,
	   count(*) filter (where product_target_status = 'Missing Target') as missing_target_products,
	   count(*) filter (where product_target_status is null) as missing_target_status,
	   count(*) filter (where assigned_target < 0
	   					or unassigned_target < 0
	   					or overall_target < 0) as negative_product_targets
from analytics.vw_product_allocation_summary;
-- Part B: Validate product-level allocation
-- metric consistency, derived calculations,
-- NULL preservation and target status
-- classification accuracy.
select count(*) filter (where total_shops != populated_target_shops + missing_target_shops)
																as inconsistent_assigned_record_counts,
	   count(*) filter (where populated_target_shops != positive_target_shops + zero_target_shops)
																as inconsistent_populated_assigned_counts,
	   count(*) filter (where unassigned_records != populated_unassigned_records + missing_unassigned_records)
																as inconsistent_unassigned_record_counts,
	   count(*) filter (where populated_unassigned_records != positive_unassigned_records + zero_unassigned_records)
																as inconsistent_populated_unassigned_counts,
	   count(*) filter (where total_shops < 0
	   					or populated_target_shops < 0
	   					or positive_target_shops < 0
	   					or zero_target_shops < 0
	   					or missing_target_shops < 0
	   					or unassigned_records < 0
	   					or populated_unassigned_records < 0
	   					or positive_unassigned_records < 0
	   					or zero_unassigned_records < 0
	   					or missing_unassigned_records < 0) as negative_record_counts,
	   count(*) filter (where (case when assigned_target is null
		   	and unassigned_target is null then null
		   	else coalesce(assigned_target, 0) + coalesce(unassigned_target, 0) end) 
		   							is distinct from overall_target) as incorrect_overall_target,
	   count(*) filter (where 100.0*populated_target_shops/nullif(total_shops, 0) 
	   								is distinct from target_completeness_pct) as incorrect_target_completeness_pct,
       count(*) filter (where 100.0*positive_target_shops/nullif(total_shops, 0) 
       								is distinct from product_coverage_pct) as incorrect_product_coverage_pct,
       count(*) filter (where 100.0*zero_target_shops/nullif(total_shops, 0)
       								is distinct from allocation_gap_pct) as incorrect_allocation_gap_pct,
       count(*) filter (where 100.0*missing_target_shops/nullif(total_shops, 0)
       								is distinct from missing_target_pct) as incorrect_missing_target_pct,
       count(*) filter (where 100.0*unassigned_target/nullif(overall_target, 0) 
		   							is distinct from unassigned_target_pct) as incorrect_unassigned_target_pct,
       count(*) filter (where assigned_target/nullif(positive_target_shops, 0)
       								is distinct from avg_target_per_positive_shop
       																) as incorrect_avg_target_per_positive_shop,
       count(*) filter (where assigned_target/nullif(total_shops, 0)
       								is distinct from avg_target_per_registered_shop
       																) as incorrect_avg_target_per_registered_shop,
       count(*) filter (where target_completeness_pct not between 0 and 100
	   					or product_coverage_pct not between 0 and 100
	   					or allocation_gap_pct not between 0 and 100
	   					or missing_target_pct not between 0 and 100
	   					or unassigned_target_pct not between 0 and 100
	   													) as invalid_percentage_ranges,
	   count(*) filter (where abs(target_completeness_pct
	   					- (product_coverage_pct + allocation_gap_pct)) > 0.000001
	   													) as inconsistent_completeness_pct,
	   count(*) filter (where abs(100.0 - (product_coverage_pct + allocation_gap_pct
	   										+ missing_target_pct)) > 0.000001
	   													) as inconsistent_total_percentage,
	   count(*) filter (where (populated_target_shops = 0
	   							and assigned_target is not null)
	   						or (populated_target_shops > 0
	   							and assigned_target is null)) as incorrect_assigned_target_null_handling,
	   count(*) filter (where (populated_unassigned_records = 0
	   							and unassigned_target is not null)
	   						or (populated_unassigned_records > 0
	   							and unassigned_target is null)) as incorrect_unassigned_target_null_handling,
	   count(*) filter (where (total_shops = 0
	   							and unassigned_records = 0
	   							and (assigned_target is not null
	   								or unassigned_target is not null
	   								or overall_target is not null
	   								or target_completeness_pct is not null
	   								or product_coverage_pct is not null
	   								or allocation_gap_pct is not null
	   								or missing_target_pct is not null
	   								or unassigned_target_pct is not null
	   								or avg_target_per_positive_shop is not null
	   								or avg_target_per_registered_shop is not null))
	   																	) as incorrect_missing_product_metrics,
	   count(*) filter (where product_target_status = 'Positive Target'
	   					and (overall_target <= 0
	   						or overall_target is null)) as incorrect_positive_target_status,
	   count(*) filter (where product_target_status = 'Zero Target'
	   					and overall_target is distinct from 0) as incorrect_zero_target_status,
	   count(*) filter (where product_target_status = 'Missing Target'
	   					and (assigned_target is not null
	   						or unassigned_target  is not null)) as incorrect_missing_target_status,
	   count(*) filter (where (case
       							when assigned_target > 0 
       							or unassigned_target > 0 then 'Positive Target'
       							when assigned_target is not null 
       							or unassigned_target is not null then 'Zero Target'
       						  else 'Missing Target'
                             end) is distinct from product_target_status) as incorrect_status_classification
from analytics.vw_product_allocation_summary;
-- Part C: Reconcile the consolidated
-- product-level reporting view with the
-- underlying product dimension, assigned
-- product target fact table and unassigned
-- target fact table to verify complete
-- record, attribute and target preservation.
with expected_product_targets as (
select product_id,
	   count(shop_code) as total_shops,
	   count(*) filter (where target_value is not null) as populated_target_shops,
	   count(*) filter (where target_value > 0) as positive_target_shops,
	   count(*) filter (where target_value = 0) as zero_target_shops,
	   count(*) filter (where target_value is null) as missing_target_shops,
	   sum(target_value) as assigned_target
from analytics.fact_product_target
group by product_id)
, expected_product_summary as (
select dp.product_id,
	   dp.product_name,
	   dp.brand,
	   dp.type,
	   dp.sku_count,
	   coalesce(et.total_shops, 0) as total_shops,
	   coalesce(et.populated_target_shops, 0) as populated_target_shops,
	   coalesce(et.positive_target_shops, 0) as positive_target_shops,
	   coalesce(et.zero_target_shops, 0) as zero_target_shops,
	   coalesce(et.missing_target_shops, 0) as missing_target_shops,
	   et.assigned_target,
	   coalesce(ut.total_records, 0) as unassigned_records,
	   coalesce(ut.populated_targets, 0) as populated_unassigned_records,
	   coalesce(ut.positive_targets, 0) as positive_unassigned_records,
	   coalesce(ut.zero_targets, 0) as zero_unassigned_records,
	   coalesce(ut.missing_targets, 0) as missing_unassigned_records,
	   ut.total_unassigned_target as unassigned_target
from analytics.dim_product dp
left join expected_product_targets et
on dp.product_id = et.product_id
left join analytics.fact_unassigned_target ut
on dp.product_id = ut.product_id)
select count(*) filter (where es.product_id is not null and v.product_id is not null) as matched_products,
	   count(*) filter (where es.product_id is not null and v.product_id is null) as missing_from_view,
	   count(*) filter (where es.product_id is null and v.product_id is not null) as missing_from_expected,
	   count(*) filter (where (es.product_id is not null and v.product_id is not null)
	   					 and (es.product_name is distinct from v.product_name
	                       or es.brand is distinct from v.brand
	   					   or es.type is distinct from v.type
	   	                   or es.sku_count is distinct from v.sku_count)) as mismatched_product_attributes,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.total_shops is distinct from v.total_shops) as mismatched_total_shops,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.populated_target_shops is distinct from v.populated_target_shops
	   					 											   ) as mismatched_populated_target_shops,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.positive_target_shops is distinct from v.positive_target_shops
	   					 											   ) as mismatched_positive_target_shops,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.zero_target_shops is distinct from v.zero_target_shops
	   					 											   ) as mismatched_zero_target_shops,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.missing_target_shops is distinct from v.missing_target_shops
	   					 											   ) as mismatched_missing_target_shops,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.assigned_target is distinct from v.assigned_target
	   					 											   ) as mismatched_assigned_target,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.unassigned_records is distinct from v.unassigned_records)
	   					 														as mismatched_unassigned_records,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.populated_unassigned_records is distinct from v.populated_unassigned_records
	   					 											   ) as mismatched_populated_unassigned_records,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.positive_unassigned_records is distinct from v.positive_unassigned_records
	   					 											   ) as mismatched_positive_unassigned_records,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.zero_unassigned_records is distinct from v.zero_unassigned_records
	   					 											   ) as mismatched_zero_unassigned_records,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.missing_unassigned_records is distinct from v.missing_unassigned_records
	   					 											   ) as mismatched_missing_unassigned_records,
	   count(*) filter (where es.product_id is not null and v.product_id is not null
	   					 and es.unassigned_target is distinct from v.unassigned_target
	   					 											   ) as mismatched_unassigned_target,
	   sum(es.total_shops) as expected_assigned_records,
	   sum(v.total_shops) as view_assigned_records,
	   sum(es.unassigned_records) as expected_unassigned_records,
	   sum(v.unassigned_records) as view_unassigned_records,
	   round(sum(es.assigned_target), 2) as expected_assigned_target,
	   round(sum(v.assigned_target), 2) as view_assigned_target,
	   round(sum(es.assigned_target) - sum(v.assigned_target), 2) as assigned_target_difference,
	   round(sum(es.unassigned_target), 2) as expected_unassigned_target,
	   round(sum(v.unassigned_target), 2) as view_unassigned_target,
	   round(sum(es.unassigned_target) - sum(v.unassigned_target), 2) as unassigned_target_difference
from expected_product_summary es
full outer join analytics.vw_product_allocation_summary v
on es.product_id = v.product_id;
-- Findings:
-- The consolidated product-level reporting view contains
-- 24 unique products representing 42 SKUs, with no
-- duplicate product identifiers, missing identifiers or
-- missing essential product attributes.
-- Of the 24 registered products, 17 have corresponding
-- assigned and unassigned target records, while seven
-- have no corresponding target records in either fact
-- table. All 17 products with target records have
-- positive overall target allocations.
-- The view preserves 14,158,977 assigned product-shop
-- records, comprising 12,141,825 populated target records
-- and 2,017,152 missing target records. The populated
-- records consist of 4,534,827 positive target records
-- and 7,606,998 zero target records.
-- The view also preserves 354,450 unassigned product
-- target records, all of which contain populated target
-- values. These comprise 103,649 positive target records
-- and 250,801 zero target records.
-- Total assigned targets amount to 19,241,719.01,
-- while total unassigned targets amount to 254,788.45,
-- producing a combined overall target of 19,496,507.46.
-- Unassigned targets represent approximately 1.31%
-- of the combined overall target.
-- All record count identities, target calculations,
-- allocation percentages, average target calculations
-- and product target status classifications are
-- internally consistent.
-- Products without corresponding target records retain
-- zero record counts, NULL target values, NULL derived
-- percentages and NULL average target metrics.
-- Independent reconciliation with the underlying
-- analytical tables identified no missing products,
-- mismatched product attributes, inconsistent record
-- counts or discrepancies in assigned and unassigned
-- target values. All 24 products were successfully
-- matched between the reconstructed dataset and the
-- consolidated reporting view.

-- Technical Implications:
-- The product-level reporting view maintains a consistent
-- granularity of one record per registered product,
-- supporting reliable product-level aggregation and
-- integration into downstream reporting environments.
-- The LEFT JOIN methodology preserves the complete
-- product portfolio regardless of target availability,
-- preventing products without target records from
-- being excluded from analytical reporting.
-- Selective application of COALESCE ensures that absent
-- record counts are represented as zero while missing
-- target values retain their original NULL semantics.
-- This distinction prevents unavailable target data
-- from being incorrectly interpreted as confirmed
-- zero target allocations.
-- The use of NULLIF protects derived calculations from
-- division-by-zero errors while preserving undefined
-- analytical results where valid denominators do not
-- exist.
-- NULL-safe comparisons using IS DISTINCT FROM ensure
-- that discrepancies involving missing values are
-- detected during source reconciliation.
-- Maintaining unrounded intermediate calculations
-- preserves numerical precision and supports accurate
-- downstream aggregation, with rounding applied only
-- where appropriate for final presentation.
-- Independent reconstruction of product-level metrics
-- from the underlying analytical tables confirms that
-- the reporting view preserves source attributes,
-- record counts and target allocations without
-- introducing additional duplication or data loss.
-- The separation of assigned and unassigned targets
-- maintains the distinction between shop-linked
-- allocation records and allocations that cannot
-- currently be attributed to registered retail shops.
-- The consolidated view provides a reusable and
-- consistent product-level reporting structure for
-- subsequent Power BI integration.

-- Business Implications:
-- Preservation of the complete 24-product portfolio
-- enables management to distinguish products with
-- established target allocations from products without
-- corresponding allocation records.
-- The seven products without target records represent
-- approximately 29.17% of the registered product
-- portfolio and warrant further investigation into
-- product eligibility, lifecycle status, distribution
-- strategy and target planning completeness.
-- Their absence from the target fact tables should
-- not automatically be interpreted as evidence of
-- discontinued products or commercial inactivity.
-- Approximately 32.03% of assigned product-shop
-- records contain positive targets, while 53.73%
-- contain confirmed zero targets and 14.25% contain
-- missing target values, subject to rounding.
-- Distinguishing these allocation categories enables
-- management to investigate limited allocation
-- coverage separately from target data completeness.
-- Product-level allocation coverage and average target
-- metrics provide complementary perspectives on the
-- breadth and depth of planned retail distribution.
-- Products with broad allocation coverage may require
-- different management attention from products with
-- concentrated but comparatively intensive allocations.
-- The separate identification of 254,788.45 in
-- unassigned targets provides visibility into target
-- allocations that cannot currently be linked to
-- registered retail shops.
-- Although unassigned targets represent approximately
-- 1.31% of the combined overall target, their unresolved
-- shop attribution limits geographical, channel and
-- individual retail performance analysis.
-- Reliable reconciliation of assigned, unassigned and
-- overall target values establishes a consistent
-- numerical foundation for executive reporting,
-- product portfolio analysis, allocation monitoring
-- and strategic distribution investigations.
-- The validated product-level reporting structure
-- reduces the risk of inconsistent target figures
-- across dashboards and management reports.

-- Analytical Limitations:
-- The reporting view represents planned target
-- allocations rather than actual sales, revenue,
-- profitability, customer demand or distribution
-- performance.
-- Positive target allocations indicate planned product
-- allocation and do not independently establish
-- commercial activity or successful distribution.
-- Confirmed zero targets do not necessarily represent
-- unmet demand, distribution failures or commercially
-- viable expansion opportunities. Product eligibility,
-- retail suitability and strategic allocation decisions
-- must be considered before interpreting zero targets
-- as actionable business opportunities.
-- Missing target values cannot be interpreted as
-- confirmed zero allocations or evidence of product
-- inactivity without additional business information.
-- The product coverage percentages use the complete
-- registered shop population represented in the
-- assigned product target records rather than only
-- shops with positive overall target allocations.
-- Consequently, these percentages differ conceptually
-- from the active-shop coverage metrics developed
-- during the preceding allocation gap analysis.
-- Product-level shop counts represent product-shop
-- relationships. Summing these counts across products
-- does not produce a distinct national shop count.
-- Derived percentages and average target metrics are
-- non-additive measures and should not be summed or
-- indiscriminately averaged across products.
-- Aggregated reporting measures should be reconstructed
-- using the appropriate underlying numerators and
-- denominators to preserve their intended analytical meaning.
-- The product-level reporting granularity does not
-- support direct analysis of individual shop,
-- geographical or retail segment allocation patterns.
-- Such analysis requires the underlying product-shop
-- fact table and relevant dimension attributes.
-- Unassigned target records cannot be attributed to
-- individual shops, geographical locations or retail
-- segments using the available analytical structure.
-- The absence of historical target periods prevents
-- assessment of allocation trends, seasonality,
-- growth patterns or changes in distribution strategy over time.
-- Successful structural and numerical reconciliation
-- establishes consistency with the underlying
-- analytical tables but does not independently
-- establish the commercial accuracy, completeness
-- or operational suitability of the original source
-- target allocations.

-- 102. Create a consolidated executive-level
-- analytical reporting view
-- Purpose: Consolidate national-level product
-- portfolio metrics, retail network coverage,
-- geographical completeness, target allocation
-- metrics and assigned and unassigned target
-- values into a reusable executive reporting
-- view for Power BI.
create or replace view analytics.vw_executive_summary as
with product_summary as (
select count(product_id) as total_products,
	   sum(sku_count) as total_skus,
	   count(distinct brand) as total_brands,
	   count(distinct type) as total_product_types,
	   count(*) filter (where product_target_status = 'Positive Target') as products_with_positive_targets,
	   count(*) filter (where product_target_status = 'Zero Target') as products_with_zero_targets,
	   count(*) filter (where product_target_status = 'Missing Target') as products_with_missing_targets,
	   sum(unassigned_records) as total_unassigned_records,
	   sum(populated_unassigned_records) as populated_unassigned_records,
	   sum(positive_unassigned_records) as positive_unassigned_records,
	   sum(zero_unassigned_records) as zero_unassigned_records,
	   sum(missing_unassigned_records) as missing_unassigned_records,
	   sum(unassigned_target) as unassigned_target
from analytics.vw_product_allocation_summary)
, shop_summary as (
select count(shop_code) as total_shops,
	   count(distinct division) as total_divisions,
	   count(distinct zila) as total_zilas,
	   count(*) filter (where geographical_status = 'Geocoded') as geocoded_shops,
	   count(*) filter (where geographical_status = 'Not Geocoded') as non_geocoded_shops,
	   count(*) filter (where administrative_geography_status = 'Complete Administrative Geography') 
	   																as complete_administrative_geography_shops,
	   count(*) filter (where administrative_geography_status = 'Incomplete Administrative Geography') 
	   																as incomplete_administrative_geography_shops,
	   count(*) filter (where shop_target_status = 'Positive Target') as positive_target_shops,
	   count(*) filter (where shop_target_status = 'Zero Target') as zero_target_shops,
	   count(*) filter (where shop_target_status = 'Missing Target') as missing_target_shops,
	   sum(total_products) as total_assigned_records,
	   sum(populated_products) as populated_assigned_records,
	   sum(positive_products) as positive_assigned_records,
	   sum(zero_target_products) as zero_assigned_records,
	   sum(missing_target_products) as missing_assigned_records,
	   sum(total_shop_target) as assigned_target	   
from analytics.vw_shop_allocation_summary)
select p.total_products,
	   p.total_skus,
	   p.total_brands,
	   p.total_product_types,
	   p.products_with_positive_targets,
	   p.products_with_zero_targets,
	   p.products_with_missing_targets,
	   100.0*p.products_with_positive_targets/nullif(p.total_products, 0) as product_target_coverage_pct,
	   s.total_shops,
	   s.total_divisions,
	   s.total_zilas,
	   s.geocoded_shops,
	   s.non_geocoded_shops,
	   100.0*s.geocoded_shops/nullif(s.total_shops, 0) as geographical_coverage_pct,
	   s.complete_administrative_geography_shops,
	   s.incomplete_administrative_geography_shops,
	   100.0*s.complete_administrative_geography_shops/nullif(s.total_shops, 0)
	   													    as administrative_geography_coverage_pct,
	   s.positive_target_shops,
	   s.zero_target_shops,
	   s.missing_target_shops,
	   s.positive_target_shops + s.zero_target_shops as populated_target_shops,
	   100.0*(s.positive_target_shops + s.zero_target_shops)/nullif(s.total_shops, 0)
	   													    as shop_target_completeness_pct,
	   100.0*s.positive_target_shops/nullif(s.total_shops, 0) as shop_target_coverage_pct,
	   100.0*s.zero_target_shops/nullif(s.total_shops, 0) as shop_zero_target_pct,
	   100.0*s.missing_target_shops/nullif(s.total_shops, 0) as shop_missing_target_pct,
	   s.total_assigned_records,
	   s.populated_assigned_records,
	   s.positive_assigned_records,
	   s.zero_assigned_records,
	   s.missing_assigned_records,
	   100.0*s.populated_assigned_records/nullif(s.total_assigned_records, 0)
	   													    as assigned_target_completeness_pct,
	   100.0*s.positive_assigned_records/nullif(s.total_assigned_records, 0) as assigned_allocation_coverage_pct,
	   100.0*s.zero_assigned_records/nullif(s.total_assigned_records, 0) as assigned_allocation_gap_pct,
	   100.0*s.missing_assigned_records/nullif(s.total_assigned_records, 0) as assigned_missing_target_pct,
	   p.total_unassigned_records,
	   p.populated_unassigned_records,
	   p.positive_unassigned_records,
	   p.zero_unassigned_records,
	   p.missing_unassigned_records,
	   s.assigned_target,
	   p.unassigned_target,
	   case when s.assigned_target is null and p.unassigned_target is null then null
	   else coalesce(s.assigned_target, 0) + coalesce(p.unassigned_target, 0) end as overall_target,
	   100.0*s.assigned_target/nullif((case when s.assigned_target is null and p.unassigned_target is null then null
	   									else coalesce(s.assigned_target, 0) + coalesce(p.unassigned_target, 0) end)
	   																		, 0) as assigned_target_pct,
	   100.0*p.unassigned_target/nullif((case when s.assigned_target is null and p.unassigned_target is null then null
	   									  else coalesce(s.assigned_target, 0) + coalesce(p.unassigned_target, 0) end)
	   									  									, 0) as unassigned_target_pct,
	   s.assigned_target/nullif(s.total_shops, 0) as avg_target_per_registered_shop,
	   s.assigned_target/nullif(s.positive_target_shops, 0) as avg_target_per_positive_shop,
	   s.positive_assigned_records::numeric/nullif(s.positive_target_shops, 0) 
	   												as avg_positive_products_per_positive_shop,
	   s.assigned_target/nullif(s.positive_assigned_records, 0) as avg_target_per_positive_assigned_record	   
from product_summary p
cross join shop_summary s;
-- Findings:
-- The consolidated executive-level reporting view
-- contains one record and 48 analytical metrics,
-- providing a comprehensive national-level overview
-- of the product portfolio, retail network, geographical
-- coverage and target allocation structure.
-- The registered product portfolio comprises 24
-- products, 42 SKUs, five brands and nine product
-- types. Seventeen products have positive overall
-- target allocations, while seven have no corresponding
-- target records, resulting in product target coverage
-- of approximately 70.83%.
-- The registered retail network comprises 832,881
-- shops across eight identified administrative
-- divisions and 64 identified districts.
-- Geographical coordinates are available for 719,817
-- shops, representing approximately 86.42% of the
-- registered retail network. Complete administrative
-- geography is available for 719,679 shops,
-- representing approximately 86.41% of the network.
-- The difference of 138 shops reflects records with
-- geographical coordinates but incomplete administrative
-- geography information.
-- Of the registered shops, 711,045 have positive
-- overall target allocations, 3,180 have confirmed
-- zero target allocations and 118,656 have missing
-- target allocations.
-- Shop target completeness amounts to approximately
-- 85.75%, while positive shop target coverage amounts
-- to approximately 85.37%.
-- The assigned target dataset contains 14,158,977
-- product-shop records, of which 12,141,825 contain
-- populated target values.
-- Positive target allocations account for 4,534,827
-- records, representing approximately 32.03% of
-- assigned product-shop relationships.
-- Confirmed zero target allocations account for
-- 7,606,998 records, representing approximately
-- 53.73% of assigned product-shop relationships.
-- The remaining 2,017,152 records contain missing
-- target values, representing approximately 14.25%
-- of assigned product-shop relationships.
-- The unassigned target dataset contains 354,450
-- records, all of which contain populated target
-- values. These comprise 103,649 positive target
-- records and 250,801 confirmed zero target records.
-- Total assigned targets amount to 19,241,719.01,
-- while total unassigned targets amount to 254,788.45,
-- resulting in a combined overall target allocation
-- of 19,496,507.46.
-- Assigned targets represent approximately 98.69%
-- of the combined overall target, while unassigned
-- targets represent approximately 1.31%.
-- Average assigned target allocation amounts to
-- approximately 23.10 per registered shop and
-- 27.06 per shop with positive target allocations.
-- Shops with positive target allocations have an
-- average of approximately 6.38 positively allocated
-- products, while the average target per positive
-- assigned product-shop record amounts to 4.24.

-- Technical Implications:
-- The executive-level reporting view consolidates
-- metrics from the previously established shop-level
-- and product-level analytical reporting views,
-- maintaining consistency across reporting granularities.
-- Independent aggregation of the product portfolio
-- and retail network prevents duplication of product
-- attributes, shop records and target values that
-- could arise from joining datasets with different
-- analytical granularities before aggregation.
-- The CROSS JOIN combines two single-row aggregate
-- datasets into one consolidated national-level
-- reporting record without introducing additional
-- record duplication.
-- Conditional aggregation based on established target
-- status classifications ensures consistent treatment
-- of positive, zero and missing target allocations
-- across product-level, shop-level and executive-level
-- reporting structures.
-- National-level percentages are calculated directly
-- from aggregated numerators and denominators rather
-- than averaging previously calculated product-level
-- or shop-level percentages.
-- This methodology preserves the intended weighting
-- of coverage, completeness and allocation metrics.
-- The use of NULLIF prevents division-by-zero errors,
-- while explicit numerical casting ensures fractional
-- precision in average product allocation calculations.
-- Conditional COALESCE logic preserves the distinction
-- between missing target values and confirmed zero
-- target allocations when calculating overall targets.
-- The separation of assigned and unassigned target
-- components prevents unresolved shop attribution
-- from being obscured within consolidated target totals.
-- Maintaining unrounded numerical values supports
-- consistent downstream reporting and allows final
-- presentation precision to be controlled within
-- Power BI.
-- The single-row reporting structure provides a
-- reusable national-level reference dataset for
-- executive KPI reporting and reconciliation with
-- interactive analytical measures.

-- Business Implications:
-- The consolidated executive reporting structure
-- provides management with a unified overview of
-- national product portfolio coverage, retail network
-- reach, geographical completeness and planned
-- distribution target allocations.
-- The difference between product target coverage
-- of 70.83% and shop target coverage of 85.37%
-- highlights the distinction between portfolio-level
-- allocation availability and retail network-level
-- allocation reach.
-- Although approximately 85.37% of registered shops
-- have positive overall target allocations, only
-- approximately 32.03% of assigned product-shop
-- relationships contain positive target values.
-- This indicates that broad retail network coverage
-- does not necessarily translate into broad allocation
-- coverage across individual products.
-- The average of 6.38 positively allocated products
-- per positive target shop provides an additional
-- measure of planned product allocation breadth
-- within the positively targeted retail network.
-- The substantial proportion of confirmed zero
-- product-shop target records provides a basis for
-- investigating product eligibility, retail suitability,
-- allocation concentration and potential distribution
-- coverage opportunities.
-- The approximately 14.25% of assigned records with
-- missing target values represents a separate target
-- data completeness concern that should not be
-- combined with confirmed zero target allocations.
-- Geographical and administrative coverage indicators
-- provide management with visibility into the proportion
-- of the retail network that can support location-based
-- reporting and distribution planning.
-- The separate identification of unassigned targets
-- enables management to monitor unresolved allocation
-- attribution without excluding these values from
-- national-level target reporting.
-- Allocation intensity metrics complement coverage
-- indicators by distinguishing the magnitude of
-- planned allocations from the breadth of product
-- and retail network participation.
-- The consolidated KPI structure establishes a
-- consistent national-level reference for executive
-- dashboards, strategic distribution reviews and
-- subsequent product, geographical and retail
-- segmentation analysis.

-- Analytical Limitations:
-- The executive-level metrics represent planned
-- target allocations rather than actual sales,
-- revenue, profitability, customer demand or
-- realized distribution performance.
-- Positive target allocations do not independently
-- establish actual commercial activity, successful
-- product distribution or target achievement.
-- Confirmed zero target allocations do not necessarily
-- represent unmet demand or commercially viable
-- expansion opportunities.
-- Missing target records and missing target values
-- cannot be interpreted as confirmed zero allocations
-- without additional business context.
-- National-level averages and percentages conceal
-- variations across products, geographical locations,
-- retail channels and shop importance classifications.
-- Consequently, executive-level indicators should
-- be interpreted alongside the more granular
-- analytical results developed in preceding sections.
-- Assigned product-shop record counts represent
-- individual product-shop relationships rather
-- than distinct registered retail shops.
-- Product target coverage, shop target coverage
-- and assigned allocation coverage use different
-- analytical denominators and should not be treated
-- as interchangeable performance indicators.
-- Geographical coordinate availability and complete
-- administrative geography do not independently
-- establish the positional accuracy or commercial
-- suitability of recorded retail locations.
-- Unassigned targets cannot be attributed to specific
-- shops, geographical locations or retail segments
-- using the available analytical structure.
-- The absence of historical target periods prevents
-- analysis of temporal trends, seasonality, growth
-- rates and changes in distribution strategy.
-- The single-row executive reporting view represents
-- the complete national dataset and cannot dynamically
-- recalculate its aggregated metrics in response to
-- product, geographical or retail segment filters
-- within Power BI.
-- Interactive filtered KPI calculations must therefore
-- be developed using appropriate measures based on
-- the underlying analytical fact and dimension tables.
-- The executive reporting view should serve as a
-- national-level reference and reconciliation
-- structure rather than a replacement for the
-- underlying analytical data model.

-- 103. Validate the consolidated executive-level
-- analytical reporting view
-- Purpose: Verify structural integrity, national-level
-- KPI consistency, derived metric accuracy and
-- reconciliation with the underlying analytical
-- reporting structures before Power BI integration.
-- Part A: Validate executive-level granularity,
-- product portfolio completeness, retail network
-- coverage and target allocation count consistency.
select count(*) as total_records,
	   count(*) filter (where num_nulls(total_products, total_skus, total_brands, total_product_types, 
	   					products_with_positive_targets, products_with_zero_targets, products_with_missing_targets,
	   					total_shops, total_divisions, total_zilas, geocoded_shops, non_geocoded_shops, 
	   					complete_administrative_geography_shops, incomplete_administrative_geography_shops, 
	   					positive_target_shops, zero_target_shops, missing_target_shops, populated_target_shops, 
	   					total_assigned_records, populated_assigned_records,	positive_assigned_records, 
	   					zero_assigned_records, missing_assigned_records, total_unassigned_records, 
	   			 		populated_unassigned_records, positive_unassigned_records, zero_unassigned_records, 
	   			 		missing_unassigned_records) > 0) as records_with_missing_count_metrics,
	   count(*) filter (where total_products < 0 or total_skus < 0 or total_brands < 0 or total_product_types < 0 or
	   					products_with_positive_targets < 0 or products_with_zero_targets < 0 or 
	   					products_with_missing_targets < 0 or total_shops < 0 or total_divisions < 0 or 
	   					total_zilas < 0 or geocoded_shops < 0 or non_geocoded_shops < 0 or 
	   					complete_administrative_geography_shops < 0 or incomplete_administrative_geography_shops < 0
	   					or positive_target_shops < 0 or zero_target_shops < 0 or missing_target_shops < 0 or
	   					populated_target_shops < 0 or total_assigned_records < 0 or populated_assigned_records < 0
	   					or positive_assigned_records < 0 or zero_assigned_records < 0 or missing_assigned_records < 0 
	   					or total_unassigned_records < 0 or populated_unassigned_records < 0 or 
	   					positive_unassigned_records < 0 or zero_unassigned_records < 0 or
	   					missing_unassigned_records < 0) as records_with_negative_count_metrics,
	   count(*) filter (where total_products != 
	   					products_with_positive_targets + products_with_zero_targets + products_with_missing_targets)
	   																				as inconsistent_product_counts,
	   count(*) filter (where total_skus < total_products) as invalid_sku_count,
	   count(*) filter (where total_brands > total_products) as invalid_brand_count,
	   count(*) filter (where total_product_types > total_products) as invalid_product_type_count,
	   count(*) filter (where total_shops != geocoded_shops + non_geocoded_shops) as inconsistent_geographical_counts,
	   count(*) filter (where total_shops != 
	   					complete_administrative_geography_shops + incomplete_administrative_geography_shops)
	   																as inconsistent_administrative_geography_counts,
	   count(*) filter (where complete_administrative_geography_shops > geocoded_shops)
	   																	as invalid_administrative_geography_counts,
	   count(*) filter (where total_shops != 
	   					positive_target_shops + zero_target_shops + missing_target_shops)
	   																			as inconsistent_shop_target_counts,
	   count(*) filter (where populated_target_shops != 
	   					positive_target_shops + zero_target_shops) as inconsistent_populated_shop_counts,
	   count(*) filter (where total_shops != 
	   					populated_target_shops + missing_target_shops) as inconsistent_total_shop_counts,
	   count(*) filter (where total_assigned_records != 
	   					populated_assigned_records + missing_assigned_records) 
	   																as inconsistent_assigned_record_counts,
	   count(*) filter (where populated_assigned_records != 
	   					positive_assigned_records + zero_assigned_records) as inconsistent_populated_assigned_counts,
	   count(*) filter (where total_assigned_records != 
	   					positive_assigned_records + zero_assigned_records + missing_assigned_records)
	   																as inconsistent_assigned_status_counts,
	   count(*) filter (where total_unassigned_records != 
	   					populated_unassigned_records + missing_unassigned_records) 
	   																as inconsistent_unassigned_record_counts,
	   count(*) filter (where populated_unassigned_records != 
	   					positive_unassigned_records + zero_unassigned_records) 
	   																as inconsistent_populated_unassigned_counts,
	   count(*) filter (where total_unassigned_records != 
	   					positive_unassigned_records + zero_unassigned_records + missing_unassigned_records)
	   																		as inconsistent_unassigned_status_counts,
	   count(*) filter (where ves.total_assigned_records != ves.total_shops*
	   					(select count(*) from analytics.vw_product_allocation_summary vpas where vpas.total_shops > 0)
	   														) as inconsistent_assigned_product_shop_relationships,
	   count(*) filter (where ves.missing_assigned_records != ves.missing_target_shops*
	   					(select count(*) from analytics.vw_product_allocation_summary vpas where vpas.total_shops > 0)
	   														) as inconsistent_missing_assigned_relationships,
	   count(*) filter (where positive_assigned_records < positive_target_shops) 
	   														  as invalid_positive_assigned_record_count,
	   count(*) filter (where populated_assigned_records < populated_target_shops) 
	   														  as invalid_populated_assigned_record_count	   
from analytics.vw_executive_summary ves;
-- Part B: Validate derived executive-level KPI
-- calculations, percentage consistency, target
-- reconciliation, allocation intensity metrics
-- and NULL preservation.
select count(*) filter (where 100.0*products_with_positive_targets/nullif(total_products, 0) 
						 is distinct from product_target_coverage_pct) as incorrect_product_target_coverage_pct,
	   count(*) filter (where 100.0*geocoded_shops/nullif(total_shops, 0) 
						 is distinct from geographical_coverage_pct) as incorrect_geographical_coverage_pct,
	   count(*) filter (where 100.0*complete_administrative_geography_shops/nullif(total_shops, 0) 
						 is distinct from administrative_geography_coverage_pct) 
						 										as incorrect_administrative_geography_coverage_pct,
	   count(*) filter (where 100.0*populated_target_shops/nullif(total_shops, 0)
	   					 is distinct from shop_target_completeness_pct) as incorrect_shop_target_completeness_pct,
	   count(*) filter (where 100.0*positive_target_shops/nullif(total_shops, 0) 
	   					 is distinct from shop_target_coverage_pct) as incorrect_shop_target_coverage_pct,
	   count(*) filter (where 100.0*zero_target_shops/nullif(total_shops, 0) 
	   					 is distinct from shop_zero_target_pct) as incorrect_shop_zero_target_pct,
	   count(*) filter (where 100.0*missing_target_shops/nullif(total_shops, 0) 
	   					 is distinct from shop_missing_target_pct) as incorrect_shop_missing_target_pct,
	   count(*) filter (where 100.0*populated_assigned_records/nullif(total_assigned_records, 0)
	   					 is distinct from assigned_target_completeness_pct) 
	   					 									as incorrect_assigned_target_completeness_pct,
	   count(*) filter (where 100.0*positive_assigned_records/nullif(total_assigned_records, 0)
	   				     is distinct from assigned_allocation_coverage_pct)
	   				     									as incorrect_assigned_allocation_coverage_pct,
	   count(*) filter (where 100.0*zero_assigned_records/nullif(total_assigned_records, 0) 
	   	                 is distinct from assigned_allocation_gap_pct) as incorrect_assigned_allocation_gap_pct,
	   count(*) filter (where 100.0*missing_assigned_records/nullif(total_assigned_records, 0) 
	   					 is distinct from assigned_missing_target_pct) as incorrect_assigned_missing_target_pct,
	   count(*) filter (where (case when assigned_target is null and unassigned_target is null then null
	   else coalesce(assigned_target, 0) + coalesce(unassigned_target, 0) end) is distinct from overall_target)
	   																	as incorrect_overall_target,
	   count(*) filter (where 100.0*assigned_target/nullif(overall_target, 0) 
	   					 is distinct from assigned_target_pct) as incorrect_assigned_target_pct,
	   count(*) filter (where 100.0*unassigned_target/nullif(overall_target, 0)
	   					 is distinct from unassigned_target_pct) as incorrect_unassigned_target_pct,
	   count(*) filter (where assigned_target/nullif(total_shops, 0) 
	   					 is distinct from avg_target_per_registered_shop) 
	   					 										  as incorrect_avg_target_per_registered_shop,
	   count(*) filter (where assigned_target/nullif(positive_target_shops, 0) 
	   					is distinct from avg_target_per_positive_shop) as incorrect_avg_target_per_positive_shop,
	   count(*) filter (where positive_assigned_records::numeric/nullif(positive_target_shops, 0) 
	   					is distinct from avg_positive_products_per_positive_shop) 
	   														as incorrect_avg_positive_products_per_positive_shop,
	   count(*) filter (where assigned_target/nullif(positive_assigned_records, 0) 
	   				    is distinct from avg_target_per_positive_assigned_record) 
	   				    									as incorrect_avg_target_per_positive_assigned_record,
	   count(*) filter (where product_target_coverage_pct not between 0 and 100
	   					or geographical_coverage_pct not between 0 and 100
	   					or administrative_geography_coverage_pct not between 0 and 100
	   					or shop_target_completeness_pct not between 0 and 100
	   					or shop_target_coverage_pct not between 0 and 100
	   					or shop_zero_target_pct not between 0 and 100
	   					or shop_missing_target_pct not between 0 and 100
	   					or assigned_target_completeness_pct not between 0 and 100
	   					or assigned_allocation_coverage_pct not between 0 and 100
	   					or assigned_allocation_gap_pct not between 0 and 100
	   					or assigned_missing_target_pct not between 0 and 100
	   					or assigned_target_pct not between 0 and 100
	   					or unassigned_target_pct not between 0 and 100
	   													) as invalid_percentage_ranges,
	   count(*) filter (where abs(shop_target_completeness_pct
	   					- (shop_target_coverage_pct + shop_zero_target_pct)
	   											) > 0.000001) as inconsistent_shop_completeness_pct,
	   count(*) filter (where abs(100.0
	   					- (shop_target_coverage_pct + shop_zero_target_pct + shop_missing_target_pct)
	   											) > 0.000001) as inconsistent_total_shop_percentage,
	   count(*) filter (where abs(assigned_target_completeness_pct
	   					- (assigned_allocation_coverage_pct + assigned_allocation_gap_pct)
	   											) > 0.000001) as inconsistent_assigned_completeness_pct,
	   count(*) filter (where abs(100.0
	   					- (assigned_allocation_coverage_pct + assigned_allocation_gap_pct
	   					+ assigned_missing_target_pct)) > 0.000001) as inconsistent_total_assigned_percentage,
	   count(*) filter (where abs(100.0
	   					- (assigned_target_pct + unassigned_target_pct)
	   											) > 0.000001) as inconsistent_target_contribution_pct,
	   count(*) filter (where assigned_target < 0
	   					or unassigned_target < 0
	   					or overall_target < 0) as negative_target_values,
	   count(*) filter (where (populated_assigned_records = 0
	   							and assigned_target is not null)
	   					 or (populated_assigned_records > 0
	   							and assigned_target is null)) as incorrect_assigned_target_null_handling,
	   count(*) filter (where (populated_unassigned_records = 0
	   							and unassigned_target is not null)
	   					 or (populated_unassigned_records > 0
	   							and unassigned_target is null)) as incorrect_unassigned_target_null_handling,
	   count(*) filter (where (assigned_target is null and unassigned_target is null
	   							and overall_target is not null)
	   					 or ((assigned_target is not null or unassigned_target is not null)
	   							and overall_target is null)) as incorrect_overall_target_null_handling,
	   count(*) filter (where (positive_assigned_records > 0
	   							and (assigned_target <= 0 or assigned_target is null))
	   							or (populated_assigned_records > 0
	   							and positive_assigned_records = 0 and assigned_target is distinct from 0)) as inconsistent_assigned_target_status,
	   count(*) filter (where (positive_unassigned_records > 0
	   							and (unassigned_target <= 0 or unassigned_target is null))
	   							or (populated_unassigned_records > 0
	   							and positive_unassigned_records = 0 and unassigned_target is distinct from 0)) as inconsistent_unassigned_target_status
from analytics.vw_executive_summary ves;
-- Part C: Independently reconcile executive-level
-- reporting metrics with the underlying analytical
-- dimension and fact tables to verify complete
-- portfolio, retail network, record count and
-- target value preservation.
with expected_product_summary as (
select count(product_id) as total_products,
	   sum(sku_count) as total_skus,
	   count(distinct brand) as total_brands,
	   count(distinct type) as total_product_types
from analytics.dim_product)
, expected_shop_summary as (
select count(shop_code) as total_shops,
	   count(distinct division) as total_divisions,
	   count(distinct zila) as total_zilas,
	   count(*) filter (where latitude is not null
	   					and longitude is not null) as geocoded_shops,
	   count(*) filter (where latitude is null
	   					or longitude is null) as non_geocoded_shops,
	   count(*) filter (where division is not null and zila is not null
	   					and upazila is not null) as complete_administrative_geography_shops,
	   count(*) filter (where division is null or zila is null
	   					or upazila is null) as incomplete_administrative_geography_shops
from analytics.dim_shop)
, expected_assigned_summary as (
select count(*) as total_assigned_records,
	   count(*) filter (where target_value is not null) as populated_assigned_records,
	   count(*) filter (where target_value > 0) as positive_assigned_records,
	   count(*) filter (where target_value = 0) as zero_assigned_records,
	   count(*) filter (where target_value is null) as missing_assigned_records,
	   sum(target_value) as assigned_target
from analytics.fact_product_target)
, expected_unassigned_summary as (
select sum(total_records) as total_unassigned_records,
	   sum(populated_targets) as populated_unassigned_records,
	   sum(positive_targets) as positive_unassigned_records,
	   sum(zero_targets) as zero_unassigned_records,
	   sum(missing_targets) as missing_unassigned_records,
	   sum(total_unassigned_target) as unassigned_target	   
from analytics.fact_unassigned_target)
, expected_shop_target_summary as (
select count(*) filter (where positive_products > 0) as positive_target_shops,
	   count(*) filter (where positive_products = 0 and populated_products > 0) as zero_target_shops,
	   count(*) filter (where populated_products = 0) as missing_target_shops,
	   count(*) filter (where populated_products > 0) as populated_target_shops
from (select shop_code,
	   count(*) filter (where target_value is not null) as populated_products,
	   count(*) filter (where target_value > 0) as positive_products
from analytics.fact_product_target
group by shop_code) as subquery)
select count(*) filter (where ep.total_products is distinct from v.total_products) as mismatched_total_products,
	   count(*) filter (where ep.total_skus is distinct from v.total_skus) as mismatched_total_skus,
	   count(*) filter (where ep.total_brands is distinct from v.total_brands) as mismatched_total_brands,
	   count(*) filter (where ep.total_product_types is distinct from v.total_product_types) as mismatched_total_product_types,
	   count(*) filter (where es.total_shops is distinct from v.total_shops) as mismatched_total_shops,
	   count(*) filter (where es.total_divisions is distinct from v.total_divisions) as mismatched_total_divisions,
	   count(*) filter (where es.total_zilas is distinct from v.total_zilas) as mismatched_total_zilas,
	   count(*) filter (where es.geocoded_shops is distinct from v.geocoded_shops) as mismatched_geocoded_shops,
	   count(*) filter (where es.non_geocoded_shops is distinct from v.non_geocoded_shops) as mismatched_non_geocoded_shops,
	   count(*) filter (where es.complete_administrative_geography_shops is distinct from v.complete_administrative_geography_shops) 
	   																								as mismatched_complete_administrative_geography_shops,
	   count(*) filter (where es.incomplete_administrative_geography_shops is distinct from v.incomplete_administrative_geography_shops) 
	   																								as mismatched_incomplete_administrative_geography_shops,
	   count(*) filter (where st.positive_target_shops is distinct from v.positive_target_shops) as mismatched_positive_target_shops,
	   count(*) filter (where st.zero_target_shops is distinct from v.zero_target_shops) as mismatched_zero_target_shops,
	   count(*) filter (where st.missing_target_shops is distinct from v.missing_target_shops) as mismatched_missing_target_shops,
	   count(*) filter (where st.populated_target_shops is distinct from v.populated_target_shops) as mismatched_populated_target_shops,
	   count(*) filter (where ea.total_assigned_records is distinct from v.total_assigned_records) as mismatched_total_assigned_records,
	   count(*) filter (where ea.populated_assigned_records is distinct from v.populated_assigned_records) as mismatched_populated_assigned_records,
	   count(*) filter (where ea.positive_assigned_records is distinct from v.positive_assigned_records) as mismatched_positive_assigned_records,
	   count(*) filter (where ea.zero_assigned_records is distinct from v.zero_assigned_records) as mismatched_zero_assigned_records,
	   count(*) filter (where ea.missing_assigned_records is distinct from v.missing_assigned_records) as mismatched_missing_assigned_records,
	   count(*) filter (where eu.total_unassigned_records is distinct from v.total_unassigned_records) as mismatched_total_unassigned_records,
	   count(*) filter (where eu.populated_unassigned_records is distinct from v.populated_unassigned_records) as mismatched_populated_unassigned_records,
	   count(*) filter (where eu.positive_unassigned_records is distinct from v.positive_unassigned_records) as mismatched_positive_unassigned_records,
	   count(*) filter (where eu.zero_unassigned_records is distinct from v.zero_unassigned_records) as mismatched_zero_unassigned_records,
	   count(*) filter (where eu.missing_unassigned_records is distinct from v.missing_unassigned_records) as mismatched_missing_unassigned_records,
	   round(sum(ea.assigned_target), 2) as expected_assigned_target,
	   round(sum(v.assigned_target), 2) as view_assigned_target,
	   round(sum(ea.assigned_target) - sum(v.assigned_target), 2) as assigned_target_difference,
	   round(sum(eu.unassigned_target), 2) as expected_unassigned_target,
	   round(sum(v.unassigned_target), 2) as view_unassigned_target,
	   round(sum(eu.unassigned_target) - sum(v.unassigned_target), 2) as unassigned_target_difference,
	   round(sum(
	   case when ea.assigned_target is null and eu.unassigned_target is null then null
	   else coalesce(ea.assigned_target, 0) + coalesce(eu.unassigned_target, 0) end
	   ), 2) as expected_overall_target,
	   round(sum(v.overall_target), 2) as view_overall_target,
	   round(sum(
	   case when ea.assigned_target is null and eu.unassigned_target is null then null
	   else coalesce(ea.assigned_target, 0) + coalesce(eu.unassigned_target, 0) end)
	   - sum(v.overall_target), 2) as overall_target_difference
from analytics.vw_executive_summary v
cross join expected_product_summary ep
cross join expected_shop_summary es
cross join expected_assigned_summary ea
cross join expected_unassigned_summary eu
cross join expected_shop_target_summary st;
-- Findings:
-- The consolidated executive reporting view maintains the
-- intended national-level granularity, containing one record
-- and 48 reporting attributes and calculated metrics.
-- All product portfolio, retail network, geographical coverage,
-- shop target classification and target allocation count
-- relationships are internally consistent.
-- The product portfolio comprises 24 products, 42 SKUs,
-- 5 brands and 9 product types. Of the 24 products,
-- 17 have positive target allocations and 7 have missing
-- target allocations, resulting in product target coverage
-- of approximately 70.83%.
-- The registered retail network comprises 832,881 shops,
-- distributed across 8 identified divisions and 64 identified
-- zilas. A total of 719,817 shops have geographical coordinates,
-- representing approximately 86.42% geographical coverage.
-- Complete administrative geographical information is available
-- for 719,679 shops, representing approximately 86.41% of the
-- registered retail network.
-- A total of 711,045 shops have positive target allocations,
-- 3,180 shops have confirmed zero target allocations and
-- 118,656 shops have missing target allocations.
-- Shop target completeness is approximately 85.75%, while
-- positive shop target coverage is approximately 85.37%.
-- The assigned target fact table represents 14,158,977
-- product-shop allocation records, comprising 4,534,827
-- positive target records, 7,606,998 confirmed zero target
-- records and 2,017,152 missing target records.
-- Assigned target completeness is approximately 85.75%,
-- positive allocation coverage is approximately 32.03%,
-- confirmed zero allocation coverage is approximately 53.73%
-- and missing allocation coverage is approximately 14.25%.
-- The unassigned target fact table represents 354,450
-- underlying allocation records, comprising 103,649 positive
-- target records and 250,801 confirmed zero target records,
-- with no missing target values.
-- The independently reconstructed assigned target amounts to
-- 19,241,719.01, while the unassigned target amounts to
-- 254,788.45, producing an overall target of 19,496,507.46.
-- Assigned and unassigned targets represent approximately
-- 98.69% and 1.31% of the overall target, respectively.
-- Average assigned target per registered shop is approximately
-- 23.10, while average assigned target per positive target
-- shop is approximately 27.06.
-- Positive target shops receive allocations across an average
-- of approximately 6.38 products, with an average target
-- of approximately 4.24 per positive product-shop allocation.
-- All independently reconciled record counts and target
-- amounts agree with the executive reporting view within
-- the established validation scope and numerical precision.

-- Technical Implications:
-- The executive reporting view successfully consolidates
-- multiple analytical reporting structures into a single
-- national-level reporting interface without introducing
-- unintended duplication or aggregation inconsistencies.
-- Independent reconstruction of source metrics from the
-- analytical dimension and fact tables establishes a separate
-- reconciliation pathway from the intermediate reporting views.
-- Conditional aggregation supports consistent differentiation
-- between positive, confirmed zero and missing target records
-- across shop-level and product-shop-level reporting.
-- Two-stage aggregation enables shop target classifications
-- to be independently reconstructed from product-shop-level
-- allocation records without relying on existing reporting
-- classifications.
-- The use of IS DISTINCT FROM enables NULL-safe comparison
-- of independently reconstructed metrics against the
-- corresponding executive reporting attributes.
-- NULLIF protects calculated ratios against division by zero,
-- while explicit numeric conversion prevents unintended
-- integer division in allocation breadth calculations.
-- Conditional CASE and COALESCE expressions preserve missing
-- overall target values when both assigned and unassigned
-- target components are unavailable.
-- Percentage consistency checks incorporate a numerical
-- tolerance to accommodate minor differences arising from
-- finite decimal precision.
-- Independent aggregation of the dimension and fact tables
-- before CROSS JOIN operations prevents multiplication of
-- records across different analytical granularities.
-- Maintaining unrounded target values and calculated metrics
-- within reporting structures preserves numerical precision
-- for downstream analytical and business intelligence use.
-- The consolidated executive reporting view provides a
-- consistent national-level reference against which subsequent
-- Power BI measures and dashboard totals can be reconciled.

-- Business Implications:
-- The executive reporting view provides a unified overview
-- of the product portfolio, registered retail network,
-- geographical coverage and national target allocation
-- structure.
-- The difference between shop-level target coverage of
-- approximately 85.37% and product-shop-level allocation
-- coverage of approximately 32.03% demonstrates that broad
-- retail network participation does not necessarily translate
-- into comprehensive product allocation across participating
-- shops.
-- The 7,606,998 confirmed zero product-shop allocations
-- represent a substantial area for further investigation into
-- product eligibility, distribution breadth, channel suitability
-- and allocation strategy.
-- The 118,656 shops with missing target allocations represent
-- an information completeness issue that must be distinguished
-- from shops with confirmed zero target allocations.
-- Maintaining this distinction supports more accurate
-- identification of potential distribution opportunities and
-- data quality improvement requirements.
-- The geographical and administrative information gaps
-- constrain the completeness of regional distribution
-- assessments and territory-level planning.
-- The 138-shop difference between geographical coordinate
-- availability and complete administrative geographical
-- information identifies an additional geographical enrichment
-- requirement.
-- Although unassigned targets account for only approximately
-- 1.31% of the overall target, their exclusion would result
-- in an understatement of national target allocations.
-- Separately reporting assigned and unassigned targets enables
-- management to distinguish geographically attributable
-- allocations from targets that cannot be reliably associated
-- with registered retail locations.
-- The average allocation breadth of approximately 6.38
-- products per positive target shop provides a national
-- benchmark for evaluating product penetration across
-- geographical areas and retail segments.
-- Average target intensity metrics provide complementary
-- benchmarks for evaluating the distribution of allocation
-- depth across registered shops, positive target shops and
-- positive product-shop relationships.
-- Collectively, these metrics establish a consistent foundation
-- for executive reporting, distribution planning, allocation
-- monitoring and evidence-based business prioritization.

-- Analytical Limitations:
-- The executive reporting view represents a consolidated
-- national-level snapshot rather than a dynamic transactional
-- or time-series reporting structure.
-- Its single-record granularity does not independently support
-- product, geographical or retail segment filtering.
-- Dynamic Power BI reporting requires measures calculated
-- from the underlying dimension and fact tables within the
-- appropriate filter context.
-- The dataset represents planned target allocations rather
-- than actual sales, realized revenue, customer demand,
-- inventory availability or distribution performance.
-- Positive target allocation indicates planned allocation
-- participation and does not establish actual retail activity.
-- Confirmed zero target allocations do not necessarily
-- represent unmet demand or commercially viable expansion
-- opportunities, as product eligibility and distribution
-- restrictions are not available.
-- Missing target values represent unavailable allocation
-- information and cannot be interpreted as confirmed zero
-- allocations.
-- Geographical coordinate availability and administrative
-- attribute completeness do not independently establish the
-- real-world accuracy of geographical assignments.
-- Unassigned target allocations cannot be reliably attributed
-- to individual shops, geographical territories or retail
-- segments using the available source information.
-- Independent shop target reconciliation relies on the
-- previously established complete representation of registered
-- shops within the assigned product target fact table.
-- Record count relationships involving the number of targeted
-- products per shop and missing target records reflect the
-- validated structure of the current dataset and may require
-- modification if future allocation structures differ.
-- Product target status classifications were independently
-- validated during product-level reporting reconciliation
-- and were not separately reconstructed in Part C.
-- Target reconciliation differences are evaluated to two
-- decimal places and therefore establish agreement at the
-- specified reporting precision rather than unrestricted
-- numerical precision.
-- Successful reconciliation establishes internal consistency
-- and preservation of analytical source information but does
-- not independently establish the commercial accuracy of
-- the original target allocation decisions.

-- =============================================================
-- Phase 3 status: COMPLETED
-- Completion date: 2026-12-22
-- Next phase: Business Intelligence Reporting and Visualization
-- Next tool: Power BI
-- =============================================================


