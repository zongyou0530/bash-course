#!/bin/bash                                                                                                                       
# 學生實務工具系統                                                                                                                        
# ---------------- 功能 1：Check Department ----------------                                                                         
check_department() {                                                                                                              
    local id=""                                                                                                                   
    local dept=""                                                                                                                 
                                                                                                                                  
    until [[ -n "$dept" ]]; do                                                                                                    
        read -r -p "Enter student ID: " id || exit 1                                                                              
                                                                                                                                  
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
    local score=""                                                                                                                
    local grade=""                                                                                                                
    local valid="no"                                                                                                              
                                                                                                                                  
    until [[ "$valid" == "yes" ]]; do                                                                                             
        read -r -p "Enter score (0-100): " score || exit 1                                                                        
                                                                                                                                  
        # 確認輸入為 1～3 位數字                                                                                                           
        if [[ "$score" =~ ^[0-9]{1,3}$ ]]; then                                                                                   
            score=$((10#$score))                                                                                                  
                                                                                                                                  
            if [ "$score" -ge 0 ] && [ "$score" -le 100 ]; then                                                                   
                valid="yes"                                                                                                       
            else                                                                                                                  
                echo "Score must be between 0 and 100. Please try again."                                                         
            fi                                                                                                                    
        else                                                                                                                      
            echo "Invalid score. Please enter an integer between 0 and 100."                                                      
        fi                                                                                                                        
    done                                                                                                                          
                                                                                                                                  
    if [ "$score" -ge 90 ]; then                                                                                                  
        grade="A+"                                                                                                                
    elif [ "$score" -ge 80 ]; then                                                                                                
        grade="A"                                                                                                                 
    elif [ "$score" -ge 70 ]; then                                                                                                
        grade="B"                                                                                                                 
    elif [ "$score" -ge 60 ]; then                                                                                                
        grade="C"                                                                                                                 
    else                                                                                                                          
        grade="F"                                                                                                                 
    fi                                                                                                                            
                                                                                                                                  
    echo "Score : $score"                                                                                                         
    echo "Grade : $grade"                                                                                                         
}                                                                                                                                 
                                                                                                                                  
# ---------------- 功能 3：Check Program File ----------------                                                                       
check_program_file() {                                                                                                            
    local filename=""                                                                                                             
    local answer=""                                                                                                               
    local status="checking"                                                                                                       
                                                                                                                                  
    until [[ "$status" == "ok" || "$status" == "quit" ]]; do                                                                      
        read -r -p "Enter file name: " filename || exit 1                                                                         
                                                                                                                                  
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
                read -r -p "Try another file? (Y/N) " answer || exit 1                                                            
                                                                                                                                  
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
        read -r -p "Are you sure you want to exit? (Y/N) " answer || exit 1                                                       
                                                                                                                                  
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
    local handled=""                                                                                                              
                                                                                                                                  
    while true; do                                                                                                                
        handled="no"                                                                                                              
                                                                                                                                  
        select choice in "Check Department" "Check Score" "Check Program File" "Exit"; do                                         
            handled="yes"                                                                                                         
                                                                                                                                  
            case "$choice" in                                                                                                     
                "Check Department")   check_department ;;                                                                         
                "Check Score")        check_score ;;                                                                              
                "Check Program File") check_program_file ;;                                                                       
                "Exit")               exit_program ;;                                                                             
                *)                    echo "Invalid selection." ;;                                                                
            esac                                                                                                                  
                                                                                                                                  
            break                                                                                                                 
        done                                                                                                                      
                                                                                                                                  
        # select 遇到 EOF 時結束                                                                                                       
        if [[ "$handled" == "no" ]]; then                                                                                         
            echo                                                                                                                  
            echo "Input ended. Bye!"                                                                                              
            exit 0                                                                                                                
        fi                                                                                                                        
    done                                                                                                                          
}                                                                                                                                 
                                                                                                                                  
main     
