hanoi() {
local n=$1
local sor=$2
local des=$3
local aux=$4

if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$sor --> $des"
else
hanoi $((n-1)) "$sor" "$aux" "$des"
echo "$sor --> $des"
hanoi $((n-1)) "$aux" "$des" "$sor"
fi
}

read -p "enter num :" n sor des aux
hanoi "$n" "$sor" "$des" "$aux"



_____________________________________

h() {
local n=$1
local s=$2
local d=$3
local a=$4

if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$s --> $d"
else
h $((n-1)) "$s" "$a" "$d"
echo "$s --> $d"
h $((n-1)) "$a" "$d" "$s"
fi
}
read -p "enternum" n s d a
h "$n" "$s" "$d" "$a"

_____________________________________________

#在精簡版本

h() {
local n=$1 s=$2 d=$3 a=$4
if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$s --> $d"
else
h $((n-1)) "$s" "$a" "$d"
echo "$s --> $d"
h $((n-1)) "$a" "$d" "$s"
fi
}
read n s d a
h "$n" "$s" "$d" "$a"

_____________________________________________

h() {
local n=$1 s=$2 d=$3 a=$4
if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$s --> $d"
else
h $((n-1)) "$s" "$a" "$d"
echo "$s --> $d"
h $((n-1)) "$a" "$d" "$s"
fi
}

read n s d a
h "$n" "$s" "$d" "$a"


_____________________________________________
h() {
local n="$1" s="$2" d="$3" a="$4"
if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$s --> $d"
else
h $((n-1)) "$s" "$a" "$d"
echo "$s --> $d"
h $((n-1)) "$a" "$d" "$s"
fi
}

read n s d a
h "$n" "$s" "$d" "$a"


____________________________________________

h() {
local n="$1" s="$2" d="$3" a="$4"
if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$s -> $d"
else
h $((n-1)) "$s" "$a" "$d"
echo "$s --> $d"
h $((n-1)) "$a" "$d" "$s"
fi
}
read n s d a
h "$n" "$s" "$d" "$a"


______________________________________________

 h() {
 local n="$1" s="$2" d="$3" a="$4"
 if [ "$n" -le 0 ]; then
 return
 elif [ "$n" -eq 1 ]; then
 echo "$s --> $d"
 else
 h $((n-1)) "$s" "$a" "$d"
 echo "$s --> $d"
 h $((n-1)) "$a" "$d" "$s"
 fi
 }
 read n s d a
h "$n" "$s" "$d" "$a"


#____________________________________________________

h() {
local n="$1" s="$2" d="$3" a="$4"
if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$s --> $d"
else
h $((n-1)) "$s" "$a" "$d"
echo "$s　－－＞　$d"
h $((n-1)) "$a" "$d" "$s"
fi 
}
read n s d a
h "$n" "$s" "$d" "$a"


___________________________________________________________

h() {
local n="$1" s="$2" d="$3" a="$4"
if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$s --> $d"
else
h $((n-1)) "$s" "$a" "$d" 
echo "$s --> $d"
h $((n-1)) "$a" "$d" "$s"
fi 
}

read n s d a 
h "$n" "$s" "$d" "$a" 




________________________________________________________________

h() {
local n="$1" s="$2" d="$3" a="$4"
if [ "$n" -le 0 ]; then
return
elif [ "$n" -eq 1 ]; then
echo "$s --> $d"
else
h $((n-1)) "$s" "$a" "$d" 
echo "$s --> "$d"
h $((n-1)) "$a" "$d" "$s"
fi 
}
read n s a d
h "$n" "$s" "$a" "$d"
