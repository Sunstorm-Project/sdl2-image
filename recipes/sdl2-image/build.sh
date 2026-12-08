PKG_CODE="SSTsdi"
VERSION="2.8.10"
URL="https://github.com/libsdl-org/SDL_image/releases/download/release-2.8.10/SDL2_image-2.8.10.tar.gz"
SHA256="ebc059d01c007a62f4b04f10cf858527c875062532296943174df9a80264fd65"

build_sdl2_image() {
    banner "Building: SDL2_image ${VERSION}"
    local staging_destination="${STAGING}/sdl2-image"
    rm -rf "$staging_destination" "${WORK}/SDL2_image-${VERSION}"

    ensure_deps sdl2-image

    download "${URL}" "${SOURCES}/SDL2_image-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/SDL2_image-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/SDL2_image-${VERSION}.tar.gz"

    std_cross_build sdl2-image "${WORK}/SDL2_image-${VERSION}" "$staging_destination" \
        --disable-webp \
        --disable-avif \
        --disable-jxl \
        --disable-tif \
        --disable-webp-shared \
        --disable-avif-shared \
        --disable-jxl-shared \
        --disable-tif-shared \
        --enable-png \
        --enable-jpg \
        SDL_CFLAGS="-I${SYSROOT}${PREFIX}/include/SDL2" \
        SDL_LIBS="-lSDL2"

    # Stage headers, libs, and pkgconfig for downstream
    cp -rP "${staging_destination}${PREFIX}/lib"/libSDL2_image*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -rP "${staging_destination}${PREFIX}/lib"/libSDL2_image*.a   "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/SDL2_image*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/sdl2-image"
}
