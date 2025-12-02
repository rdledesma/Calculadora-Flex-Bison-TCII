/* sum.l — Lexer para suma de enteros */

%{
#include "sum.tab.h"
#include <stdlib.h>
%}

%%

[0-9]+     { yylval.number = atoi(yytext); return ENTERO; }

"+"         { return MAS; }

[\n]        { return NL; }

[ \t\r]     ;   /* ignorar espacios */

.           { return OTRO; }

%%

int yywrap() { return 1; }
