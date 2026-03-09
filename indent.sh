#! /bin/bash
format='clang-framat -style=google' //llvm google webkit chromeium mozilla
function read_dir(){
    for file in `ls $1` #注意此处这是两个反引号，表示运行系统命令
    do
        if [ -d $1"/"$file ] #注意此处之间一定要加上空格，否则会报错
        then
            read_dir $1"/"$file
        else
            temp_file=$1"/"$file
            echo $temp_file #在此处处理文件即可
            c_file=${temp_file##*/}
            file_name=${c_file%.*}
            suffix=${c_file##*.}
            echo $suffix
            [ $suffix == h ] && echo "hhhhhhhh" && `$format $1"/"$file`
            [ $suffix == c ] && echo "ccccccc" && `$format $1"/"$file`
            [ $suffix == cpp ] && echo "cpppppppp" && `$format $1"/"$file`
            echo "format over"
        fi
    done
}
read_dir $1
