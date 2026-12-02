## [GLPK (GNU Linear Programming Kit)](https://www.gnu.org/software/glpk/)

The GLPK (Gnu Linear Programming Kit) by Andrew Makhorin, is a package intended for solving large-scale linear programming (LP), mixed integer programming (MIP), and other related problems. It is a set of routines written in ANSI C and organized in the form of a callable library.

### 1. building shared object library for rlab

To use GLPK with rlab it is necessary to download the entire rlab archive, which provides glpk-5.0, and to build it
for the linux system. In the glpk subdirectory, a _myconfigure_ script is provided which determines the local gcc version with which _rlab_ was built, and then uses the same version to build static glpk library. Please notice that in the script below opensuse versioning of gcc is implied where multiple gcc's can coexist on the same system, each being called gcc-XX, where XX is the version.
```
# #!/bin/bash
# myconfigure for rlabplus: glpk
# (c) Marijan Kostrun, 2020

#
# figure out gcc compiler used in local rlab
#
gccver=`ls -l /usr/local/lib64/rlab3 | gawk -F "->" '{print $2}'`
[ -z ${gccver} ]&& exit 1
gccver=`echo $gccver | gawk -F "-" '{print $3}'`
[ -z ${gccver} ]&& exit 1
gccver=`echo $gccver | gawk -F "." '{print $1}'`
[ -z ${gccver} ]&& exit 1
gccver="${gccver/gcc/}"
[ -z ${gccver} ]&& exit 1
echo "using gcc with which rlab was built on this computer: CC=gcc-${gccver} -std=gnu11"
export CC="gcc-${gccver} -std=gnu11"

rm -rf ../libglpk-gcc-${gccver}.a 2>/dev/null

./configure \
  --enable-static     \
  --with-pic          \
  --with-gnu-ld       \
  --enable-reentrant  \
  --libdir=$PWD       \
  $*

```
then go to the directory where the rlab library is being built (default $HOME/rlab/lib.so/glpk), and there execute
```
# ./rmake
```
To use the library, put the line
```
rfile libglkp.so.r3
```
at the beginning of your rlab-3 script If one is to use rlab-2, then file extension would be
```
>> rfile libglpk.so.r
```
and the provided file need be renamed.

### 2. GLKP in rlab

Check installed library by typing
```
>> lp
ans = 
	<user-class>
>> names("_glpk")?
_glpk_read
_glpk_solve
_glpk_write
>>
```
It is a user-class, in rlab-parlance a function that can create other functions mildly similar to concept of a class from object orienteed programming. Besides user-class _lp_, rlab interface provides low-level functions _glpk_read, _glpk_write and _glpk_solve.

**rlab/** subdirectory contains number of scripts organized either as individual examples, or in further subdirectories like projects on their own. Besides scripts, the directory contains number of linear programming problems written in form of files with extensions ".mps" and ".lpt"

### 3. Example Scripts

#### 3.1 Load Problem from LP-file and Solve It

An **rlab** script *rlab/eg_glpk_1.r3* of which this is an excerpt.
```
rfile libglpk.so

lpopts = <<>>;
lpopts.stdout  = term();

y0 = _glpk_read ("plan.lpt");

ys = <<>>;
for (m in ["primal", "dual", "dualp", "interior"])
{
    spinner();
    lpopts.method  = m;
    ys.[m] = _glpk_solve(y0, lpopts);
}

```
Each list entry _m_ is a list with entries
```
>>ys.primal?
   coef_col             coef_row        dual_coef_col   dual_coef_row   fail
   objective            status
>>
```
containing a full solution of the _lp_ problem obtained using particular method.

A solution of the _lp_ is given in _coef_col_ entry of the list:
```
>>ys.primal.coef_col?
8.03712443e-07     665.34294    490.252695    424.187739  1.29950069e-05    299.638995    120.577618
>>
```
while the entry _objective_ contains the final cost of the solution:
```
>>ys.primal.objective?
296.216608
>>
```
#### 3.2 Define and Solve _lp_ Problem

An **rlab** script *rlab/eg_glpk_2.r3* of which this is an excerpt.
```
rfile libglpk.so

lpopts = <<>>;
lpopts.stdout = term();

y0 = <<>>;
y0.objective    = [10,6,4];               // cost function
y0.constraints  = [1,1,1; 10,4,5; 2,2,6]; // constraint matrix
y0.bounds_col   = [0,inf(); 0,inf(); 0,inf()];           // column (structural) bounds
y0.bounds_row   = [-inf(),100; -inf(),600; -inf(),300];  // row (auxiliary) bounds
y0.opt_direction = "max";
y0.problem       = "lp";

s = <<>>;
for (m in ["primal", "dual", "dualp", "interior"])
{
  lpopts.method = m;
  tic();
  s.[ m ] = _glpk_solve(y0, lpopts);
  printf("GLPK solver %10s : time needed for %s problems is %s sec.\n", ...
      "'" + m + "'", num2str(NITER,"%g"), num2str(toc(),"%g"));
}

printf("\nSolutions:\n");
for (m in ["primal", "dual", "dualp", "interior"])
{
  printf("Method %10s solution = (%s)\n", "'" + m + "'", num2str(s.[m].coef_col,"%g",","));
}

_glpk_write(y0,"test_lp2.lpt");
_glpk_write(y0,"test_lp2.mps");

```
Its execution prints the following output to rlab terminal
```
>> rfile eg_glpk_2
GLPK solver   'primal' : time needed for 1000 problems is 0.103468 sec.
GLPK solver     'dual' : time needed for 1000 problems is 0.109891 sec.
GLPK solver    'dualp' : time needed for 1000 problems is 0.113433 sec.
GLPK solver 'interior' : time needed for 1000 problems is 0.18981 sec.

Solutions:
Method   'primal' solution = (33.3333,66.6667,0)
Method     'dual' solution = (33.3333,66.6667,0)
Method    'dualp' solution = (33.3333,66.6667,0)
Method 'interior' solution = (33.3333,66.6667,3.97491e-07)

```
The timing are for rlab installation on AMD Ryzen 7 5800X 8-Core Processor with 128GB of RAM.

#### 3.3 User-class vs. Low-level Functions

Use what you wish. With user-class problem formulation might be simpler. Consider example 3.2 above stated using low level functions, and how it would be stated using user-class _lp()_ :
```
y0 = lp();
y0.ncol(3);
y0.nrow(3);
y0.objective([10,6,4]);
y0.constraints([1,1,1; 10,4,5; 2,2,6);
y0.bounds_col([0,inf(); 0,inf(); 0,inf()]);
y0.bounds_row([-inf(),100; -inf(),600; -inf(),300]);
y0.opt_direction("max");
y0.problem("lp");

ys = y0.solve(<<method=m;stdout=term()>>);

```


