#!/bin/bash

# 定義河內塔遞迴函式
# 注意：Bash 函式不在括號內宣告參數名稱，而是透過 $1, $2, $3, $4 依序接收傳入的參數
Hanoi() {
    # 使用 local 宣告區域變數，這在「遞迴呼叫」中極為重要！
    # 若不加 local，所有變數在 Bash 中預設為全域變數，遞迴時會互相覆蓋導致錯誤
    local N=$1      # 圓盤數量
    local Sor=$2    # 起始柱 (Source)
    local Des=$3    # 目標柱 (Destination)
    local Aux=$4    # 輔助柱 (Auxiliary)

    # 終止條件：當只剩下 1 個圓盤時，直接從起始柱移動到目標柱
    # -eq 代表數值上的等於 (Equal)
    if [ "$N" -eq 1 ]; then
        echo "$Sor --> $Des"
    else
        # 1. 將上方 N-1 個圓盤，從起始柱 (Sor) 經由目標柱 (Des) 移到輔助柱 (Aux)
        # $((N - 1)) 是 Bash 進行整數算術運算的標準寫法
        Hanoi $((N - 1)) "$Sor" "$Aux" "$Des"

        # 2. 將第 N 個（最大的）圓盤，直接從起始柱 (Sor) 移到目標柱 (Des)
        echo "$Sor --> $Des"

        # 3. 將剛才放在輔助柱 (Aux) 的 N-1 個圓盤，經由起始柱 (Sor) 移到目標柱 (Des)
        Hanoi $((N - 1)) "$Aux" "$Des" "$Sor"
    fi
}

# 呼叫函式：移動 3 個圓盤，從第 1 柱移到第 3 柱，以第 2 柱作為輔助
# Bash 呼叫函式時不加括號，參數直接以空白分隔
Hanoi 3 1 3 2
