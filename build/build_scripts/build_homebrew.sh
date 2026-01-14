#!/bin/bash
set -euo pipefail

BREW="$(command -v brew)"
if [[ -z "${BREW}" ]]; then
  echo "Error: brew not found in PATH"
  exit 1
fi

# Homebrew prefixes for dependencies
CAF_PREFIX="$("$BREW" --prefix caf 2>/dev/null || true)"
NETCDF_C_PREFIX="$("$BREW" --prefix netcdf 2>/dev/null || true)"
NETCDF_FORTRAN_PREFIX="$("$BREW" --prefix netcdf-fortran 2>/dev/null || true)"
LAPACK_PREFIX="$("$BREW" --prefix lapack 2>/dev/null || true)"

# Build CMAKE_PREFIX_PATH from whatever exists
prefixes=()
[[ -n "${CAF_PREFIX}" && -d "${CAF_PREFIX}" ]] && prefixes+=("${CAF_PREFIX}")
[[ -n "${NETCDF_FORTRAN_PREFIX}" && -d "${NETCDF_FORTRAN_PREFIX}" ]] && prefixes+=("${NETCDF_FORTRAN_PREFIX}")
[[ -n "${NETCDF_C_PREFIX}" && -d "${NETCDF_C_PREFIX}" ]] && prefixes+=("${NETCDF_C_PREFIX}")
[[ -n "${LAPACK_PREFIX}" && -d "${LAPACK_PREFIX}" ]] && prefixes+=("${LAPACK_PREFIX}")

export CMAKE_PREFIX_PATH="$(IFS=:; echo "${prefixes[*]}")${CMAKE_PREFIX_PATH:+:${CMAKE_PREFIX_PATH}}"
SUNDIALS_INSTALL_DIR=Users/tristanmontoya/Projects/sundials/install
export CMAKE_PREFIX_PATH="$SUNDIALS_INSTALL_DIR/sundials:$CMAKE_PREFIX_PATH"

echo "CMAKE_PREFIX_PATH=${CMAKE_PREFIX_PATH}"

# If you installed gcc via brew and want to use it (common when Fortran is involved), uncomment:
# GCC_PREFIX="$("$BREW" --prefix gcc)"
# export CC="${GCC_PREFIX}/bin/gcc"
# export CXX="${GCC_PREFIX}/bin/g++"
# export FC="$(ls -1 "${GCC_PREFIX}"/bin/gfortran* 2>/dev/null | head -n 1)"

# ---- Configure + build WITHOUT SUNDIALS ----
# cmake -B ./cmake_build -S .. -DUSE_V4=ON -DCMAKE_BUILD_TYPE=Debug
# cmake --build ./cmake_build --target all -j4

# ---- Configure + build WITH SUNDIALS ----
cmake -B ./cmake_build -S ..
cmake --build ./cmake_build --target all -j