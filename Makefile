# JibunDev の Linux 側の入り口。
#   make build : 構築する（何度実行してもよい）
#   make check : 構築済みかを検査する
.PHONY: build check
build:
	linux/jibundev_env_build.sh "$(CURDIR)"
	linux/jibundev_env_check.sh "$(CURDIR)"
check:
	linux/jibundev_env_check.sh "$(CURDIR)"
