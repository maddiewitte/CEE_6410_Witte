$onText
Maddie Witte
maddie.witte@usu.edu
CEE 6410
November, 2026

Homework 3: Linear Programming in GAMS


Problem:
Maximizing profits from irrigation below a reservoir.


A farmer is using a diversion from a reservoir to water his crops. The reservoir has an intial storage 3,000 af and a maximum capacity 9,000 af. Any water over the
storage capacity is spilled to a river. The final storage must be 3,000 af or more. The inflow and economic benefits are found in the table below.

            Inflow af   Irrigation Benefits $/af
June        5000        150
July        3200        170
August      2000        425

$offText

* Define sets
Sets t months /Jun, Jul, Aug/
     l locations /Sto, Div, Spl/;
     
* Define parameters
Parameters I(t) inflow af /Jun 5000, Jul 3200, Aug 2000/
           b(t) benefit $ per af /Jun 150, Jul 170, Aug 425/;
           

Scalars C capacity af /9000/, S0 initial storage af /3000/;


Positive Variable Vol(l,t) volume af;

Variable Z total benefit $;

Equations Obj, Bal(t), Cap(t), EndSto(t);
Obj.. Z =e= sum(t, b(t)*Vol('Div',t));
Bal(t).. Vol('Sto',t) =e= S0$(ord(t)=1) + Vol('Sto',t-1)
         + I(t) - Vol('Div',t) - Vol('Spl',t);
Cap(t).. Vol('Sto',t) =l= C;
EndSto(t)$(ord(t)=card(t)).. Vol('Sto',t) =g= S0;

Model Reservoir /all/;

Solve Reservoir using LP maximizing Z;
Display Vol.l, Vol.m, Z.l, Bal.m, Cap.m, EndSto.m;