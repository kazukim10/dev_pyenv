#!/usr/bin/env bash

config_tcltk() {
    TCLTK_PREFIX="$(brew --prefix tcl-tk@8)"

    export LDFLAGS="-L${TCLTK_PREFIX}/lib"
    export CPPFLAGS="-I${TCLTK_PREFIX}/include"
    export PKG_CONFIG_PATH="${TCLTK_PREFIX}/lib/pkgconfig"
    export PATH="${TCLTK_PREFIX}/bin:$PATH"

    echo ">>> before_install: Using tcl-tk@8 at ${TCLTK_PREFIX}"
}

check_tcltk() {
    INSTALL_VERSION="${INSTALL_VERSION}"
    PREFIX="${PYENV_ROOT}/versions/${INSTALL_VERSION}"
    echo ">>> after_install: checking for _tkinter.so in ${PREFIX}"

    # Python のバージョン（3.12 など）を抽出
    PYVER=$(echo "${INSTALL_VERSION}" | cut -d. -f1,2)

    # チェック候補パス
    CANDIDATES=(
        "${PREFIX}/lib/python${PYVER}/lib-dynload/_tkinter*.so"
        "${PREFIX}/lib/python${PYVER}/site-packages/_tkinter*.so"
        "${PREFIX}/lib/python${PYVER}/_tkinter*.so"
    )

    # 最大 10 回（約 1 秒）リトライ
    FOUND=false
    for i in {1..10}; do
        for path in "${CANDIDATES[@]}"; do
            if ls $path >/dev/null 2>&1; then
                echo ">>> SUCCESS: _tkinter.so found at: $path"
                FOUND=true
                break 2
            fi
        done
        sleep 0.1
    done

    if [ "$FOUND" = false ]; then
        echo ">>> ERROR: _tkinter.so NOT found"
        echo ">>> Checked paths:"
        for path in "${CANDIDATES[@]}"; do
            echo "    - $path"
        done
        echo ">>> Python may have placed _tkinter.so in a non-standard location."
    fi
}

before_install config_tcltk
after_install check_tcltk