//
//
//
rfile libmatio.so

fns = ls("./data/*.mat");
i = shuffle(range(fns),1);

for (j in 1:100)
{
  i = shuffle(range(fns),1);
  fn_i = fns[i];
  // fn_i = "./data/acone.mat"
  "file: " + fn_i + "\n"?
  [j,i]?
  clear(x);
  matread(fn_i,x);
  x?

  i = shuffle(range(fns),1);
  fn_i = fns[i];
  // fn_i = "./data/box.mat"
  "file: " + fn_i + "\n"?
  [j,i]?
  clear(x);
  matread(fn_i,x);
  x?


  i = shuffle(range(fns),1);
  fn_i = fns[i];
  //fn_i = "./data/longbox.mat"
  "file: " + fn_i + "\n"?
  [j,i]?
  clear(x);
  matread(fn_i,x);
  x?
}




