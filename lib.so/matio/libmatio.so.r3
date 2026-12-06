//
// libgpib.so.r
// loader for the functions that communicate with gpib card
//
static(_LIB_NAME,fileaddr,_HOME_,_LIBD_);

if (exist(_LIB_NAME))
{
  EOF
}

_LIB_NAME = "matio";
_HOME_ = getenv("HOME");
if (finite(gccbuild)>0)
{
  GCCVER="-gcc-" + num2str(gccbuild);
}
else
{
  GCCVER = "";
}

if(getenv("CPU") == "i686")
{
  _LIBD_ = "/rlab/lib.so/"+_LIB_NAME+"/rlabplus_lib"+_LIB_NAME+GCCVER+".so";
}
else
{
  _LIBD_ = "/rlab/lib.so/"+_LIB_NAME+"/rlabplus_lib64"+_LIB_NAME+GCCVER+".so";
}

fileaddr = _HOME_ + _LIBD_ ;

if (!exist(matread))
{
  matread = dlopen(fileaddr, "ent_matio_read");
}

if (!exist(matwritem))
{
  matwritem = dlopen(fileaddr, "ent_matio_writem");
}


if (!exist(matopen))
{
  matopen = dlopen(fileaddr, "ent_matio_open");
}

if (!exist(matclose))
{
  matclose = dlopen(fileaddr, "ent_matio_close");
}

clear(fileaddr,_HOME_,_LIBD_);




