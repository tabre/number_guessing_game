#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --tuples-only -c"

user() {
    N=0
    rand_num=$(( $RANDOM % 1000 + 1 ))
    echo -e "Enter your username: "
    read un
    user=$($PSQL "SELECT username, games, best FROM games WHERE username = '$un'")

    if [[ -z $user ]]; then
        echo $user
        echo -e "\nWelcome, $un! It looks like this is your first time here."
        echo -e "\nGuess the secret number between 1 and 1000:\n"
        play $rand_num $un $N
    else
        echo $user | while read username bar games bar best
        do
            echo -e "Welcome back, $un! You have played $games games, and your best game took $best guesses."
        done
        echo -e "\nGuess the secret number between 1 and 1000:\n"
        play $rand_num $un $N
    fi
}

play() {
    read num
    N=$((N + 1))
    if [[ ! $num =~ ^[[0-9]+$ ]]; then
        echo -e "\nThat is not an integer, guess again:\n"
    else
        if [[ "$num" < $rand_num ]]; then
            echo -e "\nIt's higher than that, guess again:\n"
            play $rand_num $N
        elif [[ "$num" > $rand_num ]]; then
            echo -e "\nIt's lower than that, guess again:\n"
            play $rand_num $N
        else
            echo -e "You guessed it in $N tries. The secret number was $rand_num. Nice job!"
            insert $un $N
        fi
    fi
}

insert(){
    user_data=$($PSQL "SELECT username, games, best FROM games")
    echo $user_data | while read username bar games bar best

    do
        user_exist=$($PSQL "SELECT username FROM games WHERE username = '$un'")

        if [[ -z $user_exist ]]; then
            insert_new=$($PSQL "INSERT INTO games(username, games, best) VALUES('$un', 1, $N)")
        else
            if [[ $best > $N ]]; then
                insert_game=$($PSQL "UPDATE games SET games = games + 1 WHERE username='$un'")
            else
                insert_new_record=$($PSQL "UPDATE games SET (games, best) = (games + 1, $N) WHERE username = '$un'")
            fi
        fi
    done
}

user
