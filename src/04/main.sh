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

# Цвета по умолчанию
DEFAULT_COL1_BG=6
DEFAULT_COL1_FG=1
DEFAULT_COL2_BG=2
DEFAULT_COL2_FG=4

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

# Функция для чтения конфигурационного файла
read_config() {
    local config_file="config.conf"
    
    if [ -f "$config_file" ]; then
        # Читаем значения из файла, если он существует
        source <(grep -E "^(column1_background|column1_font_color|column2_background|column2_font_color)=" "$config_file" 2>/dev/null || echo "")
    fi
    
    # Устанавливаем значения, если они не заданы в конфиге
    column1_background=${column1_background:-$DEFAULT_COL1_BG}
    column1_font_color=${column1_font_color:-$DEFAULT_COL1_FG}
    column2_background=${column2_background:-$DEFAULT_COL2_BG}
    column2_font_color=${column2_font_color:-$DEFAULT_COL2_FG}
}

# Функция для проверки корректности цветов
validate_colors() {
    # Проверяем что цвета в диапазоне 1-6
    for color in "$@"; do
        if ! [[ $color =~ ^[1-6]$ ]]; then
            echo "Ошибка: неверный код цвета в конфигурации: $color"
            echo "Используются цвета по умолчанию"
            return 1
        fi
    done
    
    # Проверяем что цвета не совпадают в одном столбце
    if [ $1 -eq $2 ] || [ $3 -eq $4 ]; then
        echo "Ошибка: цвета фона и текста в одном столбце не должны совпадать"
        echo "Используются цвета по умолчанию"
        return 1
    fi
    
    return 0
}

# Функция для получения информации о системе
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

# Функция для вывода цветовой схемы
print_color_scheme() {
    echo ""
    echo "Color scheme:"
    
    # Column 1 background
    if [ $column1_background -eq $DEFAULT_COL1_BG ]; then
        echo "Column 1 background = default ($(get_color_name $DEFAULT_COL1_BG))"
    else
        echo "Column 1 background = $column1_background ($(get_color_name $column1_background))"
    fi
    
    # Column 1 font color
    if [ $column1_font_color -eq $DEFAULT_COL1_FG ]; then
        echo "Column 1 font color = default ($(get_color_name $DEFAULT_COL1_FG))"
    else
        echo "Column 1 font color = $column1_font_color ($(get_color_name $column1_font_color))"
    fi
    
    # Column 2 background
    if [ $column2_background -eq $DEFAULT_COL2_BG ]; then
        echo "Column 2 background = default ($(get_color_name $DEFAULT_COL2_BG))"
    else
        echo "Column 2 background = $column2_background ($(get_color_name $column2_background))"
    fi
    
    # Column 2 font color
    if [ $column2_font_color -eq $DEFAULT_COL2_FG ]; then
        echo "Column 2 font color = default ($(get_color_name $DEFAULT_COL2_FG))"
    else
        echo "Column 2 font color = $column2_font_color ($(get_color_name $column2_font_color))"
    fi
}

# Основная программа
read_config

# Проверяем цвета и используем дефолтные если есть ошибки
if ! validate_colors "$column1_background" "$column1_font_color" "$column2_background" "$column2_font_color"; then
    column1_background=$DEFAULT_COL1_BG
    column1_font_color=$DEFAULT_COL1_FG
    column2_background=$DEFAULT_COL2_BG
    column2_font_color=$DEFAULT_COL2_FG
fi

# Получаем цвета
name_bg=$(get_bg_color $column1_background)
name_fg=$(get_color $column1_font_color)
value_bg=$(get_bg_color $column2_background)
value_fg=$(get_color $column2_font_color)

get_system_info
print_colored_system_info
print_color_scheme