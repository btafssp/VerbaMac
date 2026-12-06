#!/bin/sh
# Usage: Tools/ci/check-app-binary.sh path/to/VerbaMac.app
# libzstd must be linked statically into the app binary (cd04d9b). A bundled
# or system libzstd.dylib made signed builds lose article formatting
# (31c4f68) and then crash at launch (fixed in 1.0.8).
set -eu
app=$1
bin="$app/Contents/MacOS/VerbaMac"
status=0
if otool -L "$bin" | grep -q 'libzstd'; then
  echo "error: $bin links a libzstd dylib; force_load ThirdParty/zstd/libzstd.a instead" >&2
  status=1
fi
if [ -e "$app/Contents/Frameworks/libzstd.dylib" ]; then
  echo "error: $app bundles libzstd.dylib; link ThirdParty/zstd/libzstd.a statically instead" >&2
  status=1
fi
if ! nm -gU "$bin" | grep -q ' _ZSTD_decompress$'; then
  echo "error: $bin does not export ZSTD_decompress; ZstdCodec finds libzstd via dlsym(RTLD_DEFAULT), so force_load ThirdParty/zstd/libzstd.a" >&2
  status=1
fi
[ $status -eq 0 ] && echo "ok: libzstd is linked statically into $bin"
exit $status
