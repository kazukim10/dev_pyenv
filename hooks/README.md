# hooks/README.md

pyenvでPythonをインストール時に、hooksを利用してライブラリのインストールや設定を自動化できる。

## hooksディレクトリ

homebrewでpyenvをインストールした場合、hooksディレクトリは以下のパスに存在する。  
（.pyenv側に配置したが発火しなかった。）

```
/opt/homebrew/Cellar/pyenv/<pyenv-version>/pyenv.d/install/

```

hooksが何を認識しているかは、pyenvのコマンドで確認できる

```bash
pyenv hooks install
```

## hooksの種類

hooksには、before-install、after-install、before-uninstall、after-uninstallの4種類がある。

- before-install: Pythonのインストール前に実行されるスクリプト
- after-install: Pythonのインストール後に実行されるスクリプト
- before-uninstall: Pythonのアンインストール前に実行されるスクリプト
- after-uninstall: Pythonのアンインストール後に実行されるスクリプト

hooksは、bashスクリプト内で関数を定義し、その関数を実行する形で記述する。

## 例

以下は、after-installフックの例で、Pythonインストール後に特定のライブラリをインストールするスクリプト

```bash
#!/usr/bin/env bash

hello_world() {
    echo "Installing additional libraries..."
    pip install numpy pandas requests
}

after_install hello_world # <- フックに関数を登録する
```

copilotやAI回答だと、ディレクトリ構成で制御する例が多いが、おそらく上手くいかない。  
上記のように関数を登録する形で実装すれば実現可能。

## hooks-list

- install_tcltk.bash:
  pyenvで入れたPythonのtkinterがデフォルトだと、ttkライブラリを参照できない問題がある。
  バージョンを上げてttkを利用できるようにするスクリプト。

## 参考資料

- [参考資料](https://github.com/pyenv/pyenv/wiki/Authoring-plugins#pyenv-hooks)
