while true
do
    dumpsys meminfo com.hpplay.sdk.sink.test | grep "Native Heap"
    sleep 1
done
