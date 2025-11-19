/* [SQL Data Mart 구축] 
  목표: 일별 최고 기온에 따른 업종별 총 소비 금액 집계 
  - 소비 데이터와 기상 데이터를 날짜(Date) 기준으로 LEFT JOIN 
  - 기온 구간(30도, 33도)을 CASE WHEN으로 범주화하여 분석 용이성 확보
*/

SELECT 
    t.trans_date AS date,           -- 거래 날짜
    t.category,                     -- 업종 (가전, 인터넷쇼핑 등)
    w.max_temp,                     -- 최고 기온
    -- 기온 구간 범주화 (Core Logic)
    CASE 
        WHEN w.max_temp >= 33 THEN '폭염(Extreme)'
        WHEN w.max_temp >= 30 THEN '주의(Warning)'
        ELSE '일반(Normal)' 
    END AS temp_condition,
    SUM(t.amount) AS total_sales,   -- 매출 합계
    COUNT(t.trans_id) AS trans_cnt  -- 결제 건수
FROM 
    card_transaction t
LEFT JOIN 
    daily_weather w 
    ON t.trans_date = w.date        -- 날짜 기준으로 테이블 결합
WHERE 
    t.trans_date BETWEEN '2025-05-01' AND '2025-06-30' -- 분석 기간 필터링
GROUP BY 
    1, 2, 3, 4                      -- 날짜, 업종, 기온, 구간별 그룹핑
ORDER BY 
    date ASC;
