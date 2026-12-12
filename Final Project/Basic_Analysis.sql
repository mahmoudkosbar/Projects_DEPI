
-- Analyze campaign performance across different target audiences.

select a.Target_Audience,
    count(*) as total_campaigns,
    round(avg(f.ROI), 3) as avg_roi,
    round(avg(f.Conversion_Rate), 4) as avg_conversion_rate,
    round(cast(sum(f.Clicks) as float) / nullif(sum(f.Impressions), 0), 4) as ctr,
    round(avg(f.Acquisition_Cost), 2) as avg_acquisition_cost

from dbo.Fact_Campaigns f join dbo.Dim_Audience a
    on a.Audience_Key = f.Audience_Key

group by a.Target_Audience
order by avg_roi desc;


-- Analyze campaign performance across different customer segments.

select s.Customer_Segment,
    count(*) as total_campaigns,
    round(avg(f.ROI), 3) as avg_roi,
    round(avg(f.Conversion_Rate), 4) as avg_conversion_rate,
    round(cast(sum(f.Clicks) as float) / nullif(sum(f.Impressions), 0), 4) as ctr,
    round(avg(f.Acquisition_Cost), 2) as avg_acquisition_cost

from dbo.Fact_Campaigns f join dbo.Dim_Segment s
    on s.Segment_Key = f.Segment_Key

group by s.Customer_Segment
order by avg_roi desc;


-- Analyze campaign performance based on campaign duration.

select f.Duration,
    count(*) as total_campaigns,
    round(avg(f.ROI), 3) as avg_roi,
    round(avg(f.Conversion_Rate), 4) as avg_conversion_rate,
    round(cast(sum(f.Clicks) as float) / nullif(sum(f.Impressions), 0), 4) as ctr,
    round(avg(f.Acquisition_Cost), 2) as avg_acquisition_cost

from dbo.Fact_Campaigns f
group by f.Duration
order by f.Duration;


-- Analyze campaign performance across different months.

select d.Year_Num, d.Month_Num, d.Month_Name,
    count(*) as total_campaigns,
    round(avg(f.ROI), 3) as avg_roi,
    round(avg(f.Conversion_Rate), 4) as avg_conversion_rate,
    round(cast(sum(f.Clicks) as float) / nullif(sum(f.Impressions), 0), 4) as ctr,
    round(avg(f.Acquisition_Cost), 2) as avg_acquisition_cost

from dbo.Fact_Campaigns f join dbo.Dim_Date d
    on d.Date_Key = f.Date_Key

group by d.Year_Num, d.Month_Num, d.Month_Name
order by d.Year_Num, d.Month_Num;


-- Analyze engagement score in relation to campaign performance.

select Engagement_Score,
    count(*) as total_campaigns,
    round(avg(ROI), 3) as avg_roi,
    round(avg(Conversion_Rate), 4) as avg_conversion_rate,
    round(cast(sum(Clicks) as float) / nullif(sum(Impressions), 0), 4) as ctr

from dbo.Fact_Campaigns
group by Engagement_Score
order by Engagement_Score;


-- Compare monthly ROI with the previous month.

with monthly_roi as (
    select d.Year_Num, d.Month_Num, d.Month_Name, avg(f.ROI) as avg_roi

    from dbo.Fact_Campaigns f join dbo.Dim_Date d
        on d.Date_Key = f.Date_Key

    group by d.Year_Num, d.Month_Num, d.Month_Name
),

monthly_comparison as (
    select *, lag(avg_roi) over (order by Year_Num, Month_Num) as previous_month_roi

    from monthly_roi
)

select Year_Num, Month_Num, Month_Name,
    round(avg_roi, 3) as avg_roi,
    round(previous_month_roi, 3) as previous_month_roi,
    round(avg_roi - previous_month_roi, 3) as roi_change

from monthly_comparison
order by Year_Num, Month_Num;


-- Analyze campaign performance by duration categories.

select
    case
        when Duration = 15 then 'Short'
        when Duration = 30 then 'Medium'
        when Duration in (45, 60) then 'Long'
        else 'Other'
    end as Duration_Category,

    count(*) as total_campaigns,
    round(avg(ROI), 3) as avg_roi,
    round(avg(Conversion_Rate), 4) as avg_conversion_rate,
    round(avg(Acquisition_Cost), 2) as avg_acquisition_cost

from dbo.Fact_Campaigns
group by
    case
        when Duration = 15 then 'Short'
        when Duration = 30 then 'Medium'
        when Duration in (45, 60) then 'Long'
        else 'Other'
    end
order by avg_roi desc;


-- Analyze performance by target audience and marketing channel.

select a.Target_Audience, ch.Channel_Used, count(*) as total_campaigns,
    round(avg(f.ROI), 3) as avg_roi,
    round(avg(f.Conversion_Rate), 4) as avg_conversion_rate,
    round( cast(sum(f.Clicks) as float) / nullif(sum(f.Impressions), 0), 4) as ctr,
    round(avg(f.Acquisition_Cost), 2) as avg_acquisition_cost

from dbo.Fact_Campaigns f
join dbo.Dim_Audience a
    on a.Audience_Key = f.Audience_Key
join dbo.Dim_Channel ch
    on ch.Channel_Key = f.Channel_Key
group by a.Target_Audience, ch.Channel_Used
order by avg_roi desc;