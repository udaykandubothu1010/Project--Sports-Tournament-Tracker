CREATE DATABASE sports_tournment;
use sports_tournment;

-- Teams Table
CREATE TABLE Teams (
    team_id INT PRIMARY KEY AUTO_INCREMENT,
    team_name VARCHAR(50) NOT NULL
);

-- Players Table
CREATE TABLE Players (
    player_id INT PRIMARY KEY AUTO_INCREMENT,
    player_name VARCHAR(50) NOT NULL,
    team_id INT,
    FOREIGN KEY (team_id) REFERENCES Teams(team_id)
);

-- Matches Table
CREATE TABLE Matches (
    match_id INT PRIMARY KEY AUTO_INCREMENT,
    match_date DATE,
    team1_id INT,
    team2_id INT,
    team1_score INT,
    team2_score INT,
    FOREIGN KEY (team1_id) REFERENCES Teams(team_id),
    FOREIGN KEY (team2_id) REFERENCES Teams(team_id)
);

-- Stats Table
CREATE TABLE Stats (
    stat_id INT PRIMARY KEY AUTO_INCREMENT,
    match_id INT,
    player_id INT,
    goals INT DEFAULT 0,
    assists INT DEFAULT 0,
    FOREIGN KEY (match_id) REFERENCES Matches(match_id),
    FOREIGN KEY (player_id) REFERENCES Players(player_id)
);



INSERT INTO Teams (team_name) VALUES ('Lions'), ('Tigers'), ('Eagles');


INSERT INTO Players (player_name, team_id) VALUES
('Alice', 1), ('Bob', 1),
('Charlie', 2), ('David', 2),
('Ethan', 3);


INSERT INTO Matches (match_date, team1_id, team2_id, team1_score, team2_score) VALUES
('2025-08-10', 1, 2, 2, 3),
('2025-08-12', 2, 3, 1, 1),
('2025-08-15', 1, 3, 3, 0);


INSERT INTO Stats (match_id, player_id, goals, assists) VALUES
(1, 1, 1, 0), (1, 2, 1, 1), (1, 3, 2, 0), (1, 4, 1, 1),
(2, 3, 0, 1), (2, 4, 1, 0), (2, 5, 1, 0),
(3, 1, 2, 0), (3, 2, 1, 2), (3, 5, 0, 1);

SELECT * from Teams;
SELECT* from players;
SELECT * from matches;
SELECT * from stats;

-- all matches with results
SELECT m.match_id, m.match_date, t1.team_name AS Team1, m.team1_score, t2.team_name AS Team2, m.team2_score
FROM Matches m
JOIN Teams t1 ON m.team1_id = t1.team_id
JOIN Teams t2 ON m.team2_id = t2.team_id
ORDER BY m.match_date;

-- Top player scores,goals
SELECT p.player_name, SUM(s.goals) AS total_goals
FROM Stats s
JOIN Players p ON s.player_id = p.player_id
GROUP BY p.player_id, p.player_name
ORDER BY total_goals DESC;

-- Player Goal Leaderboard
CREATE VIEW Player_Goal_Leaderboard AS
SELECT p.player_name, t.team_name, SUM(s.goals) AS total_goals
FROM Stats s
JOIN Players p ON s.player_id = p.player_id
JOIN Teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.player_name, t.team_name
ORDER BY total_goals DESC;


SELECT * FROM Player_Goal_Leaderboard;

-- Team Points Table (Win=3, Draw=1, Loss=0)
CREATE VIEW Team_Points_Table AS
SELECT
    t.team_name,
    SUM(
        CASE
            WHEN (m.team1_id = t.team_id AND m.team1_score > m.team2_score) OR
                 (m.team2_id = t.team_id AND m.team2_score > m.team1_score) THEN 3
            WHEN m.team1_score = m.team2_score THEN 1
            ELSE 0
        END
    ) AS points
FROM Teams t
LEFT JOIN Matches m ON t.team_id = m.team1_id OR t.team_id = m.team2_id
GROUP BY t.team_id, t.team_name
ORDER BY points DESC;

SELECT * FROM Team_Points_Table;

-- Average goals per match for each player
WITH Player_Matches AS (
    SELECT p.player_name, COUNT(DISTINCT s.match_id) AS matches_played, SUM(s.goals) AS total_goals
    FROM Stats s
    JOIN Players p ON s.player_id = p.player_id
    GROUP BY p.player_id, p.player_name
)
SELECT player_name, matches_played, total_goals, 
       ROUND(total_goals / matches_played, 2) AS avg_goals_per_match
FROM Player_Matches;

-- Team performance report (goals & points)
SELECT t.team_name, 
       COUNT(DISTINCT m.match_id) AS matches_played,
       SUM(
           CASE
               WHEN m.team1_id = t.team_id THEN m.team1_score
               ELSE m.team2_score
           END
       ) AS total_goals,
       tpt.points
FROM Teams t
LEFT JOIN Matches m ON t.team_id = m.team1_id OR t.team_id = m.team2_id
LEFT JOIN Team_Points_Table tpt ON t.team_name = tpt.team_name
GROUP BY t.team_id, t.team_name, tpt.points
ORDER BY tpt.points DESC;







