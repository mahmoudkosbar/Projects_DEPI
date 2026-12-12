use MarketingDB

-- 1. KPI OVERVIEW
SELECT
    COUNT(*)                                              AS total_campaigns,
    ROUND(AVG(ROI), 3)                                    AS avg_roi,
    ROUND(AVG(Conversion_Rate), 4)                        AS avg_conversion_rate,
    ROUND(AVG(Acquisition_Cost), 2)                       AS avg_acquisition_cost,
    ROUND(SUM(Acquisition_Cost), 2)                       AS total_acquisition_cost,
    SUM(Clicks)                                           AS total_clicks,
    SUM(Impressions)                                      AS total_impressions,
    ROUND(CAST(SUM(Clicks) AS FLOAT) / NULLIF(SUM(Impressions), 0), 4) AS overall_ctr,
    ROUND(AVG(CAST(Engagement_Score AS FLOAT)), 2)        AS avg_engagement_score
FROM dbo.Fact_Campaigns;

-- 2. PERFORMANCE BY CAMPAIGN TYPE, CHANNEL, AND CHANNEL x CAMPAIGN TYPE
-- 2a. By campaign type
SELECT
    ct.Campaign_Type,
    COUNT(*)                                  AS campaigns,
    ROUND(AVG(f.ROI), 3)                      AS avg_roi,
    ROUND(AVG(f.Conversion_Rate), 4)          AS avg_conversion_rate,
    ROUND(AVG(f.Acquisition_Cost), 2)         AS avg_cost,
    ROUND(CAST(SUM(f.Clicks) AS FLOAT) / NULLIF(SUM(f.Impressions), 0), 4) AS ctr
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_CampaignType ct ON ct.CampaignType_Key = f.CampaignType_Key
GROUP BY ct.Campaign_Type
ORDER BY avg_roi DESC;

-- 2b. By channel
SELECT
    ch.Channel_Used,
    COUNT(*)                                  AS campaigns,
    ROUND(AVG(f.ROI), 3)                      AS avg_roi,
    ROUND(AVG(f.Conversion_Rate), 4)          AS avg_conversion_rate,
    ROUND(AVG(f.Acquisition_Cost), 2)         AS avg_cost,
    ROUND(CAST(SUM(f.Clicks) AS FLOAT) / NULLIF(SUM(f.Impressions), 0), 4) AS ctr
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_Channel ch ON ch.Channel_Key = f.Channel_Key
GROUP BY ch.Channel_Used
ORDER BY avg_roi DESC;

-- 2c. Channel x campaign type
SELECT
    ch.Channel_Used,
    ct.Campaign_Type,
    COUNT(*)                                  AS campaigns,
    ROUND(AVG(f.ROI), 3)                      AS avg_roi,
    ROUND(AVG(f.Conversion_Rate), 4)          AS avg_conversion_rate,
    ROUND(AVG(f.Acquisition_Cost), 2)         AS avg_cost
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_Channel      ch ON ch.Channel_Key      = f.Channel_Key
JOIN dbo.Dim_CampaignType ct ON ct.CampaignType_Key = f.CampaignType_Key
GROUP BY ch.Channel_Used, ct.Campaign_Type
ORDER BY avg_roi DESC;

-- 3. COST EFFICIENCY: cost per click, ROI per unit of cost

-- 3a. By channel
SELECT
    ch.Channel_Used,
    ROUND(SUM(f.Acquisition_Cost) / NULLIF(SUM(f.Clicks), 0), 2) AS cost_per_click,
    ROUND(SUM(f.Acquisition_Cost) / NULLIF(SUM(f.Impressions), 0) * 1000, 2) AS cost_per_1000_impressions
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_Channel ch
    ON ch.Channel_Key = f.Channel_Key
GROUP BY ch.Channel_Used
ORDER BY cost_per_click ASC;

-- 3b. By campaign type
SELECT
    ct.Campaign_Type,
    ROUND(SUM(f.Acquisition_Cost) / NULLIF(SUM(f.Clicks), 0), 2) AS cost_per_click,
    ROUND(SUM(f.Acquisition_Cost) / NULLIF(SUM(f.Impressions), 0) * 1000, 2) AS cost_per_1000_impressions
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_CampaignType ct
    ON ct.CampaignType_Key = f.CampaignType_Key
GROUP BY ct.Campaign_Type
ORDER BY cost_per_click ASC;

-- 4. COMPANY RANKING WITH RANK()

SELECT
    co.Company,
    COUNT(*)                                  AS campaigns,
    ROUND(AVG(f.ROI), 3)                      AS avg_roi,
    ROUND(AVG(f.Conversion_Rate), 4)          AS avg_conversion_rate,
    ROUND(AVG(f.Acquisition_Cost), 2)         AS avg_cost,
    RANK() OVER (ORDER BY AVG(f.ROI) DESC)             AS roi_rank,
    RANK() OVER (ORDER BY AVG(f.Conversion_Rate) DESC) AS conversion_rank,
    RANK() OVER (ORDER BY AVG(f.Acquisition_Cost) ASC) AS cost_rank_cheapest_first
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_Company co ON co.Company_Key = f.Company_Key
GROUP BY co.Company
ORDER BY roi_rank;

-- 5. TOP 10 AND BOTTOM 10 CAMPAIGNS BY ROI

-- 5a. Top 10
SELECT TOP 10
    f.Campaign_ID, co.Company, ct.Campaign_Type, ch.Channel_Used,
    f.ROI, f.Conversion_Rate, f.Acquisition_Cost
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_Company      co ON co.Company_Key      = f.Company_Key
JOIN dbo.Dim_CampaignType ct ON ct.CampaignType_Key = f.CampaignType_Key
JOIN dbo.Dim_Channel      ch ON ch.Channel_Key      = f.Channel_Key
ORDER BY f.ROI DESC, f.Conversion_Rate DESC;

-- 5b. Bottom 10
SELECT TOP 10
    f.Campaign_ID, co.Company, ct.Campaign_Type, ch.Channel_Used,
    f.ROI, f.Conversion_Rate, f.Acquisition_Cost
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_Company      co ON co.Company_Key      = f.Company_Key
JOIN dbo.Dim_CampaignType ct ON ct.CampaignType_Key = f.CampaignType_Key
JOIN dbo.Dim_Channel      ch ON ch.Channel_Key      = f.Channel_Key
ORDER BY f.ROI ASC, f.Conversion_Rate ASC;

-- 6. PERFORMANCE BY LOCATION AND LANGUAGE

-- 6a. By location
SELECT
    l.Location,
    COUNT(*)                                  AS campaigns,
    ROUND(AVG(f.ROI), 3)                      AS avg_roi,
    ROUND(AVG(f.Conversion_Rate), 4)          AS avg_conversion_rate,
    ROUND(AVG(f.Acquisition_Cost), 2)         AS avg_cost
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_Location l ON l.Location_Key = f.Location_Key
GROUP BY l.Location
ORDER BY avg_roi DESC;

-- 6b. By language
SELECT
    la.Language,
    COUNT(*)                                  AS campaigns,
    ROUND(AVG(f.ROI), 3)                      AS avg_roi,
    ROUND(AVG(f.Conversion_Rate), 4)          AS avg_conversion_rate,
    ROUND(AVG(f.Acquisition_Cost), 2)         AS avg_cost
FROM dbo.Fact_Campaigns f
JOIN dbo.Dim_Language la ON la.Language_Key = f.Language_Key
GROUP BY la.Language
ORDER BY avg_roi DESC;