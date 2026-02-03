🧩 pyenv Hooks を使って macOS で tkinter を確実にビルドするまでの記録

1. 背景：なぜ pyenv の hooks を使う必要があったのか
   macOS（特に Apple Silicon）では、Python の tkinter をビルドする際に Homebrew の tcl-tk を正しくリンクさせないと tkinter が使えないという問題がある。　　

   具体的には：  
   pyenv install 3.x.x を実行しても \_tkinter.so が生成されない.  
   python -m tkinter は起動するが、中身が表示されない.  
   configure が Homebrew の tcl-tk を見つけられない.  
   この問題を解決するには、Python のビルド前に：  
   LDFLAGS  
   CPPFLAGS  
   PKG_CONFIG_PATH  
   PATH  
   などを tcl-tk@8 のパスに差し替える必要がある。  
   しかし、毎回手動で環境変数を設定するのは煩雑で、複数バージョンをビルドする際にミスが起きやすい。  
   そこで、pyenv の hooks を使って自動化するという方針を採用した。

2. 試したこと（失敗と成功の両方）  
   ❌ 2.1 plugins ディレクトリに python-build を clone  
   → Homebrew 版 pyenv は ~/.pyenv/plugins を見ない  
   → hooks が一切発火しない  
   ❌ 2.2 ファイル名で before / after の順序を制御しようとした  
   → pyenv hooks は ファイル名順では動かない  
   → ステージ名（before_install / install / after_install）で制御される  
   ❌ 2.3 after_install で PYTHON_BUILD_VERSION を参照  
   → after_install では渡されない（仕様）  
   → 値が空になる  
   ❌ 2.4 after_install で PYTHON_BUILD_PREFIX を参照  
   → Homebrew 版では空になるケースがある  
   → 正しいインストール先を特定できない  
   ❌ 2.5 after_install のタイミングで `_tkinter.so` が見つからない  
   → macOS ではビルド後のファイル移動が遅延することがある  
   → after_install の時点ではまだ配置されていない

✔ 2.6 before_install で環境変数を設定  
→ tcl-tk のパスを正しく設定できる  
→ Python が \_tkinter.so をビルドできるようになる  
✔ 2.7 install.sh でインストール対象バージョンを環境変数に書き出す  
→ after_install でも確実に参照できる  
→ python-build の不安定な環境変数に依存しない  
✔ 2.8 after_install で複数パスをリトライしながらチェック  
→ macOS の遅延コピーにも対応  
→ tkinter が確実に検出できる

3. 最終的に完成した構成  
   3.1 install.sh（インストール対象バージョンを外部から注入）  
   Bash  
   #!/usr/bin/env bash

```
TARGET_VERSION="3.12.2"
export INSTALL_VERSION="$TARGET_VERSION"

echo "Installing Python $TARGET_VERSION..."
pyenv install $TARGET_VERSION
```

3.2 before_install（tcl-tk のパス設定）  
Bash

```
#!/usr/bin/env bash

config_tcltk() {
TCLTK_PREFIX="$(brew --prefix tcl-tk@8)"

    export LDFLAGS="-L${TCLTK_PREFIX}/lib"
    export CPPFLAGS="-I${TCLTK_PREFIX}/include"
    export PKG_CONFIG_PATH="${TCLTK_PREFIX}/lib/pkgconfig"
    export PATH="${TCLTK_PREFIX}/bin:$PATH"

    echo ">>> before_install: Using tcl-tk@8 at ${TCLTK_PREFIX}"

}

before_install config_tcltk
```

3.3 after_install（tkinter の存在チェック）  
Bash

```
#!/usr/bin/env bash

check_tcltk() {
INSTALL_VERSION="${INSTALL_VERSION}"
    PREFIX="${PYENV_ROOT}/versions/${INSTALL_VERSION}"
echo ">>> after_install: checking for \_tkinter.so in ${PREFIX}"

    PYVER=$(echo "${INSTALL_VERSION}" | cut -d. -f1,2)

    CANDIDATES=(
        "${PREFIX}/lib/python${PYVER}/lib-dynload/_tkinter*.so"
        "${PREFIX}/lib/python${PYVER}/site-packages/_tkinter*.so"
        "${PREFIX}/lib/python${PYVER}/_tkinter*.so"
    )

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
    fi

}

after_install check_tcltk
```

4. まとめ：今回得られた知見  
   ✔ pyenv hooks はbefore_install / after_install が使える
   ✔ インストール対象バージョンは外部から注入するのが最も堅牢
   → install.sh で export する方式が最適解
   ✔ Homebrew 版 pyenv は独自の pyenv.d を使う
   → ~/.pyenv/plugins/python-build は無視される

🎉 最終的な成果  
Python の tkinter を 確実にビルドできる  
バージョン指定も 外部から柔軟に制御できる  
after_install でのチェックも 誤検知ゼロ  
pyenv / python-build / Homebrew / macOS の複雑な仕様を踏まえた 堅牢な構成が完成
