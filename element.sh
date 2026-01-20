#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Jika tidak ada argumen
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

INPUT=$1

# Cek berdasarkan atomic_number
if [[ $INPUT =~ ^[0-9]+$ ]]
then
  RESULT=$($PSQL "
    SELECT e.atomic_number, e.name, e.symbol, t.type,
           p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
    FROM elements e
    JOIN properties p USING(atomic_number)
    JOIN types t USING(type_id)
    WHERE e.atomic_number = $INPUT;
  ")
else
  RESULT=$($PSQL "
    SELECT e.atomic_number, e.name, e.symbol, t.type,
           p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
    FROM elements e
    JOIN properties p USING(atomic_number)
    JOIN types t USING(type_id)
    WHERE e.symbol = '$INPUT'
       OR e.name = '$INPUT';
  ")
fi

# Jika tidak ditemukan
if [[ -z $RESULT ]]
then
  echo "I could not find that element in the database."
  exit
fi

# Parsing hasil query
IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$RESULT"

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
# Handle element input and output formatting
# Database query logic