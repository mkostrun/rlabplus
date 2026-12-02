//
//
//
rfile libglpk.so

if (!exist(NITER))
{
  NITER = 100;
}

//
// load problem from mps-file
//
mpsfns = ls("./*.mps");
ridxs = range(mpsfns);

// idx=6

//
// solve problem loaded from mps-file
//
for (i in 1:NITER)
{
  idx  = shuffle(ridxs)[1];
  fn = mpsfns[idx];
  y0 = lp(fn);

  spinner();
  for (m in ["primal", "dual", "dualp", "interior"])
  {
    ys = y0.solve(<<method=m;stdout=term();presolve=1>>); /* presolve is needed for MIP problems files 6,7 */
    if (ys.fail)
    {
      stop("we failed");
    }
  }
}

ys ?


