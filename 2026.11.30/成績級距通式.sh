#!/bin/bash
# 成績級距通式：將任意 x～y 的成績範圍換算成 0～100，再判斷 A、B、C、D、F

main() {
    local x y score new_score grade

    echo "===== 成績級距換算系統 ====="
    echo "本程式使用整數成績，將自訂範圍換算成 0～100 分。"
    echo

    # 輸入最低分 x
    while true; do
        read -r -p "請輸入成績最低分 x： " x

        if [[ "$x" =~ ^[0-9]+$ ]]; then
            x=$((10#$x))
            break
        else
            echo "輸入錯誤，請輸入非負整數。"
        fi
    done

    # 輸入最高分 y，且必須大於最低分 x
    while true; do
        read -r -p "請輸入成績最高分 y： " y

        if [[ "$y" =~ ^[0-9]+$ ]]; then
            y=$((10#$y))

            if [ "$y" -gt "$x" ]; then
                break
            else
                echo "最高分必須大於最低分，請重新輸入。"
            fi
        else
            echo "輸入錯誤，請輸入非負整數。"
        fi
    done

    # 輸入實際成績，必須介於 x～y
    while true; do
        read -r -p "請輸入學生實際成績： " score

        if [[ "$score" =~ ^[0-9]+$ ]]; then
            score=$((10#$score))

            if [ "$score" -ge "$x" ] && [ "$score" -le "$y" ]; then
                break
            else
                echo "成績必須介於 $x～$y，請重新輸入。"
            fi
        else
            echo "輸入錯誤，請輸入非負整數。"
        fi
    done

    # 位移＋伸縮：將 x～y 換算成 0～100
    # Bash 使用整數運算，小數部分會捨去
    new_score=$(( (score - x) * 100 / (y - x) ))

    # 依照換算後的成績判斷等級
    if [ "$new_score" -ge 90 ]; then
        grade="A"
    elif [ "$new_score" -ge 80 ]; then
        grade="B"
    elif [ "$new_score" -ge 70 ]; then
        grade="C"
    elif [ "$new_score" -ge 60 ]; then
        grade="D"
    else
        grade="F"
    fi

    echo
    echo "===== 換算結果 ====="
    echo "原始成績：$score"
    echo "原始範圍：$x～$y"
    echo "換算成績：$new_score / 100"
    echo "成績等級：$grade"
}

main
