create database MarketingDB
use MarketingDB

select count(*) as row_count
from [dbo].[marketing_campaign_cleaned]

--Star Schema--

--1. Pre-checks
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT Campaign_ID) AS distinct_ids      -- should be equal
FROM [dbo].[marketing_campaign_cleaned];

SELECT  SUM(CASE WHEN Company          IS NULL THEN 1 ELSE 0 END) AS null_company,
        SUM(CASE WHEN Campaign_Type    IS NULL THEN 1 ELSE 0 END) AS null_type,
        SUM(CASE WHEN Channel_Used     IS NULL THEN 1 ELSE 0 END) AS null_channel,
        SUM(CASE WHEN Target_Audience  IS NULL THEN 1 ELSE 0 END) AS null_audience,
        SUM(CASE WHEN Customer_Segment IS NULL THEN 1 ELSE 0 END) AS null_segment,
        SUM(CASE WHEN Location         IS NULL THEN 1 ELSE 0 END) AS null_location,
        SUM(CASE WHEN Language         IS NULL THEN 1 ELSE 0 END) AS null_language,
        SUM(CASE WHEN [Date]           IS NULL THEN 1 ELSE 0 END) AS null_date
FROM [dbo].[marketing_campaign_cleaned];

-- 2. Dimension tables
CREATE TABLE dbo.Dim_Company (
    Company_Key  INT IDENTITY(1,1) CONSTRAINT PK_Dim_Company PRIMARY KEY,
    Company      NVARCHAR(100) NOT NULL
);
INSERT INTO dbo.Dim_Company (Company)
SELECT DISTINCT TRIM(Company) FROM [dbo].[marketing_campaign_cleaned] WHERE Company IS NOT NULL;

CREATE TABLE dbo.Dim_CampaignType (
    CampaignType_Key INT IDENTITY(1,1) CONSTRAINT PK_Dim_CampaignType PRIMARY KEY,
    Campaign_Type    NVARCHAR(100) NOT NULL
);
INSERT INTO dbo.Dim_CampaignType (Campaign_Type)
SELECT DISTINCT TRIM(Campaign_Type) FROM [dbo].[marketing_campaign_cleaned] WHERE Campaign_Type IS NOT NULL;

CREATE TABLE dbo.Dim_Channel (
    Channel_Key  INT IDENTITY(1,1) CONSTRAINT PK_Dim_Channel PRIMARY KEY,
    Channel_Used NVARCHAR(100) NOT NULL
);
INSERT INTO dbo.Dim_Channel (Channel_Used)
SELECT DISTINCT TRIM(Channel_Used) FROM [dbo].[marketing_campaign_cleaned] WHERE Channel_Used IS NOT NULL;

CREATE TABLE dbo.Dim_Audience (
    Audience_Key    INT IDENTITY(1,1) CONSTRAINT PK_Dim_Audience PRIMARY KEY,
    Target_Audience NVARCHAR(100) NOT NULL
);
INSERT INTO dbo.Dim_Audience (Target_Audience)
SELECT DISTINCT TRIM(Target_Audience) FROM [dbo].[marketing_campaign_cleaned] WHERE Target_Audience IS NOT NULL;

CREATE TABLE dbo.Dim_Segment (
    Segment_Key      INT IDENTITY(1,1) CONSTRAINT PK_Dim_Segment PRIMARY KEY,
    Customer_Segment NVARCHAR(100) NOT NULL
);
INSERT INTO dbo.Dim_Segment (Customer_Segment)
SELECT DISTINCT TRIM(Customer_Segment) FROM [dbo].[marketing_campaign_cleaned] WHERE Customer_Segment IS NOT NULL;

CREATE TABLE dbo.Dim_Location (
    Location_Key INT IDENTITY(1,1) CONSTRAINT PK_Dim_Location PRIMARY KEY,
    Location     NVARCHAR(100) NOT NULL
);
INSERT INTO dbo.Dim_Location (Location)
SELECT DISTINCT TRIM(Location) FROM [dbo].[marketing_campaign_cleaned] WHERE Location IS NOT NULL;

CREATE TABLE dbo.Dim_Language (
    Language_Key INT IDENTITY(1,1) CONSTRAINT PK_Dim_Language PRIMARY KEY,
    Language     NVARCHAR(100) NOT NULL
);
INSERT INTO dbo.Dim_Language (Language)
SELECT DISTINCT TRIM(Language) FROM [dbo].[marketing_campaign_cleaned] WHERE Language IS NOT NULL;

--Dim_Date  (one row per distinct date in the data)
--Date_Key is yyyymmdd as an INT
CREATE TABLE dbo.Dim_Date (
    Date_Key    INT  NOT NULL CONSTRAINT PK_Dim_Date PRIMARY KEY,
    Full_Date   DATE NOT NULL,
    Day_Num     INT      NOT NULL,
    Month_Num   INT      NOT NULL,
    Month_Name  NVARCHAR(20) NOT NULL,
    Quarter_Num INT      NOT NULL,
    Year_Num    INT     NOT NULL
);
INSERT INTO dbo.Dim_Date (Date_Key, Full_Date, Day_Num, Month_Num, Month_Name, Quarter_Num, Year_Num)
SELECT DISTINCT
    CONVERT(INT, FORMAT([Date], 'yyyyMMdd')),
    [Date],
    DAY([Date]),
    MONTH([Date]),
    DATENAME(MONTH, [Date]),
    DATEPART(QUARTER, [Date]),
    YEAR([Date])
FROM [dbo].[marketing_campaign_cleaned]
WHERE [Date] IS NOT NULL;



-- 3. Fact table: foreign keys + measures only
--    INNER JOINs on purpose, so a failing join shows up as missing rows.
CREATE TABLE dbo.Fact_Campaigns (
    Campaign_ID      INT           NOT NULL CONSTRAINT PK_Fact_Campaigns PRIMARY KEY,
    Company_Key      INT           NOT NULL,
    CampaignType_Key INT           NOT NULL,
    Channel_Key      INT           NOT NULL,
    Audience_Key     INT           NOT NULL,
    Segment_Key      INT           NOT NULL,
    Location_Key     INT           NOT NULL,
    Language_Key     INT           NOT NULL,
    Date_Key         INT           NOT NULL,
    Conversion_Rate  DECIMAL(6,4)  NULL,
    Acquisition_Cost DECIMAL(12,2) NULL,
    ROI              DECIMAL(8,4)  NULL,
    Clicks           INT           NULL,
    Impressions      INT           NULL,
    Engagement_Score INT           NULL,
    Duration         INT           NULL
);

INSERT INTO dbo.Fact_Campaigns
    (Campaign_ID, Company_Key, CampaignType_Key, Channel_Key, Audience_Key,
     Segment_Key, Location_Key, Language_Key, Date_Key,
     Conversion_Rate, Acquisition_Cost, ROI, Clicks, Impressions,
     Engagement_Score, Duration)
SELECT
    c.Campaign_ID,
    dco.Company_Key,
    dct.CampaignType_Key,
    dch.Channel_Key,
    dau.Audience_Key,
    dsg.Segment_Key,
    dlo.Location_Key,
    dla.Language_Key,
    dd.Date_Key,
    c.Conversion_Rate,
    c.Acquisition_Cost,
    c.ROI,
    c.Clicks,
    c.Impressions,
    c.Engagement_Score,
    c.Duration_Days
FROM [dbo].[marketing_campaign_cleaned] c
JOIN dbo.Dim_Company      dco ON dco.Company          = TRIM(c.Company)
JOIN dbo.Dim_CampaignType dct ON dct.Campaign_Type    = TRIM(c.Campaign_Type)
JOIN dbo.Dim_Channel      dch ON dch.Channel_Used     = TRIM(c.Channel_Used)
JOIN dbo.Dim_Audience     dau ON dau.Target_Audience  = TRIM(c.Target_Audience)
JOIN dbo.Dim_Segment      dsg ON dsg.Customer_Segment = TRIM(c.Customer_Segment)
JOIN dbo.Dim_Location     dlo ON dlo.Location         = TRIM(c.Location)
JOIN dbo.Dim_Language     dla ON dla.Language         = TRIM(c.Language)
JOIN dbo.Dim_Date         dd  ON dd.Full_Date         = c.[Date];

-- 4. Foreign key constraints
ALTER TABLE dbo.Fact_Campaigns ADD
    CONSTRAINT FK_Fact_Company  FOREIGN KEY (Company_Key)      REFERENCES dbo.Dim_Company(Company_Key),
    CONSTRAINT FK_Fact_Type     FOREIGN KEY (CampaignType_Key) REFERENCES dbo.Dim_CampaignType(CampaignType_Key),
    CONSTRAINT FK_Fact_Channel  FOREIGN KEY (Channel_Key)      REFERENCES dbo.Dim_Channel(Channel_Key),
    CONSTRAINT FK_Fact_Audience FOREIGN KEY (Audience_Key)     REFERENCES dbo.Dim_Audience(Audience_Key),
    CONSTRAINT FK_Fact_Segment  FOREIGN KEY (Segment_Key)      REFERENCES dbo.Dim_Segment(Segment_Key),
    CONSTRAINT FK_Fact_Location FOREIGN KEY (Location_Key)     REFERENCES dbo.Dim_Location(Location_Key),
    CONSTRAINT FK_Fact_Language FOREIGN KEY (Language_Key)     REFERENCES dbo.Dim_Language(Language_Key),
    CONSTRAINT FK_Fact_Date     FOREIGN KEY (Date_Key)         REFERENCES dbo.Dim_Date(Date_Key);

-- 5. Validation
-- 5a. Row counts: fact must match the clean table (200,000)
SELECT (SELECT COUNT(*) FROM [dbo].[marketing_campaign_cleaned]) AS clean_rows,
       (SELECT COUNT(*) FROM dbo.Fact_Campaigns)  AS fact_rows;

-- 5b. NULL keys (every value must be 0; the NOT NULL constraints already enforce this)
SELECT  SUM(CASE WHEN Company_Key      IS NULL THEN 1 ELSE 0 END) AS null_company,
        SUM(CASE WHEN CampaignType_Key IS NULL THEN 1 ELSE 0 END) AS null_type,
        SUM(CASE WHEN Channel_Key      IS NULL THEN 1 ELSE 0 END) AS null_channel,
        SUM(CASE WHEN Audience_Key     IS NULL THEN 1 ELSE 0 END) AS null_audience,
        SUM(CASE WHEN Segment_Key      IS NULL THEN 1 ELSE 0 END) AS null_segment,
        SUM(CASE WHEN Location_Key     IS NULL THEN 1 ELSE 0 END) AS null_location,
        SUM(CASE WHEN Language_Key     IS NULL THEN 1 ELSE 0 END) AS null_language,
        SUM(CASE WHEN Date_Key         IS NULL THEN 1 ELSE 0 END) AS null_date
FROM dbo.Fact_Campaigns;

-- 5c. Dimension sizes
SELECT 'Dim_Company' AS dim, COUNT(*) AS n FROM dbo.Dim_Company
UNION ALL SELECT 'Dim_CampaignType', COUNT(*) FROM dbo.Dim_CampaignType
UNION ALL SELECT 'Dim_Channel',      COUNT(*) FROM dbo.Dim_Channel
UNION ALL SELECT 'Dim_Audience',     COUNT(*) FROM dbo.Dim_Audience
UNION ALL SELECT 'Dim_Segment',      COUNT(*) FROM dbo.Dim_Segment
UNION ALL SELECT 'Dim_Location',     COUNT(*) FROM dbo.Dim_Location
UNION ALL SELECT 'Dim_Language',     COUNT(*) FROM dbo.Dim_Language
UNION ALL SELECT 'Dim_Date',         COUNT(*) FROM dbo.Dim_Date;

-- 5d. Totals must match between the clean table and the fact table
SELECT (SELECT SUM(ROI)              FROM [dbo].[marketing_campaign_cleaned]) AS clean_roi_sum,
       (SELECT SUM(ROI)              FROM dbo.Fact_Campaigns)  AS fact_roi_sum,
       (SELECT SUM(Acquisition_Cost) FROM [dbo].[marketing_campaign_cleaned]) AS clean_cost_sum,
       (SELECT SUM(Acquisition_Cost) FROM dbo.Fact_Campaigns)  AS fact_cost_sum;






ALTER TABLE dbo.Fact_Campaigns
ADD CTR DECIMAL(10,4) NULL,
    CPC DECIMAL(12,4) NULL,
    CPM DECIMAL(12,4) NULL;


UPDATE f
SET f.CTR = c.CTR,
    f.CPC = c.CPC,
    f.CPM = c.CPM
FROM dbo.Fact_Campaigns f
JOIN dbo.marketing_campaign_cleaned c
ON f.Campaign_ID = c.Campaign_ID;


SELECT TOP 10 Campaign_ID,CTR,CPC,CPM
FROM dbo.Fact_Campaigns;


ALTER TABLE dbo.Dim_Date
ADD Week_Num INT NULL;


UPDATE dbo.Dim_Date
SET Week_Num = DATEPART(WEEK, Full_Date);


SELECT TOP 10 Full_Date,Day_Num,Month_Num,Week_Num,Quarter_Num,Year_Num
FROM dbo.Dim_Date
ORDER BY Full_Date;

