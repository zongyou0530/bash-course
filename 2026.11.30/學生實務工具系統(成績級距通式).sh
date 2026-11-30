
#!/bin/bash
# 學生實務工具系統

# ---------------- 功能 1：Check Department ----------------
check_department() {
    local id=""
    local dept=""

    until [[ -n "$dept" ]]; do
        read -r -p "Enter student ID: " id || return

        case "${id:0:1}" in
            E) dept="Electrical Engineering" ;;
            C) dept="Computer Science" ;;
            M) dept="Mechanical Engineering" ;;
            *) echo "Illegal student ID. Please try again." ;;
        esac
    done

    echo "Student ID : $id"
    echo "Department : $dept"
}


# ---------------- 功能 2：Check Score ----------------
check_score() {
    local x=0
    local y=100
    local score=""
    local new_score=""
    local grade=""

    # 輸入成績，檢查是否介於 x～y
    until [[ "$score" =~ ^[0-9]+$ ]] && \
          [ "$score" -ge "$x" ] && [ "$score" -le "$y" ]; do

        read -r -p "Enter score ($x-$y): " score || return

        if [[ ! "$score" =~ ^[0-9]+$ ]]; then
            echo "Please enter a non-negative integer."
        elif [ "$score" -lt "$x" ] || [ "$score" -gt "$y" ]; then
            echo "Score must be between $x and $y."
        fi
    done

    # 位移＋伸縮：將 x～y 換算成 0～100
    new_score=$(( (score - x) * 100 / (y - x) ))

    # 判斷成績等級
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

    echo "Original Score : $score"
    echo "Converted Score : $new_score"
    echo "Grade : $grade"
}


# ---------------- 功能 3：Check Program File ----------------
check_program_file() {
    local filename=""
    local answer=""
    local status="checking"

    until [[ "$status" == "ok" || "$status" == "quit" ]]; do
        read -r -p "Enter file name: " filename || return

        if [[ -z "$filename" ]]; then
            echo "File name cannot be empty."
            status="failed"
        elif [[ ! -e "$filename" ]]; then
            echo "File does not exist."
            status="failed"
        elif [[ ! -f "$filename" ]]; then
            echo "Not a regular file."
            status="failed"
        elif [[ ! -r "$filename" ]]; then
            echo "File is not readable."
            status="failed"
        else
            echo "FILE OK"
            status="ok"
        fi

        if [[ "$status" == "failed" ]]; then
            answer=""

            until [[ "$answer" == "Y" || "$answer" == "N" ]]; do
                read -r -p "Try another file? (Y/N) " answer || return

                case "$answer" in
                    Y|y) answer="Y"; status="checking" ;;
                    N|n) answer="N"; status="quit" ;;
                    *)   echo "Please enter Y or N."; answer="" ;;
                esac
            done
        fi
    done
}


# ---------------- 功能 4：Exit ----------------
exit_program() {
    local answer=""

    until [[ "$answer" == "Y" || "$answer" == "N" ]]; do
        read -r -p "Are you sure you want to exit? (Y/N) " answer || return

        case "$answer" in
            Y|y) answer="Y" ;;
            N|n) answer="N" ;;
            *)   echo "Please enter Y or N."; answer="" ;;
        esac
    done

    if [[ "$answer" == "Y" ]]; then
        echo "Bye!"
        exit 0
    else
        echo "Back to main menu."
    fi
}


# ---------------- 主選單 ----------------
main() {
    local PS3="Please select an option: "
    local choice=""

    while true; do
        select choice in "Check Department" "Check Score" "Check Program File" "Exit"; do

            case "$choice" in
                "Check Department")   check_department ;;
                "Check Score")        check_score ;;
                "Check Program File") check_program_file ;;
                "Exit")               exit_program ;;
                *)                    echo "Invalid selection." ;;
            esac

            break
        done
    done
}

main
