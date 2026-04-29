with revenue_usd as (
SELECT s.date, sum(price) as revenue
FROM `data-analytics-mate.DA.product` p
left join `DA.order` o
on p.item_id = o.item_id
join `DA.session` s
on o.ga_session_id = s.ga_session_id
group by s.date
),


predict_usd as (
SELECT p.date, sum(predict) as predict
from `DA.revenue_predict` p
group by p.date),


union_rev_pre as (
SELECT date, revenue, null as predict
FROM revenue_usd
union all
SELECT date, null as price, predict
from predict_usd
),


day_sum as (
  SELECT
    date,
    extract(DAY from date) as day,
    sum(revenue) as revenue,
    sum(predict) as predict
    from union_rev_pre
    group by date
    )
   


SELECT
    date,
    SUM(revenue) OVER (ORDER BY date) as revenue,
        SUM(predict) OVER (ORDER BY date) as predict,
        SUM(revenue) OVER (ORDER BY date) / SUM(predict) OVER (ORDER BY date) * 100 as percent
from day_sum
