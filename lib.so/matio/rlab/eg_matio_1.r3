//
//
//
rfile libmatio.so

fn = "test_writem.mat";

x = rand(3,5);
y = x * x';

matopen(fn, "w");
matwritem(fn,x);
matwritem(fn,y);
matclose(fn);



