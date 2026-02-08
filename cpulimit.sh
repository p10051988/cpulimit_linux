#!/bin/bash

# Kiểm tra quyền root
if [ "$EUID" -ne 0 ]; then 
  echo "Vui lòng chạy script với quyền root (sudo)."
  exit
fi

# 1. Dò thông số CPU thực tế từ phần cứng
MIN_FREQ=$(cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_min_freq)
MAX_FREQ=$(cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq)

# 2. Tính toán 5 khung (Sử dụng phép tính số nguyên)
RANGE=$(( MAX_FREQ - MIN_FREQ ))
STEP=$(( RANGE / 4 ))

LEVEL1=$MIN_FREQ
LEVEL2=$(( MIN_FREQ + STEP ))
LEVEL3=$(( MIN_FREQ + STEP * 2 ))
LEVEL4=$(( MIN_FREQ + STEP * 3 ))
LEVEL5=$MAX_FREQ

clear
echo "================================================="
echo "   CÔNG CỤ GIỚI HẠN XUNG NHỊP CPU (PROXMOX/LINUX) "
echo "================================================="
echo "Thiết bị: $(hostname)"
echo "Xung nhịp phần cứng: $((MIN_FREQ/1000))MHz - $((MAX_FREQ/1000))MHz"
echo "-------------------------------------------------"
echo "Hãy chọn mức giới hạn (CPU sẽ không vượt quá mức này):"
echo "1) Mức 1 (Min)   : $((LEVEL1/1000)) MHz"
echo "2) Mức 2 (Thấp)  : $((LEVEL2/1000)) MHz"
echo "3) Mức 3 (Vừa)   : $((LEVEL3/1000)) MHz"
echo "4) Mức 4 (Cao)   : $((LEVEL4/1000)) MHz"
echo "5) Mức 5 (Max)   : $((LEVEL5/1000)) MHz"
echo "-------------------------------------------------"
read -p "Nhập lựa chọn của bạn (1-5): " CHOICE

case $CHOICE in
    1) TARGET=$LEVEL1 ;;
    2) TARGET=$LEVEL2 ;;
    3) TARGET=$LEVEL3 ;;
    4) TARGET=$LEVEL4 ;;
    5) TARGET=$LEVEL5 ;;
    *) echo "Lựa chọn không hợp lệ!"; exit 1 ;;
esac

# 3. Áp dụng cấu hình
# Chuyển sang chế độ powersave để tối ưu điện năng
echo "powersave" | tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor > /dev/null

# Áp dụng mức trần xung nhịp đã chọn
echo "$TARGET" | tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_max_freq > /dev/null

# 4. Xử lý Turbo Boost (Nếu là CPU Intel)
TURBO_PATH="/sys/devices/system/cpu/intel_pstate/no_turbo"
if [ -f "$TURBO_PATH" ]; then
    if [ "$CHOICE" -eq "5" ]; then
        echo "0" > "$TURBO_PATH" # Bật Turbo nếu chọn Max
    else
        echo "1" > "$TURBO_PATH" # Tắt Turbo để tiết kiệm điện
    fi
fi

echo "-------------------------------------------------"
echo "THÀNH CÔNG: Đã giới hạn xung nhịp tối đa về $((TARGET/1000)) MHz."
echo "Kiểm tra thực tế bằng lệnh: watch -n 1 \"grep 'cpu MHz' /proc/cpuinfo\""
