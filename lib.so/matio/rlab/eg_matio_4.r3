//
//
//
rfile libmatio.so

//fn = "nfhplc.mat";
//fn = "test_le.mat";
fn = "test_writem.mat";

matopen(fn,"r");
matread(fn);
matclose(fn);
"x=\n"?
x?
"y=\n"?
y?













