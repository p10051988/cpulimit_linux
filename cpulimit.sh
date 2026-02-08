#!/bin/bash

# 1. Dò thông số CPU
MIN_FREQ=$(cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_min_freq)
MAX_FREQ=$(cat /sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq)

# Tính toán 5 mức độ (Sử dụng bc để chia)
STEP=$(( (MAX_FREQ - MIN_FREQ) / 4 ))

LEVEL1=$MIN_FREQ
LEVEL2=$(( MIN_FREQ + STEP ))
LEVEL3=$(( MIN_FREQ + STEP * 2 ))
LEVEL4=$(( MIN_FREQ + STEP * 3 ))
LEVEL5=$MAX_FREQ

echo "=========================================="
echo "    TRÌNH QUẢN LÝ XUNG NHỊP CPU PROXMOX   "
echo "=========================================="
echo "CPU Min: $((MIN_FREQ/1000)) MHz"
echo "CPU Max: $((MAX_FREQ/1000)) MHz"
echo "------------------------------------------"
echo "Hãy chọn mức xung nhịp bạn muốn (1-5):"
echo "1) Tối thiểu  : $((LEVEL1/1000)) MHz (Tiết kiệm nhất)"
echo "2) Thấp       : $((LEVEL2/1000)) MHz"
echo "3) Trung bình : $((LEVEL3/1000)) MHz"
echo "4) Cao        : $((LEVEL4/1000)) MHz"
echo "5) Tối đa     : $((LEVEL5/1000)) MHz (Hiệu năng cao)"
echo "------------------------------------------"
read -p "Lựa chọn của bạn: " CHOICE

case $CHOICE in
    1) TARGET=$LEVEL1 ;;
    2) TARGET=$LEVEL2 ;;
    3) TARGET=$LEVEL3 ;;
    4) TARGET=$LEVEL4 ;;
    5) TARGET=$LEVEL5 ;;
    *) echo "Lựa chọn không hợp lệ!"; exit 1 ;;
esac

# Thực hiện áp dụng
echo "powersave" | tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor > /dev/null
echo "$TARGET" | tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_max_freq > /dev/null

# Tắt/Bật Turbo nếu cần
if [ "$CHOICE" -eq "5" ]; then
    echo "0" > /sys/devices/system/cpu/intel_pstate/no_turbo 2>/dev/null
else
    echo "1" > /sys/devices/system/cpu/intel_pstate/no_turbo 2>/dev/null
fi

echo "==> Đã thiết lập xung nhịp tối đa về: $((TARGET/1000)) MHz"
