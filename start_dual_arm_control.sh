#!/bin/bash

# 定义左右机械臂控制命令
LEFT_CMD="ros2 launch interbotix_xsarm_joy_left xsarm_joy_left.launch.py controller:=ps4 robot_model:=wx250s0"
RIGHT_CMD="ros2 launch interbotix_xsarm_joy_right xsarm_joy_right.launch.py controller:=ps4 robot_model:=wx250s1"

# 函数：启动带两个标签页的终端
launch_terminal_tabs() {
    local term_type=$1
    
    case $term_type in
        gnome-terminal)
            # 先启动第一个标签页
            gnome-terminal --tab --title="Left Arm (wx250s0)" -- bash -c "$LEFT_CMD; exec bash" &
            # 短暂延迟确保第一个标签页已创建
            sleep 1
            # 再启动第二个标签页（附加到已存在的窗口）
            gnome-terminal --tab --title="Right Arm (wx250s1)" -- bash -c "$RIGHT_CMD; exec bash"
            ;;
        konsole)
            # Konsole 支持一次创建多个标签页
            konsole \
                --new-tab -p tabTitle="Left Arm (wx250s0)" -e "bash -c '$LEFT_CMD; exec bash'" \
                --new-tab -p tabTitle="Right Arm (wx250s1)" -e "bash -c '$RIGHT_CMD; exec bash'"
            ;;
        terminator)
            # 先启动主窗口
            terminator --title "Arm Controllers" -e "bash -c '$LEFT_CMD; exec bash'" &
            sleep 1
            # 添加第二个终端面板（垂直分屏）
            terminator --new-window -e "bash -c '$RIGHT_CMD; exec bash'"
            ;;
        *)
            echo "不支持的终端类型: $term_type"
            return 1
            ;;
    esac
    return 0
}

# 检测可用终端并启动
if command -v gnome-terminal &> /dev/null; then
    echo "使用 gnome-terminal 启动双标签页..."
    launch_terminal_tabs "gnome-terminal"
elif command -v konsole &> /dev/null; then
    echo "使用 konsole 启动双标签页..."
    launch_terminal_tabs "konsole"
elif command -v terminator &> /dev/null; then
    echo "使用 terminator 启动双面板..."
    launch_terminal_tabs "terminator"
else
    echo "错误：未找到支持的终端程序"
    echo "请安装 gnome-terminal、konsole 或 terminator 后重试"
    exit 1
fi

echo "终端启动完成"

