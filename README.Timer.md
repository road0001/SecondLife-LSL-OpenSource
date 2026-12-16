# 计时器系统文档
脚本通过调用llMessageLink方法将计时器指令传递到计时器脚本，即可实现相关功能。计时器的执行结果（如设置时间、计时中、计时结束等）也通过触发link_message返回。
###### 阅读本文档前，请先阅读[菜单文档](README.Menu.md)，此计时器系统中的部分功能依赖菜单系统，并且指令格式与用法与菜单系统基本保持一致。

## 计时器功能指令
- 通过调用llMessageLink方法传递指令。格式：llMessageLinked(LINK_SET, 计时器指令ID, 计时器指令字符串, 用户UUID)。
- 计时器指令ID恒为1004。ID不为1004的消息将被全部忽略。
- 计时器指令字符串格式：指令标头 | 指令参数1 | 指令参数2 | 指令数据1; 指令数据2; ... | ...
- 计时器指令字符串根据不同的指令会有所变化，详见下面指令介绍。
- 为了方便阅读，下面的计时器指令和回调中的分隔符【|】、【;】、【&&】两边都添加了空格，实际执行时并不会添加此空格。
	- 虽然计时器系统能自动处理分割符两边的空格，但仍然不建议在拼接时加空格。

### 设置计时器类型
#### TIMER.SET.TYPE
- 设置计时器的类型。
- 类型为数字，0=现实时间，1=在线时间。
```lsl
TIMER.SET.TYPE | 1
// 示例：
TIMER.SET.TYPE|1
TIMER.SET.TYPE|0
// 回调：
TIMER.EXEC | TIMER.SET.TYPE | 1
TIMER.EXEC | TIMER.SET.TYPE | 0
```

### 设置计时器时长
#### TIMER.SET
- 设置计时器的时长。
- 参数为≥0的整数，代表秒数。
- 设置此时长，将重置当前的计时状态。
```lsl
TIMER.SET | 60
// 示例：
TIMER.SET | 60
// 回调：
TIMER.EXEC | TIMER.SET | 60
```

### 设置计时器文字显示
#### TIMER.SET.TEXT.SHOW
- 设置计时器是否显示倒计时文字。
- 参数为数字，0=不显示，1=显示。
```lsl
TIMER.SET.TEXT.SHOW | 1
// 示例：
TIMER.SET.TEXT.SHOW|1
TIMER.SET.TEXT.SHOW|0
// 回调：
TIMER.EXEC | TIMER.SET.TEXT.SHOW | 1
TIMER.EXEC | TIMER.SET.TEXT.SHOW | 0
```

### 设置计时器文字颜色
#### TIMER.SET.TEXT.COLOR
- 设置计时器显示倒计时文字的颜色。
- 参数为向量，\<R, G, B\>分别代表红、绿、蓝三种颜色，每种颜色取值0~1的小数。
```lsl
TIMER.SET.TEXT.COLOR | <1.0, 1.0, 1.0>
// 示例：
TIMER.SET.TEXT.COLOR | <1.0, 1.0, 1.0>
// 回调：
TIMER.EXEC | TIMER.SET.TEXT.COLOR | <1.0, 1.0, 1.0>
```

### 设置计时器文字透明度
#### TIMER.SET.TEXT.ALPHA
- 设置计时器显示倒计时文字的透明度。
- 参数为0~1的小数。
```lsl
TIMER.SET.TEXT.ALPHA | 1.0
// 示例：
TIMER.SET.TEXT.ALPHA | 1.0
// 回调：
TIMER.EXEC | TIMER.SET.TEXT.ALPHA | 1.0
```

### 设置计时器与RLV锁联动
#### TIMER.SET.CONNECT
- 设置计时器与RLV锁联动。
- 类型为数字，0=关闭联动，1=开启联动。
```lsl
TIMER.SET.CONNECT | 1
// 示例：
TIMER.SET.CONNECT|1
TIMER.SET.CONNECT|0
// 回调：
TIMER.EXEC | TIMER.SET.CONNECT | 1
TIMER.EXEC | TIMER.SET.CONNECT | 0
```

### 增加计时器时长
#### TIMER.ADD
- 为计时器增加时长。
- 参数为≥0的整数，代表秒数。
- 回调为计时器的总时长。
```lsl
TIMER.ADD | 60
// 示例：
TIMER.ADD | 60
// 回调：
TIMER.EXEC | TIMER.ADD | 120
```

### 获取计时器类型
#### TIMER.GET.TYPE
- 获取计时器的类型。
- 类型为数字，0=现实时间，1=在线时间。
```lsl
TIMER.GET.TYPE
// 回调：
TIMER.EXEC | TIMER.GET.TYPE | 1
```

### 获取计时器状态
#### TIMER.GET
- 获取计时器的状态。
- 获得的数据分别为：当前计时器状态；计时器类型；当前秒数；总体秒数。
	- 当前计时器状态：STOP=停止；RUNNING=正在计时；TIMEOUT=已超时
```lsl
TIMER.GET
// 回调：
TIMER.EXEC | TIMER.GET | STOPPED; 0; 60; 120
```

### 获取就绪状态
#### TIMER.GET.READY
- 获取就绪状态。当脚本存在且初始化完成时，回调自己的就绪状态。
```lsl
TIMER.GET.READY
// 回调：
TIMER.READY
```

### 获取计时器文字显示状态
#### TIMER.GET.TEXT
- 设置计时器是否显示倒计时文字。
- 获得的数据分别为：是否显示文字；文字颜色；文字透明度
```lsl
TIMER.GET.TEXT
// 回调：
TIMER.EXEC | TIMER.GET.TEXT | 1; <1.0, 1.0, 1.0>, 1.0
```

### 获取计时器与RLV锁联动状态
#### TIMER.GET.CONNECT
- 获取计时器与RLV锁联动状态
```lsl
TIMER.GET.CONNECT
// 示例：
TIMER.GET.CONNECT
// 回调：
TIMER.EXEC | TIMER.GET.CONNECT | 1
```

### 暂停计时器
#### TIMER.PAUSE
- 设置计时器处于暂停状态。
```lsl
TIMER.PAUSE
// 回调：
TIMER.EXEC | TIMER.PAUSE | 0
```

### 恢复计时器
#### TIMER.RUN
- 设置计时器处于正常状态。
```lsl
TIMER.RUN
// 回调：
TIMER.EXEC | TIMER.RUN | 1
```

### 重启计时器
#### TIMER.RESTART
- 重置计时器状态并启动计时。
```lsl
TIMER.RESTART
// 回调：
TIMER.EXEC | TIMER.RESTART | 1
```

### 重置计时器
#### TIMER.CLEAR
- 重置计时器状态。
```lsl
TIMER.CLEAR
// 回调：
TIMER.EXEC | TIMER.CLEAR | 1
```

### 内存检测
#### TIMER.MEMORY
#### TIMER.MEMORY.OUT
- 获取脚本内存状态
- 获取并输出脚本内存状态。
- 单位为字节数。
```lsl
TIMER.MEMORY
TIMER.MEMORY.OUT
// 回调：
TIMER.EXEC | TIMER.MEMORY | 已用内存; 空闲内存; 可用内存
// 输出：
TIMER MEMORY USED: 已用内存/空闲内存 FREE: 可用内存
```

### 显示计时器菜单
#### TIMER.MENU
- 立即显示计时器菜单。
```lsl
TIMER.MENU | 上级菜单名
```

### 读取记事卡列表
#### TIMER.LOAD.LIST
- 读取库存中timer_开头的记事卡列表。
```lsl
TIMER.LOAD.LIST
// 回调：
TIMER.EXEC | TIMER.LOAD.LIST | timer_t1; timer_t2; timer_t3; ...
```

### 读取记事卡
#### TIMER.LOAD
- 从timer_开头的记事卡中获取配置数据。
  - 名字中不需要带timer_前缀，如记事卡为timer_main，则只需传递main。
```lsl
TIMER.LOAD | file1
// 回调：
TIMER.EXEC | TIMER.LOAD | 1
// 读取记事卡成功后的回调
TIMER.LOAD.NOTECARD | file1 | 1
// 记事卡不存在的回调
TIMER.LOAD.NOTECARD | file1 | 0
```

## 计时器状态通知
- 当计时器正在运行、计时结束、状态变更时，会发送状态通知。
- 当计时器正在计时时，每秒钟都会发送一次当前状态，用于其他脚本监测计时器运行状态。
	- TIMER.RUNNING | timerType | timerCurrent | timerLength
- 当计时器计时结束时，会发送一次计时结束的通知。
	- TIMER.TIMEOUT | timerType | timerCurrent | timerLength
- 当启动、暂停、重启计时器时，会发送一次状态变更通知。
	- TIMER.SETRUNNING | timerType | timerRunning | timerLength

## 扩展用法
### 批量执行计时器指令
- 可通过【&&】拼接多条计时器指令，一次性执行完毕。执行完毕后，回调也是以同样的格式合并发送。
```lsl
TIMER.SET | 60 && TIMER.RUN
// 回调：
TIMER.EXEC | TIMER.SET | 60 && TIMER.EXEC | TIMER.RUN | 1
```

## 配置文件格式
- 配置文件名为timer_开头的记事卡。
- 配置文件格式为【配置名=配置值】这种形式，每行一条。
### 示例
timer_main
```lsl
# 计时器类型（0=限时时间，1=在线时间）
timerType=1
# 显示倒计时文字
timerTextBool=1
# 倒计时文字颜色
timerTextColor=<1.0, 0.0, 0.0>
# 倒计时文字透明度
timerTextAlpha=1.0
```