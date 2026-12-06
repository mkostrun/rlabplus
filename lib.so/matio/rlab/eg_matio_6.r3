//
//
//
rfile libmatio.so


//fn = "nfhplc.mat";
//fn = "test_le.mat";
fn = "COLORS.mat";

clear(x);
matread(fn,x);

colors("red");
"Some MATLAB colors with exciting names:\n"?
colors("yellow");
"TABLE color name: decimal [R,G,B]\n"?
colors();
for (s in members(x))
{
  printf("%20s: [%5.2f,%5.2f,%5.2f]\n", s, x.[s][1], x.[s][2], x.[s][3]);
}

fn2 = "./SpeciesDensity.mat";
matopen(fn2,"r");
matread(fn2,y);
matclose(fn2);

gnuwins(1);
gnuwin (1);
gnuscale  ("lin","log");
gnuxlabel ("Altitude (km)");
gnuylabel ("Mole Density (mole/m^3)");
gnuxtics  (20,4);
gnuytics  (10,10);
gnulegend (["For the tires N_2", "Just Say no to NO_2"]);
gnucmd    ("set grid xtics ytics");
gnuplot(<<...
    a1=[y.SpeciesDensityMetric.altitude./1e3,y.SpeciesDensityMetric.NN2./mks.Na]; ...
    a2=[y.SpeciesDensityMetric.altitude./1e3,y.SpeciesDensityMetric.NO2./mks.Na]; ...
>>);










