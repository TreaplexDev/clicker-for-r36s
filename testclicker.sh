#!/bin/bash

# ==============================================================================
# СТИЛИЗАЦИЯ И ЦВЕТА
# ==============================================================================
CLR_NC='\033[0m'       # Сброс цвета
CLR_RED='\033[1;31m'   # Красный
CLR_GRN='\033[1;32m'   # Зеленый
CLR_YLW='\033[1;33m'   # Желтый
CLR_CYN='\033[1;36m'   # Циановый
CLR_MAG='\033[1;35m'   # Пурпурный

# Очистка экрана для красивого отображения (опционально)
clear

# ASCII-арт "Clicker" и подпись автора
echo -e "${CLR_CYN}   ______     __  _               __                 ${CLR_NC}"
echo -e "${CLR_CYN}  / ____/____/ /_(_)____  _____  / /_  ___  _____    ${CLR_NC}"
echo -e "${CLR_CYN} / /   / ___/ / / / ___/ / ___/ / __ \/ _ \/ ___/    ${CLR_NC}"
echo -e "${CLR_CYN}/ /___/ /  / / / / /__  / /    / /_/ /  __/ /        ${CLR_NC}"
echo -e "${CLR_CYN}\____/_/  /_/_/_/\___/ /_/    /_.___/\___/_/         ${CLR_NC}"
echo -e "                                                     "
echo -e "${CLR_MAG}  [ Compiled by SNEZY ]${CLR_NC}"
echo -e "${CLR_MAG}==================================================${CLR_NC}"
echo ""

# 1. Автоматический поиск папки PortMaster для загрузки системных настроек управления
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

# 2. Указываем путь к вашей папке с игрой
GAMEDIR="/$directory/ports/testclicker"
cd $GAMEDIR

# 3. Включаем логирование ошибок
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# Принудительно даем права на запуск исполняемому файлу Godot/FRT
$ESUDO chmod +x $GAMEDIR/testclicker

# 4. Экспортируем системные библиотеки и раскладку геймпада консоли
export LD_LIBRARY_PATH="/usr/lib:$GAMEDIR/lib:$LD_LIBRARY_PATH"
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

# 5. Запуск маппера кнопок и платформенного хелпера
$GPTOKEYB "testclicker" -c "testclicker.gptk" &
pm_platform_helper "$GAMEDIR/testclicker"

# Анимированный ползунок загрузки перед стартом движка
echo -e "${CLR_YLW}Загрузка ресурсов игры...${CLR_NC}"
echo -ne ' [########################################] (100%)\r'
sleep 0.1
echo -ne ' [##########                              ] (25%)\r'
sleep 0.4
echo -ne ' [####################                    ] (50%)\r'
sleep 0.3
echo -ne ' [##############################          ] (75%)\r'
sleep 0.4
echo -ne ' [########################################] (100%)\n'
echo ""

echo -e "${CLR_GRN}LOADING...${CLR_NC}"
echo -e "${CLR_MAG}--------------------------------------------------${CLR_NC}"

# Запуск самого движка Godot с вашей игрой
./testclicker --main-pack testclicker.pck

# 6. Безопасное закрытие端口 при выходе
echo ""
echo -e "${CLR_YLW}Closing port${CLR_NC}"
pm_finish
