tap_num=0
while true
do
    adb shell input tap 800 270
    sleep 1
    adb  shell input tap 420 260
    sleep 1
    tap_num=$(( $tap_num + 1 ))
    time=`date`
    echo "$time"
    echo "tap_num: $tap_num"
done
