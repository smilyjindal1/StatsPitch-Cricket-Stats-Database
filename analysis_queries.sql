-- StatsPitch: Cricket Statistics Analysis

-- 1. Match details with team names
SELECT
    m.match_id,
    m.season,
    m.match_date,
    t1.team_name AS team1,
    t2.team_name AS team2,
    tw.team_name AS winner
FROM matches m
JOIN teams t1 ON m.team1_id = t1.team_id
JOIN teams t2 ON m.team2_id = t2.team_id
LEFT JOIN teams tw ON m.winner_team_id = tw.team_id;

-- 2. Player batting and bowling details
SELECT
    d.match_id,
    batter.player_name AS batter,
    bowler.player_name AS bowler,
    d.batsman_runs,
    d.total_runs
FROM deliveries d
JOIN players batter ON d.batter_id = batter.player_id
JOIN players bowler ON d.bowler_id = bowler.player_id
LIMIT 20;

-- 3. Delivery details with team names
SELECT
    d.match_id,
    batting.team_name AS batting_team,
    bowling.team_name AS bowling_team,
    d.total_runs
FROM deliveries d
JOIN teams batting ON d.batting_team_id = batting.team_id
JOIN teams bowling ON d.bowling_team_id = bowling.team_id
LIMIT 20;

-- 4. Match and delivery details
SELECT
    m.match_date,
    m.venue,
    d.inning,
    d.over_number,
    d.total_runs
FROM matches m
JOIN deliveries d ON m.match_id = d.match_id
LIMIT 20;

-- 5. Total runs by each batter
SELECT
    p.player_name,
    SUM(d.batsman_runs) AS total_runs
FROM deliveries d
JOIN players p ON d.batter_id = p.player_id
GROUP BY p.player_id, p.player_name
ORDER BY total_runs DESC;

-- 6. Total runs by each team
SELECT
    t.team_name,
    SUM(d.total_runs) AS total_runs
FROM deliveries d
JOIN teams t ON d.batting_team_id = t.team_id
GROUP BY t.team_id, t.team_name
ORDER BY total_runs DESC;

-- 7. Total wins by each team
SELECT
    t.team_name,
    COUNT(m.match_id) AS total_wins
FROM matches m
JOIN teams t ON m.winner_team_id = t.team_id
GROUP BY t.team_id, t.team_name
ORDER BY total_wins DESC;

-- 8. Batters scoring more than 500 runs
SELECT
    p.player_name,
    SUM(d.batsman_runs) AS total_runs
FROM deliveries d
JOIN players p ON d.batter_id = p.player_id
GROUP BY p.player_id, p.player_name
HAVING SUM(d.batsman_runs) > 500
ORDER BY total_runs DESC;