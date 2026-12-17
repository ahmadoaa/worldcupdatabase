#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -qAt --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -qAt --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

$PSQL "truncate table games, teams"

cat games.csv | while IFS=',' read -r YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS;
do
  if [[ $YEAR -eq 'year' ]] 
  then
    continue;
  fi

  WINNER_TEAM_ID=$($PSQL "select team_id from teams where name='$WINNER';")
  if [[ -z $WINNER_TEAM_ID ]]
  then
    WINNER_TEAM_ID=$($PSQL "insert into teams(name) values('$WINNER') returning team_id;")
  fi

  OPPONENT_TEAM_ID=$($PSQL "select team_id from teams where name='$OPPONENT';")
  if [[ -z $OPPONENT_TEAM_ID ]]
  then
    OPPONENT_TEAM_ID=$($PSQL "insert into teams(name) values('$OPPONENT') returning team_id;")  
  fi
 
  # insert game
  INSERT_GAME=$($PSQL "insert into games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) values($YEAR, '$ROUND', $WINNER_TEAM_ID, $OPPONENT_TEAM_ID, $WINNER_GOALS, $OPPONENT_GOALS)")
  
done

echo Command completed successfully
