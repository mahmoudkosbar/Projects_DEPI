-- Create a view for the main campaign KPIs.

create view dbo.vw_KPI as

select count(*) as total_campaigns,
    round(avg(ROI), 3) as avg_roi,
    round(avg(Conversion_Rate), 4) as avg_conversion_rate,
    round(avg(Acquisition_Cost), 2) as avg_acquisition_cost,
    round(sum(Acquisition_Cost), 2) as total_acquisition_cost,
    sum(Clicks) as total_clicks,
    sum(Impressions) as total_impressions,
    round(cast(sum(Clicks) as float) / nullif(sum(Impressions), 0), 4) as overall_ctr,
    round(avg(Engagement_Score), 2) as avg_engagement_score

from dbo.Fact_Campaigns;

select * from dbo.vw_KPI;


-- Create a view for campaign and channel performance.

create view dbo.vw_Campaign_Channel as

select ct.Campaign_Type,ch.Channel_Used,
    count(*) as total_campaigns,
    round(avg(f.ROI), 3) as avg_roi,
    round(avg(f.Conversion_Rate), 4) as avg_conversion_rate,
    round(cast(sum(f.Clicks) as float) / nullif(sum(f.Impressions), 0), 4) as ctr,
    round(avg(f.Acquisition_Cost), 2) as avg_acquisition_cost

from dbo.Fact_Campaigns f join dbo.Dim_CampaignType ct
    on ct.CampaignType_Key = f.CampaignType_Key
join dbo.Dim_Channel ch
    on ch.Channel_Key = f.Channel_Key

group by ct.Campaign_Type, ch.Channel_Used;

select * 
from dbo.vw_Campaign_Channel;



-- Create a view for audience and location performance.

create view dbo.vw_Audience_Geo as

select a.Target_Audience, l.Location,
    count(*) as total_campaigns,
    round(avg(f.ROI), 3) as avg_roi,
    round(avg(f.Conversion_Rate), 4) as avg_conversion_rate,
    round( cast(sum(f.Clicks) as float) / nullif(sum(f.Impressions), 0), 4) as ctr,
    round(avg(f.Acquisition_Cost), 2) as avg_acquisition_cost

from dbo.Fact_Campaigns f join dbo.Dim_Audience a
    on a.Audience_Key = f.Audience_Key
join dbo.Dim_Location l
    on l.Location_Key = f.Location_Key

group by a.Target_Audience,l.Location;

select * from dbo.vw_Audience_Geo;



-- Create a view for monthly campaign trends.

create view dbo.vw_Time_Trends as

with monthly_data as (
    select
        d.Year_Num,d.Month_Num,d.Month_Name,
        count(*) as total_campaigns,
        avg(f.ROI) as avg_roi,
        avg(f.Conversion_Rate) as avg_conversion_rate,
        cast(sum(f.Clicks) as float) / nullif(sum(f.Impressions), 0) as ctr,
        avg(f.Acquisition_Cost) as avg_acquisition_cost

    from dbo.Fact_Campaigns f join dbo.Dim_Date d
        on d.Date_Key = f.Date_Key

    group by d.Year_Num, d.Month_Num, d.Month_Name
),

monthly_comparison as (
    select *, lag(avg_roi) over (order by Year_Num, Month_Num) as previous_month_roi
    from monthly_data
)

select Year_Num, Month_Num, Month_Name, total_campaigns,
    round(avg_roi, 3) as avg_roi,
    round(avg_conversion_rate, 4) as avg_conversion_rate,
    round(ctr, 4) as ctr,
    round(avg_acquisition_cost, 2) as avg_acquisition_cost,
    round(previous_month_roi, 3) as previous_month_roi,
    round(avg_roi - previous_month_roi, 3) as roi_change

from monthly_comparison;

select * from dbo.vw_Time_Trends
order by Year_Num, Month_Num;