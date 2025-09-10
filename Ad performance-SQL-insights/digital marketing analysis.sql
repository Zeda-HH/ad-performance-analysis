USE ADS_DB

--CTR (Click Through Rate) per Ad--
SELECT 
    a.ad_id,
    COUNT(CASE WHEN e.event_type = 'impression' THEN 1 END) AS impressions,
    COUNT(CASE WHEN e.event_type = 'click' THEN 1 END) AS clicks,
    ROUND(
        100.0 * COUNT(CASE WHEN e.event_type = 'click' THEN 1 END) /
        NULLIF(COUNT(CASE WHEN e.event_type = 'impression' THEN 1 END), 0), 2
    ) AS CTR_percent
FROM dbo.Adss a
JOIN dbo.Ad_Events e ON a.ad_id = e.ad_id
GROUP BY a.ad_id
ORDER BY CTR_percent DESC;


--Conversion Rate per Ad--
SELECT 
    a.ad_id,
    COUNT(CASE WHEN e.event_type = 'click' THEN 1 END) AS clicks,
    COUNT(CASE WHEN e.event_type = 'conversion' THEN 1 END) AS conversions,
    ROUND(
        100.0 * COUNT(CASE WHEN e.event_type = 'conversion' THEN 1 END) /
        NULLIF(COUNT(CASE WHEN e.event_type = 'click' THEN 1 END), 0), 2
    ) AS conversion_rate_percent
FROM dbo.Adss a
JOIN dbo.Ad_Events e ON a.ad_id = e.ad_id
GROUP BY a.ad_id
ORDER BY conversion_rate_percent DESC;

---Events by Gender---

SELECT 
    u.user_gender,
    COUNT(*) AS total_events
FROM dbo.Ad_Events e
JOIN dbo.Adss a ON a.ad_id = e.ad_id
JOIN dbo.cleaned_users u ON u.age_group = a.target_age_group -- linking logic depends on your model
GROUP BY u.user_gender
ORDER BY total_events DESC;

---Events by Age Group---
SELECT 
    u.age_group,
    COUNT(*) AS total_events
FROM dbo.Ad_Events e
JOIN dbo.Adss a ON a.ad_id = e.ad_id
JOIN dbo.cleaned_users u ON u.age_group = a.target_age_group
GROUP BY u.age_group
ORDER BY total_events DESC;

---Events by Day of Week---
SELECT 
    e.day_of_week,
    COUNT(*) AS total_events
FROM dbo.Ad_Events e
GROUP BY e.day_of_week
ORDER BY total_events DESC;

---Events by Time of Day---
SELECT 
    e.time_of_day,
    COUNT(*) AS total_events
FROM dbo.Ad_Events e
GROUP BY e.time_of_day
ORDER BY total_events DESC;

---Budget Spent per Campaign---
SELECT 
    c.campaign_id,
    c.name,
    c.total_budget,
    COUNT(e.event_id) AS total_events,
    ROUND(c.total_budget * 1.0 / NULLIF(COUNT(e.event_id), 0), 2) AS cost_per_event
FROM dbo.cleaned_campaigns c
JOIN dbo.Adss a ON a.ad_id IN (SELECT ad_id FROM dbo.Adss)
JOIN dbo.Ad_Events e ON e.ad_id = a.ad_id
GROUP BY c.campaign_id, c.name, c.total_budget
ORDER BY cost_per_event;

---Top Interests Driving Conversions---

SELECT 
    a.target_interests,
    COUNT(*) AS conversions
FROM dbo.Ad_Events e
JOIN dbo.Adss a ON a.ad_id = e.ad_id
WHERE e.event_type = 'conversion'
GROUP BY a.target_interests
ORDER BY conversions DESC;



















