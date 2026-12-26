function [p1,p2,p3] = position2(xbs,ybs,xue,yue)

   %% Load final bistatic and monostatic ranges at t = 1 s

   load("CAFbistaticdoppler.mat", ...
       'R_bi1_final','R_bi2_final','R_bi3_final');

   load("CAFmonostaticdoppler.mat", ...
       'S_mn1_final','S_mn2_final','S_mn3_final');

   %% Baseline length

   dists.bs_ue = hypot(xbs - xue, ybs - yue);

   Rbase = dists.bs_ue;

   %% UE-target distances from final monostatic detections

   Rue1 = S_mn1_final;

   Rue2 = S_mn2_final;

   Rue3 = S_mn3_final;

   %% Final bistatic ranges

   Rbistatic1 = R_bi1_final;

   Rbistatic2 = R_bi2_final;

   Rbistatic3 = R_bi3_final;

   %% Solve ellipse major axis and BS-target distances

   % Target 1

   majoraxis1 = Rbistatic1 + Rbase;

   Rbs1 = majoraxis1 - Rue1;

   % Target 2

   majoraxis2 = Rbistatic2 + Rbase;

   Rbs2 = majoraxis2 - Rue2;

   % Target 3

   majoraxis3 = Rbistatic3 + Rbase;

   Rbs3 = majoraxis3 - Rue3;

   %% Computing the circles' intersections

   % Target 1

   syms x1 y1 real

   eq1_1 = (x1-xbs)^2 + (y1-ybs)^2 == Rbs1^2;

   eq1_2 = (x1-xue)^2 + (y1-yue)^2 == Rue1^2;

   [solx1, soly1] = solve(eq1_1, eq1_2, x1, y1, 'Real', true);

   p1 = [double(solx1), double(soly1)];


   % Target 2

   syms x2 y2 real

   eq2_1 = (x2-xbs)^2 + (y2-ybs)^2 == Rbs2^2;

   eq2_2 = (x2-xue)^2 + (y2-yue)^2 == Rue2^2;

   [solx2, soly2] = solve(eq2_1, eq2_2, x2, y2, 'Real', true);

   p2 = [double(solx2), double(soly2)];


   % Target 3

   syms x3 y3 real

   eq3_1 = (x3-xbs)^2 + (y3-ybs)^2 == Rbs3^2;

   eq3_2 = (x3-xue)^2 + (y3-yue)^2 == Rue3^2;

   [solx3, soly3] = solve(eq3_1, eq3_2, x3, y3, 'Real', true);

   p3 = [double(solx3), double(soly3)];


   %% Save output

   save("position2.mat", ...
       'p1','p2','p3','Rbase', ...
       'Rue1','Rue2','Rue3', ...
       'Rbistatic1','Rbistatic2','Rbistatic3');

end