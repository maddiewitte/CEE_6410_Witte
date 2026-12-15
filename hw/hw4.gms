$onText
Maddie Witte
maddie.witte@usu.edu
CEE 6410
Homework 4: Reservoir Operation 2 Electric Boogaloo


Problem: A 9-unit reservoir starts with 5 units and must end month 6 with at least 5. Turbines pass up to
4 units per month and other releases bypass them. At least 1 unit must remain in the river at point A each
month. Irrigation demand has no upper limit. The goal is to maximize combined hydropower and irrigation
benefits.

Month   Inflow (units)    Hydropower Benefits ($/unit)    Irrigation Benefits ($/unit)
1       2                 1.6                             1.0
2       2                 1.7                             1.2
3       3                 1.8                             1.9
4       4                 1.9                             2.0
5       3                 2.0                             2.2
6       2                 2.0                             2.2

$offText

* Define sets
Set t months /m1*m6/;

* Define parameters
Parameters
  Inflow(t) inflow units  /m1 2, m2 2, m3 3, m4 4, m5 3, m6 2/
  HB(t) hydropower benefit     /m1 1.6, m2 1.7, m3 1.8, m4 1.9, m5 2.0, m6 2.0/
  IB(t) irrigation benefit /m1 1.0, m2 1.2, m3 1.9, m4 2.0, m5 2.2, m6 2.2/
  qmin(t) minimum river flow at point A;
qmin(t) = 1;

* Define scalers
Scalars
  Kmax reservoir capacity units /9/
  S0   initial storage units    /5/
  Tmax turbine capacity   /4/;

* Define variables
Positive Variables
  Stor(t) end-of-month storage
  Turb(t) turbine release
  Byp(t)  bypass release
  Irr(t)  irrigation diversion
  Riv(t)  river flow at point A;

Variable Z total benefit;

* Define equations
Equations Obj, Bal(t), Node(t), Cap(t), TurbCap(t), MinQ(t), EndSto(t);

* Objective Function
Obj..      Z =e= sum(t, HB(t)*Turb(t) + IB(t)*Irr(t));

* Mass balance
Bal(t)..   Stor(t) =e= S0$(ord(t)=1) + Stor(t-1) + Inflow(t) - Turb(t) - Byp(t);

* Diversion at Point A between turbine, bypass, and irrigation
Node(t)..  Riv(t) =e= Turb(t) + Byp(t) - Irr(t);

* Max reservoir storage capacity
Cap(t)..   Stor(t) =l= Kmax;

* Max cap. of the turbines for hydropower
TurbCap(t).. Turb(t) =l= Tmax;

* Minimum flow requirement
MinQ(t)..  Riv(t) =g= qmin(t);

* Final minimum storage
EndSto(t)$(ord(t)=card(t)).. Stor(t) =g= S0;

* Define and run full model for each circumstance
Model Reservoir /all/;


* Part A w/ just base case
Solve Reservoir using LP maximizing Z;
Display Z.l, Stor.l, Turb.l, Byp.l, Irr.l, Riv.l;
Display Bal.m, Cap.m, TurbCap.m, MinQ.m, EndSto.m, Irr.m;

Parameter BaseIrr(t), Zbase;
BaseIrr(t) = Irr.l(t);
Zbase = Z.l;

$onText
* B-1 w/ storage capacity expanded by one unit
Parameter dZcap;
Kmax = 10;
Solve Reservoir using LP maximizing Z;
dZcap = Z.l - Zbase;
Display Z.l, Stor.l, Turb.l, Byp.l, Irr.l, Riv.l;
Display Bal.m, Cap.m, TurbCap.m, MinQ.m, EndSto.m, Irr.m;
Display dZcap;
Kmax = 9;


* B-2 and part C increase streamflow requirement every month
Set k /k1*k4/;
Parameter qtest(k) /k1 1.25, k2 1.333333, k3 1.5, k4 2/;
Parameter Zq(k), X3(k);
loop(k,
  qmin(t) = qtest(k);
  Solve Reservoir using LP maximizing Z;
  Zq(k) = Z.l;
  X3(k) = Irr.l('m3');
);
Display Z.l, Stor.l, Turb.l, Byp.l, Irr.l, Riv.l;
Display Bal.m, Cap.m, TurbCap.m, MinQ.m, EndSto.m, Irr.m;
Display qtest, Zq, X3;
qmin(t) = 1;
$offText

* B-3 w/ one more unit of irrigation in months 1-3
Parameter dZirr;
Irr.lo(t)$(ord(t) <= 3) = BaseIrr(t) + 1;
Solve Reservoir using LP maximizing Z;
dZirr = Z.l - Zbase;
Display dZirr, Stor.l, Turb.l, Irr.l;
Irr.lo(t) = 0;

