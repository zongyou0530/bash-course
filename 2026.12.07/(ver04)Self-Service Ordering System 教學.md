# Self-Service Ordering System（自助點餐系統）
## ver04｜Bash 零基礎超詳細教學

日期：2026.12.07  
對應程式：(ver04)Self-Service Ordering System.sh  
適合對象：第一次接觸程式設計的初學者。

---

## 1. 這支程式要做什麼？

這是一個 Bash 自助點餐系統。使用者可以選商品、輸入數量、查看訂單、結帳、付款，最後選擇是否離開。

| 編號 | 選項 | 單價 |
|---:|---|---:|
| 1 | Hamburger（漢堡） | $80 |
| 2 | Pizza（披薩） | $120 |
| 3 | Coffee（咖啡） | $50 |
| 4 | Checkout（結帳） | — |
| 5 | Exit（離開） | — |

系統規則：

1. 可以連續購買不同商品，也可以重複購買同一商品。
2. 每次選商品後，都要輸入數量，必須是 1 到 10 的整數。
3. 輸入不合法時，持續要求重新輸入。
4. 每次購買金額會累加到訂單總額。
5. 結帳時列出各商品的單價、累計數量與小計。
6. 原價總額達到 $500（含）以上，就打九折。
7. 付款不足時，持續要求重新輸入。
8. 付款足夠後，計算並顯示找零。
9. 結帳完成後清空訂單，讓下一位顧客重新使用。
10. 選 Exit 時，輸入 Y 才會離開；輸入 N 就回到選單。

例子：漢堡 2 個、披薩 2 個、咖啡 2 杯，金額分別是 160、240、100，總額剛好 500。九折後應付 450；若付 500，找零 50。

---

## 2. 完全初學者先懂這些

### 2.1 Bash 是什麼？

Bash 是一種 Shell，也是一種命令列指令解譯器。使用者在終端機輸入指令，Bash 讀取指令並執行工作。把許多指令寫進同一個檔案，就能做成 Shell Script。

### 2.2 變數是什麼？

變數可以想成一個有名字的盒子，用來存放資料。

~~~bash
total=0
~~~

意思是建立一個叫 total 的變數，裡面放入 0。

設定變數時通常不加 $；讀取變數時才加 $：

~~~bash
total=100
echo "$total"
~~~

畫面會印出 100。

**等號左右不能有空格。**

- 正確：total=100
- 錯誤：total = 100

### 2.3 字串是什麼？

字串就是文字，例如：

~~~bash
name="Hamburger"
echo "$name"
~~~

雙引號可以保護變數內容，避免空格等字元讓資料被錯誤拆開。讀取變數時通常建議加上雙引號。

### 2.4 註解是什麼？

註解是寫給人看的說明，Bash 執行時會忽略它。

~~~bash
# 這是一行註解
total=0
~~~

### 2.5 流程控制是什麼？

流程控制就是決定程式接下來要做什麼：

- if：依條件決定走哪條路。
- case：依不同選項執行不同內容。
- until：條件尚未成立時重複執行。
- select：產生編號選單。

---

## 3. 程式中的變數

| 變數 | 用途 | 範例 |
|---|---|---|
| total | 目前訂單累計原價 | 500 |
| item_amount | 最近一次購買的金額 | 160 |
| quantity | 最近一次輸入的數量 | 2 |
| payable | 折扣後應付金額 | 450 |
| qty_hamburger | 本筆訂單漢堡總數 | 2 |
| qty_pizza | 本筆訂單披薩總數 | 2 |
| qty_coffee | 本筆訂單咖啡總數 | 2 |
| input | 使用者輸入的原始文字 | 02 |
| discount | 折扣金額 | 50 |
| paid | 實際付款金額 | 500 |
| change | 找零 | 50 |
| answer | 整理後的離開答案 | Y |
| reply | 使用者原始輸入 | y |
| item | select 選到的選項文字 | Checkout |

### 3.1 全域變數與 local 區域變數

**全域變數：** 在函式外建立，通常可以讓不同函式讀取或修改。例如 total、item_amount、quantity、payable 和三個 qty 變數。

**區域變數：** 在函式內用 local 宣告，只在該函式的範圍內使用。

~~~bash
read_quantity() {
    local input
}
~~~

input 是 read_quantity 自己的暫存資料，不需要讓其他函式共用。

簡單記：全域變數是大家共用的資料；local 是某個函式自己的暫存資料。

---

## 4. function 函式與參數

函式可以把一組指令包裝成一個有名字的功能。之後只要呼叫名稱，就能執行裡面的工作。

基本格式：

~~~bash
函式名稱() {
    要執行的指令
}
~~~

例如：

~~~bash
hello() {
    echo "Hello"
}
hello
~~~

前半段是定義函式，最後一行才是呼叫函式。

### 4.1 參數是什麼？

參數就是呼叫函式時交給它的資料。

~~~bash
calculate 80 3
~~~

這次傳入兩個資料：

- $1：第一個參數，也就是 80。
- $2：第二個參數，也就是 3。

因此函式裡的：

~~~bash
item_amount=$(( $1 * $2 ))
~~~

相當於：

~~~bash
item_amount=$(( 80 * 3 ))
~~~

結果是 240。

注意：$1、$2 並不是永遠代表單價和數量，而是代表函式收到的第一個、第二個參數。它們的實際意義取決於呼叫函式時傳入什麼。

---

## 5. reset_order：初始化與清空訂單

程式：

~~~bash
reset_order() {
    total=0
    qty_hamburger=0
    qty_pizza=0
    qty_coffee=0
}
~~~

這個函式負責清空「目前這一筆訂單」的累計資料。

假設上一位顧客買了漢堡 2 個、披薩 1 個、咖啡 3 杯，總金額 430 元：

~~~bash
total=430
qty_hamburger=2
qty_pizza=1
qty_coffee=3
~~~

如果結帳後沒有清空，下一位顧客就會接著上一位的金額繼續計算。因此要把這四個變數重新設成 0。

程式開始時會呼叫一次 reset_order，確保初始狀態乾淨；每次結帳完成後也會再呼叫一次，讓下一位顧客從零開始。

---

## 6. calculate：計算商品金額

程式：

~~~bash
calculate() {
    item_amount=$(( $1 * $2 ))
    echo "This purchase: \$$item_amount ($1 x $2)"
}
~~~

### 6.1 函式的工作

只計算「這一次」購買的商品金額，不負責累加整張訂單。

公式：

~~~text
商品單價 × 購買數量 = 本次購買金額
~~~

### 6.2 第一行：算術運算

~~~bash
item_amount=$(( $1 * $2 ))
~~~

- item_amount：存放結果的變數。
- $(( ))：Bash 的算術展開語法，用來做整數計算。
- $1：第一個參數。
- *：乘法。
- $2：第二個參數。

呼叫 calculate 80 3，就會算出 80 × 3 = 240。

### 6.3 第二行：顯示結果

~~~bash
echo "This purchase: \$$item_amount ($1 x $2)"
~~~

在雙引號中：

- \$：顯示真正的美元符號，不把它當成變數開頭。
- $item_amount：讀取計算結果。
- $1、$2：顯示傳入的單價和數量。

結果例如：

~~~text
This purchase: $240 (80 x 3)
~~~

### 6.4 為什麼不直接修改 total？

因為函式分工比較清楚：

- calculate 只計算本次購買金額。
- 主程式負責把本次金額加進整張訂單。

~~~bash
calculate 80 3
total=$(( total + item_amount ))
~~~

---

## 7. read_quantity：輸入數量與檢查

程式：

~~~bash
read_quantity() {
    local input
    quantity=0
    until [ "$quantity" -ge 1 ] && [ "$quantity" -le 10 ]; do
        read -r -p "Enter quantity (1-10): " input || { echo; exit 1; }
        case $input in
            ''|*[!0123456789]*|??????????*)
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
~~~

這個函式負責確保數量合法，避免文字或錯誤數字進入計算。

### 7.1 local input

~~~bash
local input
~~~

建立區域變數 input，暫時保存使用者輸入的原始內容。例如輸入 abc，input 就保存文字 abc。

為什麼不直接把輸入放進 quantity？因為 quantity 最後要保存合法數字。先用 input 接收原始內容，才能先檢查格式。

### 7.2 quantity=0

先把 quantity 設成 0。合法範圍是 1 到 10，因此 0 一定不合法，可以確保第一次進入 until 迴圈。

### 7.3 until 迴圈

基本格式：

~~~bash
until 條件; do
    重複執行的內容
done
~~~

until 的意思是：只要條件還不成立，就一直執行；條件成立時才離開。

| 語法 | 迴圈何時執行 |
|---|---|
| while | 條件成立時 |
| until | 條件不成立時 |

本程式：

~~~bash
until [ "$quantity" -ge 1 ] && [ "$quantity" -le 10 ]; do
~~~

意思是：直到 quantity 同時大於或等於 1，而且小於或等於 10，才離開迴圈。

- -ge：大於或等於。
- -le：小於或等於。
- &&：而且，左右兩邊都必須成立。

### 7.4 read：讀取輸入

~~~bash
read -r -p "Enter quantity (1-10): " input
~~~

- read：等待使用者輸入。
- -r：不把反斜線當成特殊跳脫符號處理。
- -p：先顯示提示文字。
- 最後的 input：把輸入內容存進 input 變數。

### 7.5 為什麼 read 後面有 ||？

~~~bash
read -r -p "Enter quantity (1-10): " input || { echo; exit 1; }
~~~

|| 表示左邊指令失敗時，才執行右邊。

如果使用者按 Ctrl+D，輸入串流可能結束，read 就會失敗。右邊的大括號區塊會執行：

- echo：先換行。
- exit 1：結束整個程式，並以非 0 狀態表示異常結束。

這可以避免輸入已經結束，程式卻仍然無限要求輸入。

### 7.6 case：檢查輸入格式

基本格式：

~~~bash
case 變數 in
    條件一)
        指令
        ;;
    條件二)
        指令
        ;;
esac
~~~

本程式的條件：

~~~bash
''|*[!0123456789]*|??????????*)
~~~

包含三種不合法情況。

**第一種：空字串**

~~~bash
''
~~~

代表使用者直接按 Enter，沒有輸入任何內容。

**第二種：含有非數字字元**

~~~bash
*[!0123456789]*
~~~

拆開來看：

- *：任意數量的字元。
- [ ]：指定一組要比對的字元。
- !：在這個字元集合中表示「不是」。
- 0123456789：允許的數字字元。

整個模式代表：只要輸入中有任何一個不是 0 到 9 的字元，就符合。

例如 abc、1a、-2、2.5 都會符合；3 和 10 不會符合。

**第三種：輸入太長**

~~~bash
??????????*
~~~

? 代表一個任意字元。十個問號代表至少十個字元，後面的 * 代表還可以接更多字元。因此這個模式會拒絕長度達十個字元以上的輸入。

**單一 |：** 在 case 模式中代表「或」。只要符合任一種情況，就會進入錯誤分支。這和邏輯運算的 || 不一樣。

### 7.7 輸入不合法時

~~~bash
echo "Invalid input. Please enter an integer between 1 and 10."
quantity=0
;;
~~~

先顯示錯誤訊息，再把 quantity 設回 0，確保 until 條件仍不成立，下一輪會再次要求輸入。

### 7.8 轉成十進位數字

~~~bash
quantity=$(( 10#$input ))
~~~

使用者輸入的內容一開始是文字。這裡把它放進算術運算，並用 10# 指定以十進位解讀。

例如：

~~~bash
quantity=$(( 10#03 ))
~~~

結果是 3。這可以避免前面有 0 的數字被當成八進位解讀。

### 7.9 if / elif：檢查數字範圍

~~~bash
if [ "$quantity" -lt 1 ]; then
    echo "Quantity cannot be less than 1."
elif [ "$quantity" -gt 10 ]; then
    echo "Quantity cannot be greater than 10."
fi
~~~

- if：如果條件成立，就執行 then 後面的內容。
- -lt：小於。
- elif：前一個條件不成立時，再檢查另一個條件。
- -gt：大於。
- fi：結束 if 判斷。

格式檢查和範圍檢查是兩件事：

| 輸入 | 格式正確？ | 範圍正確？ |
|---|---|---|
| abc | 否 | 不需要檢查 |
| 2.5 | 否 | 不需要檢查 |
| 0 | 是 | 否 |
| 11 | 是 | 否 |
| 5 | 是 | 是 |

---

## 8. print_item_line：印出單項商品

程式：

~~~bash
print_item_line() {
    if [ "$3" -gt 0 ]; then
        printf "%-12s \$%-4s x %2s = \$%s\n" "$1" "$2" "$3" "$(( $2 * $3 ))"
    fi
}
~~~

### 8.1 函式的工作

印出訂單中的一種商品，例如：

~~~text
Hamburger    $80    x  2 = $160
~~~

如果商品數量是 0，就不顯示那一行。

### 8.2 三個參數

~~~bash
print_item_line "Hamburger" 80 2
~~~

| 參數 | 內容 | 意義 |
|---|---|---|
| $1 | Hamburger | 商品名稱 |
| $2 | 80 | 商品單價 |
| $3 | 2 | 購買數量 |

### 8.3 if 判斷

~~~bash
if [ "$3" -gt 0 ]; then
~~~

如果第三個參數，也就是商品數量，大於 0，就顯示這項商品；數量是 0 就不顯示。

### 8.4 printf 格式化輸出

printf 是格式化輸出指令，比 echo 更適合控制欄位寬度、文字對齊與輸出格式。

~~~bash
printf "%-12s \$%-4s x %2s = \$%s\n" "$1" "$2" "$3" "$(( $2 * $3 ))"
~~~

格式字串後面的資料會依序填入：

1. $1：商品名稱。
2. $2：商品單價。
3. $3：商品數量。
4. $(( $2 * $3 ))：商品小計。

| 格式 | 意思 |
|---|---|
| %s | 顯示字串 |
| %-12s | 靠左對齊，欄位寬度至少 12 |
| %-4s | 靠左對齊，欄位寬度至少 4 |
| %2s | 靠右對齊，欄位寬度至少 2 |
| \n | 換行 |

例如 %-12s：
- %：格式控制開始。
- -：靠左對齊。
- 12：欄位寬度至少 12。
- s：顯示字串。

欄位寬度是「至少」多少，不是文字最多只能有多少字。

### 8.5 小計

~~~bash
"$(( $2 * $3 ))"
~~~

例如單價 120、數量 2，小計就是 120 × 2 = 240。

### 8.6 printf 的美元符號注意事項

本版本的 printf 格式字串使用反斜線加美元符號，例如：

~~~bash
printf "\$%s\n" "$1"
~~~

在 Bash 的 printf 格式字串中，\$ 不是必要的跳脫寫法，可能會把反斜線也印出來。若希望畫面只出現 $，建議改成：

~~~bash
printf "$%s\n" "$1"
~~~

這和 echo 的雙引號字串不同：在 echo 的雙引號中，使用 \$ 是為了顯示真正的美元符號。

---

## 9. print_receipt：印出訂單明細

程式會依序呼叫 print_item_line，傳入商品名稱、單價和該商品的累計數量：

- Hamburger：單價 80，使用 qty_hamburger。
- Pizza：單價 120，使用 qty_pizza。
- Coffee：單價 50，使用 qty_coffee。

如果某種商品的數量是 0，print_item_line 會略過它，所以收據不會顯示沒有購買的商品。

### 9.1 為什麼先 echo？

~~~bash
echo
~~~

沒有文字的 echo 會印出一個空白行，讓訂單明細和前面的畫面分開。

### 9.2 為什麼重複呼叫同一個函式？

因為三種商品的輸出格式相同，只是名稱、價格和數量不同。因此可以重複使用 print_item_line，不必為每種商品另外寫一個輸出函式。

### 9.3 變數預設值展開

程式在讀取商品數量時，使用 Bash 的預設值展開語法：如果變數沒有設定或內容為空，就改用 0。

這樣即使商品數量變數尚未設定，也不會把空字串傳給後面的整數比較。

---

## 10. checkout：折扣與應付金額

程式：

~~~bash
checkout() {
    local discount

    if [ "$1" -ge 500 ]; then
        payable=$(( $1 * 9 / 10 ))
    else
        payable=$1
    fi

    discount=$(( $1 - payable ))

    printf "%-22s \$%s\n" "Original price:" "$1"
    if [ "$discount" -gt 0 ]; then
        printf "%-22s -\$%s\n" "Discount (10% off):" "$discount"
    else
        printf "%-22s \$%s\n" "Discount:" "0 (none)"
        echo "(Spend \$500 or more to get 10% off.)"
    fi
    echo "---------------------------------------"
    printf "%-22s \$%s\n" "Amount due:" "$payable"
    echo
}
~~~

### 10.1 函式的工作

checkout 負責接收原價總額、判斷折扣門檻、計算應付金額、計算折扣金額，最後顯示明細。

### 10.2 local discount

~~~bash
local discount
~~~

建立區域變數 discount，只在 checkout 函式內使用，用來暫存折扣金額。

### 10.3 $1 是什麼？

主程式會呼叫 checkout，並把 total 傳進去。假設 total 是 520，那麼 checkout 裡面的 $1 就是 520，也就是目前訂單的原價總額。

### 10.4 判斷折扣門檻

~~~bash
if [ "$1" -ge 500 ]; then
~~~

-ge 是大於或等於：

- 499：不符合。
- 500：符合。
- 520：符合。

題目規則是滿 500 元打九折，所以要使用 -ge，而不是 -gt。若使用 -gt，就會變成必須超過 500 元才有折扣。

### 10.5 九折怎麼算？

~~~bash
payable=$(( $1 * 9 / 10 ))
~~~

九折代表原價的 90%，數學上可寫成原價 × 0.9。

Bash 的一般整數算術不直接處理 0.9 這種小數，因此改寫成：

~~~text
原價 × 9 ÷ 10
~~~

例如 520 × 9 ÷ 10 = 468。

注意：Bash 的整數除法會捨去小數部分。如果總金額不是適合整除的數字，結果可能會有小數捨去的情況。

### 10.6 else

~~~bash
else
    payable=$1
~~~

如果原價沒有達到 500 元，就不打折，應付金額等於原價。

### 10.7 計算折扣金額

~~~bash
discount=$(( $1 - payable ))
~~~

折扣金額 = 原價 - 折扣後應付金額。例如 520 - 468 = 52。

### 10.8 顯示折扣明細

~~~bash
if [ "$discount" -gt 0 ]; then
~~~

如果 discount 大於 0，就代表真的有折扣。有折扣時顯示折扣金額；沒有折扣時顯示 0 (none)，並提醒顧客滿 500 元可以打折。

### 10.9 顯示應付金額

~~~bash
printf "%-22s \$%s\n" "Amount due:" "$payable"
~~~

payable 是前面算好的折扣後金額，payment 函式會使用這個變數，所以它必須能被其他函式讀取。

---

## 11. payment：付款與找零

程式：

~~~bash
payment() {
    local paid=0 input change

    until [ "$paid" -ge "$payable" ]; do
        read -r -p "Enter payment amount: " input || { echo; exit 1; }
        case $input in
            ''|*[!0123456789]*|??????????*)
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
    printf "%-22s \$%s\n" "Amount paid:" "$paid"
    printf "%-22s \$%s\n" "Change:" "$change"
}
~~~

### 11.1 函式的工作

payment 負責輸入付款金額、檢查格式、檢查付款是否足夠、不足時重新詢問，最後計算找零。

### 11.2 local paid=0 input change

建立三個區域變數：

- paid：已輸入的付款金額，初始值為 0。
- input：暫存使用者輸入的文字。
- change：最後的找零金額。

paid 一開始是 0，而正常訂單的應付金額大於 0，所以第一次會進入 until 迴圈。

### 11.3 until 判斷付款是否足夠

~~~bash
until [ "$paid" -ge "$payable" ]; do
~~~

意思是：直到付款金額大於或等於應付金額，才離開迴圈。

假設應付金額是 468：

| 付款金額 | 是否足夠 | 程式行為 |
|---:|---|---|
| 100 | 否 | 再次要求輸入 |
| 300 | 否 | 再次要求輸入 |
| 467 | 否 | 再次要求輸入 |
| 468 | 是 | 離開迴圈 |
| 500 | 是 | 離開迴圈 |

### 11.4 為什麼付款也要用 case？

付款金額也可能輸入錯誤，例如空白、abc、10.5、-100。因此先檢查格式，只有純數字才進入算術運算。

### 11.5 付款不足時

~~~bash
if [ "$paid" -lt "$payable" ]; then
    echo "Not enough. Amount due is \$$payable."
fi
~~~

-lt 代表小於。如果 paid 小於 payable，就顯示不足訊息。until 條件仍不成立，所以程式會繼續詢問，直到付款足夠。

### 11.6 計算找零

~~~bash
change=$(( paid - payable ))
~~~

找零 = 付款金額 - 應付金額。例如 500 - 468 = 32。

---

## 12. confirm_exit：確認離開

程式：

~~~bash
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
~~~

### 12.1 函式的工作

- Y 或 y：離開程式。
- N 或 n：回到主選單。
- 其他內容：要求重新輸入。

### 12.2 local answer="" reply

建立兩個區域變數：

- answer：整理後的答案。
- reply：使用者原始輸入的答案。

answer 一開始是空字串。

### 12.3 until 的條件

~~~bash
until [ "$answer" = "Y" ] || [ "$answer" = "N" ]; do
~~~

這裡的 = 是字串比較。

- 第一個條件：answer 是否等於 Y。
- ||：或者。
- 第二個條件：answer 是否等於 N。

只要 answer 還不是 Y，也不是 N，就繼續詢問。

### 12.4 Y|y 和 N|n

~~~bash
Y|y) answer="Y" ;;
N|n) answer="N" ;;
~~~

case 中的 | 表示「或」。輸入大寫 Y 或小寫 y，都會把 answer 設成大寫 Y；N 或 n 也會統一成大寫 N。後面就不需要分別判斷大小寫。

### 12.5 預設分支 *

~~~bash
*) echo "Please enter Y or N." ;;
~~~

* 代表其他沒有符合前面條件的內容，例如 yes、1、abc 或空字串。

### 12.6 exit 0

~~~bash
exit 0
~~~

exit 代表結束整個 Shell Script。

- exit 0：通常表示正常結束。
- exit 1：通常表示因錯誤或異常狀況結束。

---

## 13. 主程式：select 與 case

主程式負責把前面定義的函式串起來，決定整個點餐系統如何運作。

### 13.1 顯示標題與初始化

~~~bash
echo "===== Self-Service Ordering System ====="
reset_order
~~~

先顯示標題，再呼叫 reset_order，確保 total 和三種商品數量都是 0。

### 13.2 PS3 是什麼？

~~~bash
PS3="Please select an option (1-5): "
~~~

PS3 是 Bash 中專門給 select 選單使用的提示字串。選單顯示完後，Bash 會顯示 PS3 的內容，等待使用者輸入選項編號。

### 13.3 select 是什麼？

基本格式：

~~~bash
select 變數 in 選項一 選項二 選項三; do
    執行內容
done
~~~

本程式：

~~~bash
select item in 'Hamburger – $80' 'Pizza – $120' 'Coffee – $50' 'Checkout' 'Exit'; do
~~~

select 會自動幫每個選項編號，畫面大致如下：

~~~text
1) Hamburger – $80
2) Pizza – $120
3) Coffee – $50
4) Checkout
5) Exit

Please select an option (1-5):
~~~

使用者輸入 1，select 會把第一個選項的完整文字存入 item。因此 item 是 Hamburger – $80，而不是數字 1。

### 13.4 item 和 REPLY 的差別

| 變數 | 儲存內容 |
|---|---|
| item | 使用者選擇的選項文字 |
| REPLY | 使用者輸入的選項編號 |

例如輸入 1，item 會是 Hamburger – $80，REPLY 會是 1。

### 13.5 case $item in

~~~bash
case $item in
~~~

接著用 case 判斷使用者選了哪一個項目。

### 13.6 為什麼 Hamburger 後面有 *？

~~~bash
Hamburger*)
~~~

因為 item 的完整內容是 Hamburger – $80。如果只寫 Hamburger，就無法比對整段文字。

Hamburger* 的意思是：只要文字以 Hamburger 開頭，後面接任何內容都可以符合。Pizza* 和 Coffee* 也是相同概念。

### 13.7 Hamburger 的完整流程

~~~bash
Hamburger*)
    echo "You selected Hamburger."
    read_quantity
    calculate 80 "$quantity"
    total=$(( total + item_amount ))
    qty_hamburger=$(( qty_hamburger + quantity ))
    echo "Current total: \$$total"
    ;;
~~~

逐行理解：

1. echo：告訴使用者已選擇漢堡。
2. read_quantity：呼叫數量輸入函式，合法數量會存進 quantity。
3. calculate 80 "$quantity"：呼叫計算函式，傳入單價 80 和購買數量。
4. total=$(( total + item_amount ))：把本次購買金額加進訂單總額。
5. qty_hamburger=$(( qty_hamburger + quantity ))：累加漢堡購買數量。
6. echo：顯示目前總金額。
7. ;;：結束這個 case 分支。

例如原本 total 是 100，這次漢堡買 2 個：

- calculate 算出 80 × 2 = 160。
- total 變成 100 + 160 = 260。
- qty_hamburger 增加 2。

### 13.8 Pizza 和 Coffee 的差別

Pizza：

~~~bash
calculate 120 "$quantity"
total=$(( total + item_amount ))
qty_pizza=$(( qty_pizza + quantity ))
~~~

Coffee：

~~~bash
calculate 50 "$quantity"
total=$(( total + item_amount ))
qty_coffee=$(( qty_coffee + quantity ))
~~~

流程相同，只是商品單價和累加數量的變數不同。

### 13.9 Checkout 的流程

~~~bash
Checkout)
    if [ "${total:-0}" -eq 0 ]; then
        echo "No items selected."
    else
        print_receipt
        checkout "$total"
        payment
        echo
        echo "Thank you for your purchase!"
        echo
        reset_order
    fi
    ;;
~~~

先檢查 total 是否為 0。

如果 total 是 0，代表沒有購買任何商品，顯示 No items selected.，不進入付款流程。

如果 total 大於 0，就依序：

1. print_receipt：印出訂單明細。
2. checkout "$total"：計算折扣和應付金額。
3. payment：收款與找零。
4. 顯示感謝文字。
5. reset_order：清空這筆訂單。

**為什麼 reset_order 放在最後？** 因為印明細、計算折扣和付款都需要原本的訂單資料。如果太早清空，就會失去結帳需要的金額和數量。

### 13.10 Exit 的流程

~~~bash
Exit)
    confirm_exit
    ;;
~~~

使用者選擇 Exit 時，呼叫 confirm_exit。是否真正結束程式，由 confirm_exit 裡面的 Y/N 判斷決定。

### 13.11 預設分支 *

~~~bash
*)
    echo "Invalid option. Please choose 1-5."
    ;;
~~~

如果輸入的選項不符合前面任何一種，就會進入這個分支，例如輸入 9、abc 或 0。

### 13.12 done 與 REPLY=

~~~bash
    REPLY=
done
~~~

done 表示 select 迴圈主體結束。select 會繼續顯示選單並等待下一次輸入。

REPLY 是 Bash select 使用的特殊變數，會保存使用者輸入的選項編號。REPLY= 把它清空，讓下一輪重新顯示選單。

---

## 14. 重要語法總整理

| 語法 | 意思 |
|---|---|
| total=0 | 設定變數 total |
| $total | 讀取 total 的內容 |
| $1、$2、$3 | 函式收到的位置參數 |
| local input | 宣告區域變數 |
| $(( a + b )) | 整數加法 |
| $(( a - b )) | 整數減法 |
| $(( a * b )) | 整數乘法 |
| $(( a / b )) | 整數除法 |
| 10#數字 | 指定以十進位解讀 |
| -eq | 整數等於 |
| -ne | 整數不等於 |
| -gt | 大於 |
| -ge | 大於或等於 |
| -lt | 小於 |
| -le | 小於或等於 |
| = | 字串相等比較 |
| && | 而且，兩邊都要成立 |
| \|\| | 或者，其中一邊成立即可 |
| if / elif / else / fi | 條件判斷 |
| case / esac | 多種情況比對 |
| while | 條件成立時重複 |
| until | 條件不成立時重複 |
| select | 建立編號選單 |
| read | 接收使用者輸入 |
| echo | 顯示文字 |
| printf | 格式化輸出 |
| exit 0 | 正常結束 |
| exit 1 | 非正常狀態結束 |

case 常見萬用字元：

| 符號 | 意思 |
|---|---|
| * | 任意數量的字元 |
| ? | 任意一個字元 |
| [abc] | a、b、c 其中一個字元 |
| [!0-9] | 不是 0 到 9 的一個字元 |
| \| | case 模式中的「或」 |

---

## 15. 整體執行流程

~~~text
程式開始
   |
   v
顯示系統標題
   |
   v
reset_order：初始化訂單
   |
   v
select：顯示商品選單
   |
   v
使用者選擇項目
   |
   +------------------------------+
   |              |               |
   v              v               v
Hamburger        Pizza           Coffee
   |              |               |
   +--------------+---------------+
                  |
                  v
          read_quantity
          輸入並檢查數量
                  |
                  v
             calculate
             計算本次金額
                  |
                  v
          累加總金額與商品數量
                  |
                  v
               回到選單

選擇 Checkout
   |
   v
檢查 total 是否為 0
   |
   +----------------------+
   |                      |
   v                      v
 total = 0             total > 0
   |                      |
   v                      v
顯示沒有商品          print_receipt
                          |
                          v
                       checkout
                       計算折扣
                          |
                          v
                       payment
                       輸入付款
                          |
                          v
                       計算找零
                          |
                          v
                       reset_order
                          |
                          v
                       回到選單

選擇 Exit
   |
   v
confirm_exit
   |
   +----------------------+
   |                      |
   v                      v
   N                      Y
   |                      |
   v                      v
回到選單                結束程式
~~~

---

## 16. 測試案例

### 測試一：正常購買，沒有折扣

輸入流程：

~~~text
1
2
3
1
4
250
~~~

代表漢堡 2 個、咖啡 1 杯、結帳、付款 250 元。

計算：

~~~text
80 × 2 = 160
50 × 1 = 50
總額 = 210
找零 = 250 - 210 = 40
~~~

預期結果重點：

~~~text
Current total: $160
Current total: $210
Original price: $210
Discount: 0 (none)
Amount due: $210
Amount paid: $250
Change: $40
~~~

### 測試二：達到折扣門檻

輸入流程：

~~~text
1
5
2
1
4
500
~~~

計算：

~~~text
80 × 5 = 400
120 × 1 = 120
原價 = 520
折扣 = 520 - 468 = 52
應付 = 468
找零 = 500 - 468 = 32
~~~

預期結果重點：

~~~text
Original price: $520
Discount (10% off): -$52
Amount due: $468
Amount paid: $500
Change: $32
~~~

### 測試三：剛好 $500

購買漢堡 5 個（400 元）和咖啡 2 杯（100 元），原價剛好 500。

輸入流程：

~~~text
1
5
3
2
4
450
~~~

預期：

~~~text
Original price: $500
Discount (10% off): -$50
Amount due: $450
Amount paid: $450
Change: $0
~~~

### 測試四：數量輸入錯誤

輸入流程：

~~~text
1
abc
0
11
3
~~~

預期：

~~~text
Enter quantity (1-10): abc
Invalid input. Please enter an integer between 1 and 10.

Enter quantity (1-10): 0
Quantity cannot be less than 1.

Enter quantity (1-10): 11
Quantity cannot be greater than 10.

Enter quantity (1-10): 3
This purchase: $240 (80 x 3)
~~~

### 測試五：付款不足

假設應付金額是 160，依序輸入 100、150、200。

預期：

~~~text
Enter payment amount: 100
Not enough. Amount due is $160.

Enter payment amount: 150
Not enough. Amount due is $160.

Enter payment amount: 200
Amount paid: $200
Change: $40
~~~

### 測試六：Exit 選擇 N

輸入：

~~~text
5
N
5
Y
~~~

預期：

~~~text
Are you sure you want to exit? (Y/N) N

Please select an option (1-5): 5
Are you sure you want to exit? (Y/N) Y
Goodbye!
~~~

---

## 17. 常見錯誤與除錯

### 17.1 integer expression expected

錯誤訊息：

~~~text
[: : integer expression expected
~~~

意思是程式想做整數比較，但收到的值是空的或不是有效整數。

例如：

~~~bash
[ "$total" -eq 0 ]
~~~

如果 total 沒有設定，就可能出現這類錯誤。

檢查方式：

1. 確認變數有沒有初始化。
2. 確認函式有沒有正確執行。
3. 確認函式參數有沒有傳入。
4. 在比較前確認變數不是空值。

### 17.2 command not found

常見原因：指令拼錯、函式名稱拼錯、把一般文字誤當成指令，或指令不在目前環境中。

### 17.3 syntax error

常見原因：

- 少了 fi。
- 少了 done。
- 少了 esac。
- 大括號沒有配對。
- 引號沒有關閉。
- 括號寫錯。

### 17.4 如何檢查 Bash 語法？

~~~bash
bash -n "(ver04)Self-Service Ordering System.sh"
~~~

-n 代表只檢查語法，不真正執行程式。如果沒有輸出錯誤訊息，通常代表語法檢查通過。

### 17.5 如何執行程式？

~~~bash
bash "(ver04)Self-Service Ordering System.sh"
~~~

因為檔名包含空格和括號，所以用引號包住整個檔名，避免 Shell 把檔名拆成多個部分。

如果已經設定執行權限，也可以：

~~~bash
chmod +x "(ver04)Self-Service Ordering System.sh"
./"(ver04)Self-Service Ordering System.sh"
~~~

---

## 18. 助教可能提問

### Q1. 為什麼要使用 function？

**回答：** 把不同工作拆開，例如計算金額、輸入數量、結帳和付款。這樣主程式比較簡潔，也方便重複使用和修改。

### Q2. $1、$2 是什麼？

**回答：** 它們是函式的位置參數。$1 代表第一個傳入的資料，$2 代表第二個傳入的資料。例如 calculate 80 3，$1 就是 80，$2 就是 3。

### Q3. 為什麼 calculate 不直接使用商品變數？

**回答：** 使用參數可以讓 calculate 更通用。只要傳入不同的單價和數量，同一個函式就能計算不同商品。

### Q4. local 是什麼？

**回答：** local 用來宣告區域變數，讓變數只在目前函式的範圍內使用，避免影響其他地方的變數。

### Q5. select 是什麼？

**回答：** select 可以自動建立編號選單。使用者輸入選項編號後，對應的選項文字會存入指定變數。

### Q6. PS3 是什麼？

**回答：** PS3 是 Bash select 選單使用的提示字串，可以設定選單顯示完後，等待使用者輸入時出現的文字。

### Q7. item 和 REPLY 有什麼差別？

**回答：** item 存放使用者選擇的選項文字；REPLY 存放使用者輸入的選項編號。

### Q8. 為什麼要寫 REPLY=？

**回答：** 清空 select 使用的 REPLY，讓下一輪重新顯示選單。

### Q9. case 是什麼？

**回答：** case 可以根據變數內容比對不同情況，再執行對應的程式區塊，適合處理多個選項。

### Q10. Hamburger* 的星號是什麼意思？

**回答：** 星號是萬用字元，代表後面可以接任意數量的字元。因為選單文字除了 Hamburger 還有價格，所以使用 Hamburger* 比對開頭。

### Q11. until 和 while 有什麼差別？

**回答：** while 是條件成立時重複執行；until 是條件不成立時重複執行，直到條件成立才離開。

### Q12. 為什麼 quantity 一開始設定為 0？

**回答：** 因為合法數量是 1 到 10，0 不合法，所以可以確保第一次一定進入 until 迴圈，要求使用者輸入。

### Q13. -ge、-le、-lt、-gt 是什麼？

**回答：** 它們是整數比較運算子：-ge 是大於或等於、-le 是小於或等於、-lt 是小於、-gt 是大於。

### Q14. *[!0123456789]* 是什麼？

**回答：** 這是 case 的模式比對。只要輸入內容包含任何一個不是 0 到 9 的字元，就符合這個模式，用來檢查是不是純數字。

### Q15. 10#$input 是什麼？

**回答：** 這是 Bash 算術運算中的進位指定，表示強制把輸入當成十進位數字，避免前面有 0 時被解讀成八進位。

### Q16. $(( )) 是什麼？

**回答：** 這是 Bash 的算術展開語法，可以進行加、減、乘、除等整數運算。

### Q17. 為什麼九折使用乘以 9 再除以 10？

**回答：** 因為 Bash 一般的整數算術不直接處理 0.9 這種小數，所以用原價乘以 9 再除以 10，達到九折效果。

### Q18. 為什麼要另外記錄 qty_hamburger 等變數？

**回答：** total 只能記錄總金額，不能知道各商品買了多少，所以需要另外累加每種商品的數量，才能印出訂單明細。

### Q19. reset_order 的作用是什麼？

**回答：** 結帳完成後將總金額和各商品數量歸零，避免下一位顧客受到上一筆訂單影響。

### Q20. 為什麼 Checkout 要先判斷 total 是否為 0？

**回答：** 避免顧客還沒買任何商品就直接結帳。如果 total 是 0，就顯示 No items selected.，不進行付款流程。

### Q21. 為什麼 payment 要使用 until？

**回答：** 因為付款金額必須大於或等於應付金額。如果付款不足，until 會繼續要求輸入，直到付款足夠才離開。

### Q22. exit 0 和 exit 1 有什麼差別？

**回答：** exit 0 通常表示程式正常結束；exit 1 通常表示程式因錯誤或異常狀況結束。

### Q23. 為什麼折扣金額要另外計算？

**回答：** 折扣金額等於原價減去應付金額。分開計算後，就能同時顯示原價、折扣和最後應付金額。

### Q24. 為什麼結帳後才 reset_order？

**回答：** 因為列印明細、計算折扣和付款都需要使用原本的訂單資料，所以必須等結帳完成後才能清空。

---

## 19. 自我檢查

- [ ] 我知道變數是什麼，也知道設定和讀取變數的差別。
- [ ] 我知道 function 是什麼，以及如何呼叫函式。
- [ ] 我知道 $1、$2、$3 代表什麼。
- [ ] 我知道 local 和一般變數的差別。
- [ ] 我知道 select 如何產生選單。
- [ ] 我知道 PS3 的用途。
- [ ] 我知道 item 和 REPLY 的差別。
- [ ] 我知道 case 如何比對選項。
- [ ] 我知道 * 和 ? 萬用字元的用途。
- [ ] 我知道 until 和 while 的差別。
- [ ] 我知道 read 如何接收輸入。
- [ ] 我知道如何檢查輸入是不是數字。
- [ ] 我知道 -ge、-le、-gt、-lt 的意思。
- [ ] 我知道 $(( )) 如何計算金額。
- [ ] 我知道 10# 為什麼可以指定十進位。
- [ ] 我知道 printf 如何控制輸出格式。
- [ ] 我知道如何計算九折。
- [ ] 我知道為什麼需要額外記錄每種商品的數量。
- [ ] 我知道 reset_order 為什麼要在程式開始和結帳後執行。
- [ ] 我能自己解釋整份程式從選商品到結帳的流程。

---

## 學習建議

不要一次背完整份程式。建議依照以下順序學習：

1. 先理解變數、echo、read。
2. 再理解 function 和參數 $1、$2。
3. 接著學習 if、case 和比較運算子。
4. 再理解 until 和輸入驗證。
5. 最後把所有函式串起來，理解 select 主程式。

**最重要的不是背下每一行，而是知道每一行在解決什麼問題。**

當你能回答「為什麼這裡需要 until？」、「為什麼這裡要使用 $1？」、「為什麼結帳後要重設變數？」時，就代表你真的理解這份程式，而不只是把程式碼複製下來。
