
-- ==========================================
-- StatsPitch - IPL Cricket Database
-- DATA IMPORT AND CLEANING
-- ==========================================

PRAGMA foreign_keys = ON;

-- STEP 1: Create staging tables
-- CSV files should be imported into these tables
-- with the following column names.

CREATE TABLE IF NOT EXISTS staging_matches (
    id TEXT,
    season TEXT,
    city TEXT,
    date TEXT,
    team1 TEXT,
    team2 TEXT,
    toss_winner TEXT,
    toss_decision TEXT,
    result TEXT,
    dl_applied TEXT,
    winner TEXT,
    win_by_runs TEXT,
    win_by_wickets TEXT,
    player_of_match TEXT,
    venue TEXT,
    umpire1 TEXT,
    umpire2 TEXT,
    umpire3 TEXT
);

CREATE TABLE IF NOT EXISTS staging_deliveries (
    match_id TEXT,
    inning TEXT,
    batting_team TEXT,
    bowling_team TEXT,
    over TEXT,
    ball TEXT,
    batsman TEXT,
    non_striker TEXT,
    bowler TEXT,
    is_super_over TEXT,
    wide_runs TEXT,
    bye_runs TEXT,
    legbye_runs TEXT,
    noball_runs TEXT,
    penalty_runs TEXT,
    batsman_runs TEXT,
    extra_runs TEXT,
    total_runs TEXT,
    player_dismissed TEXT,
    dismissal_kind TEXT,
    fielder TEXT
);

-- STEP 2: Standardize team names
UPDATE staging_matches
SET team1 = CASE TRIM(team1)
    WHEN 'Delhi Daredevils' THEN 'Delhi Capitals'
    WHEN 'Kings XI Punjab' THEN 'Punjab Kings'
    WHEN 'Royal Challengers Bangalore' THEN 'Royal Challengers Bengaluru'
    WHEN 'Rising Pune Supergiants' THEN 'Rising Pune Supergiant'
    ELSE TRIM(team1) END;

UPDATE staging_matches
SET team2 = CASE TRIM(team2)
    WHEN 'Delhi Daredevils' THEN 'Delhi Capitals'
    WHEN 'Kings XI Punjab' THEN 'Punjab Kings'
    WHEN 'Royal Challengers Bangalore' THEN 'Royal Challengers Bengaluru'
    WHEN 'Rising Pune Supergiants' THEN 'Rising Pune Supergiant'
    ELSE TRIM(team2) END;

UPDATE staging_matches
SET winner = CASE TRIM(winner)
    WHEN 'Delhi Daredevils' THEN 'Delhi Capitals'
    WHEN 'Kings XI Punjab' THEN 'Punjab Kings'
    WHEN 'Royal Challengers Bangalore' THEN 'Royal Challengers Bengaluru'
    WHEN 'Rising Pune Supergiants' THEN 'Rising Pune Supergiant'
    ELSE TRIM(winner) END;

UPDATE staging_deliveries
SET batting_team = CASE TRIM(batting_team)
    WHEN 'Delhi Daredevils' THEN 'Delhi Capitals'
    WHEN 'Kings XI Punjab' THEN 'Punjab Kings'
    WHEN 'Royal Challengers Bangalore' THEN 'Royal Challengers Bengaluru'
    WHEN 'Rising Pune Supergiants' THEN 'Rising Pune Supergiant'
    ELSE TRIM(batting_team) END;

UPDATE staging_deliveries
SET bowling_team = CASE TRIM(bowling_team)
    WHEN 'Delhi Daredevils' THEN 'Delhi Capitals'
    WHEN 'Kings XI Punjab' THEN 'Punjab Kings'
    WHEN 'Royal Challengers Bangalore' THEN 'Royal Challengers Bengaluru'
    WHEN 'Rising Pune Supergiants' THEN 'Rising Pune Supergiant'
    ELSE TRIM(bowling_team) END;

-- STEP 3: Insert teams
INSERT OR IGNORE INTO teams (team_name)
SELECT DISTINCT TRIM(team_name)
FROM (
    SELECT team1 AS team_name FROM staging_matches
    UNION ALL
    SELECT team2 FROM staging_matches
    UNION ALL
    SELECT batting_team FROM staging_deliveries
    UNION ALL
    SELECT bowling_team FROM staging_deliveries
)
WHERE team_name IS NOT NULL
AND TRIM(team_name) <> ''
AND UPPER(TRIM(team_name)) NOT IN ('NA','N/A','NULL');

-- STEP 4: Insert players
INSERT OR IGNORE INTO players (player_name)
SELECT DISTINCT TRIM(player_name)
FROM (
    SELECT batsman AS player_name FROM staging_deliveries
    UNION
    SELECT bowler FROM staging_deliveries
)
WHERE player_name IS NOT NULL
AND TRIM(player_name) <> ''
AND UPPER(TRIM(player_name)) NOT IN ('NA','N/A','NULL');

-- STEP 5: Insert matches
INSERT OR IGNORE INTO matches (
    match_id,
    season,
    match_date,
    venue,
    team1_id,
    team2_id,
    winner_team_id
)
SELECT
    CAST(sm.id AS INTEGER),
    CAST(sm.season AS INTEGER),
    sm.date,
    sm.venue,
    t1.team_id,
    t2.team_id,
    tw.team_id
FROM staging_matches sm
JOIN teams t1 ON TRIM(sm.team1) = t1.team_name
JOIN teams t2 ON TRIM(sm.team2) = t2.team_name
LEFT JOIN teams tw ON TRIM(sm.winner) = tw.team_name
WHERE sm.id IS NOT NULL
AND TRIM(sm.id) <> ''
AND sm.team1 IS NOT NULL
AND sm.team2 IS NOT NULL;

-- STEP 6: Insert deliveries
INSERT INTO deliveries (
    match_id,
    inning,
    over_number,
    ball_number,
    batting_team_id,
    bowling_team_id,
    batter_id,
    bowler_id,
    batsman_runs,
    extra_runs,
    total_runs,
    is_wicket
)
SELECT
    CAST(sd.match_id AS INTEGER),
    CAST(sd.inning AS INTEGER),
    CAST(sd.over AS INTEGER),
    CAST(sd.ball AS INTEGER),
    bt.team_id,
    bw.team_id,
    p1.player_id,
    p2.player_id,
    CAST(sd.batsman_runs AS INTEGER),
    CAST(sd.extra_runs AS INTEGER),
    CAST(sd.total_runs AS INTEGER),
    CASE
        WHEN sd.player_dismissed IS NOT NULL
        AND TRIM(sd.player_dismissed) <> ''
        THEN 1 ELSE 0
    END
FROM staging_deliveries sd
JOIN matches m
    ON m.match_id = CAST(sd.match_id AS INTEGER)
JOIN teams bt
    ON TRIM(sd.batting_team) = bt.team_name
JOIN teams bw
    ON TRIM(sd.bowling_team) = bw.team_name
JOIN players p1
    ON TRIM(sd.batsman) = p1.player_name
JOIN players p2
    ON TRIM(sd.bowler) = p2.player_name;

-- STEP 7: Verify imported records
SELECT 'Teams' AS table_name, COUNT(*) AS total_records
FROM teams
UNION ALL
SELECT 'Players', COUNT(*) FROM players
UNION ALL
SELECT 'Matches', COUNT(*) FROM matches
UNION ALL
SELECT 'Deliveries', COUNT(*) FROM deliveries;

PRAGMA foreign_key_check;
