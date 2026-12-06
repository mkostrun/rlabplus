## [MATIO (MATLAB Input/Output)](https://github.com/tbeu/matio)

The MATIO (Matlab Input/Output) is an open-source C library for reading and writing binary MATLAB MAT files. This library is designed for use by programs/libraries that do not have access or do not want to rely on MATLAB's shared libraries.

### 1. building shared object library for rlab

To use MATIO with rlab it is necessary to download the MATIO the current archive and unpack it in the _matio_ subdirectory in the rlab library tree. _rlab_ source tree provides a shell sub-script _rlab-build-matio-for-rmake_ to build the static library with all the necessary parameters. Required are the libraries _libz_ and _libhdf_. Please notice that in the script below opensuse versioning of gcc is implied where multiple gcc's can coexist on the same system, each being called gcc-XX, where XX is the version.
```
#!/bin/sh
# script: rlab-build-matio-for-rmake.sh
#    builds matio using the variables exported by the calling script rmake
#    tested on matio-1.6.0 and earlier versions

[ -z "${PROJSRC}" ]&& exit
[ -z "${LIBNAME_A}" ]&& exit

LIBA=./${PROJSRC}/src/.libs/lib${PROJSRC}.a

rm ${LIBA} 2>/dev/null
cd ${PROJSRC}
make clean
cd ..


if ! [ -f ${LIBNAME_A} ]; then
  echo "Static MATIO library ${LIBNAME_A} does not exist: Building it"
  cd ${PROJSRC}
  if ! [ -x ./configure ]; then
    # this has to be done because configure build script sux
    echo -n "To generating 'configure' file for matio build"
    echo    "execute ./autogen.sh in ${PROJSRC} directory"
    exit 1
  fi
  make clean
  ./configure \
    --enable-gnu-ld \
    --enable-static \
    --disable-shared \
    --enable-mat73=yes \
    --enable-extended-sparse=yes \
    --enable-mcos=yes
  make -j8
  cd ..
  echo "Done!"
fi

if ! [ -f ${LIBNAME_A} ]; then
  # put static matio library where rlab can build its shared library with it
  cp ${LIBA} ./${LIBNAME_A}
fi

if ! [ -f ${LIBNAME_A} ]; then
  echo "Horrible internal error: Help! I need somebody! Help! Just anybody!"
  exit 1
fi

echo "We should be ready for 'rmake' now!"

```
then execute
```
# ./rmake
```
The script _rmake_ is given below
```
#!/bin/bash
# rmake for rlabplus: matio
# (c) Marijan Kostrun, 2022, 2026
PROJSRC=matio
RPROJSRC=r_matio

# figure out gcc compiler used in local rlab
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

# rlab includes location after systemwide installation
RLAB_SDK=/usr/local/include/rlab

# garbage collector include directory. part of the rlab includes
GC_RLAB=$RLAB_SDK/gc

HOSTTYPE=`uname -i`
if [ "$HOSTTYPE" = "x86_64" ]; then
  LIB_RLAB_SO=rlabplus_lib64${PROJSRC}-gcc-${gccver}.so
else
  LIB_RLAB_SO=rlabplus_lib${PROJSRC}-gcc-${gccver}.so
fi

INCLUDE_DIR=./${PROJSRC}/src/
LIBNAME_A=lib${PROJSRC}-gcc-${gccver}.a

echo "building ${PROJSRC} library from downloaded static library ${LIBNAME_A}"
echo "rlab shared library is ${LIB_RLAB_SO}"

# MATIO static library should exist for 'rmake' to succeed
if ! [ -f ${LIBNAME_A} ]; then
  export PROJSRC LIBNAME_A
  echo "Static MATIO library ${LIBNAME_A} does not exist: executing ./rlab-build-matio-for-rmake.sh"
  ./rlab-build-matio-for-rmake.sh
fi

# create so
#   it will contain static MATIO and the rlab wrappers as shared object library
#   so it will not depend on the system wide (if any) installation of matio
echo "Building MATIO bindings for rlabplus:"
rc=`${CC} ${CFLAGS} -fPIC -c ${RPROJSRC}.c -I${RLAB_SDK} -I${GC_RLAB} -I${INCLUDE_DIR}`
iserr=`echo $rc | grep error`
[ -z "$iserr" ] || (echo "Errors occurred: Cannot continue!"; exit 2)
if [ -z "$iserr" ]; then
  echo -n "Building shared library . "
  rc=`${CC} -shared -o ${LIB_RLAB_SO} ${RPROJSRC}.o -Wl,--whole-archive ${LIBNAME_A} -Wl,--no-whole-archive -lz -lhdf5`
  [ -z "$iserr" ] || (echo $rc; echo "Errors occurred: Cannot continue!"; exit 2)
  rm -rf *.o 1>/dev/null 2>&1
  echo " . Done!"
fi
```

### 2. MATIO in rlab

To use the library, put the line
```
rfile libmatio.so.r3
```
at the beginning of your rlab-3 script If one is to use rlab-2, then the file's extension should be changed from .r3 to .r.

The installed MATIO library provides functions
1. _matopen_ - open MAT file for read or write.
E.g., let string variable _fn_ contain available file with name filename, then
```
>> matopen(fn, "w")
```
would open the file for writing access.

2. _matclose_ - close MAT file
E.g., previously open file would be now closed with this command,
```
>> matclose(fn)
```

3. _matread_
There are two formats of the command:
```
>> matread(fn);
```
which reads all the named variables into the _rlab_ variable space; and
```
>> matread(fn, x);
```
which will read all the named variables from file into the _rlab_ variable _x_. If a varible _x_ was to be used in repeated executions of a script, then it is good practice to do _clear(x)_ before loading a content of MAT file into it - this deletes its previous content indisciminantly (otherwise, _rlab_ will update the fields of _x_ that appear in the file, and leave all the other intact).

**Remark 1**: _matread_ reads an entire content of a file into the variable space or into the variable _x_. 

**Remark 2**: User need not use _matopen_ / _matclose_ necessarily, in which case _rlab_ will internally open the file, read its content, then close the file.

4. _matwrite_
E.g.,
```
>> matwrite(fn, x);
```
will write content of variable _x_ to file _fn_ using MAT format.

### 2.1 Caveats

MATLAB and _rlab_ differ in string matrix data type:
- In _rlab_ string matrix is a dense matrix object that is a collection of (char * ) pointers. For that reasons there is no limits on string length of each entry. This also makes it undistinguishable from other dense matrix objects in _rlab_.
- MATLAB differentiates two types of string "matrices":
    - Two dimensional array of string arrays of identical length;
    - Two dimensional CELL arrays, which entries are 1-by-strlen string matrices, where now lengths of strings can vary across CELL entries.

For that reason, reading MAT files with strings will produce two results in _rlab_: 
- If the MATLAB string is of the first type above, it will be read into a single dense string matrix (where all entries will appear of the same length); and,
- If the MATLAB string is of the second type above, then _rlab_ will dutifully create a CELL array, and populate its entries with 1-by-1 string matrices of the content found in MAT file.

I still have to finalize _matwrite_ to conform to the scheme above. 

### 3. Example Scripts

#### 3.1 Load MAT file and Do Something With the Data

An **rlab** script *rlab/eg_matio_6.r3*  which prints a content of the MAT file _COLORS.mat_ is given below:
```
rfile libmatio.so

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

```
Notice that _rlab/data_ directory contains some public [pofacet](https://www.mathworks.com/matlabcentral/fileexchange/50602-pofacets4-5) matlab files, that is, representation of various 3-D objects.

#### 3.2 Write Some Atomic Data to MAT File

An **rlab** script *rlab/eg_matio_1.r3* of which this is an excerpt.
```
rfile libmatio.so

fn = "test_writem.mat";

x = rand(3,5);
y = x * x';

matopen(fn, "w");
matwritem(fn,x);
matwritem(fn,y);
matclose(fn);
```
will create two real matrices, then dump their content under labels 'x' and 'y' in MAT file _fn_.


#### 4. Parting Remarks

_rlab_ supports much of HDF5 natively, as there is natural correspondence between _rlab_ lists and atomic data to HDF's data objects. As such _rlab_ does not export CELL data types to HDF: In _rlab_, lists are (like MATLAB struct, or python dictionary) key indexed data, while CELLs are indexed data. So while 'key' naturally translates to HDF's object hierarchy similar to files/directories structure in a file system, the index does not. So to write CELL indexed data one has to convert it to a list first (and generates a cell-index-specific-key), and then writes that list to the file. Upon retrieval, these steps need be reversed. So even though _rlab_ has CELLs, they have "experimental" status as they do not confer much advantages over lists.
The other challange with CELL arrays in _rlab_ is that besides indexing they can be anything, so no uniform data structure is imposed between CELL arrays entries.
The only improvement of CELL over list is in speed of data retrieval: indexing is faster than lexicographical search of sorted keys. So some super duper numerical scheme that iterates over CELL may be a little-faster than when iterated over keys. 

MATLAB implements MAT, which is, on the other hand, a derivative of HDF5. However, MATLAB needs CELLs to support matrices of strings of variable length.

