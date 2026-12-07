#!/bin/bash
#==============================================================================
#  Self-Service Ordering System（自助點餐系統）v2
#------------------------------------------------------------------------------
#  功能說明：
#    1. 使用 select 顯示選單：Hamburger / Pizza / Coffee / Checkout / Exit
#    2. 選擇商品後輸入數量（1~10），不合法就用 until 持續重新輸入
#    3. 由 calculate function 以 $1(單價)、$2(數量) 計算本次購買金額
#    4. 持續累加總金額，直到選擇 Checkout
#    5. 結帳時由 checkout function 以 $1(總金額) 計算折扣：滿 $500 打 9 折
#    6. 輸入付款金額，不足就用 until 重新輸入，足夠後顯示找零
#    7. Exit 時用 until 確認 (Y/N)
#
#  v2 新增功能：
#    [新增 1] 訂單明細：結帳時列出每項商品的單價、數量與小計
#    [新增 2] 折扣明細：結帳時顯示「原價、折扣金額、應付金額」
#
#  使用到的語法：function、function parameters($1,$2)、select、until、
#                case、if / elif / else、整數運算 $(( ))
#==============================================================================


#------------------------------------------------------------------------------
# 一、全域變數區
#------------------------------------------------------------------------------

# --- 商品單價（集中定義，之後要調整價格只需改這裡）---
# 注意：select 選單的文字（'Hamburger – $80' 等）是寫死的，改價格時要一起改。
PRICE_HAMBURGER=80
PRICE_PIZZA=120
PRICE_COFFEE=50

# --- 折扣規則 ---
DISCOUNT_THRESHOLD=500   # 折扣門檻：總金額達到 500 元以上才打折

# --- 購物狀態 ---
total=0          # 目前累計的總金額（原價，尚未折扣）
item_amount=0    # 「本次」購買的商品金額，由 calculate 設定
quantity=0       # 「本次」購買的數量，由 read_quantity 設定
payable=0        # 折扣後的最終應付金額，由 checkout 設定

# --- [新增 1] 各商品的累計購買數量（用來產生訂單明細）---
# 同一項商品可以分多次購買，所以每次購買都要「累加」，而不是覆蓋。
qty_hamburger=0
qty_pizza=0
qty_coffee=0


#------------------------------------------------------------------------------
# 二、function 區
#------------------------------------------------------------------------------

#------------------------------------------------------------------------------
# calculate：計算單項商品的金額
#   參數 $1：商品單價
#   參數 $2：購買數量
#   結果　　：把金額存到全域變數 item_amount，並顯示本次購買金額
#   用法範例：calculate 80 3   → 顯示 This purchase: $240 (80 x 3)
#------------------------------------------------------------------------------
calculate() {
    # $(( )) 是 Bash 的整數運算；金額 = 單價($1) * 數量($2)
    item_amount=$(( $1 * $2 ))

    # \$ 代表「印出 $ 這個字元」，避免被當成變數符號
    echo "This purchase: \$$item_amount ($1 x $2)"
}

#------------------------------------------------------------------------------
# read_quantity：輸入購買數量（必須是 1~10 的整數）
#   結果：合法的數量會存到全域變數 quantity
#   做法：用 until 迴圈，直到 quantity 落在 1~10 之間才離開
#------------------------------------------------------------------------------
read_quantity() {
    local input      # local：變數只在這個 function 內有效，不影響外部
    quantity=0       # 先設成 0，確保第一次一定會進入 until 迴圈

    # until：「條件為假就一直執行，條件為真才跳出」
    # 這裡的條件是「quantity >= 1 且 quantity <= 10」
    until [ "$quantity" -ge 1 ] && [ "$quantity" -le 10 ]; do

        # -r：不處理反斜線；-p：顯示提示文字
        # "|| { echo; exit 1; }"：如果輸入串流被關閉（例如按 Ctrl+D），
        # read 會失敗，這時直接結束程式，避免 until 變成無窮迴圈
        read -r -p "Enter quantity (1-10): " input || { echo; exit 1; }

        # 用 case 先檢查「輸入的格式」：
        #   ''          → 空字串（直接按 Enter）
        #   *[!0-9]*    → 含有任何「非數字」的字元（字母、符號、負號、小數點…）
        #   ???*        → 長度 3 個字元以上（數量最多 10，只可能是 1~2 位數）
        case $input in
            ''|*[!0-9]*|???*)
                echo "Invalid input. Please enter an integer between 1 and 10."
                quantity=0       # 重設為 0，讓 until 繼續要求輸入
                ;;
            *)
                # 走到這裡代表輸入是 1~2 位的純數字
                # 10#$input：強制以十進位解讀，避免 "08" 被當成八進位而出錯
                quantity=$(( 10#$input ))

                # 再檢查「數值範圍」
                if [ "$quantity" -lt 1 ]; then
                    echo "Quantity cannot be less than 1."
                elif [ "$quantity" -gt 10 ]; then
                    echo "Quantity cannot be greater than 10."
                fi
                # 範圍合法時不用做任何事，until 的條件成立會自動離開迴圈
                ;;
        esac
    done
}

#------------------------------------------------------------------------------
# [新增 1] print_item_line：印出訂單明細中的「單一商品」那一行
#   參數 $1：商品名稱
#   參數 $2：商品單價
#   參數 $3：累計購買數量
#   說明　　：數量為 0 的商品（沒買）不會顯示
#------------------------------------------------------------------------------
print_item_line() {
    if [ "$3" -gt 0 ]; then
        # printf 可以用格式控制對齊：
        #   %-12s → 字串，靠左對齊，佔 12 格
        #   %-4s  → 字串，靠左對齊，佔 4 格
        #   %2s   → 字串，靠右對齊，佔 2 格
        #   %s    → 字串，依原長度顯示（小計不補空白）
        # 小計 = 單價($2) * 數量($3)，同樣用整數運算
        printf "%-12s \$%-4s x %2s = \$%s\n" "$1" "$2" "$3" "$(( $2 * $3 ))"
    fi
}

#------------------------------------------------------------------------------
# [新增 1] print_receipt：印出完整的訂單明細
#   說明：依序列出三種商品（沒買的會被 print_item_line 略過）
#------------------------------------------------------------------------------
print_receipt() {
    echo
    echo "============ Order Details ============"
    print_item_line "Hamburger" "$PRICE_HAMBURGER" "$qty_hamburger"
    print_item_line "Pizza"     "$PRICE_PIZZA"     "$qty_pizza"
    print_item_line "Coffee"    "$PRICE_COFFEE"    "$qty_coffee"
    echo "---------------------------------------"
}

#------------------------------------------------------------------------------
# checkout：結帳，計算折扣後的應付金額
#   參數 $1：目前的總金額（原價）
#   規則　　：總金額 >= 500 → 打 9 折；否則維持原價
#   結果　　：把應付金額存到全域變數 payable，並顯示折扣明細
#------------------------------------------------------------------------------
checkout() {
    local discount   # 折扣金額（原價 - 應付金額）

    # --- 判斷是否符合折扣條件 ---
    if [ "$1" -ge "$DISCOUNT_THRESHOLD" ]; then
        # 9 折 = 乘以 9 再除以 10。
        # Bash 只支援整數運算，所以不能寫 * 0.9，要改成 * 9 / 10
        # （本系統單價都是 10 的倍數，所以除以 10 不會有小數被捨去）
        payable=$(( $1 * 9 / 10 ))
    else
        payable=$1
    fi

    # --- [新增 2] 折扣金額 = 原價 - 應付金額 ---
    discount=$(( $1 - payable ))

    # --- [新增 2] 顯示「原價 / 折扣 / 應付金額」---
    # 標籤放在 %s 的「參數」而不是格式字串裡，
    # 這樣標籤中的 % 符號就不會被 printf 誤認成格式控制字元
    printf "%-22s \$%s\n" "Original price:" "$1"
    if [ "$discount" -gt 0 ]; then
        printf "%-22s -\$%s\n" "Discount (10% off):" "$discount"
    else
        printf "%-22s \$%s\n" "Discount:" "0 (none)"
        echo "(Spend \$$DISCOUNT_THRESHOLD or more to get 10% off.)"
    fi
    echo "---------------------------------------"
    printf "%-22s \$%s\n" "Amount due:" "$payable"
    echo
}

#------------------------------------------------------------------------------
# payment：輸入付款金額並顯示找零
#   說明：使用全域變數 payable（checkout 算出的應付金額）
#   做法：用 until 迴圈，付款金額 >= 應付金額才離開
#------------------------------------------------------------------------------
payment() {
    local paid=0 input change

    # paid 一開始是 0，而應付金額一定大於 0，所以第一次一定會進入迴圈
    until [ "$paid" -ge "$payable" ]; do
        read -r -p "Enter payment amount: " input || { echo; exit 1; }

        # 格式檢查：
        #   ''          → 空字串
        #   *[!0-9]*    → 含有非數字字元
        #   ???????*    → 長度 7 個字元以上（避免數字過大造成運算溢位）
        case $input in
            ''|*[!0-9]*|???????*)
                echo "Invalid input. Please enter a whole number."
                paid=0           # 重設為 0，讓 until 繼續要求輸入
                ;;
            *)
                paid=$(( 10#$input ))
                if [ "$paid" -lt "$payable" ]; then
                    echo "Not enough. Amount due is \$$payable."
                fi
                ;;
        esac
    done

    # 找零 = 付款金額 - 應付金額
    change=$(( paid - payable ))
    printf "%-22s \$%s\n" "Amount paid:" "$paid"
    printf "%-22s \$%s\n" "Change:" "$change"
}

#------------------------------------------------------------------------------
# reset_order：結帳完成後，清空這一筆訂單，準備服務下一位顧客
#------------------------------------------------------------------------------
reset_order() {
    total=0
    qty_hamburger=0
    qty_pizza=0
    qty_coffee=0
}

#------------------------------------------------------------------------------
# confirm_exit：確認是否離開
#   輸入 Y（或 y）→ 結束程式
#   輸入 N（或 n）→ 結束這個 function，回到選單
#   其他輸入　　　→ 提示後重新詢問
#------------------------------------------------------------------------------
confirm_exit() {
    local answer="" reply

    # answer 要等於 Y 或 N 才會離開迴圈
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
        exit 0       # 結束整個程式
    fi
    # answer 是 N 的話什麼都不做，function 結束後會回到 select 選單
}


#------------------------------------------------------------------------------
# 三、主程式
#------------------------------------------------------------------------------
echo "===== Self-Service Ordering System ====="

# PS3 是 select 專用的提示字串
PS3="Please select an option (1-5): "

# select 會自動為每個項目編號並顯示選單，使用者輸入編號後，
# 對應的文字會存進變數 item，然後執行迴圈主體。
select item in 'Hamburger – $80' 'Pizza – $120' 'Coffee – $50' 'Checkout' 'Exit'; do

    # 用 case 判斷使用者選了哪一項
    # 前三項的文字結尾含有價格，所以用 Hamburger* 這種萬用字元比對開頭
    case $item in

        Hamburger*)
            echo "You selected Hamburger."
            read_quantity                                    # 取得合法數量 → quantity
            calculate "$PRICE_HAMBURGER" "$quantity"         # 以參數傳入單價與數量
            total=$(( total + item_amount ))                 # 累加總金額
            qty_hamburger=$(( qty_hamburger + quantity ))    # [新增 1] 累加此商品數量
            echo "Current total: \$$total"
            ;;

        Pizza*)
            echo "You selected Pizza."
            read_quantity
            calculate "$PRICE_PIZZA" "$quantity"
            total=$(( total + item_amount ))
            qty_pizza=$(( qty_pizza + quantity ))
            echo "Current total: \$$total"
            ;;

        Coffee*)
            echo "You selected Coffee."
            read_quantity
            calculate "$PRICE_COFFEE" "$quantity"
            total=$(( total + item_amount ))
            qty_coffee=$(( qty_coffee + quantity ))
            echo "Current total: \$$total"
            ;;

        Checkout)
            if [ "$total" -eq 0 ]; then
                # 還沒買任何商品就結帳
                echo "No items selected."
            else
                print_receipt            # [新增 1] 訂單明細
                checkout "$total"        # [新增 2] 折扣明細（總金額以參數傳入）
                payment                  # 輸入付款金額、顯示找零
                echo
                echo "Thank you for your purchase!"
                echo
                reset_order              # 清空訂單，回到選單服務下一位顧客
            fi
            ;;

        Exit)
            confirm_exit
            ;;

        *)
            # 輸入的不是 1~5（例如 9 或 abc），item 會是空字串，走到這裡
            echo "Invalid option. Please choose 1-5."
            ;;
    esac

    # select 預設只在第一次顯示選單。把 REPLY 清空後，
    # select 在下一輪會重新顯示選單，操作起來比較方便。
    REPLY=
done
