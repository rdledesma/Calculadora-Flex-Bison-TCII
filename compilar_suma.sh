#!/bin/bash
clear
echo "Compilando sum..."

flex sum.l
bison -dv sum.y
gcc -o sum sum.tab.c lex.yy.c -lfl

echo "Listo. Ejecuta: ./sum"
