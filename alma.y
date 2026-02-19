%{
#include <iostream>
#include <string>
#include <fstream>
#include <map>
#include <vector>
#include <cstring>
#include <algorithm>
#include <sstream>

using namespace std;

extern int yylex();
extern int yylineno;
extern char* yytext;
extern int column;

void yyerror(const char* s);

ofstream sem_out("semantic.txt");
ofstream code_out("output.py");

struct SymbolData {
    string type;
    string python_name;
};

vector<map<string, SymbolData>> scopes;

int scope_counter = 0;
vector<int> current_scope_id_stack;

void init_scopes() {
    scopes.push_back(map<string, SymbolData>());
    current_scope_id_stack.push_back(0);
}

void enter_scope() {
    scopes.push_back(map<string, SymbolData>());
    scope_counter++;
    current_scope_id_stack.push_back(scope_counter);
    sem_out << "--- Uj blokk (scope) nyitva (ID: " << scope_counter << ") ---" << endl;
}

void exit_scope() {
    scopes.pop_back();
    current_scope_id_stack.pop_back();
    sem_out << "--- Blokk (scope) lezarva ---" << endl;
}

string get_python_name(string name) {
    for (auto it = scopes.rbegin(); it != scopes.rend(); ++it) {
        if (it->find(name) != it->end()) {
            return (*it)[name].python_name;
        }
    }
    sem_out << "HIBA [sor: " << yylineno << "]: '" << name << "' valtozo nincs deklaralva!" << endl;
    return name + "_ERROR";
}

string get_symbol_type(string name) {
    for (auto it = scopes.rbegin(); it != scopes.rend(); ++it) {
        if (it->find(name) != it->end()) {
            return (*it)[name].type;
        }
    }
    return "ismeretlen";
}

void add_symbol(string name, string type) {
    if (scopes.back().find(name) != scopes.back().end()) {
        sem_out << "Figyelmeztetes [sor: " << yylineno << "]: '" << name << "' mar deklaralva ebben a scope-ban." << endl;
    }
    
    string unique_name = name + "_" + to_string(current_scope_id_stack.back());

    SymbolData data;
    data.type = type;
    data.python_name = unique_name;

    scopes.back()[name] = data;
    sem_out << "Valtozo deklaralva [sor: " << yylineno << "]: '" << name << "' -> '" << unique_name << "' (" << type << ")" << endl;
}

struct CodeBlock {
    vector<string> lines;
    int indent;
};

int current_indent = 0;

void write_code(string code) {
    for(int i = 0; i < current_indent; i++) {
        code_out << "    ";
    }
    code_out << code << "\n";
}
%}

%error-verbose

%union {
    char* str;
    int token;
    struct {
        char* code;
        char* type;
    } expr;
}

%token EGESZ VALOS IGAZHAMIS
%token HA AKKOR KULONBEN
%token AMIG CIKLUS
%token KI BE
%token ES VAGY NEM
%token IGAZ HAMIS
%token VEGE
%token NAGYOBB_EGYENLO KISEBB_EGYENLO EGYENLO_EGYENLO NEM_EGYENLO
%token EGYENLO NAGYOBB KISEBB
%token PLUSZ MINUSZ SZOR OSZT
%token <str> VALOS_SZAM EGESZ_SZAM AZONOSITO
%token BAL_ZAROJEL JOBB_ZAROJEL
%token PONTOSVESSZO KETTOSPONT
%token TOMB BAL_SZOGZAROJEL JOBB_SZOGZAROJEL 

%type <token> tipus
%type <expr> kifejezes

%nonassoc AKKOR
%nonassoc KULONBEN
%left VAGY
%left ES
%left EGYENLO_EGYENLO NEM_EGYENLO
%left NAGYOBB KISEBB NAGYOBB_EGYENLO KISEBB_EGYENLO
%left PLUSZ MINUSZ
%left SZOR OSZT
%right NEM

%%

program: utasitas_lista 
         { 
             sem_out << "Program elemzes befejezve." << endl; 
         }
       | error { yyerror("Hibas program struktura"); }
       ;

utasitas_lista: utasitas
              | utasitas_lista utasitas
              ;

utasitas: deklaracio
        | ertekadas
        | io_utasitas
        | ha_utasitas
        | ciklus_utasitas
        | error PONTOSVESSZO { yyerror("Hibas utasitas"); }
        ;

scope_be: { enter_scope(); } ;
scope_ki: { exit_scope(); } ;

deklaracio: tipus AZONOSITO EGYENLO kifejezes PONTOSVESSZO
         {
             string type_name;
             if ($1 == EGESZ) type_name = "egesz";
             else if ($1 == VALOS) type_name = "valos";
             else if ($1 == IGAZHAMIS) type_name = "igazhamis";
             
             add_symbol($2, type_name);
             
             string py_name = get_python_name($2);
             
             write_code(py_name + " = " + $4.code);
         }
         | tipus TOMB AZONOSITO BAL_SZOGZAROJEL EGESZ_SZAM JOBB_SZOGZAROJEL PONTOSVESSZO
         {
             string type_name;
             string init_val;
             if ($1 == EGESZ) { type_name = "egesz_tomb"; init_val = "0"; }
             else if ($1 == VALOS) { type_name = "valos_tomb"; init_val = "0.0"; }
             else if ($1 == IGAZHAMIS) { type_name = "igazhamis_tomb"; init_val = "False"; }

             add_symbol($3, type_name);
             string py_name = get_python_name($3);

             sem_out << "Tomb deklaracio: " << $3 << " (" << py_name << ")" << endl;
             write_code(py_name + " = [" + init_val + "] * " + string($5));
         }
         ;

tipus: EGESZ      { $$ = EGESZ; }
     | VALOS      { $$ = VALOS; }
     | IGAZHAMIS  { $$ = IGAZHAMIS; }
     ;

ertekadas: AZONOSITO EGYENLO kifejezes PONTOSVESSZO
         {
             sem_out << "Ertekadas: " << $1 << endl;
             string py_name = get_python_name($1);
             write_code(py_name + " = " + $3.code);
         }
         | AZONOSITO BAL_SZOGZAROJEL kifejezes JOBB_SZOGZAROJEL EGYENLO kifejezes PONTOSVESSZO
         {
             sem_out << "Tomb ertekadas: " << $1 << endl;
             string py_name = get_python_name($1);
             write_code(py_name + "[" + $3.code + "] = " + $6.code);
         }
         ;

io_utasitas: KI BAL_ZAROJEL kifejezes JOBB_ZAROJEL PONTOSVESSZO
           { 
               sem_out << "Kiiras utasitas" << endl; 
               write_code(string("print(") + $3.code + ")");
           }
           | BE BAL_ZAROJEL AZONOSITO JOBB_ZAROJEL PONTOSVESSZO
           { 
               sem_out << "Beolvasas utasitas: " << $3 << endl;
               string py_name = get_python_name($3);
               write_code(py_name + " = input()");
           }
           ;

ha_fej: HA kifejezes AKKOR KETTOSPONT
      { 
          write_code(string("if ") + $2.code + ":");
          current_indent++;
      }
      ;

ha_ag_kozos: ha_fej scope_be utasitas_lista scope_ki ;

ha_utasitas: ha_ag_kozos VEGE PONTOSVESSZO
           { 
               sem_out << "Ha utasitas (egyagu)" << endl; 
               current_indent--;
           }
           | ha_ag_kozos KULONBEN 
           {
               current_indent--;
               write_code("else:");
               current_indent++;
           }
           KETTOSPONT scope_be utasitas_lista scope_ki VEGE PONTOSVESSZO
           { 
               sem_out << "Ha utasitas (ketagu)" << endl; 
               current_indent--;
           }
           ;

ciklus_fej: AMIG kifejezes CIKLUS KETTOSPONT
          {
               write_code(string("while ") + $2.code + ":");
               current_indent++;
          }
          ;

ciklus_utasitas: ciklus_fej scope_be utasitas_lista scope_ki VEGE PONTOSVESSZO
               { 
                   sem_out << "Ciklus utasitas" << endl; 
                   current_indent--;
               }
               ;

kifejezes: EGESZ_SZAM
         { 
             $$.code = $1;
             $$.type = strdup("egesz");
         }
         | VALOS_SZAM
         { 
             $$.code = $1;
             $$.type = strdup("valos");
         }
         | IGAZ
         { 
             $$.code = strdup("True");
             $$.type = strdup("igazhamis");
         }
         | HAMIS
         { 
             $$.code = strdup("False");
             $$.type = strdup("igazhamis");
         }
         | AZONOSITO
         { 
             string py_name = get_python_name($1);
             string var_type = get_symbol_type($1);
             sem_out << "Valtozo olvasasa: " << $1 << " -> " << py_name << endl;
             $$.code = strdup(py_name.c_str());
             $$.type = strdup(var_type.c_str());
         }
         | AZONOSITO BAL_SZOGZAROJEL kifejezes JOBB_SZOGZAROJEL
         {
             string py_name = get_python_name($1);
             string tmp = py_name + "[" + $3.code + "]";
             $$.code = strdup(tmp.c_str());
             
             string var_type = get_symbol_type($1);
             if (var_type == "egesz_tomb") $$.type = strdup("egesz");
             else if (var_type == "valos_tomb") $$.type = strdup("valos");
             else if (var_type == "igazhamis_tomb") $$.type = strdup("igazhamis");
             else $$.type = strdup("ismeretlen");
         }
         | EGESZ BAL_ZAROJEL kifejezes JOBB_ZAROJEL
         {
             string tmp = string("int(") + $3.code + ")";
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("egesz");
         }
         | VALOS BAL_ZAROJEL kifejezes JOBB_ZAROJEL
         {
             string tmp = string("float(") + $3.code + ")";
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("valos");
         }
         | BAL_ZAROJEL kifejezes JOBB_ZAROJEL
         {
             string tmp = string("(") + $2.code + ")";
             $$.code = strdup(tmp.c_str());
             $$.type = $2.type;
         }
         | kifejezes PLUSZ kifejezes
         { 
             string left_type = $1.type;
             string right_type = $3.type;
             
             // Típusellenőrzés
             if ((left_type == "egesz" && right_type == "valos") ||
                 (left_type == "valos" && right_type == "egesz")) {
                 sem_out << "HIBA [sor: " << yylineno 
                         << "]: Tipus inkompatibilis: " 
                         << left_type << " plusz " << right_type << endl;
             }
             
             string tmp = string($1.code) + " + " + $3.code;
             $$.code = strdup(tmp.c_str());
             
             if (left_type == "valos" || right_type == "valos")
                 $$.type = strdup("valos");
             else
                 $$.type = strdup("egesz");
         }
         | kifejezes MINUSZ kifejezes
         { 
             string left_type = $1.type;
             string right_type = $3.type;
             
             if ((left_type == "egesz" && right_type == "valos") ||
                 (left_type == "valos" && right_type == "egesz")) {
                 sem_out << "HIBA [sor: " << yylineno 
                         << "]: Tipus inkompatibilis: " 
                         << left_type << " minusz " << right_type << endl;
             }
             
             string tmp = string($1.code) + " - " + $3.code;
             $$.code = strdup(tmp.c_str());
             
             if (left_type == "valos" || right_type == "valos")
                 $$.type = strdup("valos");
             else
                 $$.type = strdup("egesz");
         }
         | kifejezes SZOR kifejezes
         { 
             string left_type = $1.type;
             string right_type = $3.type;
             
             if ((left_type == "egesz" && right_type == "valos") ||
                 (left_type == "valos" && right_type == "egesz")) {
                 sem_out << "HIBA [sor: " << yylineno 
                         << "]: Tipus inkompatibilis: " 
                         << left_type << " szor " << right_type << endl;
             }
             
             string tmp = string($1.code) + " * " + $3.code;
             $$.code = strdup(tmp.c_str());
             
             if (left_type == "valos" || right_type == "valos")
                 $$.type = strdup("valos");
             else
                 $$.type = strdup("egesz");
         }
         | kifejezes OSZT kifejezes
         { 
             string left_type = $1.type;
             string right_type = $3.type;
             
             if ((left_type == "egesz" && right_type == "valos") ||
                 (left_type == "valos" && right_type == "egesz")) {
                 sem_out << "HIBA [sor: " << yylineno 
                         << "]: Tipus inkompatibilis: " 
                         << left_type << " osztva " << right_type << endl;
             }
             
             string tmp = string($1.code) + " / " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("valos");
         }
         | kifejezes NAGYOBB kifejezes
         { 
             string tmp = string($1.code) + " > " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         | kifejezes KISEBB kifejezes
         { 
             string tmp = string($1.code) + " < " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         | kifejezes NAGYOBB_EGYENLO kifejezes
         { 
             string tmp = string($1.code) + " >= " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         | kifejezes KISEBB_EGYENLO kifejezes
         { 
             string tmp = string($1.code) + " <= " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         | kifejezes EGYENLO_EGYENLO kifejezes
         { 
             string tmp = string($1.code) + " == " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         | kifejezes NEM_EGYENLO kifejezes
         { 
             string tmp = string($1.code) + " != " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         | kifejezes ES kifejezes
         { 
             string tmp = string($1.code) + " and " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         | kifejezes VAGY kifejezes
         { 
             string tmp = string($1.code) + " or " + $3.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         | NEM kifejezes
         { 
             string tmp = string("not ") + $2.code;
             $$.code = strdup(tmp.c_str());
             $$.type = strdup("igazhamis");
         }
         ;

%%

void yyerror(const char* s) {
    cerr << "Szintaktikai hiba [sor: " << yylineno << ", oszlop: " << column << "]: " << s << endl;
    sem_out << "SZINTAKTIKAI HIBA [sor: " << yylineno << "]: " << s << endl;
}

int main() {
    init_scopes();
    
    if (yyparse() == 0) {
        cout << "A szintaktikai elemzes sikeresen befejezodott." << endl;
    } else {
        cerr << "Hibak tortent az elemzes soran." << endl;
    }
    
    sem_out.close();
    code_out.close();
    return 0;
}