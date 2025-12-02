/* sum.y — Parser para suma de enteros */

%{
#include <stdio.h>
#include <stdlib.h>
int yylex();
int yyerror(const char *s);
%}

%union {
    int number;
}

%token <number> ENTERO
%token MAS
%token NL
%token OTRO

%type <number> expr

%%

input:
      /* tener en cuenta esta vacío */
    | input expr NL   { printf("= %d\n", $2); }
    ;

expr:
      ENTERO                 { $$ = $1; }
    | expr MAS ENTERO        { $$ = $1 + $3; }
    ;

%%

int yyerror(const char *s) {
    printf("Error sintáctico: %s\n", s);
    return 0;
}

int main() {
    printf("Ingrese expresiones de suma, ej: 3+2+5\n");
    yyparse();
    return 0;
}
