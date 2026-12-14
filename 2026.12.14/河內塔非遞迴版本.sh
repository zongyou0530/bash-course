#!/bin/bash

Hanoi_Iterative() {
    local N=$1      # 圓盤數量
    local Sor=$2    # 起始柱 (1)
    local Des=$3    # 目標柱 (3)
    local Aux=$4    # 輔助柱 (2)

    # 計算總步數：2^N - 1 (使用左移運算子 1 << N 代表 2 的 N 次方)
    local total_moves=$(( (1 << N) - 1 ))

    # 建立柱子編號陣列，方便透過餘數索引 (0, 1, 2) 取得對應的柱子名稱
    # 注意：當圓盤數 N 為「偶數」時，輔助柱與目標柱的循環方向必須互換
    local pegs
    if [ $((N % 2)) -eq 1 ]; then
        pegs=("$Sor" "$Des" "$Aux")   # 奇數個圓盤：起始 -> 目標 -> 輔助
    else
        pegs=("$Sor" "$Aux" "$Des")   # 偶數個圓盤：起始 -> 輔助 -> 目標
    fi

    # 迴圈執行每一步 (i 從 1 到 total_moves)
    for (( i=1; i<=total_moves; i++ )); do
        # 【位元運算核心公式】
        # (i & (i - 1)) % 3 代表「起始柱索引」
        # ((i | (i - 1)) + 1) % 3 代表「目標柱索引」
        local from_idx=$(( (i & (i - 1)) % 3 ))
        local to_idx=$(( ((i | (i - 1)) + 1) % 3 ))

        # 印出該步驟的移動方向
        echo "${pegs[$from_idx]} --> ${pegs[$to_idx]}"
    done
}

# 呼叫函式：3 個圓盤，從 1 移到 3，輔助為 2
Hanoi_Iterative 3 1 3 2
