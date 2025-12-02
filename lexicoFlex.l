%{

//Bloque de cabeceras
#include <stdio.h>
#include <string.h> 
#include "sintacticoBison.tab.h"

void showError();
%}

numbers ([0-9])+
alpha ([a-zA-Z])+

%%

"chmod" {yylval.reservada  = yytext; return (CHMOD);}
{numbers} {yylval.number = atoi(yytext); return (ENTERO);}
";" {return (PUNTOCOMA);}

{alpha} {sscanf(yytext, "%s", yylval.cad); return (CADENA);}

.       {showError(); return (OTHER);}
%%


void showError(char * other){
    printf(" <<Error Léxico>> \"%s\" >>", other );
}