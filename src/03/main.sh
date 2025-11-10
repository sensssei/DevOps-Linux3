#!/bin/bash

# Цветовые коды
WHITE='\033[97m'
RED='\033[91m'
GREEN='\033[92m'
BLUE='\033[94m'
PURPLE='\033[95m'
BLACK='\033[30m'

# Фоновые цвета
BG_WHITE='\033[107m'
BG_RED='\033[101m'
BG_GREEN='\033[102m'
BG_BLUE='\033[104m'
BG_PURPLE='\033[105m'
BG_BLACK='\033[40m'

# Сброс цветов
RESET='\033[0m'

# Функция для получения цвета по номеру
get_color() {
    case $1 in
        1) echo "$WHITE" ;;
        2) echo "$RED" ;;
        3) echo "$GREEN" ;;
        4) echo "$BLUE" ;;
        5) echo "$PURPLE" ;;
        6) echo "$BLACK" ;;
        *) echo "" ;;
    esac
}

# Функция для получения фона по номеру
get_bg_color() {
    case $1 in
        1) echo "$BG_WHITE" ;;
        2) echo "$BG_RED" ;;
        3) echo "$BG_GREEN" ;;
        4) echo "$BG_BLUE" ;;
        5) echo "$BG_PURPLE" ;;
        6) echo "$BG_BLACK" ;;
        *) echo "" ;;
    esac
}

# Функция для получения названия цвета
get_color_name() {
    case $1 in
        1) echo "white" ;;
        2) echo "red" ;;
        3) echo "green" ;;
        4) echo "blue" ;;
        5) echo "purple" ;;
        6) echo "black" ;;
        *) echo "default" ;;
    esac
}

# Проверка количества параметров
if [ $# -ne 4 ]; then
    echo "Ошибка: скрипт должен запускаться с 4 параметрами"
    echo "Пример: ./main.sh 1 2 3 4"
    echo "Где:"
    echo "  Параметр 1 - фон имен значений"
    echo "  Параметр 2 - цвет шрифта имен значений" 
    echo "  Параметр 3 - фон значений"
    echo "  Параметр 4 - цвет шрифта значений"
    exit 1
fi

# Проверка что параметры числа от 1 до 6
for i in {1..4}; do
    if ! [[ ${!i} =~ ^[1-6]$ ]]; then
        echo "Ошибка: параметр $i должен быть числом от 1 до 6"
        exit 1
    fi
done

# Проверка что цвета не совпадают в одном столбце
if [ $1 -eq $2 ] || [ $3 -eq $4 ]; then
    echo "Ошибка: цвета фона и текста в одном столбце не должны совпадать"
    echo "Первый столбец: фон=$1, текст=$2"
    echo "Второй столбец: фон=$3, текст=$4"
    echo "Пожалуйста, запустите скрипт с разными цветами для фона и текста"
    exit 1
fi

# Получаем цвета
name_bg=$(get_bg_color $1)
name_fg=$(get_color $2)
value_bg=$(get_bg_color $3)
value_fg=$(get_color $4)

# Функция для получения информации о системе (та же что в части 2)
get_system_info() {
    HOSTNAME=$(hostname)
    TIMEZONE=$(timedatectl show --property=Timezone --value)
    TIMEZONE_OFFSET=$(date +%z | sed 's/../&:/g;s/:$//')
    USER=$(whoami)
    OS=$(source /etc/os-release && echo "$PRETTY_NAME")
    DATE=$(date "+%d %B %Y %T")
    UPTIME=$(uptime -p)
    UPTIME_SEC=$(awk '{print int($1)}' /proc/uptime)
    IP=$(hostname -I | awk '{print $1}')
    INTERFACE=$(ip route | awk '/default/ {print $5}' | head -1)
    MASK=$(ifconfig $INTERFACE 2>/dev/null | awk '/netmask/ {print $4}' | head -1)
    if [ -z "$MASK" ]; then
        MASK="не найдена"
    fi
    GATEWAY=$(ip route | awk '/default/ {print $3}' | head -1)
    RAM_TOTAL=$(free -b | awk '/Mem:/ {printf "%.3f", $2/1024/1024/1024}')
    RAM_USED=$(free -b | awk '/Mem:/ {printf "%.3f", $3/1024/1024/1024}')
    RAM_FREE=$(free -b | awk '/Mem:/ {printf "%.3f", $4/1024/1024/1024}')
    SPACE_ROOT=$(df / -B1 | awk 'NR==2 {printf "%.2f", $2/1024/1024}')
    SPACE_ROOT_USED=$(df / -B1 | awk 'NR==2 {printf "%.2f", $3/1024/1024}')
    SPACE_ROOT_FREE=$(df / -B1 | awk 'NR==2 {printf "%.2f", $4/1024/1024}')
}

# Функция для вывода с цветами
print_colored_system_info() {
    echo -e "${name_bg}${name_fg}HOSTNAME${RESET} = ${value_bg}${value_fg}$HOSTNAME${RESET}"
    echo -e "${name_bg}${name_fg}TIMEZONE${RESET} = ${value_bg}${value_fg}$TIMEZONE UTC $TIMEZONE_OFFSET${RESET}"
    echo -e "${name_bg}${name_fg}USER${RESET} = ${value_bg}${value_fg}$USER${RESET}"
    echo -e "${name_bg}${name_fg}OS${RESET} = ${value_bg}${value_fg}$OS${RESET}"
    echo -e "${name_bg}${name_fg}DATE${RESET} = ${value_bg}${value_fg}$DATE${RESET}"
    echo -e "${name_bg}${name_fg}UPTIME${RESET} = ${value_bg}${value_fg}$UPTIME${RESET}"
    echo -e "${name_bg}${name_fg}UPTIME_SEC${RESET} = ${value_bg}${value_fg}$UPTIME_SEC${RESET}"
    echo -e "${name_bg}${name_fg}IP${RESET} = ${value_bg}${value_fg}$IP${RESET}"
    echo -e "${name_bg}${name_fg}MASK${RESET} = ${value_bg}${value_fg}$MASK${RESET}"
    echo -e "${name_bg}${name_fg}GATEWAY${RESET} = ${value_bg}${value_fg}$GATEWAY${RESET}"
    echo -e "${name_bg}${name_fg}RAM_TOTAL${RESET} = ${value_bg}${value_fg}${RAM_TOTAL} GB${RESET}"
    echo -e "${name_bg}${name_fg}RAM_USED${RESET} = ${value_bg}${value_fg}${RAM_USED} GB${RESET}"
    echo -e "${name_bg}${name_fg}RAM_FREE${RESET} = ${value_bg}${value_fg}${RAM_FREE} GB${RESET}"
    echo -e "${name_bg}${name_fg}SPACE_ROOT${RESET} = ${value_bg}${value_fg}${SPACE_ROOT} MB${RESET}"
    echo -e "${name_bg}${name_fg}SPACE_ROOT_USED${RESET} = ${value_bg}${value_fg}${SPACE_ROOT_USED} MB${RESET}"
    echo -e "${name_bg}${name_fg}SPACE_ROOT_FREE${RESET} = ${value_bg}${value_fg}${SPACE_ROOT_FREE} MB${RESET}"
}

# Основная программа
get_system_info
print_colored_system_info