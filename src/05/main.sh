#!/bin/bash

# Проверка количества параметров
if [ $# -ne 1 ]; then
    echo "Ошибка: скрипт должен запускаться с одним параметром - путем к каталогу"
    echo "Пример: ./main.sh /var/log/"
    exit 1
fi

# Проверка что параметр заканчивается на /
if [[ $1 != */ ]]; then
    echo "Ошибка: путь должен заканчиваться на '/'"
    exit 1
fi

# Проверка что каталог существует
if [ ! -d "$1" ]; then
    echo "Ошибка: каталог '$1' не существует"
    exit 1
fi

# Запоминаем время начала
start_time=$(date +%s.%N)

# Функция для форматирования размера
format_size() {
    local size=$1
    if [ $size -ge 1099511627776 ]; then  # 1TB
        echo "$(echo "scale=2; $size/1099511627776" | bc) TB"
    elif [ $size -ge 1073741824 ]; then  # 1GB
        echo "$(echo "scale=2; $size/1073741824" | bc) GB"
    elif [ $size -ge 1048576 ]; then     # 1MB
        echo "$(echo "scale=2; $size/1048576" | bc) MB"
    elif [ $size -ge 1024 ]; then        # 1KB
        echo "$(echo "scale=2; $size/1024" | bc) KB"
    else
        echo "$size B"
    fi
}

# Основной анализ
echo "Анализ каталога: $1"
echo "=========================================="

# 1. Общее количество папок (включая вложенные)
total_folders=$(find "$1" -type d 2>/dev/null | wc -l)
echo "Total number of folders (including all nested ones) = $total_folders"

# 2. Топ 5 папок по размеру
echo "TOP 5 folders of maximum size arranged in descending order (path and size):"
du -h "$1" 2>/dev/null | sort -hr | head -6 | tail -5 | awk '{print NR " - " $2 ", " $1}' | while read line; do
    echo "$line"
done

# 3. Общее количество файлов
total_files=$(find "$1" -type f 2>/dev/null | wc -l)
echo "Total number of files = $total_files"

# 4. Количество файлов по типам
echo "Number of:"

# Конфигурационные файлы (.conf)
conf_files=$(find "$1" -type f -name "*.conf" 2>/dev/null | wc -l)
echo "Configuration files (with the .conf extension) = $conf_files"

# Текстовые файлы
text_files=$(find "$1" -type f -exec file {} \; 2>/dev/null | grep -c "text")
echo "Text files = $text_files"

# Исполняемые файлы
exec_files=$(find "$1" -type f -executable 2>/dev/null | wc -l)
echo "Executable files = $exec_files"

# Лог файлы (.log)
log_files=$(find "$1" -type f -name "*.log" 2>/dev/null | wc -l)
echo "Log files (with the extension .log) = $log_files"

# Архивы
archive_files=$(find "$1" -type f \( -name "*.zip" -o -name "*.tar" -o -name "*.gz" -o -name "*.bz2" -o -name "*.rar" -o -name "*.7z" \) 2>/dev/null | wc -l)
echo "Archive files = $archive_files"

# Символические ссылки
symlink_files=$(find "$1" -type l 2>/dev/null | wc -l)
echo "Symbolic links = $symlink_files"

# 5. Топ 10 файлов по размеру
echo "TOP 10 files of maximum size arranged in descending order (path, size and type):"
find "$1" -type f -exec ls -la {} \; 2>/dev/null | sort -k5 -nr | head -10 | while read -r perm links user group size month day time file; do
    filename=$(echo "$file" | sed 's/.*\///')
    extension="${filename##*.}"
    if [ "$extension" = "$filename" ]; then
        filetype="none"
    else
        filetype="$extension"
    fi
    formatted_size=$(format_size $size)
    echo "$((++i)) - $file, $formatted_size, $filetype"
done

# 6. Топ 10 исполняемых файлов по размеру с хешем
echo "TOP 10 executable files of the maximum size arranged in descending order (path, size and MD5 hash of file):"
i=0
find "$1" -type f -executable -exec ls -la {} \; 2>/dev/null | sort -k5 -nr | head -10 | while read -r perm links user group size month day time file; do
    if [ -f "$file" ]; then
        hash=$(md5sum "$file" 2>/dev/null | awk '{print $1}')
        formatted_size=$(format_size $size)
        echo "$((++i)) - $file, $formatted_size, $hash"
    fi
done

# 7. Время выполнения скрипта
end_time=$(date +%s.%N)
execution_time=$(echo "$end_time - $start_time" | bc | awk '{printf "%.1f", $1}')
echo "Script execution time (in seconds) = $execution_time"