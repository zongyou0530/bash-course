#!/bin/bash

hanoi() {
    local N=$1
    local Sor=$2
    local Des=$3
    local Aux=$4

    if [ "$N" -le 0 ]; then
        return
    elif [ "$N" -eq 1 ]; then
        echo "$Sor --> $Des"
    else
        hanoi $((N - 1)) "$Sor" "$Aux" "$Des"
        echo "$Sor --> $Des"
        hanoi $((N - 1)) "$Aux" "$Des" "$Sor"
    fi
}

read -p "請輸入圓盤數與柱子編號 (例如 3 1 3 2): " n sor des aux
hanoi "$n" "$sor" "$des" "$aux"
