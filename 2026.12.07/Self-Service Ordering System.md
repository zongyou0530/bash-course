請撰寫一個 Bash Shell Script，建立「Self-Service Ordering System」。
程式使用 select 顯示下列選單：
Hamburger – $80
Pizza – $120
Coffee – $50
Checkout
Exit
選擇商品後，要求輸入購買數量。數量必須介於 1～10，若輸入不合法，必須使用 until 持續要求重新輸入。
每項商品的金額計算必須由 function 完成，並將「商品單價」與「購買數量」以 parameters 傳入，例如：
calculate 80 3
function 必須使用 $1 與 $2 計算該商品金額，並顯示本次購買金額。
系統必須持續累加目前的總金額，直到使用者選擇 Checkout。
結帳時，必須呼叫另一個 function，將目前總金額以 parameter 傳入。若總金額達 500 元以上，打 9 折；否則維持原價，並顯示最後應付金額。
接著要求輸入付款金額。若付款金額小於應付金額，必須使用 until 持續要求重新輸入，直到付款金額足夠，再顯示找零金額。
若使用者在尚未購買任何商品前選擇 Checkout，顯示 No items selected.。
選擇 Exit 時，使用 until 詢問 Are you sure you want to exit? (Y/N)，輸入 Y 才結束，輸入 N 則回到選單。
本題必須使用 function、function parameters ($1, $2)、select、until、case、if / elif / else 及整數運算完成。
<img width="1611" height="533" alt="image" src="https://github.com/user-attachments/assets/65494c55-898e-48ba-9c9e-7dd55c9af1fc" />
