//
//
//
rfile libmatio.so libgts.so
rfile libgeomview


fn = ls("./data/pofacet_*.mat");

for (i in range(fn))
{
  fn_i = fn[i];

  "file : " + fn_i + "\n"?

  clear(s);
  matread(fn_i,s);

  // imported matlab structure 's' as a list containing
  //    comments
  //    coord -> points
  //    facet -> triangles + aditional info
  //    matrl
  //    scale
  //    symplanes
  gts.surface.from_vertices("surface", s.coord, <<f=s.facet[;1:3];color=uniform(1,3)>>);
  geomview.plot_gts_surface("scene", "surface");

  pause("Press 'enter' to continue ...");
}





