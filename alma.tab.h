
/* A Bison parser, made by GNU Bison 2.4.1.  */

/* Skeleton interface for Bison's Yacc-like parsers in C
   
      Copyright (C) 1984, 1989, 1990, 2000, 2001, 2002, 2003, 2004, 2005, 2006
   Free Software Foundation, Inc.
   
   This program is free software: you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation, either version 3 of the License, or
   (at your option) any later version.
   
   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.
   
   You should have received a copy of the GNU General Public License
   along with this program.  If not, see <http://www.gnu.org/licenses/>.  */

/* As a special exception, you may create a larger work that contains
   part or all of the Bison parser skeleton and distribute that work
   under terms of your choice, so long as that work isn't itself a
   parser generator using the skeleton or a modified version thereof
   as a parser skeleton.  Alternatively, if you modify or redistribute
   the parser skeleton itself, you may (at your option) remove this
   special exception, which will cause the skeleton and the resulting
   Bison output files to be licensed under the GNU General Public
   License without this special exception.
   
   This special exception was added by the Free Software Foundation in
   version 2.2 of Bison.  */


/* Tokens.  */
#ifndef YYTOKENTYPE
# define YYTOKENTYPE
   /* Put the tokens into the symbol table, so that GDB and other debuggers
      know about them.  */
   enum yytokentype {
     EGESZ = 258,
     VALOS = 259,
     IGAZHAMIS = 260,
     HA = 261,
     AKKOR = 262,
     KULONBEN = 263,
     AMIG = 264,
     CIKLUS = 265,
     KI = 266,
     BE = 267,
     ES = 268,
     VAGY = 269,
     NEM = 270,
     IGAZ = 271,
     HAMIS = 272,
     VEGE = 273,
     NAGYOBB_EGYENLO = 274,
     KISEBB_EGYENLO = 275,
     EGYENLO_EGYENLO = 276,
     NEM_EGYENLO = 277,
     EGYENLO = 278,
     NAGYOBB = 279,
     KISEBB = 280,
     PLUSZ = 281,
     MINUSZ = 282,
     SZOR = 283,
     OSZT = 284,
     VALOS_SZAM = 285,
     EGESZ_SZAM = 286,
     AZONOSITO = 287,
     BAL_ZAROJEL = 288,
     JOBB_ZAROJEL = 289,
     PONTOSVESSZO = 290,
     KETTOSPONT = 291,
     TOMB = 292,
     BAL_SZOGZAROJEL = 293,
     JOBB_SZOGZAROJEL = 294
   };
#endif



#if ! defined YYSTYPE && ! defined YYSTYPE_IS_DECLARED
typedef union YYSTYPE
{

/* Line 1676 of yacc.c  */
#line 102 "alma.y"

    char* str;
    int token;
    struct {
        char* code;
        char* type;
    } expr;



/* Line 1676 of yacc.c  */
#line 102 "alma.tab.h"
} YYSTYPE;
# define YYSTYPE_IS_TRIVIAL 1
# define yystype YYSTYPE /* obsolescent; will be withdrawn */
# define YYSTYPE_IS_DECLARED 1
#endif

extern YYSTYPE yylval;


