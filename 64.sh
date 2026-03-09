adb shell mkdir -p /data/user/0/com.hpplay.sdk.sink.test/lib
adb push liblelink.so /data/user/0/com.hpplay.sdk.sink.test/lib/
adb push /Users/weizhiyuan/wei_file/sdk_259/SDK/android/sink/sdk-api/libs/arm64-v8a/*.so liblelink.so /data/user/0/com.hpplay.sdk.sink.test/lib/
adb shell am start com.hpplay.sdk.sink.test/.MainActivity 
