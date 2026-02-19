%{
#include <iostream>
#include <string>
#include <fstream>
#include <cstring>
#include "alma.tab.h"
using namespace std;

int column = 1;
int token_start_column = 1;
ofstream out("lexical.txt");

void update_column(int len) {
    column += len;
}

void print_token(const char* token_name, int len) 
{
    out << "[sor: " << yylineno << ", oszlop: " << token_start_column << ", hossz: " << len << "] " << token_name << endl;
}

%}

%option noyywrap
%option yylineno

DIGIT [0-9]
LETTER [a-zA-ZáéíóöőúüűÁÉÍÓÖŐÚÜŰ]
IDENT {LETTER}({LETTER}|{DIGIT}|_)*

%%

"egész"     { token_start_column = column; print_token("EGESZ", yyleng); update_column(yyleng); return EGESZ; }
"valós"     { token_start_column = column; print_token("VALOS", yyleng); update_column(yyleng); return VALOS; }
"igazhamis" { token_start_column = column; print_token("IGAZHAMIS", yyleng); update_column(yyleng); return IGAZHAMIS; }


"tömb"      { token_start_column = column; print_token("TOMB", yyleng); update_column(yyleng); return TOMB; }
"ha"        { token_start_column = column; print_token("HA", yyleng); update_column(yyleng); return HA; }
"akkor"     { token_start_column = column; print_token("AKKOR", yyleng); update_column(yyleng); return AKKOR; }
"különben"  { token_start_column = column; print_token("KULONBEN", yyleng); update_column(yyleng); return KULONBEN; }
"amig"      { token_start_column = column; print_token("AMIG", yyleng); update_column(yyleng); return AMIG; }
"ciklus"    { token_start_column = column; print_token("CIKLUS", yyleng); update_column(yyleng); return CIKLUS; }
"ki"        { token_start_column = column; print_token("KI", yyleng); update_column(yyleng); return KI; }
"be"        { token_start_column = column; print_token("BE", yyleng); update_column(yyleng); return BE; }
"és"        { token_start_column = column; print_token("ES", yyleng); update_column(yyleng); return ES; }
"vagy"      { token_start_column = column; print_token("VAGY", yyleng); update_column(yyleng); return VAGY; }
"nem"       { token_start_column = column; print_token("NEM", yyleng); update_column(yyleng); return NEM; }
"igaz"      { token_start_column = column; print_token("IGAZ", yyleng); update_column(yyleng); return IGAZ; }
"hamis"     { token_start_column = column; print_token("HAMIS", yyleng); update_column(yyleng); return HAMIS; }
"vége"      { token_start_column = column; print_token("VEGE", yyleng); update_column(yyleng); return VEGE; }

"nagyobbegyenlő" { token_start_column = column; print_token("NAGYOBB_EGYENLO", yyleng); update_column(yyleng); return NAGYOBB_EGYENLO; }
"kisebbegyenlő"  { token_start_column = column; print_token("KISEBB_EGYENLO", yyleng); update_column(yyleng); return KISEBB_EGYENLO; }
"egyenlővele"    { token_start_column = column; print_token("EGYENLO_EGYENLO", yyleng); update_column(yyleng); return EGYENLO_EGYENLO; }
"nemegyenlő"     { token_start_column = column; print_token("NEM_EGYENLO", yyleng); update_column(yyleng); return NEM_EGYENLO; }
"egyenlő"        { token_start_column = column; print_token("EGYENLO", yyleng); update_column(yyleng); return EGYENLO; }
"nagyobb"        { token_start_column = column; print_token("NAGYOBB", yyleng); update_column(yyleng); return NAGYOBB; }
"kisebb"         { token_start_column = column; print_token("KISEBB", yyleng); update_column(yyleng); return KISEBB; }
"plusz"          { token_start_column = column; print_token("PLUSZ", yyleng); update_column(yyleng); return PLUSZ; }
"minusz"         { token_start_column = column; print_token("MINUSZ", yyleng); update_column(yyleng); return MINUSZ; }
"szor"           { token_start_column = column; print_token("SZOR", yyleng); update_column(yyleng); return SZOR; }
"osztva"         { token_start_column = column; print_token("OSZT", yyleng); update_column(yyleng); return OSZT; }


{DIGIT}+"."{DIGIT}+     { 
    token_start_column = column; 
    print_token(("VALOS_SZAM(" + string(yytext) + ")").c_str(), yyleng); 
    update_column(yyleng); 
    yylval.str = strdup(yytext);
    return VALOS_SZAM; 
}
{DIGIT}+                { 
    token_start_column = column; 
    print_token(("EGESZ_SZAM(" + string(yytext) + ")").c_str(), yyleng); 
    update_column(yyleng); 
    yylval.str = strdup(yytext);
    return EGESZ_SZAM; 
}
{IDENT}                 { 
    token_start_column = column; 
    print_token(("AZONOSITO(" + string(yytext) + ")").c_str(), yyleng); 
    update_column(yyleng); 
    yylval.str = strdup(yytext);
    return AZONOSITO; 
}

"("     { token_start_column = column; print_token("BAL_ZAROJEL", yyleng); update_column(yyleng); return BAL_ZAROJEL; }
")"     { token_start_column = column; print_token("JOBB_ZAROJEL", yyleng); update_column(yyleng); return JOBB_ZAROJEL; }

"["     { token_start_column = column; print_token("BAL_SZOGZAROJEL", yyleng); update_column(yyleng); return BAL_SZOGZAROJEL; }
"]"     { token_start_column = column; print_token("JOBB_SZOGZAROJEL", yyleng); update_column(yyleng); return JOBB_SZOGZAROJEL; }

";"     { token_start_column = column; print_token("PONTOSVESSZO", yyleng); update_column(yyleng); return PONTOSVESSZO; }
":"     { token_start_column = column; print_token("KETTOSPONT", yyleng); update_column(yyleng); return KETTOSPONT; }


"#".* { token_start_column = column; update_column(yyleng);}


" "             { token_start_column = column; update_column(1); }
"\t"            { token_start_column = column; update_column(4); }
"\n"            { column = 1; }
"\r"            {}


.   {   
        token_start_column = column; 
        out << "[sor: " << yylineno << ", oszlop: " << token_start_column << ", hossz: " << yyleng << "] " << "LEXIKALIS HIBA: Ismeretlen karakter '" << yytext << "'" << endl; 
        update_column(yyleng);
    }

%%