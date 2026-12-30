clear all; close all; clc;

%% A
load A1_real.mat;
load A1_pred.mat;


max_real=max(max(real));
min_real=min(min(real));
real = 1.5 + ((2.3-1.5)/(max_real-min_real))*(real-min_real);

max_pred=max(max(all));
min_pred=min(min(all));
all = 1.5 + ((2.3-1.5)/(max_pred-min_pred))*(all-min_pred);

y0=2.28347;
xc=1.90558;
w = 0.23244;
A = 12.09861;

Fre_real=zeros(1,1000);
Fre_pred=zeros(1,1000);
for i = 1:1000;

    Fre_real(1,i) = y0+(A/(w*sqrt(pi/2)))*exp(-2*((real(1,i)-xc)/w)^2);
    Fre_pred(1,i) = y0+(A/(w*sqrt(pi/2)))*exp(-2*((all(1,i)-xc)/w)^2);
end


x_star=Fre_pred/50;
x=Fre_real/50;
A_rel_err = norm(x_star - x) / norm(x);

%% D

load D4_real.mat;
load D4_pred.mat;

max_real=max(max(real));
min_real=min(min(real));
real = 1.5 + ((2.3-1.5)/(max_real-min_real))*(real-min_real);

max_pred=max(max(all));
min_pred=min(min(all));
all = 1.5 + ((2.3-1.5)/(max_pred-min_pred))*(all-min_pred);

y0=2.28347;
xc=1.90558;
w = 0.23244;
A = 12.09861;

Fre_real=zeros(1,1000);
Fre_pred=zeros(1,1000);
for i = 1:1000;

    Fre_real(1,i) = y0+(A/(w*sqrt(pi/2)))*exp(-2*((real(1,i)-xc)/w)^2);
    Fre_pred(1,i) = y0+(A/(w*sqrt(pi/2)))*exp(-2*((all(1,i)-xc)/w)^2);
end


x_star=Fre_pred/50;
x=Fre_real/50;
D_rel_err = norm(x_star - x) / norm(x);

%% 
load E4_real.mat;
load E4_pred.mat;

max_real=max(max(real));
min_real=min(min(real));
real = 1.5 + ((2.3-1.5)/(max_real-min_real))*(real-min_real);

max_pred=max(max(all));
min_pred=min(min(all));
all = 1.5 + ((2.3-1.5)/(max_pred-min_pred))*(all-min_pred);

y0=2.28347;
xc=1.90558;
w = 0.23244;
A = 12.09861;

Fre_real=zeros(1,1000);
Fre_pred=zeros(1,1000);
for i = 1:1000;

    Fre_real(1,i) = y0+(A/(w*sqrt(pi/2)))*exp(-2*((real(1,i)-xc)/w)^2);
    Fre_pred(1,i) = y0+(A/(w*sqrt(pi/2)))*exp(-2*((all(1,i)-xc)/w)^2);
end


x_star=Fre_pred/50;
x=Fre_real/50;
E_rel_err = norm(x_star - x) / norm(x);