#!/bin/bash

# Функция для получения информации о системе
get_system_info() {
    # HOSTNAME = имя сети
    HOSTNAME=$(hostname)
    
    # TIMEZONE = часовой пояс
    TIMEZONE=$(timedatectl show --property=Timezone --value)
    TIMEZONE_OFFSET=$(date +%z | sed 's/../&:/g;s/:$//')
    
    # USER = текущий пользователь
    USER=$(whoami)
    
    # OS = тип и версия ОС
    OS=$(source /etc/os-release && echo "$PRETTY_NAME")
    
    # DATE = текущее время
    DATE=$(date "+%d %B %Y %T")
    
    # UPTIME = время работы системы
    UPTIME=$(uptime -p)
    
    # UPTIME_SEC = время в секундах
    UPTIME_SEC=$(awk '{print int($1)}' /proc/uptime)
    
    # IP = ip-адрес
    IP=$(hostname -I | awk '{print $1}')
    
    # MASK = сетевая маска
    INTERFACE=$(ip route | awk '/default/ {print $5}' | head -1)
    MASK=$(ifconfig $INTERFACE 2>/dev/null | awk '/netmask/ {print $4}' | head -1)
    if [ -z "$MASK" ]; then
        MASK="не найдена"
    fi
    
    # GATEWAY = шлюз по умолчанию
    GATEWAY=$(ip route | awk '/default/ {print $3}' | head -1)
    
    # RAM информация
    RAM_TOTAL=$(free -b | awk '/Mem:/ {printf "%.3f", $2/1024/1024/1024}')
    RAM_USED=$(free -b | awk '/Mem:/ {printf "%.3f", $3/1024/1024/1024}')
    RAM_FREE=$(free -b | awk '/Mem:/ {printf "%.3f", $4/1024/1024/1024}')
    
    # Disk информация (корневой раздел)
    SPACE_ROOT=$(df / -B1 | awk 'NR==2 {printf "%.2f", $2/1024/1024}')
    SPACE_ROOT_USED=$(df / -B1 | awk 'NR==2 {printf "%.2f", $3/1024/1024}')
    SPACE_ROOT_FREE=$(df / -B1 | awk 'NR==2 {printf "%.2f", $4/1024/1024}')
}

# Функция для вывода информации
print_system_info() {
    echo "HOSTNAME = $HOSTNAME"
    echo "TIMEZONE = $TIMEZONE UTC $TIMEZONE_OFFSET"
    echo "USER = $USER"
    echo "OS = $OS"
    echo "DATE = $DATE"
    echo "UPTIME = $UPTIME"
    echo "UPTIME_SEC = $UPTIME_SEC"
    echo "IP = $IP"
    echo "MASK = $MASK"
    echo "GATEWAY = $GATEWAY"
    echo "RAM_TOTAL = ${RAM_TOTAL} GB"
    echo "RAM_USED = ${RAM_USED} GB"
    echo "RAM_FREE = ${RAM_FREE} GB"
    echo "SPACE_ROOT = ${SPACE_ROOT} MB"
    echo "SPACE_ROOT_USED = ${SPACE_ROOT_USED} MB"
    echo "SPACE_ROOT_FREE = ${SPACE_ROOT_FREE} MB"
}

# Основная программа
echo "=== Сбор системной информации ==="
get_system_info
print_system_info

echo ""
read -p "Сохранить данные в файл? (Y/N): " answer

# Проверяем ответ (Y/y - да, остальное - нет)
if [[ $answer =~ ^[Yy]$ ]]; then
    # Создаем имя файла с текущей датой
    filename=$(date +"%d_%m_%Y_%H_%M_%S").status
    {
        echo "=== Системная информация ==="
        print_system_info
    } > "$filename"
    echo "Данные сохранены в файл: $filename"
else
    echo "Данные не сохранены"
fi