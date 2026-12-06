//
//
//
rfile libmatio.so

fn = "test_writem.mat";

x = rand(3,5);
y = x * x';

matopen(fn, "w", <<version=5>>);
"x=\n"?
x?
matwritem(fn,x);
"y=\n"?
y?
matwritem(fn,y);
matclose(fn);












