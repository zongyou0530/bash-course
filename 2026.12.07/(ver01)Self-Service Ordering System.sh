#!/bin/bash
# Self-Service Ordering System

total=0         # 目前累計總金額
item_amount=0   # 本次商品金額
quantity=0      # 本次購買數量
payable=0       # 最後應付金額

# 計算單項商品金額：$1 = 商品單價, $2 = 購買數量
calculate() {
    item_amount=$(( $1 * $2 ))
    echo "This purchase: \$$item_amount ($1 x $2)"
}

# 結帳：$1 = 目前總金額；滿 500 元打 9 折（整數運算）
checkout() {
    echo "Total amount: \$$1"
    if [ "$1" -ge 500 ]; then
        payable=$(( $1 * 9 / 10 ))
        echo "Total reaches \$500: 10% discount applied."
    else
        payable=$1
        echo "No discount applied."
    fi
    echo "Amount due: \$$payable"
}

# 輸入購買數量，不合法就一直重新輸入（1~10）
read_quantity() {
    local input
    quantity=0
    until [ "$quantity" -ge 1 ] && [ "$quantity" -le 10 ]; do
        read -r -p "Enter quantity (1-10): " input || { echo; exit 1; }
        case $input in
            ''|*[!0-9]*|???*)
                echo "Invalid input. Please enter an integer between 1 and 10."
                quantity=0
                ;;
            *)
                quantity=$(( 10#$input ))
                if [ "$quantity" -lt 1 ]; then
                    echo "Quantity cannot be less than 1."
                elif [ "$quantity" -gt 10 ]; then
                    echo "Quantity cannot be greater than 10."
                fi
                ;;
        esac
    done
}

# 輸入付款金額，不足就一直重新輸入，最後顯示找零
payment() {
    local paid=0 input change
    until [ "$paid" -ge "$payable" ]; do
        read -r -p "Enter payment amount: " input || { echo; exit 1; }
        case $input in
            ''|*[!0-9]*|???????*)
                echo "Invalid input. Please enter a whole number."
                paid=0
                ;;
            *)
                paid=$(( 10#$input ))
                if [ "$paid" -lt "$payable" ]; then
                    echo "Not enough. Amount due is \$$payable."
                fi
                ;;
        esac
    done
    change=$(( paid - payable ))
    echo "Change: \$$change"
}

# 確認是否離開：輸入 Y 結束程式，輸入 N 回到選單
confirm_exit() {
    local answer="" reply
    until [ "$answer" = "Y" ] || [ "$answer" = "N" ]; do
        read -r -p "Are you sure you want to exit? (Y/N) " reply || { echo; exit 1; }
        case $reply in
            Y|y) answer="Y" ;;
            N|n) answer="N" ;;
            *)   echo "Please enter Y or N." ;;
        esac
    done
    if [ "$answer" = "Y" ]; then
        echo "Goodbye!"
        exit 0
    fi
}

echo "===== Self-Service Ordering System ====="
PS3="Please select an option (1-5): "

select item in 'Hamburger – $80' 'Pizza – $120' 'Coffee – $50' 'Checkout' 'Exit'; do
    case $item in
        Hamburger*)
            echo "You selected Hamburger."
            read_quantity
            calculate 80 "$quantity"
            total=$(( total + item_amount ))
            echo "Current total: \$$total"
            ;;
        Pizza*)
            echo "You selected Pizza."
            read_quantity
            calculate 120 "$quantity"
            total=$(( total + item_amount ))
            echo "Current total: \$$total"
            ;;
        Coffee*)
            echo "You selected Coffee."
            read_quantity
            calculate 50 "$quantity"
            total=$(( total + item_amount ))
            echo "Current total: \$$total"
            ;;
        Checkout)
            if [ "$total" -eq 0 ]; then
                echo "No items selected."
            else
                checkout "$total"
                payment
                echo "Thank you for your purchase!"
                total=0
            fi
            ;;
        Exit)
            confirm_exit
            ;;
        *)
            echo "Invalid option. Please choose 1-5."
            ;;
    esac
    REPLY=   # 清空 REPLY，讓 select 下一輪重新顯示選單
done
