PRAGMA foreign_keys = ON;

CREATE TABLE teams (
    team_id INTEGER PRIMARY KEY,
    team_name TEXT NOT NULL UNIQUE
);

CREATE TABLE players (
    player_id INTEGER PRIMARY KEY,
    player_name TEXT NOT NULL UNIQUE
);

CREATE TABLE matches (
    match_id INTEGER PRIMARY KEY,
    season INTEGER,
    match_date TEXT,
    venue TEXT,
    team1_id INTEGER NOT NULL,
    team2_id INTEGER NOT NULL,
    winner_team_id INTEGER,
    FOREIGN KEY (team1_id) REFERENCES teams(team_id),
    FOREIGN KEY (team2_id) REFERENCES teams(team_id),
    FOREIGN KEY (winner_team_id) REFERENCES teams(team_id)
);

CREATE TABLE deliveries (
    delivery_id INTEGER PRIMARY KEY,
    match_id INTEGER NOT NULL,
    inning INTEGER,
    over_number INTEGER,
    ball_number INTEGER,
    batting_team_id INTEGER NOT NULL,
    bowling_team_id INTEGER NOT NULL,
    batter_id INTEGER NOT NULL,
    bowler_id INTEGER NOT NULL,
    batsman_runs INTEGER DEFAULT 0,
    extra_runs INTEGER DEFAULT 0,
    total_runs INTEGER DEFAULT 0,
    is_wicket INTEGER DEFAULT 0,
    FOREIGN KEY (match_id) REFERENCES matches(match_id),
    FOREIGN KEY (batting_team_id) REFERENCES teams(team_id),
    FOREIGN KEY (bowling_team_id) REFERENCES teams(team_id),
    FOREIGN KEY (batter_id) REFERENCES players(player_id),
    FOREIGN KEY (bowler_id) REFERENCES players(player_id)
);