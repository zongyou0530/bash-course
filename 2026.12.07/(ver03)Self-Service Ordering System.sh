#!/bin/bash

total=0
item_amount=0
quantity=0
payable=0
qty_hamburger=0
qty_pizza=0
qty_coffee=0

calculate() {
    item_amount=$(( $1 * $2 ))
    echo "This purchase: \$$item_amount ($1 x $2)"
}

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

print_item_line() {
    if [ "$3" -gt 0 ]; then
        printf "%-12s \$%-4s x %2s = \$%s\n" "$1" "$2" "$3" "$(( $2 * $3 ))"
    fi
}

print_receipt() {
    echo
    echo "============ Order Details ============"
    print_item_line "Hamburger" 80  "$qty_hamburger"
    print_item_line "Pizza"     120 "$qty_pizza"
    print_item_line "Coffee"    50  "$qty_coffee"
    echo "---------------------------------------"
}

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

reset_order() {
    total=0
    qty_hamburger=0
    qty_pizza=0
    qty_coffee=0
}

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
            qty_hamburger=$(( qty_hamburger + quantity ))
            echo "Current total: \$$total"
            ;;
        Pizza*)
            echo "You selected Pizza."
            read_quantity
            calculate 120 "$quantity"
            total=$(( total + item_amount ))
            qty_pizza=$(( qty_pizza + quantity ))
            echo "Current total: \$$total"
            ;;
        Coffee*)
            echo "You selected Coffee."
            read_quantity
            calculate 50 "$quantity"
            total=$(( total + item_amount ))
            qty_coffee=$(( qty_coffee + quantity ))
            echo "Current total: \$$total"
            ;;
        Checkout)
            if [ "$total" -eq 0 ]; then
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
        Exit)
            confirm_exit
            ;;
        *)
            echo "Invalid option. Please choose 1-5."
            ;;
    esac
    REPLY=
done
