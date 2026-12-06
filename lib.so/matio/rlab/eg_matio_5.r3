//
//
//
rfile libmatio.so

//fn = "nfhplc.mat";
//fn = "test_le.mat";
fn = "atmLookupTables.mat";

matopen(fn,"r");
matread(fn,x);
matclose(fn);

x?

gnuwins (1);
gnuwin  (1);
gnuxlabel ("Breakpoints (m)");
gnuylabel ("Air Density (kg/m^3)");
gnuplot([x.atmModel.altitudeBreakpoints_m',x.atmModel.density_kgpm3']);













