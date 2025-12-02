# Paso a paso con nuestra primer gramática en código #

Vamos a empezar desde definición de una gramática que simplemente reconozca expresiones
aritméticas simples.

Luego procederemos a utilizar un lexer(Flex) y un parser (Bison) que acepten y evalúen sumas de enteros (por ejemplo 1 + 2 +3).

Esta es la primer etapa del proyecto. Luego añadiremos algunas funcionalidades adicionales como variables, asignación, etc. En este apartado solo vamos a trabajar con sumas. 

## 1 Idea y Gramática informal 
Nuestro objetivo sera poder sistmatizar el reconocimiento de sentencias (expresiones) de texto que contengan sumas de enteros y poder evaluarlas.

Por ejemplo.

1 + 2 + 3

42 + 8

y devuelva el resultado por línea. No hay paréntesis, no hay variables, solo números y el operador +.


De manera coloquial la gramática que describe esto podría expresarse de la siguiente manera.

expr = expr + NUMBER | NUMBER

si a esto lo llevamos a BNF podríamos definir.

~~~
expr -> expr '+' NUMBER
      | NUMBER
~~~

Nota: usamos recursión izquierda (expr -> expr + NUMBER) para que reglas tipo 1 + 2 + 3 se acumulen como (1 + 2) + 3 (asociatividad izquierda), que es exactamente lo que queremos para la suma.


## 2 ¿Qué hacer después de definir la gramática?

Una vez que ya tenemos claro **qué** queremos reconocer (esto se expresa mediante la gramática informal y formal), el siguiente paso es entender cómo convertir esa gramática en un programa que pueda leer texto real, es decir, la entrada del usuario.

Como se visto en los apuntes en clases, para esto necesitamos un **analizador léxico** + **analizador sintático**

Aunque se pueden utilizar distintas herramientas para esto, vamos a optar por usar:

* Flex → construye el lexer (analizador léxico).
* Bison → construye el parser (analizador sintáctico).

La idea detras del uso de estas herramientas es fundamental, 
 * Flex trocea el texto en tokens, luego
 *  Bison interpreta esos tokens según la gramática.

### Construyendo el lexer con Flex.

Teniendo en cuenta que vamos  a usar Flex para leer caracteres (por ejemplo "1 + 2 + 23") y transformarlos en unidades significativas llamadas **tokens**.

| Texto leído    | Token que produce |
| -------------- | ----------------- |
| `1`            | NUMBER(1)         |
| `+`            | `+`               |
| `23`           | NUMBER(23)        |
| salto de línea | `\n`              |


Esto simplifica muchísimo el trabajo del parser.
En vez de lidiar con caracteres sueltos, recibe elementos ya clasificados.

En este paso creamos el archivo:
sum.l

Allí definimos:

* qué patrones representan números

* qué hacer con espacios

* cómo devolver cada token a Bison


### Estructura general de un programa Flex
Un fichero de Flex (.l) se divide conceptualmente en tres partes (separadas por %%):

Prologo / código C inicial (%{ ... %})
Código C que se copia literalmente al principio del .c generado. Aquí se incluyen #include (por ejemplo el header generado por Bison), declaraciones de variables globales, prototipos, #define útiles, y configuraciones.

Reglas (patterns → acciones) (entre %% y %%)
La sección central: una lista de pares patrón acción donde cada patrón es una expresión regular; cuando Flex encuentra texto que coincide, ejecuta la acción C correspondiente. Éstas son las que definen el comportamiento del lexer.

Código C adicional (después del segundo %%)
Funciones auxiliares (por ejemplo int yywrap(void) si se necesita), main() opcional para testeo si quieres que el lexer sea un programa autónomo, o funciones helper usadas en las acciones.

Además, Flex ofrece directivas/ordenes como %option, y un conjunto de macros variables útiles:

yytext → puntero char * al texto que coincidió con el patrón.

yyleng → longitud en bytes de yytext.

yylex() → función generada que ejecuta el análisis (escanea la entrada y ejecuta acciones).

yyin → FILE * por defecto stdin (puedes cambiarlo para leer desde un archivo).

yyout → FILE * por defecto stdout.

Otros puntos importantes:

Orden de las reglas: Flex aplica la primera regla que coincide siguiendo la política del “longest match” y, en empate, la regla que aparece más arriba.

Start conditions: permiten tener estados del lexer (por ejemplo para manejar strings o comentarios multilínea).

Reentrancia / thread-safety: con %option reentrant puedes pedir que el lexer no use variables globales y sea reentrante.

Interacción con Bison: cuando el lexer se integra con Bison, las acciones devuelven tokens usando return <TOKEN>; y pasan valores semánticos usando la variable yylval (o yylval dentro de la unión YYSTYPE). Para esto hay que #include "nombre.tab.h" (header generado por Bison) en el prologo.

```

/* sum.l - lexer para integrar con Bison (sum_simple.y) */
%{
/* --- Prologo C --- */
#include "sum_simple.tab.h"   /* contiene la enum de tokens y la declaración de yylval */
#include <stdlib.h>           /* atoi */
#include <stdio.h>            /* opcional: para debug */
%}

/* --- Reglas --- */
%%

[ \t]+              { /* ignorar espacios y tabs */ }

/* números: una o más cifras (sin signo en esta versión).
   Guardamos el valor numérico en yylval.ival y devolvemos el token NUMBER */
[0-9]+              {
                      yylval.ival = atoi(yytext);
                      return NUMBER;
                    }

/* símbolo + como token de un solo carácter (Bison acepta '+' literal) */
"+"                 { return '+'; }

/* salto de línea: lo devolvemos a Bison como '\n' (útil para delimitar líneas) */
"\n"                { return '\n'; }

/* cualquier otro caracter no reconocido: podemos emitir un error o ignorarlo.
   Aquí notificamos al usuario y seguimos (no retornamos token). */
.                   { fprintf(stderr, "Lexer: carácter no reconocido: '%s'\\n", yytext); }

%%

/* Código C adicional */

/* Si trabajamos con Bison, normalmente no definimos main aquí.
   yywrap se necesita para que flex sepa qué hacer al llegar al EOF. */
int yywrap(void) { return 1; }

```





### Construyendo el parser con Bison (analizador Sintáctico).

El analizador sintáctico sirve para  interpretar la secuencia de tokens según la gramática.
Cuando reconoce que una secuencia forma una expresión válida, ejecuta una acción asociada (por ejemplo, realizar la suma).

Este paso se basa directamente en la gramática que definimos.

Esto será implementado mediante un archivo sum.y, y en el serán definidos.

* los tokens que vienen del lexer.
* las reglas gramaticales
* las acciones semánticas (esto no es mas que el códido C en este caso, que evalúa la suma).
* qué imprimir como resultado.
