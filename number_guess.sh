#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess --tuples-only -c"
echo "Enter your username: "
read USERNAME
USER_ID=$($PSQL "SELECT user_id FROM users WHERE name = '$USERNAME';")
if [[ -z $USER_ID ]]
then
  RESULT=$($PSQL "INSERT INTO users(name) VALUES('$USERNAME');")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE name = '$USERNAME';")
else
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE user_id = $USER_ID;")
  BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE user_id = $USER_ID;")
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses." 
fi

echo "Guess the secret number between 1 and 1000:"

SECRET_NUMBER=$((1 + $RANDOM % 1000))
GUESS_COUNT=0 
echo $SECRET_NUMBER
until [[ $GUESSED_NUMBER == $SECRET_NUMBER ]]
do
  read GUESSED_NUMBER
  (( GUESS_COUNT++ ))
  re='^[0-9]+$'
  if ! [[ $GUESSED_NUMBER =~ $re ]]
  then
   echo "That is not an integer, guess again:r"
  else
    if [[ $GUESSED_NUMBER ]]
    then
      if [[ $GUESSED_NUMBER < $SECRET_NUMBER ]]
      then
        echo "It's higher than that, guess again:"
      fi
      if [[ $GUESSED_NUMBER > $SECRET_NUMBER ]]
      then
        echo "It's lower than that, guess again:"
      fi
    fi
  fi
done
echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
(( GAMES_PLAYED++ ))
if [[ ${#BEST_GAME} = 0 || $GUESS_COUNT -lt $BEST_GAME ]]
then
  RESULT=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED, best_game = $GUESS_COUNT WHERE user_id = $USER_ID")
else
  RESULT=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED WHERE user_id = $USER_ID")
fi
