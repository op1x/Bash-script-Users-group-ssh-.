#!/bin/bash

USERS=(
    "FrontendDev:sudo,www-data:/bin/bash:FrontendDeveloper User"
    "adminuser:sudo,adm:/bin/bash:Administrator User"
)

DEFAULT_PASSWORD="11111111"

echo "Начинаем создание пользователей..."

for user_info in "${USERS[@]}"; do
    IFS=':' read -ra USER_DATA <<< "$user_info"
    username="${USER_DATA[0]}"
    groups="${USER_DATA[1]}"
    shell="${USER_DATA[2]}"
    comment="${USER_DATA[3]}"
    
    echo "Создаем пользователя: $username"

    # Проверка на существующего пользователя.
    if id "$username" &>/dev/null; then
        echo "Пользователь $username уже существует, пропускаем..."
        continue
    fi

    # Создание пользователя.
    sudo useradd -m -s "$shell" -c "$comment" "$username"
    
    # Добавление его в группы.
    IFS=',' read -ra GROUP_LIST <<< "$groups"
    for group in "${GROUP_LIST[@]}"; do
        sudo usermod -aG "$group" "$username"
    done
    
    # Устанавливаем пароль (игнорируем предупреждения)
    echo "$username:$DEFAULT_PASSWORD" | sudo chpasswd 2>/dev/null
    
    # Заставляем сменить пароль при первом входе
    sudo chage -d 0 "$username"
    
    echo "Пользователь $username создан успешно!"
done

# ПРОВЕРЯЕМ есть ли SSH перед настройкой
if [ -f /etc/ssh/sshd_config ]; then
    echo "Настраиваем SSH..."
    
    # Делаем backup конфига
    sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup
    
    # Разрешаем вход по паролю
    sudo sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
    sudo sed -i 's/^PasswordAuthentication no/#PasswordAuthentication no/' /etc/ssh/sshd_config
    
    # Перезагружаем SSH (проверяем правильное имя службы)
    if systemctl is-active --quiet ssh; then
        sudo systemctl restart ssh
    elif systemctl is-active --quiet sshd; then
        sudo systemctl restart sshd
    else
        echo "SSH служба не найдена, устанавливаем..."
        sudo apt install openssh-server -y
        sudo systemctl restart ssh
    fi
else
    echo "Файл /etc/ssh/sshd_config не найден, устанавливаем SSH..."
    sudo apt install openssh-server -y
    sudo systemctl restart ssh
fi

echo "Готово! Пользователи созданы."
echo "Пароль для всех: $DEFAULT_PASSWORD"
echo "При первом входе нужно будет сменить пароль!"

# Показываем созданных пользователей
echo "Созданные пользователи:"
for user_info in "${USERS[@]}"; do
    IFS=':' read -ra USER_DATA <<< "$user_info"
    username="${USER_DATA[0]}"
    echo " - $username"
done
