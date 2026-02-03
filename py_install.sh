#!/usr/bin/env bash

# インストールしたいPythonのバージョン
TARGET_VERSION="3.10.12"

# pyenv hooks用にインストールバージョンを環境変数に設定
export INSTALL_VERSION="$TARGET_VERSION"

echo "Installing Python $TARGET_VERSION..."

# pyenvで指定バージョンをインストール
pyenv install $TARGET_VERSION

