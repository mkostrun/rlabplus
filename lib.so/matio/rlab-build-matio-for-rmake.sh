#!/bin/sh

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
    echo -n "To generating 'configure' file for matio build"
    echo    "execute ./autogen.sh in ${PROJSRC} directory"
    exit 1
  fi
  # this has to be done because configure build script sux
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






 
