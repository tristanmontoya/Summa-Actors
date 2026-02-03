#!/bin/bash
# Build script for building the project using Homebrew-installed dependencies on macOS.
# Assumes that Homebrew is installed and the necessary packages are already installed 
# via Homebrew.  Make sure you have updated the SUNDIALS_DIR path to point to your sundials 
# installation. Before running this script, you will need to run the following commands:
#
#   brew install caf netcdf netcdf-fortran lapack
#   cd build
#   git clone -b develop_sundials https://github.com/CH-Earth/summa.git
#   cd build_scripts
#
#   Then run this script: ./build_homebrew.sh
set -euo pipefail

BREW="$(command -v brew)"
if [[ -z "${BREW}" ]]; then
  echo "Error: brew not found in PATH"
  exit 1
fi

# Library search path + link flags
export SUNDIALS_DIR=../../../sundials/install/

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
echo "CMAKE_PREFIX_PATH=${CMAKE_PREFIX_PATH}"

cmake -B ./cmake_build -S ../. \
  -DUSE_SUNDIALS=ON \
  -DSPECIFY_LAPACK_LINKS=ON \
  -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
  -DCMAKE_BUILD_TYPE=Release

cmake --build ./cmake_build --target all -j
