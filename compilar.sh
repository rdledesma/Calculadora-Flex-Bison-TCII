#!/bin/bash
    clear
echo "inicio de bison y flex"
    flex  -l lexicoFlex.l
    bison -dv sintacticoBison.y
    gcc -o main sintacticoBison.tab.c lex.yy.c -lfl

echo "fin"
