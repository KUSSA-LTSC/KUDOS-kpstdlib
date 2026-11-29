;kpstdlib.asm

;KUSSA_LTSC 2026 保留所有权利

;旧版声明保留：

    ; Copyright (c) 2026-8086 KUSSA (KUSSA_LTSC)
    ; All rights reserved.
    ;
    ; SPDX-License-Identifier: LicenseRef-scancode-kudos-sal-2.5

;KUSSA's standard library
;源码可见，仅供免费教育研究和学习
;注释以后再补充吧

    ; 这是什么：一个NASM项目（废话）
    ; 用来干嘛：为了用来写C代码
    ; 你为啥要看：关我屁事
    ; 能从里面学到东西吗：能，但是我还没补完注释
    ; 它可能不像网上其它教程那么模范
    ; 它更倾向于8086时代的老式写法
    ; 对于x86-64架构的指令集做出了决策和取舍
    ; 比起8086少了诸多限制
    ; 这是初学者版本吗：不是，我建议你先学别的语言或者先去看别的汇编教程
    ; 这是初学者版本吗：是的，这里几乎可以遇到大部分初学者容易错和迷惑的地方
    ; 能从中学到什么：很多，看你咋学
    ; 它标准化吗：从调用约定上来讲基本符合微软x64ABI
    ; 但是它的写法可能比较诡异
    ; 看不懂咋办：不看，或者你去问AI
    ; 是完全手写的吗：是的，可能让AI帮我做了一些参数上的检查，比如我曾经把GetFileSizeEx打错字成GetFileSizeEX
    ; 我经常让AI帮我看编译和链接报错，辅助查询intel SDM PDF
    ; 它好用吗：不一定，但是除了win32api封装以外都会返回NULL代表失败
    ; NULL是个常量，等于零
    ; 怎么考虑更新内容的：我需要啥我就写啥
    ; （事实上一个月过去了我的日志功能要用的函数都还没写完
    ; 它能替代CRT吗：现在能做不少事情，但是还不能完全替代
    ; 为啥要封装系统api：因为和windows.h不一定兼容，为了让我更好记住，为了能方便维护和移植，为了写程序更方便
    ; 再说你为啥要学汇编：它能让你更好理解代码的工作，以及解决非常多匪夷所思的BUG
    ; 但是学习汇编对于大多数人来讲并不容易
    ; 我是例外，我反而写C代码总是出问题，还不会修BUG
    ; 它性能会比CRT更好吗：不会，差不多，可能某些激进的函数会快一点点点
    ; 总之你要有一定的编程基础，而且你要能够有耐心去了解8086的指令或者x86的指令才能看懂大部分，注释不是保姆，只会写出来最重要的，容易错的
    ; 警告：内部函数，未完成函数，永远不能被导出，也不应该被修改，只是为了方便代码复用，用于特定场景下的业务服务
    ; 大部分函数都是时间顺序写的，也就是越往下面翻，越可能是我后来写的

;bash:

    ; nasm -f win64 .\kpstdlib.asm -o .\kpstdlib.obj 
    ; gcc -o test.exe test.c kpstdlib.obj -nostdlib -lkernel32 -luser32 -mwindows -e main -ffreestanding -fno-stack-protector -fno-asynchronous-unwind-tables -O2
    ; 注意：这份GCC的命令只是参考，或者说是我之前测试用过的编译命令，我现在用的是CL而不是GCC，所以，你如果要自己写C程序的话，不用看这GCC的编译命令

    ; 注意事项：

        ; 1.如果禁用了CRT，你需要手动指定入口点，千万不能用return 0返回，必须显式用ExitProcess否则程序会跑飞
        ; 2.如果禁用了CRT，某些编译器或者链接器会自作多情检查有没有各种启动和初始化函数，这时候通常需要写一个空的来通过链接
        ; 3.如果需要PDB调试符号，必须用微软的link，当然别的也不是不行，但是话摆在这
        ; 4.我强烈建议把文件名，编译命令和环境注释在代码开头，无论任何代码，这份代码通常是utf8保存的，对于cl需要加上/utf-8选项，而GCC就通常默认utf8
        ; 5.没有头文件的这个库，你需要自己准备，或者让AI写，或者直接写extern，本身不需要，但是和CRT以及系统API兼容，但是链接的时候必须要kernel32和user32
        ; 6.这份代码是免费观看的，但是不是开源

;新版声明：

    ; Copyright (c) 2026-8086 KUSSA (KUSSA_LTSC)
    ; All rights reserved.
    ;
    ; SPDX-License-Identifier: LicenseRef-KUDOS-Source-Available-2.5
    ;
    ; KUSSA's standard library
    ; This is NOT an open source license. This is a source-available,
    ; anti-commercial license.
    ;
    ; 本文件仅按 KUDOS SOURCE AVAILABLE LICENSE Version 2.5 授权。
    ; 完整条款见项目根目录：
    ; KUDOS SOURCE AVAILABLE LICENSE.txt
    ;
    ; 未经项目所有者事先纸质书面同意，禁止：
    ; - 商业使用、营利实体使用、营利实体评估或测试；
    ; - 将本软件或修改版分发、公开、上传、分享给任何第三方；
    ; - 与商业相关捆绑包组合、链接或一起分发；
    ; - 使用本软件训练、微调、蒸馏、评估任何 AI 或机器学习模型。
    ;
    ; 允许的用途仅限许可证明确规定的：
    ; - 个人私人学习；
    ; - 非营利组织对原始未修改软件的内部行政使用；
    ; - 主流在线平台上的公开免费课程；
    ; - 按第 1.4 条进行的非商业研究、同行评审和论文发表。
    ;
    ; 配置文件如不含源代码、脚本、二进制或可执行逻辑，可以公开共享。

    ;关于许可证：

    ; 这是个倾向于教育的许可证，排斥商业化
    ; 不是一个开源许可证，但是它可以比较好的方便我以后用别人的闭源库
    ; 当然，如果以后有机会，而且它本身可以独立实现所有除了系统功能以外的所有函数的时候，库的许可证很可能重新变回 GPLv3

    ;当然，想要不依赖第三方库、闭源库实现所有功能很难，我不可能学会所有东西

;……代码往下……

; %include 'third.inc'
%include 'kmarco.inc'

;宏展开放这里了别再问我啦！
;就是开头的宏文件里面的，我自己写的
;看到这两行不用纠结，看不懂没关系
;默认栈对齐16字节就行
;某名言：如果你没事你就写strlen

;kmarco.inc

    ; %macro adod 0
    ;     push rbp
    ;     mov rbp , rsp
    ;     and rsp , -16
    ; %endmacro

    ; %macro pdod 0
    ;     mov rsp,rbp
    ;     pop rbp
    ; %endmacro    

    ; %macro kook 2-*
    ;     push rbp
    ;     mov  rbp, rsp
    ;     and  rsp, -16
    ;     %if (%0 & 1)
    ;         push rax
    ;     %endif
    ;     %rep %0
    ;         %rotate (%0 - 1)
    ;         push %1
    ;     %endrep
    ;     sub rsp, 32
    ; %endmacro

    ; 等价于pdod
    ; %macro kaak 0
    ;     mov rsp, rbp
    ;     pop rbp
    ; %endmacro

    ; %define L __?utf16?__

bits    64
default rel

;遗产展示：

    ; DATA SEGMENT
    ;     DST    DB  'i love you so,but you don''t love me,so i will leave you'
    ;     DSTLEN EQU $ - DST
    ;     SRC    DB  'i will'
    ;     SRCLEN EQU $ - SRC
    ; DATA ENDS

    ; CODE SEGMENT
    ; ASSUME CS:CODE, DS:DATA
    ; START:
    ;     MOV AX, DATA
    ;     MOV DS, AX

    ;     MOV CX, DSTLEN
    ;     MOV AX, SRCLEN
    ;     MOV SI, OFFSET SRC
    ;     MOV DI, OFFSET DST
    ;     CALL SUB_LOCATENGRCPT

    ;     PUSH AX
    ;     MOV CX, 1
    ;     CALL SUB_PRT_NUM_FROM_STACK_WITH_CX_TIME
    ;     ADD  SP, 2

    ;     MOV AH, 4CH
    ;     XOR AL, AL
    ;     INT 21H


    ; SUB_LOCATENGRCPT:
    ;     PUSH DI
    ;     PUSH CX
    ;     SUB  CX, AX
    ;     INC  CX
    ; LOCATE:
    ;     PUSH CX
    ;     MOV  CX, AX
    ;     CALL SUB_CMPLTRNGRCPTINCRETSTC
    ;     JC   MATCH_OK
    ;     POP  CX
    ;     INC  DI
    ;     LOOP LOCATE
    ;     CLC
    ;     JMP  LOC_EXIT
    ; MATCH_OK:
    ;     POP  CX
    ;     STC
    ; LOC_EXIT:
    ;     MOV  AX, DI
    ;     POP  CX
    ;     POP  DI
    ;     RET


    ; SUB_CMPLTRNGRCPTINCRETSTC:
    ;     OR  CX, CX
    ;     JNZ START_PROC
    ;     CLC
    ;     RET
    ; START_PROC:
    ;     PUSH AX
    ;     PUSH DX
    ;     PUSH CX
    ;     PUSH SI
    ;     PUSH DI

    ; BJLOP:
    ;     MOV AX, [SI]
    ;     MOV DX, [DI]

    ;     CMP AL, DL
    ;     JE  AL_DL_OK

    ;     CMP AL, 'A'
    ;     JB  ALMMT
    ;     CMP AL, 'Z'
    ;     JA  ALMMT
    ;     OR  AL, 20H
    ; ALMMT:
    ;     CMP DL, 'A'
    ;     JB  DLMMT
    ;     CMP DL, 'Z'
    ;     JA  DLMMT
    ;     OR  DL, 20H
    ; DLMMT:
    ;     CMP AL, DL
    ;     JNE YMT

    ; AL_DL_OK:
    ;     DEC CX
    ;     JZ  JCLMMT

    ;     CMP AH, DH
    ;     JE  AH_DH_OK

    ;     CMP AH, 'A'
    ;     JB  AHMMT
    ;     CMP AH, 'Z'
    ;     JA  AHMMT
    ;     OR  AH, 20H
    ; AHMMT:
    ;     CMP DH, 'A'
    ;     JB  DHMMT
    ;     CMP DH, 'Z'
    ;     JA  DHMMT
    ;     OR  DH, 20H
    ; DHMMT:
    ;     CMP AH, DH
    ;     JNE YMT

    ; AH_DH_OK:
    ;     ADD SI, 2
    ;     ADD DI, 2
    ;     LOOP BJLOP

    ; JCLMMT:
    ;     STC
    ;     JMP RETMP
    ; YMT:
    ;     CLC
    ; RETMP:
    ;     POP DI
    ;     POP SI
    ;     POP CX
    ;     POP DX
    ;     POP AX
    ;     RET


    ; SUB_PRT_NUM_FROM_STACK_WITH_CX_TIME:
    ;     PUSH    BP
    ;     MOV     BP, SP
    ;     PUSH    SI
    ;     PUSH    AX
    ;     PUSH    CX

    ;     MOV     SI, 2
    ; PRT_NUM_LOOP:
    ;     ADD     SI, 2
    ;     MOV     AX, [BP+SI]
    ;     CALL    SUB_PRT_NUM_FROM_AX_NL
    ;     LOOP    PRT_NUM_LOOP

    ;     POP     CX
    ;     POP     AX
    ;     POP     SI
    ;     POP     BP
    ;     RET


    ; SUB_PRT_NUM_FROM_AX_NL:
    ;     PUSH    BX
    ;     PUSH    AX
    ;     PUSH    DX
    ;     PUSH    CX

    ;     MOV     BX, 10
    ;     XOR     CX, CX
    ;     XOR     DX, DX
    ; DIV_LOOP:
    ;     DIV     BX
    ;     PUSH    DX
    ;     INC     CX
    ;     XOR     DX, DX
    ;     OR      AX, AX
    ;     JNZ     DIV_LOOP

    ;     MOV     AH, 02H
    ; PRT_LOOP:
    ;     POP     DX
    ;     ADD     DL, 48
    ;     INT     21H
    ;     LOOP    PRT_LOOP

    ;     MOV     DL, 0DH
    ;     INT     21H
    ;     MOV     DL, 0AH
    ;     INT     21H

    ;     POP     CX
    ;     POP     DX
    ;     POP     AX
    ;     POP     BX
    ;     RET

    ; CODE ENDS
    ; END START

; 遗产代码说明：

    ; 1. 数据段
    ;   DST    : 目标字符串，长度由 DSTLEN 定义
    ;   SRC    : 待查找子串，长度由 SRCLEN 定义
    ;   字符串中单引号使用双单引号转义
    ;
    ; 2. 主程序
    ;   初始化 DS 段寄存器，传入目标串、子串的地址与长度
    ;   调用子串查找子程序，将结果压栈后调用批量打印子程序输出
    ;   打印完成后平衡栈指针，最后调用 DOS 中断退出程序
    ;
    ; 3. SUB_LOCATENGRCPT 子程序
    ;   功能：大小写不敏感查找子串首次出现位置
    ;   入口：DI = 目标串首址，SI = 子串首址
    ;         CX = 目标串长度，AX = 子串长度
    ;   出口：CF = 1 找到，AX = 匹配位置偏移地址
    ;         CF = 0 未找到
    ;   保护寄存器：CX、DI、SI
    ;   逻辑：滑动窗口遍历目标串，逐位调用字符串比较子程序匹配
    ;
    ; 4. SUB_CMPLTRNGRCPTINCRETSTC 子程序
    ;   功能：大小写不敏感字符串比较
    ;   入口：SI = 源串偏移，DI = 目标串偏移，CX = 比较字节数
    ;   出口：CF = 1 完全匹配，CF = 0 不匹配
    ;   特别处理：CX = 0 直接返回不匹配，所有用到的寄存器现场保护
    ;   逻辑：字访问加速，先直接比较原值，不相同则转小写后再比对
    ;
    ; 5. SUB_PRT_NUM_FROM_STACK_WITH_CX_TIME 子程序
    ;   功能：批量打印栈中 16 位无符号十进制数，每个数自动换行
    ;   入口：栈内预先压入 N 个数字，CX = 数字个数
    ;   调用约定：调用后需自行 ADD SP, N*2 平衡栈指针
    ;   保护寄存器：BP、SI、AX、CX
    ;
    ; 【栈帧布局】地址从高到低，栈向下生长
    ;   高地址
    ;       第 N 个数字参数      ← 最先压入，最后被取出
    ;       ......
    ;       第 2 个数字参数
    ;       第 1 个数字参数      ← [BP+4]
    ;       外层返回地址         ← [BP+2]
    ;       旧 BP 值             ← [BP+0]，BP 固定指向此处
    ;       保存的 SI            ← [BP-2]
    ;       保存的 AX            ← [BP-4]
    ;       保存的 CX            ← [BP-6]
    ;       内层返回地址         ← 调用内层打印子程序时压入
    ;       保存的 BX
    ;       保存的 AX
    ;       保存的 DX
    ;       保存的 CX            ← 内层压完保护寄存器时的栈顶
    ;       ......
    ;       除法余数 N           ← DIV 循环逐位压入，栈动态向下增长
    ;       ......
    ;       除法余数 1（最低位）  ← 最后压入的余数，地址最低
    ;   低地址
    ;   注：打印完成后所有出栈操作会将 SP 恢复至进入时的状态
    ;
    ; 6. SUB_PRT_NUM_FROM_AX_NL 子程序
    ;   功能：打印 AX 中的 16 位无符号十进制数，末尾自动回车换行
    ;   入口：AX = 待打印的 16 位无符号整数（0 ~ 65535）
    ;   保护寄存器：BX、AX、DX、CX
    ;   算法：除 10 取余入栈，逆序出栈转 ASCII 输出，末尾补 CR+LF

; 我两万年前草稿纸上写的

;这个库的立项日期无从考究，但是可以确定在2026年8月26日及以前

;虽然也是个教学用的性能没必要太好，但是还是想要追求完美一些
;为了方便调试和写，寄存器非必要全用r64
;标签都是瞎几把写的因为我英文不好

    ; bu, date, dlsbur, dust, wasteimm 是全局静态缓冲区。
    ; 使用了这些地址的函数绝对、绝对、绝对不能在多线程中并发调用！

    ; 我不推荐你用AVX2版本，它的性能通常反而比SSE2版本更差

    ; 对于kp_text_utf8t16le_main_fastcall_win64这种函数
    ; 如果你要在C代码里面用，最好改成sse2版本，直接取消注释就行

;对于fastcall_win64是导出函数的标志，表示它遵守调用约定，没有的默认是内部函数

; global  bu
; global  realseconds
; global  realminutes
; global  realhours
; global  realdays
; global  realmonth
; global  realyears
; 这个dlsbur可以自定义符号，限制8个ascii
; global  dlsbur
; global  kp_prtnum_frmstk_wthrcx_rep_fastcall_win64
; global  kp_replace_single_dollar_symbol_wthcnt_fastcall_win64
global  kp_improved_filetime_to_realtime_calc_fastcall_win64
; global  kp_filetime_to_realtime_frmrax_ret_fastcall_win64
global  kp_win32api_get_file_pointer_ex_fastcall_win64
global  kp_win32api_set_file_pointer_ex_fastcall_win64
global  kp_win32api_get_file_size_ex_fastcall_win64
global  kp_win32api_ezutf16le2utf8_fastcall_win64
global  kp_win32api_get_last_error_fastcall_win64
global  kp_improved_prtnum_frmrcx_fastcall_win64
global  kp_win32api_virtual_alloc_fastcall_win64
global  kp_win32api_virtual_free_fastcall_win64
global  kp_win32api_close_handle_fastcall_win64
global  kp_win32api_createfile_w_fastcall_win64
global  kp_win32api_ezutf8t16le_fastcall_win64
global  kp_win32api_write_file_fastcall_win64
global  kp_text_utf8t16le_main_fastcall_win64
global  kp_win32api_read_file_fastcall_win64
global  kp_text_format_divide_fastcall_win64
global  kp_win32api_msgbox_w_fastcall_win64
global  kp_u64_hex2ascii_fastcall_win64
global  kp_strend_wthrnl_fastcall_win64
global  kp_strcpy_enddls_fastcall_win64
; global  kp_prtnum_frmrcx_fastcall_win64
global  kp_ssse3_strchr_fastcall_win64
global  kp_avx2_strlen_fastcall_win64
global  kp_sse2_strlen_fastcall_win64
global  kp_simd_strlen_fastcall_win64
global  kp_sse2_strcpy_fastcall_win64
global  kp_sse_strlen_fastcall_win64
global  kp_hex2ascii_fastcall_win64
global  kp_ascii2hex_fastcall_win64
global  kp_timefmt_fastcall_win64
global  kp_stredy_fastcall_win64
global  kp_strcpy_fastcall_win64
global  kp_strend_fastcall_win64
global  kp_strled_fastcall_win64
global  kp_strlen_fastcall_win64
global  kp_strchr_fastcall_win64
global  kp_ermsb_fastcall_win64

global  kp_win32api_get_module_handle_w_fastcall_win64
global  kp_win32api_get_console_window_fastcall_win64
global  kp_win32api_get_foreground_window_fastcall_win64
global  kp_win32api_find_window_w_fastcall_win64
global  kp_win32api_get_std_handle_fastcall_win64
global  kp_win32api_alloc_console_fastcall_win64

global  kp_avx2_strcpy_fastcall_win64

global  kp_strddy_fastcall_win64

global  kp_memcmp_fastcall_win64
global  kp_strstr_fastcall_win64
global  kp_memset_fastcall_win64

global  kp_errormsgboxw_fastcall_win64
global  kp_wstrlen_fastcall_win64
global  kp_enhanced_sse2_strlen_fastcall_win64
global  kp_win32api_get_current_handle_fastcall_win64

global  kp_sse4_strlen_fastcall_win64
global  kp_win32api_mini_register_class_ex_w_fastcall_win64
global  kp_exit_fastcall_win64
global  kp_create_window_ex_w_fastcall_win64
global  kp_enhanced_avx2_strlen_fastcall_win64

global  kp_kana_avx2_strlen_fastcall_win64

global  kp_lgprax_fastcall_win64

;======WIN32API======

extern  ReadFile
extern  WriteFile
extern  ExitProcess
extern  CloseHandle
extern  CreateFileW
extern  MessageBoxW
extern  VirtualFree
extern  FindWindowW
extern  AllocConsole
extern  GetLastError
extern  VirtualAlloc
extern  GetStdHandle
extern  FindWindowExW
extern  GetFileSizeEx
extern  GetConsoleWindow
extern  GetModuleHandleW
extern  SetFilePointerEx
extern  GetForegroundWindow
extern  MultiByteToWideChar
extern  WideCharToMultiByte

extern  RegisterClassExW
extern  DefWindowProcW
extern  LoadCursorW
extern  LoadIconW
extern  SetWindowPos
extern  DestroyWindow
extern  ShowWindow
extern  UpdateWindow
extern  GetClientRect
extern  GetWindowRect
extern  BeginPaint
extern  EndPaint
extern  InvalidateRect
extern  ValidateRect
extern  GetMessageW
extern  TranslateMessage
extern  DispatchMessageW
extern  PostQuitMessage
extern  CreateWindowExW
extern  GetStockObject
extern  GetDC
extern  ReleaseDC
extern  SetFocus
extern  SetCapture
extern  ReleaseCapture
extern  TrackMouseEvent

section .data
    ;数据先丢这里
    bu:
    times 22  db 0
    date:
    times 256 db 0 ;日期文本
    date_end:  
    
    datelen equ (date_end - date)
    
    wasteimm dq 0

    orirsi dq 0

    errortitle db L('error'),0,0

    days        dq 0 ;总天数
    seconds     dq 0 ;总秒数
    tempyears   dq 0 ;年数暂存
    tempdays    dq 0 ;天数暂存
    nboffhys    dq 0 ;400年的数量
    nbofohys    dq 0 ;100年的数量
    nboffoys    dq 0 ;4年的数量
    nbofovys    dq 0 ;多出的年数
    overdays    dq 0 ;多出的天数
    realyears   dq 0 ;年份
    realmonth   dq 0 ;月份
    realdays    dq 0 ;天数
    realhours   dq 0 ;小时
    realminutes dq 0 ;分钟
    realseconds dq 0 ;秒数
    
    ;年份常量，1600年
    aoeg        equ 50491123200
    ;北京时间时差
    UTC8_OFFSET equ 28800
   ;禁用北京时间的filetime减法数
    unboeg equ UTC8_OFFSET*10000000
    ;加上北京时间时差的年份常量
    boeg   equ aoeg+UTC8_OFFSET
    
    ;占位垃圾
    dust times 128 db 0

    ;月表
    mthcom             db  31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
    mthlep             db  31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
    ;时间常量
    seconds_per_day    equ 86400
    days_per_4_years   equ 1461
    days_per_100_years equ 36524
    days_per_400_years equ 146097
    ;新增$替换缓冲区
    dlsbur:
        times 8 db 0
    dlsbur_end:
    
    dlsbur_len equ (dlsbur_end-dlsbur)

    align 16
    ;神人hex2ascii表
    hex2ascii_xlatable db '0123456789ABCDEF'

    align 16
    ;神人ascii2hex表
    ascii2hex_xlatable:
    times 48  db 0                       ; 0x00-0x2F 非法区
    db           0,1,2,3,4,5,6,7,8,9     ; 0x30-0x39  '0'-'9'
    times 7   db 0                       ; 0x3A-0x40  '9'到'A'之间
    db           0xA,0xB,0xC,0xD,0xE,0xF ; 0x41-0x46  'A'-'F'
    times 26  db 0                       ; 0x47-0x60  'F'到'a'之间
    db           0xA,0xB,0xC,0xD,0xE,0xF ; 0x61-0x66  'a'-'f'
    times 153 db 0                       ; 0x67-0xFF 非法区

    align 8
    wnd_class_data:
        .cb_size:    dd 80   ; +0  结构体大小，固定 80
        .style:      dd 0    ; +4  窗口类样式，CS_xxx
        .wnd_proc:   dq 0    ; +8  窗口过程地址
        .cls_extra:  dd NULL ; +16 类附加字节
        .wnd_extra:  dd NULL ; +20 窗口附加字节
        .instance:   dq 0    ; +24 模块句柄
        .icon:       dq NULL ; +32 大图标
        .cursor:     dq 0    ; +40 光标
        .background: dq NULL ; +48 背景画刷
        .menu_name:  dq NULL ; +56 菜单名，NULL 表示无菜单
        .class_name: dq 0    ; +64 类名字符串地址
        .icon_sm:    dq NULL ; +72 小图标
    wnd_class_data_end:















; 神秘常量，提取自windows.inc

; ==================== 通用 ====================
; 空内容、空指针
NULL                  equ 0
; 真
TRUE                  equ 1
; 假
FALSE                 equ 0
; 窗口位置的默认值，让系统自己选
CW_USEDEFAULT         equ 0x80000000
; 无限等待
INFINITE              equ 0xFFFFFFFF

; ==================== 窗口类样式 ====================
; 窗口垂直方向变化时重绘
CS_VREDRAW            equ 0x0001
; 窗口水平方向变化时重绘
CS_HREDRAW            equ 0x0002
; 双击时窗口收到 WM_LBUTTONDBLCLK
CS_DBLCLKS            equ 0x0008
; 窗口自己保留一个 DC
CS_OWNDC              equ 0x0020
; 类共用一个 DC
CS_CLASSDC            equ 0x0040
; 从父窗口继承 DC
CS_PARENTDC           equ 0x0080
; 屏蔽 Alt+F4 关闭
CS_NOCLOSE            equ 0x0200
; 被遮住时保存像素，露出时直接贴回
CS_SAVEBITS           equ 0x0800
; 客户区字节对齐
CS_BYTEALIGNCLIENT    equ 0x1000
; 窗口字节对齐
CS_BYTEALIGNWINDOW    equ 0x2000
; 全局类（跨进程）
CS_GLOBALCLASS        equ 0x4000

; ==================== 窗口样式 ====================
; 重叠窗口（默认无边框）
WS_OVERLAPPED         equ 0x00000000
; 弹出式窗口
WS_POPUP              equ 0x80000000
; 子窗口
WS_CHILD              equ 0x40000000
; 窗口可见
WS_VISIBLE            equ 0x10000000
; 最小化态
WS_MINIMIZE           equ 0x20000000
; 最大化态
WS_MAXIMIZE           equ 0x01000000
; 禁用窗口，不响应输入
WS_DISABLED           equ 0x08000000
; 先绘父再绘子，防止子窗口闪烁
WS_CLIPCHILDREN       equ 0x02000000
; 先绘兄弟，防止兄弟重叠闪烁
WS_CLIPSIBLINGS       equ 0x04000000
; 有标题栏
WS_CAPTION            equ 0x00C00000
; 有边框
WS_BORDER             equ 0x00800000
; 对话框边框
WS_DLGFRAME           equ 0x00400000
; 有系统菜单（左上角图标）
WS_SYSMENU            equ 0x00080000
; 可调整大小的边框
WS_THICKFRAME         equ 0x00040000
; 有最小化按钮
WS_MINIMIZEBOX        equ 0x00020000
; 有最大化按钮
WS_MAXIMIZEBOX        equ 0x00010000
; 分组（Tab 顺序）
WS_GROUP              equ 0x00020000
; Tab 停止点
WS_TABSTOP            equ 0x00010000
; 水平滚动条
WS_HSCROLL            equ 0x00100000
; 垂直滚动条
WS_VSCROLL            equ 0x00200000
; 标准重叠窗口：标题栏+系统菜单+可缩放+最小化+最大化
WS_OVERLAPPEDWINDOW   equ WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_THICKFRAME | WS_MINIMIZEBOX | WS_MAXIMIZEBOX
; 弹出式窗口：边框+系统菜单
WS_POPUPWINDOW        equ WS_POPUP | WS_BORDER | WS_SYSMENU
; 子窗口（别名）
WS_CHILDWINDOW        equ WS_CHILD
; 平铺窗口（别名）
WS_TILED              equ WS_OVERLAPPED
WS_TILEDWINDOW        equ WS_OVERLAPPEDWINDOW
; 图标态（别名）
WS_ICONIC             equ WS_MINIMIZE
; 尺寸框（别名）
WS_SIZEBOX            equ WS_THICKFRAME

; ==================== ShowWindow ====================
; 隐藏窗口
SW_HIDE               equ 0
; 正常显示
SW_SHOWNORMAL         equ 1
; 最小化显示
SW_SHOWMINIMIZED      equ 2
; 最大化显示
SW_SHOWMAXIMIZED      equ 3
; 按最近状态显示，不激活
SW_SHOWNOACTIVATE     equ 4
; 按最近状态显示
SW_SHOW               equ 5
; 最小化
SW_MINIMIZE           equ 6
; 最小化但不激活
SW_SHOWMINNOACTIVE    equ 7
; 显示但不激活
SW_SHOWNA             equ 8
; 从最小化/最大化恢复
SW_RESTORE            equ 9
; 按 STARTUPINFO 显示
SW_SHOWDEFAULT        equ 10
; 强制最小化
SW_FORCEMINIMIZE      equ 11

; ==================== SetWindowPos ====================
; 保持大小
SWP_NOSIZE            equ 0x0001
; 保持位置
SWP_NOMOVE            equ 0x0002
; 保持 z 序
SWP_NOZORDER          equ 0x0004
; 不重绘
SWP_NOREDRAW          equ 0x0008
; 不激活
SWP_NOACTIVATE        equ 0x0010
; 强制重算边框（改样式后用）
SWP_FRAMECHANGED      equ 0x0020
; 同时显示
SWP_SHOWWINDOW        equ 0x0040
; 同时隐藏
SWP_HIDEWINDOW        equ 0x0080
; 不保留旧像素
SWP_NOCOPYBITS        equ 0x0100
; 不动 owner 的 z 序
SWP_NOOWNERZORDER     equ 0x0200
; 不发 WM_WINDOWPOSCHANGING
SWP_NOSENDCHANGING    equ 0x0400
; 重画边框（别名）
SWP_DRAWFRAME         equ SWP_FRAMECHANGED
; 不重排位置（别名）
SWP_NOREPOSITION      equ SWP_NOOWNERZORDER

; ==================== 窗口消息 ====================
; 空消息（探测用）
WM_NULL               equ 0x0000
; 窗口创建
WM_CREATE             equ 0x0001
; 窗口销毁
WM_DESTROY            equ 0x0002
; 窗口移动
WM_MOVE               equ 0x0003
; 窗口大小改变
WM_SIZE               equ 0x0005
; 窗口激活/失活
WM_ACTIVATE           equ 0x0006
; 获得焦点
WM_SETFOCUS           equ 0x0007
; 失去焦点
WM_KILLFOCUS          equ 0x0008
; 启用/禁用
WM_ENABLE             equ 0x000A
; 暂停/恢复重绘
WM_SETREDRAW          equ 0x000B
; 设置标题
WM_SETTEXT            equ 0x000C
; 获取标题
WM_GETTEXT            equ 0x000D
; 获取标题长度
WM_GETTEXTLENGTH      equ 0x000E
; 需要重绘
WM_PAINT              equ 0x000F
; 关闭请求
WM_CLOSE              equ 0x0010
; 询问能否关机
WM_QUERYENDSESSION    equ 0x0011
; 退出消息循环
WM_QUIT               equ 0x0012
; 擦背景
WM_ERASEBKGND         equ 0x0014
; 关机通知
WM_ENDSESSION         equ 0x0016
; 显示/隐藏
WM_SHOWWINDOW         equ 0x0018
; 取消当前模式（Esc）
WM_CANCELMODE         equ 0x001F
; 设置光标
WM_SETCURSOR          equ 0x0020
; 点击时是否激活
WM_MOUSEACTIVATE      equ 0x0021
; 最小/最大尺寸限制
WM_GETMINMAXINFO      equ 0x0024
; 位置改变前
WM_WINDOWPOSCHANGING  equ 0x0046
; 位置改变后
WM_WINDOWPOSCHANGED   equ 0x0047
; 右键菜单
WM_CONTEXTMENU        equ 0x007B
; 获取图标
WM_GETICON            equ 0x007F
; 设置图标
WM_SETICON            equ 0x0080
; 创建窗口前（设置自定义数据）
WM_NCCREATE           equ 0x0081
; 销毁后（清理自定义数据）
WM_NCDESTROY          equ 0x0082
; 计算客户区大小（自绘标题栏时截获）
WM_NCCALCSIZE         equ 0x0083
; 命中测试（自绘边框时截获）
WM_NCHITTEST          equ 0x0084
; 绘制非客户区
WM_NCPAINT            equ 0x0085
; 激活/失活非客户区
WM_NCACTIVATE         equ 0x0086
; 键盘按下
WM_KEYDOWN            equ 0x0100
; 键盘抬起
WM_KEYUP              equ 0x0101
; 字符输入
WM_CHAR               equ 0x0102
; 死键（重音符号）
WM_DEADCHAR           equ 0x0103
; 系统键按下（Alt 组合）
WM_SYSKEYDOWN         equ 0x0104
; 系统键抬起
WM_SYSKEYUP           equ 0x0105
; 系统字符
WM_SYSCHAR            equ 0x0106
; 系统死键
WM_SYSDEADCHAR        equ 0x0107
; 菜单/控件命令
WM_COMMAND            equ 0x0111
; 系统菜单命令（最小化/最大化/关闭）
WM_SYSCOMMAND         equ 0x0112
; 定时器触发
WM_TIMER              equ 0x0113
; 鼠标移动
WM_MOUSEMOVE          equ 0x0200
; 左键按下
WM_LBUTTONDOWN        equ 0x0201
; 左键抬起
WM_LBUTTONUP          equ 0x0202
; 左键双击
WM_LBUTTONDBLCLK      equ 0x0203
; 右键按下
WM_RBUTTONDOWN        equ 0x0204
; 右键抬起
WM_RBUTTONUP          equ 0x0205
; 右键双击
WM_RBUTTONDBLCLK      equ 0x0206
; 中键按下
WM_MBUTTONDOWN        equ 0x0207
; 中键抬起
WM_MBUTTONUP          equ 0x0208
; 中键双击
WM_MBUTTONDBLCLK      equ 0x0209
; 滚轮
WM_MOUSEWHEEL         equ 0x020A
; X 键按下
WM_XBUTTONDOWN        equ 0x020B
; X 键抬起
WM_XBUTTONUP          equ 0x020C
; X 键双击
WM_XBUTTONDBLCLK      equ 0x020D
; 水平滚轮
WM_MOUSEHWHEEL        equ 0x020E
; 鼠标离开窗口（需要 TrackMouseEvent 才会收到）
WM_MOUSELEAVE         equ 0x02A3
; 自定义消息起点
WM_USER               equ 0x0400
; 应用自定义消息起点
WM_APP                equ 0x8000

; ==================== 消息框 ====================
; 只有一个"确定"按钮
MB_OK                 equ 0x00000000
; "确定"+"取消"
MB_OKCANCEL           equ 0x00000001
; "终止"+"重试"+"忽略"
MB_ABORTRETRYIGNORE   equ 0x00000002
; "是"+"否"+"取消"
MB_YESNOCANCEL        equ 0x00000003
; "是"+"否"
MB_YESNO              equ 0x00000004
; "重试"+"取消"
MB_RETRYCANCEL        equ 0x00000005
; 错误图标
MB_ICONERROR          equ 0x00000010
; 问号图标
MB_ICONQUESTION       equ 0x00000020
; 警告图标
MB_ICONWARNING        equ 0x00000030
; 信息图标
MB_ICONINFORMATION    equ 0x00000040
; 默认按钮 1
MB_DEFBUTTON1         equ 0x00000000
; 默认按钮 2
MB_DEFBUTTON2         equ 0x00000100
; 默认按钮 3
MB_DEFBUTTON3         equ 0x00000200

; ==================== 消息框返回值 ====================
; 用户点了"确定"
IDOK                  equ 1
; 用户点了"取消"
IDCANCEL              equ 2
; 用户点了"终止"
IDABORT               equ 3
; 用户点了"重试"
IDRETRY               equ 4
; 用户点了"忽略"
IDIGNORE              equ 5
; 用户点了"是"
IDYES                 equ 6
; 用户点了"否"
IDNO                  equ 7

; ==================== 系统资源 - 光标 ====================
; 标准箭头光标
IDC_ARROW             equ 32512
; I 形（文本）
IDC_IBEAM             equ 32513
; 沙漏
IDC_WAIT              equ 32514
; 十字
IDC_CROSS             equ 32515
; 向上箭头
IDC_UPARROW           equ 32516
; 西北-东南双向（斜拉）
IDC_SIZENWSE          equ 32642
; 东北-西南双向（斜拉）
IDC_SIZENESW          equ 32643
; 水平双向（左右拉）
IDC_SIZEWE            equ 32644
; 垂直双向（上下拉）
IDC_SIZENS            equ 32645
; 四向箭头（移动）
IDC_SIZEALL           equ 32646
; 禁止
IDC_NO                equ 32648
; 手形（链接）
IDC_HAND              equ 32649
; 后台+箭头
IDC_APPSTARTING       equ 32650
; 问号
IDC_HELP              equ 32651

; ==================== 系统资源 - 图标 ====================
; 标准应用图标
IDI_APPLICATION       equ 32512
; 错误图标
IDI_HAND              equ 32513
; 问号图标
IDI_QUESTION          equ 32514
; 警告图标
IDI_EXCLAMATION       equ 32515
; 信息图标
IDI_ASTERISK          equ 32516
; Windows 徽标
IDI_WINLOGO           equ 32517
; UAC 盾牌
IDI_SHIELD            equ 32518
; 错误（别名）
IDI_ERROR             equ IDI_HAND
; 警告（别名）
IDI_WARNING           equ IDI_EXCLAMATION
; 信息（别名）
IDI_INFORMATION       equ IDI_ASTERISK

; ==================== 颜色 ====================
; 窗口背景色（白）
COLOR_WINDOW          equ 5
; 按钮表面色（灰）
COLOR_BTNFACE         equ 15

; ==================== 内存 ====================
; 提交：分配物理存储
MEM_COMMIT            equ 0x1000
; 保留：只占地址空间，不分配物理存储
MEM_RESERVE           equ 0x2000
; 取消提交，保留地址
MEM_DECOMMIT          equ 0x4000
; 完全释放（地址+存储）
MEM_RELEASE           equ 0x8000
; 不可访问
PAGE_NOACCESS         equ 0x01
; 只读
PAGE_READONLY         equ 0x02
; 可读可写
PAGE_READWRITE        equ 0x04
; 写时复制
PAGE_WRITECOPY        equ 0x08

; ==================== 文件 ====================
; 读取权限
GENERIC_READ          equ 0x80000000
; 写入权限
GENERIC_WRITE         equ 0x40000000
; 创建新文件，已存在则失败
CREATE_NEW            equ 1
; 总是创建，已存在则覆盖
CREATE_ALWAYS         equ 2
; 只打开已存在的文件
OPEN_EXISTING         equ 3
; 打开已存在的，不存在则创建
OPEN_ALWAYS           equ 4
; 打开已存在的并清空
TRUNCATE_EXISTING     equ 5
; 普通文件属性
FILE_ATTRIBUTE_NORMAL equ 0x80
; 无效句柄（API 失败返回值）
INVALID_HANDLE_VALUE  equ -1
; 从文件头开始
FILE_BEGIN            equ 0
; 从当前位置开始
FILE_CURRENT          equ 1
; 从文件尾开始
FILE_END              equ 2
; 允许其他进程读
FILE_SHARE_READ       equ 1
; 允许其他进程写
FILE_SHARE_WRITE      equ 2
; 允许其他进程删除
FILE_SHARE_DELETE     equ 4
; 标准输入句柄
STD_INPUT_HANDLE      equ -10
; 标准输出句柄
STD_OUTPUT_HANDLE     equ -11
; 标准错误句柄
STD_ERROR_HANDLE      equ -12

; ==================== 画刷（GetStockObject 用）====================
; 白色画刷
WHITE_BRUSH           equ 0
; 浅灰色画刷
LTGRAY_BRUSH          equ 1
; 灰色画刷
GRAY_BRUSH            equ 2
; 深灰色画刷
DKGRAY_BRUSH          equ 3
; 黑色画刷
BLACK_BRUSH           equ 4
; 空画刷（不填充）
NULL_BRUSH            equ 5
; 黑色画笔
BLACK_PEN             equ 7
; 空画笔（不画线）
NULL_PEN              equ 8
; 系统字体
SYSTEM_FONT           equ 13
; 默认 GUI 字体
DEFAULT_GUI_FONT      equ 17


;代码段
section .text

;第一个函数？
;很老套的写法，后面有4个SIMD示例
;警告，这种早期函数，用的8086写法，通常会默认保留所有寄存器，是的，所有，除了返回值以外的，如果你修改了这函数，那么它后面所有使用了它的函数，寄存器都可能被破坏，你需要一一检查，我建议不要修改
;但是这个是破坏了rcx的，而且没有检查空指针
kp_strlen_fastcall_win64:
;只有一个参数，rcx放字符串起始，返回rax，单位字节    
    xor  rax, rax
    ;rax=0用来查找\0
    push rdi
    mov  rdi, rcx
    mov  rcx, -1

    cld;清除方向标志

    repne scasb;重复，不相等就继续扫描比对al和[rdi]
    test rcx, rcx
    ;这个纯纯8086后遗症，如果rcx=0说明没有找到或者刚好落到，但是x64的寄存器很大，所以没有特别的处理
    jz   .nofind
    not  rcx      ;取反
    dec  rcx      ;减一
    ;这样就能得到长度了，原理是因为二进制特性
    mov  rax, rcx
    pop  rdi
    ret
;这种简单的注释后面基本没了，通常只有健忘和容易错的注释
.nofind:
    xor rax, rax
.ret:
    pop rdi
    ret

;已经废弃了，单纯留在这里留档，附上栈图
;8086时代函数，当时用来批量输出数字字符串，但是我发现在x64上不好用
;！警告：未完成函数，千万不要使用！
kp_prtnum_frmstk_wthrcx_rep_fastcall_win64:
;子程序，默认已经对齐，而且没有寄存器传递参数
;目前还没做RAX传递参数的功能
;rcx是0的话说明没有数字，直接退出
    or   rcx, rcx ;.....[STACK].....
    jz   .exit    ;NUM2       RBP+56
    push rbp      ;NUM1       RBP+48
    mov  rbp, rsp ;SHADOW 4
    push rsi      ;SHADOW 3
    push rcx      ;SHADOW 2
    push rax      ;SHADOW 1
    push rbx      ;RET        RBP+8
    push rdx      ;RBP    0   RBP+0
    push rdi      ;RBP指向原来RBP的PUSH
;保存所有用到的
    ;PREPROCE

    xor rsi, rsi
    xor rdi, rdi

;整体循环转化输出
.lb_tltp:

    mov rax, [rbp+rsi+48] ;读栈上数字
;新增检查负数
    ; test rax, 0x8000000000000000
    ; 好吧x64不能直接写64位imm除了mov
    ; jz   .np
;改成更短的写法
    or  rax, rax
    jns .isnotnegative
;不是负数就跳过
    mov byte [bu], 45 ;负数符号的ASCII
    inc rdi
;负数转正
    neg rax
;标号：不是负数
.isnotnegative:
    mov  rbx, 10
    push rcx
    xor  rcx, rcx
;除法循环，每次除以10得到个位数字大小
.divlop:
    inc  rcx      ;STACK
    xor  rdx, rdx ;ori_rcx,rcx*rdx
    div  rbx
    push rdx
    or   rax, rax
    jz   .preprt

    jmp .divlop
;准备打印
.preprt:

    lea rbx, [bu]
;打印循环（其实是写入内存）
.lre:

    pop rdx
    add rdx,       48
    ;变成ASCII并且写入
    mov [rbx+rdi], dl
    inc rdi
    dec rcx
    jnz .lre

;这里rdx会全部pop，rsp指向ori_rcx

    ; inc rdi
    mov byte [rbx+rdi], 0
    ;末尾补上0

;这里应该调用输出bu，但是还没做

;初始化准备下一轮循环

    xor rdi, rdi
    add rsi, 8
    pop rcx

    dec rcx
    jnz .lb_tltp

    

;rcx=0,rsp指向ori_rdi

    pop rdi
    pop rdx
    pop rbx
    pop rax
    pop rcx
    pop rsi
    pop rbp

;按理来讲应该留个AX放返回值，但是实际上我懒得

.exit:
    ret


;待定议程，参数，比如RAX可以说明是否启用有符号，是否启用地址回写，如果启用，地址默认起始RBX，我也不知道64位有没有能够专门隔着写的文字命令，以前我记得可以直接设定方向，间隔，然后放文字就行
;现在没有待定了，这个函数被废弃了，现在是x64而不是8086
;再次声明这个函数被废弃了，当广告看就行（2026年10月3日）

;标号
.GunMu:

;内部函数，C不能直接用，8086代码移植
;单独打印rax，给日志功能用，应该不会破坏任何寄存器
;破坏RAX返回
kp_prtnum_frmrax:
;默认rax已经赋值
    push rdi
    xor  rdi,       rdi
    or   rax,       rax ;检查负数
    jns  .isnotnegative ;不是负数就跳过
    mov  byte [bu], 45  ;负数符号的ASCII
    
    inc rdi
    neg rax ;负数转正

;不是负数走这里
.isnotnegative:
    push rsi
    push rcx
    push rdx
    push rbx
    mov  rbx, 10
    xor  rcx, rcx
;除法循环
.divlop:
    inc  rcx
    xor  rdx, rdx
    div  rbx
    push rdx
    or   rax, rax
    jz   .preprt
    jmp  .divlop
;打印准备
.preprt:
    lea rbx, [bu]
    ;先打印到bu，这里加载地址
;写数字循环
.loopofrewrite:
    pop rdx
    add rdx,       48
    mov [rbx+rdi], dl
    inc rdi
    dec rcx
    jnz .loopofrewrite

    ; inc rdi ; 这个inc不能写
    mov byte [rbx+rdi], 0

    lea rax, [bu]
    ;返回地址

    pop rbx
    pop rdx
    pop rcx
    pop rsi
    pop rdi

    ret

;算出来日期，从参数3到参数8返回年份，月份，日子，小时，分钟，秒数（为啥这里会有这个）
;（这行注释就明明白白写在kp_filetime_to_realtime_frmrax_ret_fastcall_win64函数开头）
;（其实是移动时候忘了删，当彩蛋吧）（2026年10月3日）

;单独打印rcx，这下C代码能用的
;滚木函数，哈哈，这才是最短的一个
kp_prtnum_frmrcx_fastcall_win64:
    mov rax, rcx
    jmp kp_prtnum_frmrax
    ;这里的jmp直接跳转到原来的，这样就不用同时维护两套代码

;文本复制，带检查（实际没有用的检查）
;rcx放源指针，rdx放源长度，r8放目标指针，r9放目标长度，单位均为字节
;返回末尾0指针，rdx为负数自动算
kp_strcpy_fastcall_win64:
    
    or rcx, rcx
    jz .mgd
    or r8,  r8
    jz .mgd
    ;据说有空指针

    or   rdx, rdx
    jns  .havesrclen
    push rcx

    call kp_strlen_fastcall_win64 ;第一个函数
    ;没有破坏寄存器所以能直接用，但是如果用后面的SIMD版本可能会破坏寄存器，要保存
    mov  rdx, rax                 ;返回值在rax，调用约定

    pop rcx

.havesrclen:

    cmp rdx, r9
    jae .mgd
    ;如果源比目标长就退出
    ;不检查rcx是不是0了因为0也没事
    ; push rbp
    ; mov  rbp, rsp
    ; 栈帧用不上了现在

    cld

    push rsi
    push rdi

    mov rsi, rcx ;源
    mov rdi, r8  ;目标
    cmp rdx, 15  ;不同长度的分支
    ja  .msq
    mov rcx, rdx
    rep movsb

    mov byte [rdi], 0

    jmp .normal

.msq:
    mov rcx, rdx
    shr rcx, 3
    rep movsq;老CPU上的movsq比movsb更快，但是实际上所有x64都有SSE2
    mov rcx, rdx
    and rcx, 7
    rep movsb

    mov byte [rdi], 0 ;末尾补0
    
.normal:
    ; sub rdi, r8
    ; mov rax, rdi
    ; 注释这样是返回长度，没意义，等于srclen
    mov rax, rdi
    ;返回指针
    pop rdi
    pop rsi
    ret

.mgd:
    xor rax, rax ;0代表失败，或者长度为0
    ; mov rsp, rbp
    ; pop rbp
    ret

db '少羽牛逼' ;这个是签名，也就是特征，这4个字会被原封不动放进exe里面，以后要检查这个函数直接就是x64dbg里面搜特征就能定位到这里，但是说实话PDB虽然命令多，但是确实好用

;输入rcx，可以用系统提供时间GetSystemTimeAsFileTime
;传入参数：rcx放时间由系统提供，1个地址用来返回纯文本的紧凑时间
;例如：20260905220631_134330908XXXXXXXXX\0
;剩下6个地址分别是年月日时分秒的内存指针
;void(imm64,immmem64ptr,mem64addr*6)
kp_filetime_to_realtime_frmrax_ret_fastcall_win64:
;当时设计上就有问题，当时只考虑北京时间，而没有考虑一口气做成UTC偏移
;而且当时也没考虑结构体，所以就很狼狈
;如果你传空指针的话，程序不会崩溃，只是不会返回东西，是的，当初就没有考虑返回值，因为用不上，或者说我没有想过怎么可能会失败
;最大工程的函数我只能说

; ...STACK_TABLE...
; P8秒    RBP+72
; P7分    RBP+64
; P6时    RBP+56
; P5日    RBP+48
; S4      R9
; S3      R8
; S2      RDX
; S1      RCX
; RET     RBP+8
; RBP     RBP
; RBX
; RSI
; RDI

    push rbp
    mov  rbp, rsp ;到时候用来get参数
    push rbx
    push rsi
    push rdi
    push r15

    ; xor rsi, rsi
    ; mov rdi, 7
    ;展开就用不上这两行

;检查空指针，虽然说展开性能更好，好吧那就展开吧
    or  rdx, rdx
    jz  .nulptr
    or  r8,  r8
    jz  .nulptr
    or  r9,  r9
    jz  .nulptr
    mov rax, [rbp+48]
    or  rax, rax
    jz  .nulptr
    mov rax, [rbp+56]
    or  rax, rax
    jz  .nulptr
    mov rax, [rbp+64]
    or  rax, rax
    jz  .nulptr
    mov rax, [rbp+72]
    or  rax, rax
    jz  .nulptr



    mov [rbp+16], rcx
    mov [rbp+24], rdx
    mov [rbp+32], r8
    mov [rbp+40], r9
    ;已经保存了所有参数，前面4个在影子空间
    
    mov rax, rcx
    ;rax赋值filetime，等会用来除法

    xor rbx, rbx ;这行干嘛用的我也忘了，其实没用（对就是没用，留着当彩蛋）（2026年10月3日）
    
    ;修改，但是行为基本不变
    ;让ft=0时候也能正确返回
    mov r10, unboeg
    add rax, r10

    ;先换成秒
    mov rcx, 10000000
    xor rdx, rdx
    div rcx
    mov rcx, aoeg
    add rax, rcx
    xor rdx, rdx
    ;现在rax就是总秒数
    mov rcx, seconds_per_day
    div rcx
    
    ;rax=天数，rdx=剩余秒数
    ;看不懂就去查SDM
    mov [days],     rax
    mov [seconds],  rdx
    mov rcx,        days_per_400_years ;先算有多少完整400年
    ;这是个常量，是每400年的天数
    xor rdx,        rdx
    div rcx
    mov [nboffhys], rax
    mov rax,        rdx
    mov rcx,        days_per_100_years ;继续除以100年
    xor rdx,        rdx
    div rcx
    mov [nbofohys], rax
    mov rax,        rdx
    mov rcx,        days_per_4_years   ;算有多少个4年
    xor rdx,        rdx
    div rcx
    mov [nboffoys], rax
    mov [tempdays], rdx
    ;剩下的天数
    
    imul rax,[nboffhys],400
    mov [tempyears], rax
    imul rax,[nbofohys],100
    add [tempyears], rax
    imul rax,[nboffoys],4
    add [tempyears], rax
    ;现在所有除了不到4年的部分已经算完了

;先比较闰年必要
    mov rax, [tempdays]
    ;取回来暂存的天数
    cmp rax, 1460
    je  .skipdivy
    ;这个标号在后面
    mov rcx, 365
    xor rdx, rdx
    div rcx

;1460天直接传送门走这里，这样反而快，而且稳定   
.skipdivn:    
    
    ;保存剩余年数和天数
    mov [nbofovys],  rax
    mov [overdays],  rdx
    mov r9,          rax
    inc rax
    add rax,         [tempyears]
    mov [realyears], rax
    ; mov rax,         r9

    ; 被AI气死了给AI写的注释
    ; tempyears = 绝对年份-1 - ((绝对年份-1) mod 4)
    ; = 当前4年周期起点 - 1（不是绝对年份！）
    ; 例：2000 -> 1996，2001 -> 2000，1900 -> 1896
    ; 用途：拿 tempyears 和 tempyears+4 比 /100、/400
    ;   相等 -> 没跨界；不等 -> 跨界，继续查 400
    ; 绝对年份 = tempyears + 1 + nbofovys（当前周期内已过完整年数）

    ;现在算有没有世纪平年

    lea rbx, [mthlep]
    lea rcx, [mthcom]
    ;VS code里面光标放上去就能知道标号上面的注释（需要插件）

    ; cmp    rax, 3
    cmp    r9,  3
    cmovne rbx, rcx
    jne    .lepsub

    ;剩下就要考虑闰年
    mov   rax, [tempyears]
    mov   r9,  rax
    ;先复制一份rax，r9就是rax的原来tempyears
    mov   rcx, 100
    xor   rdx, rdx
    div   rcx
    mov   r8,  rax
    ;保存第一次结果
    mov   rax, r9
    add   rax, 4
    xor   rdx, rdx
    div   rcx
    cmp   rax, r8
    ;与第一次结果比较
    ;这里还是闰年表
    je    .lepsub
    ;不相等说明有世纪年
    ;现在检查有没有400年闰年
    mov   rcx, 400
    xor   rdx, rdx
    mov   rax, r9
    div   rcx
    mov   r8,  rax
    ;保存第一次结果
    xor   rdx, rdx
    mov   rax, r9
    add   rax, 4
    div   rcx
    cmp   rax, r8
    ;比较，相等说明不是400年，而是世纪平年
    lea   rbx, [mthlep]
    lea   rcx, [mthcom]
    cmove rbx, rcx

;代码复用这一块
;算月份的减法
;这个期待rax等于多出来的天数，已经下面初始化有

.lepsub:
    mov rax, [overdays]
    xor rcx, rcx
    xor rsi, rsi

.leplop:
    inc   rcx
    ;真的还有人记得rsi已经清零了吗（原来是在开头）
    ;好了现在改成提前清零
    movzx rdx, byte [rbx+rsi]
    inc   rsi
    cmp   rax, rdx
    ; jge   .lepsub
    jb    .edlepsub
    sub   rax, rdx
    jmp   .leplop

.edlepsub:    
    ;rax=剩余天数，rcx等于月份
    inc rax
    ;这里是没过完的一天，所以加上
    mov [realdays],  rax
    mov [realmonth], rcx

;至此年月日已经算完了，接下来是时分秒  
    mov rax, [seconds]
    xor rdx, rdx
    mov rcx, 3600
    div rcx

    mov [realhours], rax
    
    ;现在rdx的剩余秒数给到rax
    xchg rax, rdx
    xor  rdx, rdx
    mov  rcx, 60
    div  rcx

    mov [realminutes], rax
    mov [realseconds], rdx

;现在输出返回值

    lea rbx, [date] ;目前默认输出到这里

    ;rbx已经做好输出准备
    
    mov rax, rbx
    mov r9,  datelen
    xor rsi, rsi
    mov rdi, 6
    lea r15, [realyears]
    ;顺序就是年月日时分秒，方便循环用
.reprtlop:
    lea  rcx, [bu]
    mov  rdx, -1
    mov  r8,  rax
    sub  rax, rbx
    mov  r9,  datelen
    sub  r9,  rax
    ;计算剩余长度并且放入r9
    mov  rax, [r15+rsi]
    ;这里是习惯用rsi当变址寄存器，用别的也行
    ;或者写成r15+6，直接剩下来一个寄存器
    call kp_prtnum_frmrax_intime
    call kp_strcpy_enddls_fastcall_win64
    ;这个函数返回rax是末尾地址
    add  rsi, 8
    dec  rdi
    jnz  .reprtlop
    ;8086时代还是习惯循环来压缩代码，不过现在理论上可以展开性能更好

;现在时间已经拼接完成

    lea rcx, [bu]
    mov rdx, -1
    mov r8,  rax
    sub rax, rbx
    mov r9,  datelen
    sub r9,  rax
    ;计算剩余长度并且放入r9

    mov  al,   ('{')
    mov  ah,   0
    mov  [bu], ax
    ; 一次性写入大括号和结尾0
    call kp_strcpy_fastcall_win64
    lea  rcx,  [bu]
    mov  rdx,  -1
    mov  r8,   rax
    sub  rax,  rbx
    mov  r9,   datelen
    sub  r9,   rax
    ;计算剩余长度并且放入r9
    mov  rax,  [rbp+16]
    ;现在rax就是filetime
    call kp_prtnum_frmrax
    call kp_strcpy_enddls_fastcall_win64
    
;新增的改写$
    mov rcx, 0x007D3B3A3A5F2D2D
    ;等于('--_::;}',0)
    ;小端序要倒过来写
    ;小更新，现在有了}的结尾

    mov [dlsbur], rcx ;这个是另一个函数的事情的参数

;r9长度要自己给
    lea  rcx, [date]
    call kp_strlen_fastcall_win64
    mov  r9,  rax

    lea rcx, [dlsbur]
    mov rdx, -1
    lea r8,  [date]

    call kp_replace_single_dollar_symbol_wthcnt_fastcall_win64
    ;我觉得应该不会失败，也没啥好检查的

    mov rcx,   [rbp+24]
    lea rdx,   [date]
    mov [rcx], rdx
    ;已经回写文本日期

    xor rsi, rsi
    mov rdi, 6

.reback:

    mov rcx,   [rbp+rsi+32]
    mov rdx,   [r15+rsi]
    mov [rcx], rdx
    add rsi,   8
    dec rdi
    jnz .reback

;返回过程

;空指针返回
.nulptr:

    pop r15
    pop rdi
    pop rsi
    pop rbx
    pop rbp

    ret

;1460天特殊处理标号
.skipdivy:
    mov rax, 3
    mov rdx, 365
    jmp .skipdivn

db 'This_is_a_sentence.' ;依旧标记

    ;我去终于写完了这玩意，日期函数用了我三个星期    
    ;算出来日期，从参数3到参数8返回年份，月份，日子，小时，分钟，秒数
    ;这玩意折磨我三个星期（结束于2026年9月13日）

;这个函数已经当成废弃，而且现在有更好的，如果需要的话，重新公开就好

.GunMu:

;文本复制，带检查（实际没有用的检查）
;和strcpy唯一不同的就是
;结尾是'$\0'
;rcx放源指针，rdx放源长度，r8放目标指针，r9放目标长度，单位均为字节
;返回末尾0指针，rdx为负数自动算
kp_strcpy_enddls_fastcall_win64:
    
    test rcx, rcx
    jz   .mgd
    test r8,  r8
    jz   .mgd
    test r9,  r9
    jz   .mgd
    ;据说有空指针
    test rdx, rdx
    jns  .busu
    push rcx
    call kp_strlen_fastcall_win64 ;不要随便换成别的strlen，不然你要保存寄存器
    mov  rdx, rax
    pop  rcx
.busu:   
    lea r10, [rdx+1] ;检查需要的大小
    cmp r10, r9
    jae .mgd
    ;如果源比目标长就退出
    ;不检查rcx是不是0了因为0也没事
    ; push rbp
    ; mov  rbp, rsp
    ; 用不上了现在

    cld

    push rsi
    push rdi
    ; mov  r9,  r8
    mov  rsi, rcx
    mov  rdi, r8
    cmp  rdx, 15
    ja   .msq
    mov  rcx, rdx
    rep movsb

    ; mov byte [rdi], 0 ; 这个是strcpy剩下的，改成了下面的
    ; mov ah,    0
    ; mov al,    ('$')
    mov ax,    0x0024
    ;一次性写$\0
    mov [rdi], ax
    inc rdi
    ;现在rdi指向\0

    jmp .normal

.msq:
    mov rcx, rdx
    shr rcx, 3
    rep movsq
    mov rcx, rdx
    and rcx, 7
    rep movsb

    ; mov byte [rdi], 0
    mov ah,    0
    mov al,    ('$')
    mov [rdi], ax
    inc rdi

    ; jmp .normal
    
.normal:
    ; sub rdi, r8
    ; mov rax, rdi
    mov rax, rdi
    ;返回指针
    pop rdi
    pop rsi
    ret
    ; jmp .exit
.mgd:
    xor rax, rax
.exit:
    ; mov rsp, rbp
    ; pop rbp
    ret

;替换所有$为自定义ASCII符号，目前限制8个
;(源，源长，目标，目标长)
;以0结尾的源，源长为负数自动算
;源长也是符号替换的数量（相当于）
;不返回指针，返回当bool，不固定值
;多线程不安全
kp_replace_single_dollar_symbol_wthcnt_fastcall_win64:
    push rbp
    mov  rbp, rsp
    push rsi
    push rdi
    
    test rcx, rcx
    jz   .error

    test r9, r9
    jz   .error
    ;目标长为0那还说啥

    test rdx, rdx
    jz   .error
    jns  .havelen
    mov  r10, rcx
    ;备份rcx
    call kp_strlen_fastcall_win64
    cmp  rax, dlsbur_len
    ja   .error
    mov  rdx, rax
    mov  rcx, r10
    ;恢复rcx

.havelen:
    cmp rdx, 8
    ja  .error
    ;修改，现在最多替换8个，因为我给的缓冲区就这么点
    ;2026年9月24日
    mov rsi, rcx
    ;现在rsi指向源
    mov rdi, r8
    mov rcx, r9
    ;现在rcx就是长度了

.replop:    
    mov al, ('$')
    mov ah, [rsi]

    cld
    repne scasb;扫描
    jne .exit ;这里只有rcx=0或者找到了才会执行，如果标志是不相等，说明没找到，因为设置了长度，所以不会越界

    mov [rdi-1], ah
    inc rsi
    dec rdx

    or  rdx, rdx
    jz  .exit
    or  rcx, rcx
    jnz .replop

.exit:

;总之rax成功不返回空

    pop rdi
    pop rsi
    pop rbp
    
    ret
    
.error:
    xor rax, rax
    jmp .exit


;内部函数，仅限日期功能用    
;破坏RAX作为返回值
kp_prtnum_frmrax_intime:
;默认rax已经赋值
    push rdi
    xor  rdi,       rdi
    or   rax,       rax ;检查负数
    jns  .np            ;不是负数就跳过
    mov  byte [bu], 45  ;负数符号的ASCII
    inc  rdi
    neg  rax
.np:
    ; push rsi
    push rcx
    push rdx
    push rbx

    mov rbx, 10
    xor rcx, rcx
.divlop:
    inc  rcx
    xor  rdx, rdx
    div  rbx
    push rdx
    or   rax, rax
    ; jz   .preprt
    ; jmp  .divlop
    jnz  .divlop
.preprt:
    lea rbx, [bu]
    ;先打印到bu
.lre:
    pop rdx
    add rdx,       48
    mov [rbx+rdi], dl
    inc rdi
    dec rcx
    jnz .lre

    ; inc rdi
    mov byte [rbx+rdi], 0

;数据处理，给日期函数用来对齐
;如果rsi不等于0就保留2位
    ; mov  rsi,   [rbp+32]
    test rsi,   rsi
    jz   .sk
    mov  ax,    [rbx]
    test ah,    ah
    jnz  .sk
    xchg ah,    al
    ;交换一位数字和'0'
    mov  al,    ('0')
    mov  [rbx], ax
    xor  rax,   rax

    mov [rbx+2], al
    ;结尾补0

.sk:

    lea rax, [bu]
    ;返回地址

    pop rbx
    pop rdx
    pop rcx
    ; pop rsi
    pop rdi
    ret

;末尾拼接字符串，4个参数
;（源，源长，目标起始，目标缓冲区长）
;源长度为负数时候自动算
;返回末尾\0指针，失败返回0
kp_strend_fastcall_win64:

    ;检查空指针和0长度
    test rcx, rcx
    jz   .nullet
    test r8,  r8
    jz   .nullet
    test r9,  r9
    jz   .nullet
    test rdx, rdx
    jz   .nullet

    ;正片开始

    mov r10, rcx ; 备份源指针
    mov rcx, r8  ; rcx = dst，给内部 strlen 用
    
    call kp_strlenled_inside
    ; 返回：rax = 目标末尾\0指针，rcx = 目标当前长度

    sub rcx, r9 ; 当前长度 - 总容量
    neg rcx     ; 取反，得到剩余空间
    js  .nullet ; 如果为负，说明目标空间已满，直接跑路

    mov r9,  rcx
    mov rcx, r10

;神秘标号
.noauto:   

    ;现在可以开始复制字符串
    
    mov r8, rax ; r8 = 目标末尾的 \0 地址
    
    call kp_strcpy_fastcall_win64
    
    ret

;空指针和长度不够退出
.nullet:
    xor rax, rax
    ret

;字符串末尾
;只有一个参数，rcx放字符串起始，返回rax指向\0，失败返回0
kp_strled_fastcall_win64:

    xor  rax, rax
    push rdi
    mov  rdi, rcx
    mov  rcx, -1
    cld

    repne scasb 
    or  rcx, rcx
    jz  .nofind
    ; not rcx
    ; dec rcx
    ; mov rax, rcx
    lea rax, [rdi-1]
    pop rdi
    ret
    ; jmp .ret

.nofind:
    xor rax, rax
.ret:
    pop rdi
    ret

;内部函数，仅供内部使用
;破坏rax，rcx，分别返回长度和末尾
kp_strlenled_inside:
;只有一个参数，rcx放字符串起始，返回rax指向\0，rcx返回长度，失败均返回0
    xor  rax, rax
    push rdi
    mov  rdi, rcx
    mov  rcx, -1
    cld

    repne scasb 
    or  rcx, rcx
    jz  .nofind
    not rcx
    dec rcx
    lea rax, [rdi-1]
    pop rdi
    ret
    ; jmp .ret

.nofind:
    xor rax, rax
    xor rcx, rcx
.ret:
    pop rdi
    ret

;利用系统API快速转UTF8为UTF16le
;int(src,srclen,dst,dstlen)单位均为字节
;不检查，直接就用API返回值*2
;如果你传入的是strlen不含\0的话你要最后自己补0
;我建议长度直接填-1
kp_win32api_ezutf8t16le_fastcall_win64:
    
    adod

    shr  r9,  1
    push r9
    push r8
    sub  rsp, 32
    ;影子空间
    mov  r9,  rdx
    mov  r8,  rcx
    mov  rcx, 65001
    xor  rdx, rdx

    call MultiByteToWideChar

    shl rax, 1

    pdod

    ret

;时间函数的简短输入版本，依旧当初没考虑返回值
;void(filetime,快速字符串地址,结构体地址起始,禁用北京时间
;关于禁用北京时间（0的话就不管，如果是非0的话就给UTC时间）
kp_timefmt_fastcall_win64:    

    adod

    test rdx, rdx
    jz   .nodx    ;给一个没用的8字节，防崩
.oudx:

    push rbx
    push rdi
    push r9
    push rdx
    mov  rbx, rcx

    test r9,  r9     ;检查时间标志
    jz   .enboeg
    mov  r10, unboeg ;回退UTC时间
    sub  rcx, r10
;启用北京时间直接跳
.enboeg:

    or  r8, r8
    jnz .normal
    lea r8, [dust]

.normal:

    adod

    ;传参大队
    lea  r10, [r8+40]
    push r10
    lea  r10, [r8+32]
    push r10
    lea  r10, [r8+24]
    push r10
    lea  r10, [r8+16]
    push r10
    lea  r9,  [r8+8]
    
    ;影子空间
    sub rsp, 32
    
    call kp_filetime_to_realtime_frmrax_ret_fastcall_win64

    pdod

;回写filetime

    ;前面有个push rdx
    pop  rdi
    pop  r9
    test r9,  r9
    jz   .nore
    test rdi, rdi
    jz   .nore
    ;接下来是重新覆写回去真正的filetime
    mov  rdi, [rdi]
    mov  al,  ('{')
    mov  rcx, -1
    cld
    repne scasb
    jne  .nore
    mov  rax, rbx
    ;现在rax就是filetime
    call kp_prtnum_frmrax
    mov  rcx, rax
    mov  rdx, -1
    mov  r8,  rdi
    mov  r9,  datelen
    call kp_strcpy_enddls_fastcall_win64
    mov  dl,  ('}')
    mov  rcx, rdi
    call kp_replace_single_dollar_symbol
    pop  rdi
    pop  rbx
    pdod
    ret

    ;我知道这函数就是一坨屎
    ;但是没有办法，因为要保证以前的兼容
    ;现在只能写个憋屈的传送门滚木函数来搞
    ;以后有时间再另外写这玩意的完整版本吧

.nore:

    pop rdi
    pop rbx
    pdod

    ret

.nodx:
    lea rdx, [wasteimm]
    jmp .oudx

;替换一个$为自定义ASCII符号
;(目标，字符放dl)，破坏rax，rcx
;没有任何检查，内部函数
kp_replace_single_dollar_symbol:
    
    push rdi
    mov  rdi,     rcx
    mov  al,      ('$')
    mov  rcx,     -1
    cld
    repne scasb
    mov  [rdi-1], dl
    pop  rdi
    ret

;测试函数，SIMD版本的strlen
;rcx放字符串起始
;真就飞车还要安全带啊，烦死了
kp_simd_strlen_fastcall_win64:
    ;因为用movdqu不对齐版本所以要不停检查页边界

    mov r9,  16
    xor rdx, rdx

    pxor xmm1, xmm1

.label:

    ;检查页边界
    mov r10, rcx
    and r10, 0xFFF ;取高12位
    cmp r10, 4080  ;和最后一页起始相比较
    ja  .slow
    ;如果快到页边界就换到慢速分支

    movdqu   xmm0, [rcx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0
    
    or  r8, r8
    jnz .found

    add rdx, r9
    add rcx, r9

    jmp .label

.found:

    bsf r8d, r8d

    lea rax, [rdx+r8]

    ret

.slow:

    push rdi
    mov  rdi, rcx
    xor  rax, rax
    neg  r10
    lea  rcx, [r10+4096]
    mov  r11, rcx
    cld
    repne scasb
    jne  .nofd
    neg  rcx
    lea  rcx, [r11+rcx-1]
    lea  rax, [rdx+rcx]
    pop  rdi
    ret
    
.nofd:
    add rdx, r11
    mov rcx, rdi
    pop rdi
    jmp .label
    
;SSE版本的strlen，rcx=src
;ONE OF 目前写的最诡异的函数
;注释的话留给两万年后吧
;非常的巧妙以至于改一个字母都可能完全奔溃
kp_sse_strlen_fastcall_win64:
;这个注释是真不想写，一个寄存器当4变量个用
;没有掩码合并，一次只能处理16字节

    push rdi

    cld

    xor rax, rax
    mov r8,  rcx
    mov rdx, rcx
    and rdx, -16
    mov r9,  16
    add rdx, r9

    neg rcx
    add rcx, rdx

    mov rdx, rcx
    mov rdi, r8

    repne scasb

    je .found

    mov rcx, rdi
    
    pop rdi

    pxor xmm1, xmm1

.label:

    movdqa   xmm0, [rcx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    test r8, r8

    jnz .ssefound

    add rcx, r9
    add rdx, r9

    jmp .label

.ssefound:

    bsf r8d, r8d

    lea rax, [rdx+r8]
    lea rcx, [rcx+r8]

    ret

.found:

    not rcx

    lea rax, [rdx+rcx]
    lea rcx, [rdi-1]

    pop rdi

    ret

;测试函数，用MOVSB复制内存
;建议在支持ERMSB的CPU上用
;(src,srclen,dst,dstlen)
kp_ermsb_fastcall_win64:
;这种函数有啥意义吗，只是为了C里面能用

    cld

    cmp rdx, r9
    ja  .error

    push rsi
    push rdi
    mov  rsi, rcx
    mov  rdi, r8

    mov rcx, rdx
    rep movsb

    mov rax, rdi

    pop rdi
    pop rsi

    ret

.error:    

    xor rax, rax
    ret



;把二进制按照16进制来读取，并且转换成16进制ascii文本
;（源，源长，目标，目标长）单位字节，目标要比源长2倍
;返回：末尾 \0 的地址，链式调用时从该地址覆盖写入
;注释留给明天
kp_hex2ascii_fastcall_win64:

    cld

    lea r10, [rdx*2]
    cmp r10, r9
    jae .mgd

    test rcx, rcx
    jz   .mgd

    test r8, r8
    jz   .mgd
    
    test rdx, rdx
    jz   .mgd
    
    push rbx
    push rdi
    push rsi

    xchg rcx, rdx

    lea rbx, [hex2ascii_xlatable] ;查表
    
    mov rdi, r8
    mov rsi, rdx
    ;rsi指向源
    
;循环
.xlatloop:

    lodsb

    mov r9b, al
    shr al,  4
    
    xlat;查表
    stosb;存入

    mov al, r9b
    and al, 0xF
    ;0b1111

    xlat
    stosb

    dec rcx
    jnz .xlatloop

    xor al, al

    stosb
    ;末尾补0

    lea rax, [rdi-1]
    pop rsi
    pop rdi
    pop rbx

    ret

.mgd:
    xor rax, rax
    ret

;两个ascii当一个byte
;如果你最后写的是A\0这种的话，查表大概率是不会执行
;（源，源长，目标，目标长）单位字节
;返回：最后一个数据字节之后的地址，链式调用时从该地址继续写入
;但是你要自己算好剩余长度或者用动态内存
;注意，不会补\0
kp_ascii2hex_fastcall_win64:

    test rcx, rcx
    jz   .mgd

    test rdx, rdx
    jz   .mgd
    
    shl r9,  1
    cmp rdx, r9
    ja  .mgd
    
    cld
    
;正文

    push rbx
    push rdi
    push rsi

    mov rsi, rcx
    mov rdi, r8
    mov rcx, rdx
    shr rcx, 1

    lea rbx, [ascii2hex_xlatable] ;查表

.xlatloop:

    lodsb;取出

    xlat;查表

    mov r9b, al ;暂存
    
    lodsb;取出

    xlat;查表

    shl r9b, 4   ;写回高位
    or  al,  r9b ;合并

    stosb;储存

    dec rcx
    jnz .xlatloop

    lea rax, [rdi]

    pop rsi
    pop rdi
    pop rbx

    ret

.mgd:

    xor rax, rax

    ret

;目前最好用的strlen
;爆改sse2版本
;rcx=src
kp_sse2_strlen_fastcall_win64:

    test rcx, rcx
    jz   .np

    mov rdx, rcx
    mov r9,  rcx
    and rdx, -16 ;暴力对齐
    sub rcx, rdx

    pxor     xmm1, xmm1
    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    shr  r8d, cl ;除去无用掩码
    test r8,  r8
    jnz  .found  ;不为零说明找到

    test rdx, 16
    ;检查对齐32位
    jz   .ssego  ;如果第四位有，说明加上十六直接就是对齐32字节

    add rdx, 16 ;不然就还要单独处理16字节，再对齐

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    test r8d, r8d
    jnz  .gofind

;准备工作
.ssego:
    add rdx, 16
.sseloop:

    movdqa   xmm0, [rdx]
    movdqa   xmm2, [rdx+16]
    pcmpeqb  xmm0, xmm1
    pcmpeqb  xmm2, xmm1
    pmovmskb r8d,  xmm0
    pmovmskb eax,  xmm2
    
    shl  eax, 16   ;掩码高位
    or   r8d, eax  ;合并掩码
    test r8d, r8d
    jnz  .ssefound

    add rdx, 32
    jmp .sseloop

.gofind:

    bsf rax, r8
    sub rdx, r9
    add rax, rdx
    
    ret

.found:

    bsf rax, r8

    ret

.ssefound:

    bsf rax, r8

    sub rdx, r9
    add rax, rdx
    ret

.np:
    xor eax, eax
    ret

;爆改avx2版本，和sse2版本差不多，注释就懒得啦
;rcx=src
kp_avx2_strlen_fastcall_win64:

    test rcx, rcx
    jz   .np

    mov rdx, rcx
    mov r9,  rcx
    and rdx, -32
    sub rcx, rdx

    vpxor     ymm1,ymm1,ymm1
    vmovdqa   ymm0, [rdx]
    vpcmpeqb  ymm2,ymm0,ymm1
    vpmovmskb r8d,  ymm2

    shr  r8d, cl
    test r8,  r8
    jnz  .found

    test rdx, 32
    ;检查对齐64位
    jz   .avxgo

    add rdx, 32

    vmovdqa   ymm0, [rdx]
    vpcmpeqb  ymm2,ymm0, ymm1
    vpmovmskb r8d,  ymm2

    test r8d, r8d
    jnz  .gofind

.avxgo:
    add rdx, 32
.avxloop:

    vmovdqa   ymm0, [rdx]
    vmovdqa   ymm2, [rdx+32]
    vpcmpeqb  ymm0,ymm0, ymm1
    vpcmpeqb  ymm2,ymm2, ymm1
    vpmovmskb r8d,  ymm0
    vpmovmskb eax,  ymm2
    
    shl  rax, 32
    or   r8,  rax
    test r8,  r8
    jnz  .avxfound

    add rdx, 64
    jmp .avxloop

.gofind:

    bsf rax, r8
    sub rdx, r9
    add rax, rdx
    vzeroupper
    ret

.found:

    bsf rax, r8
    vzeroupper
    ret

.avxfound:

    bsf rax, r8
    vzeroupper
    sub rdx, r9
    add rax, rdx
    ret

.np:
    xor eax, eax
    ret

;封装CreateFileW，返回值按照api的来，但是失败为0
;int(lpFileName,dwDesiredAccess,dwShareMode,dwCreationDisposition)
;lpSecurityAttributes传NULL，hTemplateFile传NULL
;dwFlagsAndAttributes传FILE_ATTRIBUTE_NORMAL
;没有任何检查
kp_win32api_createfile_w_fastcall_win64:
    
    adod

    ; push r15 ;垃圾对齐
    push rax

    push NULL
    push FILE_ATTRIBUTE_NORMAL
    push r9

    xor r9, r9
    ; xor r15, r15

    sub  rsp, 32
    call CreateFileW

    xor   ecx, ecx
    cmp   rax, -1
    cmove rax, rcx

    ; mov r15, [rsp+56] ;恢复

    pdod

    ret;对的真就这么一点点

;封装GetFileSizeEx
;int(hFile,lpFileSize)
;和api一样，失败返回0，成功非0
kp_win32api_get_file_size_ex_fastcall_win64:

    jmp GetFileSizeEx
    ;最短小的吧估计

;封装ReadFile
;int(hFile,lpBuffer,nNumberOfBytesToRead,lpNumberOfBytesRead)
;行为基本和api一样，第5个参数永远为NULL
;nNumberOfBytesToRead，想读多少字节。DWORD，32 位。
;lpNumberOfBytesRead，指向一个 DWORD 的指针，API 把“实际读了多少”写进去。这个值可能小于你想读的。
kp_win32api_read_file_fastcall_win64:

    adod

    push rax  ;对齐
    push NULL

    sub  rsp, 32
    call ReadFile

    pdod

    ret

; 封装WriteFile
;（句柄，源，源长，实际写入指针）
;（hFile, lpBuffer, nNumberOfBytesToWrite, lpNumberOfBytesWritten）
kp_win32api_write_file_fastcall_win64:

    adod

    push rax     ;占位
    push NULL
    sub  rsp, 32

    call WriteFile

    pdod

    ret

;封装SetFilePointerEx
;（句柄，偏移量，新位置指针，起始位置）
;（hFile, liDistanceToMove, lpNewFilePointer, dwMoveMethod）
kp_win32api_set_file_pointer_ex_fastcall_win64:

    jmp SetFilePointerEx

;获取文件指针
;（句柄，64位变量指针）
kp_win32api_get_file_pointer_ex_fastcall_win64:

    mov r8,  rdx
    xor rdx, rdx
    mov r9d, FILE_CURRENT

    jmp SetFilePointerEx

;封装CloseHandle
;(handle)
kp_win32api_close_handle_fastcall_win64:

    jmp CloseHandle

;封装MessageBoxW
kp_win32api_msgbox_w_fastcall_win64:

    jmp MessageBoxW

;封装WideCharToMultiByte
;（源，源长，目标，目标字节长）
kp_win32api_ezutf16le2utf8_fastcall_win64:

    adod

    push NULL
    push NULL
    push r9
    push r8

    sub rsp, 32

    mov r9,  rdx
    mov r8,  rcx
    xor edx, edx
    mov ecx, 65001

    call WideCharToMultiByte

    pdod

    ret




;封装VirtualAlloc
;（地址，大小，分配类型，保护属性）
;（lpAddress, dwSize, flAllocationType, flProtect）
kp_win32api_virtual_alloc_fastcall_win64:

    jmp VirtualAlloc


;封装VirtualFree
;（地址，大小，释放类型）
;（lpAddress, dwSize, dwFreeType）
kp_win32api_virtual_free_fastcall_win64:

    jmp VirtualFree

;本来字符ascii_hex格式化第一步
;文本分组，字节级别处理，仅适合ascii及utf8
;你可以通过参数4输入负数来忽略（禁用）长度检查
; 你可以通过参数6输入负数来忽略（禁用）换行功能
;默认用空格划分，换行用0x0A0D（小端序）也就是回车换行
;（源，源长，目标，目标长，多少个字节一组，一行多少组）
;srclen=0直接退出，失败返回NULL，成功返回指向目标末尾\0指针
kp_text_format_divide_fastcall_win64:
;这种注释我宣布放生至少两个月

;检查srclen和dstlen

    ;表演个脱裤子放屁
    push rbp
    mov  rbp, rsp

;===STACK===
; [rbp+56]  arg 6   行组数
; [rbp+48]  arg 5   组大小
; [rbp+40]  shadow 4
; [rbp+32]  shadow 3
; [rbp+24]  shadow 2
; [rbp+16]  shadow 1
; [rbp+8]   返回地址
; [rbp+0]   .ori.RBP

    mov r10, [rbp+48]
    mov r11, [rbp+56]

    pop rbp

    push r12
    push r13
    push r14
    push r15

    test r10, r10
    jz   .error
    ;0个字节一组我也没办法
    test r11, r11
    jz   .error

    ;检查rdx
    test rdx, rdx
    jz   .error
    jns  .havestrlen
    push rcx
    push r8
    push r9
    adod
    sub  rsp, 32
    call kp_sse2_strlen_fastcall_win64
    pdod
    pop  r9
    pop  r8
    pop  rcx
    mov  rdx, rax
.havestrlen:
    test rdx, rdx
    jz   .error

    mov r12, r10
    mov r13, r11
    mov r14, rdx

    xor eax, eax

    test r9,  r9
    jns  .r9ok
    bts  rax, 0  ;禁用长度检查

.r9ok:
    test r11, r11
    jns  .chk
    bts  rax, 1   ;禁用换行

.chk:

    push rax
    push rdx
    push rbx

    mov rax, rdx
    xor edx, edx
    mov rbx, r10

    div rbx

    mov  r10, rax
    test edx, edx
    jz   .alnd
    inc  r10      ;不对齐的兜底
.alnd:
;接下来算有多少行
    mov rax, r10
    xor edx, edx
    mov rbx, r11

    div rbx

    mov  r11, rax
    test rdx, rdx
    jz   .ok
    inc  r11
.ok:
    pop rbx
    pop rdx
    pop rax

;长度计算
    
;需要长度=源长+组数-行数+（行数-1）*2+1
;(srclen+groups+lines-1)
    lea rdx, [rdx+r10]
    lea r15, [r11-1]
    add rdx, r15

    bt rax, 0
    jc .main

    cmp rdx, r9
    jbe .main

    jmp .error

;代码主体，两个
;分别为有换行和没有
;众生平等main，众生平等rdx，其它的都一样例外rax's bit 1
.main:

    bt   rax, 1
    jc   .disablenewline
    ;rcx=src,rdx=len,r8=dst,r10=groups,r11=lines,r12=objspergroup,r13=groupsperline
    push rdi
    push rsi
    mov  rsi, rcx
    mov  rdi, r8
    ;大循环=lines-1
    ;传送门
    cmp  r11, 1
    je   .last
    lea  rcx, [r11-1]
;大循环，总共执行行数-1
.big:
    push rcx
    mov  rax, 0x20
    mov  rcx, r13
    cmp  rcx, 1
    jz   .onegpl
    dec  rcx
    ;中间循环，每次执行行中组数-1
    .mid:
    push rcx
    ;小循环，每次复制一个组并且格式化
    mov  rcx, r12
    rep movsb
    stosb
    pop  rcx
    dec  rcx
    jnz  .mid
    ;当每行组数为1时候
    .onegpl:
    mov  rcx, r12
    rep movsb
    mov  rax, 0x0A0D
    stosw
    pop  rcx
    dec  rcx
    jnz  .big
.last:
    lea  rax, [r11-1]
    mov  r15, r13
    imul rax, r15
    neg  rax
    add  rax, r10
    ;现在rax就是剩余组数
    mov  rcx, rax
    mov  rax, 0x20
    cmp  rcx, 1
    je   .reallast
    dec  rcx
    .lastloop:
    push rcx
    mov  rcx, r12
    rep movsb
    stosb
    pop  rcx
    dec  rcx
    jnz  .lastloop

    .reallast:
    mov  rax,        r10
    dec  rax
    imul rax,        r12
    mov  r15,        r14
    sub  r15,        rax
    mov  rcx,        r15
    rep movsb
    mov  byte [rdi], 0
    
    mov rax, rdi
    pop rsi
    pop rdi
    jmp .normalexit

.disablenewline:

    push rdi
    push rsi
    mov  rsi, rcx
    mov  rdi, r8
    mov  rcx, r10
    mov  rax, 0x20
    cmp  rcx, 1
    je   .dislast
    dec  rcx
    .disbig:
    push rcx
    mov  rcx, r12
    rep movsb
    stosb
    pop  rcx
    dec  rcx
    jnz  .disbig

.dislast:
    mov  rax,        r10
    dec  rax
    imul rax,        r12
    mov  r15,        r14
    sub  r15,        rax
    mov  rcx,        r15
    rep movsb
    mov  byte [rdi], 0
    mov  rax,        rdi
    pop  rsi
    pop  rdi

.normalexit:

    pop r15
    pop r14
    pop r13
    pop r12
    
    ret

.error:

    pop r15
    pop r14
    pop r13
    pop r12

    xor rax, rax

    ret;又浪费了一整天写了坨狗屎出来

;utf8解码单字符，内部函数
;默认已经设置好了rsi
;rax=0失败，成功返回字符码点
;破坏rax，rdx
;自动减少rcx
kp_text_utf8_single_symbol_decode_inside:

    xor eax, eax
    xor edx, edx
    mov r10, rsi

    lodsb

    bt ax, 7
    
    jc  .notascii
    ;ascii字符直接出
    dec rcx
    ret

.notascii:


    bt  ax, 6
    jnc .broken ;如果是10开头说明是断的

    bt  ax, 5
    ;如果是110开头说明是2字节
    jnc .word

    bt  ax, 4
    ;如果是1110开头说明是3字节
    jnc .tri

    ;好像utf8最高只有4字节，所以直接进主分支
    jmp .double

;2字节
.word:

    sub rcx, 2
    js  .werr
    ;先处理第一个字节
    mov dl,  al ;110XXXXX
    and dl,  31 ; 0b11111
    shl dx,  6
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and al,  63
    or  ax,  dx
    jmp .check
    
;3字节
.tri:

    sub rcx, 3
    js  .terr
    mov dl,  al
    and dl,  15
    shl edx, 12
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and al,  63
    shl ax,  6
    or  edx, eax
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and ax,  63
    or  eax, edx
    jmp .check

;4字节
.double:

    sub rcx, 4
    js  .derr
    mov dl,  al
    and dl,  7
    shl edx, 18
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and al,  63
    shl eax, 12
    or  edx, eax
    xor eax, eax
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and al,  63
    shl ax,  6
    or  dx,  ax
    lodsb
    bt  ax,  7
    jnc .fail
    bt  ax,  6
    jc  .fail
    and ax,  63
    or  eax, edx

.check:
;rax是已经解码的

    test rax, rax
    jz   .fail

    cmp rax, 0x10FFFF
    ja  .fail

    cmp rax, 0xD800
    jb  .normalexit
    cmp rax, 0xE000
    jb  .fail

.normalexit:
    ret

.fail:
    mov rsi, r10
    ; mov word [r8], 0xFFFF
    xor rax, rax
    ret

.broken:
    dec rsi
    xor eax, eax
    ret

.werr:
    ; sub rsi, 2
    ; xor eax, eax
    ; ret

.terr:
    ; sub rsi, 3
    ; xor eax, eax
    ; ret

.derr:
    ; sub rsi, 4
    ; xor eax, eax
    ; ret

    dec rsi
    xor eax, eax
    ret

;utf8t16le主函数
;（源，源长，目标，目标长）
;源长是负数自动算，目标长必须是源长的2倍及以上
;返回值：错误（空指针，长度不够，字符错误）为0
kp_text_utf8t16le_main_fastcall_win64:
    ;（已经取消）注意：内部函数破坏r10，如果需要用，call子函数前要保存
    ;（已经取消）字符错误：r8指向的word为FFFF

    test rcx, rcx
    jz   .npointer
    test r8,  r8
    jz   .npointer

    test r9, r9
    jz   .npointer

    test rdx, rdx
    jz   .npointer
    jns  .havestrlen

    push rcx
    push r8
    push r9

    adod

    sub  rsp, 32
    ;写了不用白不用
    call kp_avx2_strlen_fastcall_win64
    ; call kp_sse2_strlen_fastcall_win64
    ; call kp_strlen_fastcall_win64

    pdod

    pop r9
    pop r8
    pop rcx

    mov rdx, rax

.havestrlen:

    lea rax, [rdx+rdx+2]
    cmp rax, r9
    ja  .npointer

.prepare:

    push rsi
    push rdi

    mov rsi, rcx
    mov al,  [rsi+rdx]
    mov rdi, r8
    ; 2026年11月29日
    ; 维护注释：这里是直接检查最后一个字符，如果最后一个字节后面一个字节是10开头，说明长度给错
    ; 让ai检查了一下流程，虽然以前测试过没问题，但是我自己都忘了流程

    bt  ax, 7
    jnc .bthept
    bt  ax, 6
    jnc .error

.bthept:
    cld
    mov  rcx, rdx
    ;rdx应该用不上了
    .main:
    ;现在rcx等于字节数
    call kp_text_utf8_single_symbol_decode_inside
    test rax, rax
    jz   .error
    cmp  rax, 0xFFFF
    ja   .pair
    stosw
    test rcx, rcx
    jnz  .main

.exit:
    xor eax, eax
    stosw
    lea rax, [rdi-2]
    pop rdi
    pop rsi
    ret

;代理对
.pair:
    sub  eax, 0x10000
    mov  edx, eax
    shr  eax, 10
    and  edx, 0x3FF
    add  eax, 0xD800
    add  edx, 0xDC00
    stosw
    mov  eax, edx
    stosw
    test rcx, rcx
    jnz  .main
    jmp  .exit

.error:

    pop rdi
    pop rsi

    xor rax, rax

    ret

;空指针，空城计，不够大返回
.npointer:
    xor rax, rax
    ret


;fmt函数重置版本
;（原filetime，结构体指针，标志位，UTC偏移-秒）
;标志：bit0是否启用UTC偏移，bit1启用毫秒，bit2启用微秒
;结构体unsigned long long，返回纯数字而不是文本
;（年，月，日，时，分，秒，毫秒，微秒）
;48~64字节，毫秒和微秒需要通过标志位启用
;默认是UTC时间，如果需要北京时间，需要加上偏移
kp_improved_filetime_to_realtime_calc_fastcall_win64:

    ;空指针检查
    test rdx, rdx
    jz   .null

    push rbp
    mov  rbp, rsp
    push rbx
    push rsi
    
    mov [rbp+16], rcx
    ; mov [rbp+24], rdx
    mov [rbp+32], r8

    mov r11, rdx
    ;保存原来的结构体指针
    mov rax, rcx
    xor rdx, rdx
    mov rcx, 10000000

    div rcx

    mov [rbp+24], rdx
    ;保存subticks

    test r8,  1
    je   .nooffset
    add  rax, r9

.nooffset:

    sub rsp,   256
    mov [rsp], rax
    
    lea rbx, [rbp-128]
    ;rax等于总秒数
    xor rdx, rdx

    mov rcx, aoeg
    add rax, rcx

    mov rcx, seconds_per_day

    div rcx
    
    ;rax=天数，rdx=剩余秒数

    mov [rbx],    rax
    mov [rbx+8],  rdx
    mov rcx,      days_per_400_years ;先算有多少完整400年
    xor rdx,      rdx
    div rcx
    mov [rbx+16], rax
    mov rax,      rdx
    mov rcx,      days_per_100_years ;继续除以100年
    xor rdx,      rdx
    div rcx
    mov [rbx+24], rax
    mov rax,      rdx
    mov rcx,      days_per_4_years   ;算有多少个4年
    xor rdx,      rdx
    div rcx
    mov [rbx+32], rax
    mov [rbx+40], rdx
    ;剩下的天数
    
    imul rax,[rbx+16],400
    mov [rbx+48], rax
    imul rax,[rbx+24],100
    add [rbx+48], rax
    imul rax,[rbx+32],4
    add [rbx+48], rax
    ;现在所有除了不到4年的部分已经算完了

    ;先比较闰年必要
    mov rax, [rbx+40]
    cmp rax, 1460
    je  .skipdivy
    ;这个标号在后面
    mov rcx, 365
    xor rdx, rdx
    div rcx

;1460天直接传送门走这里    
.skipdivn:    
    
    ;保存剩余年数和天数
    mov [rbx+56], rax
    mov [rbx+64], rdx
    mov r9,       rax
    inc rax
    add rax,      [rbx+48]
    mov [r11],    rax

    ; 被AI气死了给AI写的注释
    ; tempyears = 绝对年份-1 - ((绝对年份-1) mod 4)
    ; = 当前4年周期起点 - 1（不是绝对年份！）
    ; 例：2000 -> 1996，2001 -> 2000，1900 -> 1896
    ; 用途：拿 tempyears 和 tempyears+4 比 /100、/400
    ;   相等 -> 没跨界；不等 -> 跨界，继续查 400
    ; 绝对年份 = tempyears + 1 + nbofovys（当前周期内已过完整年数）

    ;现在算有没有世纪平年

    lea r10, [mthlep]
    lea rcx, [mthcom]
    ;VS code里面光标放上去就能知道标号上面的注释（需要插件）

    ; cmp    rax, 3
    cmp    r9,  3
    cmovne r10, rcx
    jne    .lepsub

    ;剩下就要考虑闰年
    mov rax, [rbx+48]
    mov r9,  rax
    ;先复制一份rax，r9就是rax的原来tempyears
    mov rcx, 100
    xor rdx, rdx
    div rcx
    mov r8,  rax
    ;保存第一次结果
    mov rax, r9
    add rax, 4
    xor rdx, rdx
    div rcx
    cmp rax, r8
    ;与第一次结果比较
    ;这里还是闰年表
    je  .lepsub
    ;不相等说明有世纪年
    ;现在检查有没有400年闰年
    mov rcx, 400
    xor rdx, rdx
    mov rax, r9
    div rcx
    mov r8,  rax
    ;保存第一次结果
    xor rdx, rdx
    mov rax, r9
    add rax, 4
    div rcx
    cmp rax, r8
    ;比较，相等说明不是400年，而是世纪平年

    lea   rcx, [mthcom]
    cmove r10, rcx

;代码复用这一块
;算月份的减法
;这个期待rax等于多出来的天数，已经下面初始化有

    .lepsub:
    mov rax, [rbx+64]
    xor rcx, rcx
    xor rsi, rsi

.leplop:
    inc   rcx
    ;真的还有人记得rsi已经清零了吗（原来是在开头）
    ;好了现在改成提前清零
    movzx rdx, byte [r10+rsi]
    inc   rsi
    cmp   rax, rdx
    
    jb  .edlepsub
    sub rax, rdx
    jmp .leplop

.edlepsub:    
    ;rax=剩余天数，rcx等于月份
    inc rax
    ;这里是没过完的一天，所以加上
    mov [r11+16], rax
    mov [r11+8],  rcx

;至此年月日已经算完了，接下来是时分秒  
    mov rax, [rbx+8]
    xor rdx, rdx
    mov rcx, 3600
    div rcx

    mov [r11+24], rax
    
    ;现在rdx的剩余秒数给到rax
    xchg rax, rdx
    xor  rdx, rdx
    mov  rcx, 60
    div  rcx

    mov [r11+32], rax
    mov [r11+40], rdx

    mov r8, [rbp+32]
    ;恢复标志位
    
    mov rax, [rbp+24]
    ;取得subticks
    mov ecx, 10000
    xor edx, edx
    
    div rcx

    bt  r8, 1
    jnc .exit

    mov [r11+48], rax
    ;毫秒

    bt  r8, 2
    jnc .exit
    
    mov rax, rdx
    xor edx, edx
    mov ecx, 10

    div rcx

    mov [r11+56], rax

.exit:

    add rsp, 256

    mov rax, [rbp+16]

    pop rsi
    pop rbx
    pop rbp

    ret



    ;这一部分的real地址被弃用了

    ; [rbx + 128]  realus       
    ; [rbx + 120]  realms         
    ; [rbx + 112]  realseconds    
    ; [rbx + 104]  realminutes    
    ; [rbx + 96]   realhours      
    ; [rbx + 88]   realdays       
    ; [rbx + 80]   realmonth      
    ; [rbx + 72]   realyears

    ; r11指向结构体！ 

    ; [rbx + 64]   overdays       
    ; [rbx + 56]   nbofovys       
    ; [rbx + 48]   tempyears      
    ; [rbx + 40]   tempdays       
    ; [rbx + 32]   nboffoys       
    ; [rbx + 24]   nbofohys       
    ; [rbx + 16]   nboffhys       
    ; [rbx + 8]    seconds        
    ; [rbx + 0]    days 



;1460天特殊处理标号
.skipdivy:
    mov rax, 3
    mov rdx, 365
    jmp .skipdivn

;Playing:《真昼の空の月》.mp3
;没想到今天就重制了这坨狗屎（2026年10月4日）
;代码回收这一块

;空指针直接返回
.null:
    xor rax, rax
    ret

;查找第一个字符
;（留空，源，源长，单字节字符）单位字节
;长度给负数自动算，但是要保证0结尾
kp_strchr_fastcall_win64:

    test rdx, rdx
    jz   .np

    mov  rcx, rdx
    test r9b, r9b
    ;来都来了
    jz   kp_sse2_strlen_fastcall_win64

    test r8, r8
    jz   .np
    jns  .havelen
    
    call kp_strlen_fastcall_win64
    mov  r8, rax

.havelen:

    mov rcx, r8
    mov al,  r9b
    mov r9,  rdx

    push rdi
    mov  rdi, rdx

    repne scasb
    jne .nf

    lea rax, [rdi-1]
    sub rax, r9
    ; ;返回指针（假的）
    

    pop rdi
    ret

.nf:
    pop rdi
.np:
    xor rax, rax
    ret

;目前最好用的strchr
;爆改sse2版本爆改成sse3版本strchr
;（留空，目标，目标长，单字节字符）单位字节
;长度给负数自动算，但是要保证0结尾
kp_ssse3_strchr_fastcall_win64:
;不管了改成返回索引吧，C的用索引方便
    test rdx, rdx
    jz   .np

    mov  rcx, rdx
    test r9b, r9b
    jz   kp_sse2_strlen_fastcall_win64
    ;依旧

    test r8, r8
    jz   .np
    jns  .havelen

    push r9
    push rdx

    ;其实不用考虑对齐，因为没有栈上的simd参数
    call kp_sse2_strlen_fastcall_win64
    ;本是同根生o(*￣︶￣*)o

    pop  rdx
    pop  r9
    test rax, rax
    jz   .np
    mov  r8,  rax

.havelen:

    cmp r8, 64
    jna kp_strchr_fastcall_win64

    mov r11, r8

    movzx  r9d,  r9b
    movd   xmm1, r9d
    ;这期神了
    pxor   xmm0, xmm0
    pshufb xmm1, xmm0

    ; xchg rdx, rcx
    ; ;懒得改了直接交换

    ; mov rdx, rcx
    mov rcx, rdx
    mov r9,  rcx
    and rdx, -16 ;暴力对齐
    sub rcx, rdx

    ; pxor     xmm1, xmm1
    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    shr  r8d, cl ;除去无用掩码
    test r8,  r8
    jnz  .found  ;不为零说明找到

    test rdx, 16
    ;检查对齐32位
    jz   .ssego  ;如果第四位有，说明加上十六直接就是对齐32字节

    add rdx, 16 ;不然就还要单独处理16字节，再对齐

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    test r8d, r8d
    jnz  .gofind

;准备工作
.ssego:
    add  rdx, 16
    ;加点小手段
    ;算已还要扫描的字节
    mov  r10, rdx
    sub  r10, r9
    mov  rcx, r11
    sub  rcx, r10
    ;秘制手法
    ;决定sse2循环次数
    test rcx, 31
    jz   .ald
    add  rcx, 32
    ;如果不对齐32字节要加一次
.ald:

    shr rcx, 5
    ;位移得出来循环次数

.sseloop:

    movdqa   xmm0, [rdx]
    movdqa   xmm2, [rdx+16]
    pcmpeqb  xmm0, xmm1
    pcmpeqb  xmm2, xmm1
    pmovmskb r8d,  xmm0
    pmovmskb eax,  xmm2
    
    shl  eax, 16   ;掩码高位
    or   r8d, eax  ;合并掩码
    test r8d, r8d
    jnz  .ssefound

    add rdx, 32
    ; jmp .sseloop
    dec rcx
    jnz .sseloop
    jmp .np

.gofind:

    bsf eax, r8d
    sub rdx, r9
    add rax, rdx

    ret

.found:

    bsf eax, r8d

    ret

.ssefound:

    bsf eax, r8d

    sub rdx, r9
    add rax, rdx

    cmp rax, r11
    jae .np

    ret

.np:
    xor eax, eax
    ret

;可重入版本的打印rcx
;（数字，目标）
;目标剩余长度至少22，检查空指针
kp_improved_prtnum_frmrcx_fastcall_win64:

    test rdx, rdx
    jz   .eterror

    mov rax, rcx
    mov r8,  rdx

    push rdi
    xor  rdi,       rdi
    or   rax,       rax ;检查负数
    jns  .isnotnegative ;不是负数就跳过
    mov  byte [r8], 45  ;负数符号的ASCII
    
    inc rdi
    neg rax ;负数转正

;不是负数走这里
.isnotnegative:
    push rsi
    push rcx
    push rdx
    push rbx
    mov  rbx, 10
    xor  rcx, rcx
;除法循环
.divlop:
    inc  rcx
    xor  rdx, rdx
    div  rbx
    push rdx
    test rax, rax
    jz   .preprt
    jmp  .divlop
;打印准备
.preprt:
    mov rbx, r8
;写数字循环
.loopofrewrite:
    pop rdx
    add rdx,       48
    mov [rbx+rdi], dl
    inc rdi
    dec rcx
    jnz .loopofrewrite

    ; inc rdi ; 这个inc不能写
    mov byte [rbx+rdi], 0

    mov rax, r8
    ;返回地址

    pop rbx
    pop rdx
    pop rcx
    pop rsi
    pop rdi

    ret 

.eterror:
    xor eax, eax
    ret

;末尾拼接字符串带上换行，4个参数
;（源，源长，目标起始，目标缓冲区长）
;源长度为负数时候自动算
;返回末尾\0指针，失败返回0
kp_strend_wthrnl_fastcall_win64:

    push rbp
    mov  rbp, rsp

    ;检查空指针和0长度
    test rcx, rcx
    jz   .nullet
    test r8,  r8
    jz   .nullet
    test r9,  r9
    jz   .nullet
    test rdx, rdx
    jz   .nullet
    cmp  r9,  2
    jna  .nullet

    ;正片开始

    ; mov r10, rcx ; 备份源指针
    push rcx
    mov  rcx, r8 ; rcx = dst，给内部 strlen 用
    
    call kp_strlenled_inside
    ; 返回：rax = 目标末尾\0指针，rcx = 目标当前长度

    sub r9,  2
    sub rcx, r9 ; 当前长度 - 总容量
    neg rcx     ; 取反，得到剩余空间
    js  .nullet ; 如果为负，说明目标空间已满，直接跑路

    mov r9, rcx
    ; mov rcx, r10
    pop rcx

;神秘标号
.noauto:   

    ;现在可以开始复制字符串
    
    mov r8, rax ; r8 = 目标末尾的 \0 地址
    
    call kp_strcpy_fastcall_win64

    mov word [rax], 0x0A0D
    
    add rax, 2

    mov byte [rax], 0
    
    mov rsp, rbp
    pop rbp

    ret

;空指针和长度不够退出
.nullet:
    mov rsp, rbp
    pop rbp
    xor rax, rax
    ret

;循环拼接字符串
;（地址表，表项数，目标，目标缓冲长）单位字节
;不检查空指针，从目标开始写
kp_stredy_fastcall_win64:

    push r15
    push r14
    push r13
    push r12
    push rdi
    push rsi
    push rbp
    mov  rbp, rsp

    test r9, r9
    jz   .error

    test rdx, rdx
    jz   .done

    mov r12, rcx
    mov r13, rdx
    mov r14, r8
    mov r15, r9

.callop:

    ; test r13, r13
    ; jz   .done

    mov rcx, [r12]

    mov rdx, -1
    mov r8,  r14
    mov r9,  r15

    call kp_sse2_strcpy_fastcall_win64

    test rax, rax
    jz   .error

    mov rcx, rax
    sub rcx, r14
    sub r15, rcx
    mov r14, rax

    add r12, 8
    dec r13
    jnz .callop

.done:

    mov rax,        r14
    mov byte [rax], 0

    mov rsp, rbp
    pop rbp
    pop rsi
    pop rdi
    pop r12
    pop r13
    pop r14
    pop r15

    ret

.error:

    mov rsp, rbp
    pop rbp
    pop rsi
    pop rdi
    pop r12
    pop r13
    pop r14
    pop r15

    xor eax, eax
    ret



;文本复制，SSE2版本
;rcx放源指针，rdx放源长度，r8放目标指针，r9放目标长度，单位均为字节
;返回末尾0指针，rdx为负数自动算
;警告：stredy调用它之前没留影子空间
kp_sse2_strcpy_fastcall_win64:

;2026年10月6日更改
;优化了主循环，现在一次处理32字节
;并且结尾使用movsb，尝试用mmx来保留reg

    test rcx, rcx
    jz   .np

    test r8, r8
    jz   .np

    test r9, r9
    jz   .np

    test rdx, rdx
    jz   .zerolen
    jns  .havelen

    push rcx
    push r8
    push r9

    call kp_sse2_strlen_fastcall_win64

    pop r9
    pop r8
    pop rcx

    mov rdx, rax

.havelen:

    test rdx, rdx
    jz   .zerolen

    cmp rdx, r9
    jae .np

    cmp rdx, 64
    jb  kp_strcpy_fastcall_win64

    ;比完长度r9就没用了，直接换

    mov r9,  rdx
    and r9,  31
    shr rdx, 5

.sseloop:

    movdqu xmm0,    [rcx]
    movdqu [r8],    xmm0
    movdqu xmm0,    [rcx+16]
    movdqu [r8+16], xmm0

    add r8,  32
    add rcx, 32

    dec rdx
    jnz .sseloop

    test r9, r9
    jz   .done

.left:
    ; mov al,   [rcx]
    ; mov [r8], al

    ; inc rcx
    ; inc r8

    ; dec r9
    ; jnz .left

;根据ABI，x87寄存器是易失的

    ; movq mm0, rdi
    ; movq mm1, rsi

    push rdi
    push rsi

    mov rsi, rcx
    mov rdi, r8

    cld;还是加上吧

    mov rcx, r9
    rep movsb

    mov r8,  rdi
    mov rcx, rsi
;这里赋值rcx只是为了保证状态一致

    ; movq rdi, mm0
    ; movq rsi, mm1

    ; emms;用了mmx就要加上

    pop rsi
    pop rdi

.done:
    mov byte [r8], 0

    mov rax, r8
    ret

.zerolen:
    mov byte [r8], 0
    
    mov rax, r8
    ret

.np:
    xor eax, eax
    ret


;封装GetLastError
;返回 DWORD（eax）错误码，0 表示无错误
kp_win32api_get_last_error_fastcall_win64:
    jmp GetLastError

;真·最短的一个
;Playing：《The_Everlasting_Guilty_Crown》-EGOIST_-GC-S_FLAC
;醉不成欢惨将别，别时茫茫江浸月

;打印64位，小端序封装
;rcx=num,rdx=dst，不检查长度
;不检查指针，实际检查
;必须要留影子空间
kp_u64_hex2ascii_fastcall_win64:

    bswap rcx
    mov   [rsp+8], rcx
    
    lea rcx, [rsp+8]

    mov r8,  rdx
    mov rdx, 8
    mov r9,  17

    ;现在rsp还是指向返回地址

    jmp kp_hex2ascii_fastcall_win64

;句柄获取
; 返回 HMODULE，失败返回 0
kp_win32api_get_module_handle_w_fastcall_win64:
    jmp GetModuleHandleW


; 返回 HWND，失败返回 0
kp_win32api_get_console_window_fastcall_win64:
    jmp GetConsoleWindow


; 返回 HWND，失败返回 0
kp_win32api_get_foreground_window_fastcall_win64:
    jmp GetForegroundWindow

; rcx = lpClassName（宽字符，可为 NULL）
; rdx = lpWindowName（宽字符，可为 NULL）
; 返回 HWND，失败返回 0
kp_win32api_find_window_w_fastcall_win64:
    jmp FindWindowW

; rcx = nStdHandle（STD_INPUT_HANDLE = -10 等）
; 返回 HANDLE，失败返回 INVALID_HANDLE_VALUE 或 0
kp_win32api_get_std_handle_fastcall_win64:
    jmp GetStdHandle


; 成功返回非 0，失败返回 0
; 注意：如果进程已经有控制台，会失败
kp_win32api_alloc_console_fastcall_win64:
    jmp AllocConsole

;Playing：《カラカラ》-結束バンド_-BTR-S_FLAC
;あぁカラカラ騒ぐ思考飛ばして
;前借りしてるこの命を使い切らなくちゃ
;今この瞬間も
;ダラダラ過ぎる日も愛して

;文本复制，SSE2版本爆改AVX2
;没错我水更新！
;rcx放源指针，rdx放源长度，r8放目标指针，r9放目标长度，单位均为字节
;返回末尾0指针，rdx为负数自动算
;警告：stredy没有调用它
kp_avx2_strcpy_fastcall_win64:

;2026年10月6日更改
;优化了主循环，现在一次处理64字节
;并且结尾使用movsb，尝试用mmx来保留reg

    test rcx, rcx
    jz   .np

    test r8, r8
    jz   .np

    test r9, r9
    jz   .np

    test rdx, rdx
    jz   .zerolen
    jns  .havelen

    push rcx
    push r8
    push r9

    call kp_sse2_strlen_fastcall_win64

    pop r9
    pop r8
    pop rcx

    mov rdx, rax

.havelen:

    test rdx, rdx
    jz   .zerolen

    cmp rdx, r9
    jae .np

    cmp rdx, 128
    jb  .ermsb

    ;比完长度r9就没用了，直接换

    mov r9,  rdx
    and r9,  63
    shr rdx, 6

.avxloop:

    vmovdqu ymm0,    [rcx]
    vmovdqu [r8],    ymm0
    vmovdqu ymm0,    [rcx+32]
    vmovdqu [r8+32], ymm0

    add r8,  64
    add rcx, 64

    dec rdx
    jnz .avxloop

    test r9, r9
    jz   .done

.left:
    ; mov al,   [rcx]
    ; mov [r8], al

    ; inc rcx
    ; inc r8

    ; dec r9
    ; jnz .left

;根据ABI，x87寄存器是易失的

    ; movq mm0, rdi
    ; movq mm1, rsi

    push rdi
    push rsi

    mov rsi, rcx
    mov rdi, r8

    cld;还是加上吧

    mov rcx, r9
    rep movsb

    mov r8,  rdi
    mov rcx, rsi
;这里赋值rcx只是为了保证状态一致

    ; movq rdi, mm0
    ; movq rsi, mm1

    ; emms;用了mmx就要加上

    pop rsi
    pop rdi

.done:

    vzeroupper

    mov byte [r8], 0

    mov rax, r8
    ret

.zerolen:

    mov byte [r8], 0
    
    mov rax, r8
    ret

.np:
    xor eax, eax
    ret

.ermsb:

;根据ABI，x87寄存器是易失的

    ; movq mm0, rdi
    ; movq mm1, rsi

    push rdi
    push rsi

    mov rsi, rcx
    mov rdi, r8

    cld;还是加上吧

    mov rcx, rdx
    rep movsb

    mov r8,  rdi
    mov rcx, rsi
;这里赋值rcx只是为了保证状态一致

    ; movq rdi, mm0
    ; movq rsi, mm1

    ; emms;用了mmx就要加上

    pop rsi
    pop rdi

    mov byte [r8], 0

    mov rax, r8
    ret

;虽然说avx2版本水分多了点，但是也是更新

;结尾版本stredy
;（地址表，表项数，目标，目标缓冲长）
;这个和stredy不一样的是从结尾开始写
kp_strddy_fastcall_win64:

    test rcx, rcx
    jz   .np
    test rdx, rdx
    jz   .np
    test r8,  r8
    jz   .np
    test r9,  r9
    jz   .np

    push rcx
    push rdx
    push r8
    push r9

    mov rcx, r8

    call kp_sse2_strlen_fastcall_win64
    ; 返回长度在rax

    pop r9
    pop r8
    pop rdx
    pop rcx

    add r8, rax
    sub r9, rax
    ; jb  .np
    jnb kp_stredy_fastcall_win64
    ; jmp kp_stredy_fastcall_win64

.np:

    xor eax, eax
    ret


;标量memcmp
;其实就是纯封装，相等返回末尾指针，不相等返回0，并且往返回地址写偏移
;（源，源长，目标，返回指针）
kp_memcmp_fastcall_win64:

    test rcx, rcx
    jz   .np
    test rdx, rdx
    jz   .np
    test r8,  r8
    jz   .np
    test r9,  r9
    jz   .np

    cld

    push rsi
    push rdi

    mov rsi, rcx
    mov rdi, r8

    xchg rcx, rdx

    repe cmpsb

    jne .ue

    mov rax, rdi
    ; sub rax, rdx

    pop rdi
    pop rsi

    ret

.ue:

    lea rax,  [rsi-1]
    sub rax,  rdx
    mov [r9], rax
    pop rdi
    pop rsi
    ; xor eax,  eax
    ; ret

.np:

    xor eax, eax
    ret

;查找字符串
;源长是负数就自动算，目标长必须填
;（源，源长，目标，目标长）
;主程序里面如果前面都检查了的话，返回值是0就大概率没找到
kp_strstr_fastcall_win64:

    test rcx, rcx
    jz   .np
    
    test r8, r8
    jz   .np
    test r9, r9
    jz   .np

    test rdx, rdx
    jz   .np
    jns  .havelen

    push rcx
    push r8
    push r9

    call kp_sse2_strlen_fastcall_win64

    pop r9
    pop r8
    pop rcx

    mov rdx, rax

    test rdx, rdx
    jz   .np

.havelen:

    cmp rdx, r9
    ja  .np

    push r15
    push r14
    push r13
    push r12

    push rsi
    push rdi

    ; mov r15, r9

    mov r14, r8
    mov r13, rdx
    mov r12, rcx

    not rdx
    lea r15, [r9+rdx+2]

    mov rsi, rcx

; r15   目标长
; r14   目标
; r13   源长
; r12   源

    push r14

.main:

    mov rdx, r14
    mov r8,  r15
    mov r9b, [r12]

    call kp_ssse3_strchr_fastcall_win64

    test rax, rax
    ; jz   .notfound
    jnz  .nozero
    
    mov r9b, [r12]
    cmp r9b, [r14+rax]
    jne .notfound

.nozero:

    ;第一个字母找到之后到这里
    lea rdi, [r14+rax]
    mov r14, rdi

    mov rcx, r13
    repe cmpsb

    ; je .found
    je .normalexit

    mov rsi, r12
    ; lea r14, [r14+rax+1]
    inc r14
    sub r15, rax
    dec r15

    jbe .notfound
    jmp .main

.normalexit:

    mov rax, r14
    pop r14
    sub rax, r14
    ;rax就是索引

    pop rdi
    pop rsi

    pop r12
    pop r13
    pop r14
    pop r15

    ret

.notfound:

    pop r14

    pop rdi
    pop rsi

    pop r12
    pop r13
    pop r14
    pop r15

    ; ret

.np:

    xor eax, eax
    ret

; .found:
;     ; lea r14, [r14+rax]
;     jmp .normalexit




;memset(stosX)标量版本
;（字节数，内容，目标，标志位）
;目前r9前两位启用，4种状态分别是stosb\w\d\q
;写完才发现是五代同堂
;0长度也算失败
kp_memset_fastcall_win64:

    test rcx, rcx
    jz   .np
    test r8,  r8
    jz   .np

    cld

    and r9, 3
    jnz .wrd

    push rdi
    mov  rdi, r8

    mov al, dl

    rep stosb

    mov rax, rdi

    pop rdi

    ret

.wrd:

    test r9, 2
    jnz  .duo

    shr rcx, 1
    mov ax,  dx
    
    push rdi
    mov  rdi, r8

    rep stosw

    mov rax, rdi

    pop rdi

    ret

.duo:

    test r9, 1
    jnz  .qud

    shr rcx, 2
    mov eax, edx
    
    push rdi
    mov  rdi, r8

    rep stosd

    mov rax, rdi

    pop rdi

    ret


.qud:

    shr rcx, 3
    mov rax, rdx
    
    push rdi
    mov  rdi, r8

    rep stosq

    mov rax, rdi

    pop rdi

    ret

.np:

    xor eax, eax
    ret


; 封装错误弹窗
; （句柄，utf16le文本指针）
kp_errormsgboxw_fastcall_win64:

    test rdx, rdx
    jz   .np

    lea r8, [errortitle]
    mov r9, (MB_ICONERROR+MB_OK)

    jmp MessageBoxW

.np:
    xor eax, eax
    ret


; 标量宽字符strlen
; rcx=src
kp_wstrlen_fastcall_win64:

    xor eax, eax

    test rcx, rcx
    jz   .np

    push rdi
    cld

    mov rdi, rcx
    mov rcx, -1

    repne scasw

    not rcx
    dec rcx

    mov rax, rcx
    pop rdi

    ; ret

.np:

    ret



; sse2的strlen增强版
; rcx = src
kp_enhanced_sse2_strlen_fastcall_win64:

    test rcx, rcx
    jz   .np

    pxor xmm1, xmm1
    mov  rax,  rcx

    mov rdx, rcx
    mov r9,  16

    and rdx, -16
    cmp rdx, rcx
    ; 我真的不理解一百万个初学者都会犯的错：以为test之后je，实际上并不是相等的意思

    je .beforesse

    sub rcx, rdx

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    shr r8d, cl

    test r8d, r8d
    jnz  .found

    add rdx, r9

.beforesse:

    ; rax = src

    test rdx, 63
    je   .sseloop

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    test r8d, r8d
    jnz  .ssefound

    add rdx, r9

    jmp .beforesse

.sseloop:

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    test r8d, r8d
    jnz  .ssefound

    add rdx, r9

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    test r8d, r8d
    jnz  .ssefound

    add rdx, r9

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    test r8d, r8d
    jnz  .ssefound

    add rdx, r9

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    test r8d, r8d
    jnz  .ssefound

    add rdx, r9

    jmp .sseloop

.ssefound:

    sub rdx, rax
    bsf eax, r8d
    add rax, rdx

    ret

.found:

    bsf eax, r8d
    ret

.np:

    xor eax, eax
    ret



kp_win32api_get_current_handle_fastcall_win64:
    xor ecx, ecx
    jmp GetModuleHandleW


; sse2的strlen增强版爆改sse4
; rcx = src
kp_sse4_strlen_fastcall_win64:

    test rcx, rcx
    jz   .np

    pxor xmm1, xmm1
    mov  rax,  rcx

    mov rdx, rcx
    mov r9,  16

    and rdx, -16
    cmp rdx, rcx
    ; 我真的不理解一百万个初学者都会犯的错：以为test之后je，实际上并不是相等的意思

    je .beforesse

    sub rcx, rdx

    movdqa   xmm0, [rdx]
    pcmpeqb  xmm0, xmm1
    pmovmskb r8d,  xmm0

    shr r8d, cl

    test r8d, r8d
    jnz  .found

    add rdx, r9

.beforesse:

    ; rax = src

    test rdx, 63
    je   .sseloop

    movdqa  xmm0, [rdx]
    pcmpeqb xmm0, xmm1
    ; pmovmskb r8d,  xmm0

    ptest xmm0, xmm0

    ; test r8d, r8d
    jnz .ssefound

    add rdx, r9

    jmp .beforesse

.sseloop:

    movdqa  xmm0, [rdx]
    pcmpeqb xmm0, xmm1
    ; pmovmskb r8d,  xmm0

    ptest xmm0, xmm0

    ; test r8d, r8d
    jnz .ssefound

    add rdx, r9

    movdqa  xmm0, [rdx]
    pcmpeqb xmm0, xmm1
    ; pmovmskb r8d,  xmm0

    ptest xmm0, xmm0

    ; test r8d, r8d
    jnz .ssefound

    add rdx, r9

    movdqa  xmm0, [rdx]
    pcmpeqb xmm0, xmm1
    ; pmovmskb r8d,  xmm0

    ptest xmm0, xmm0

    ; test r8d, r8d
    jnz .ssefound

    add rdx, r9

    movdqa  xmm0, [rdx]
    pcmpeqb xmm0, xmm1
    ; pmovmskb r8d,  xmm0

    ptest xmm0, xmm0

    ; test r8d, r8d
    jnz .ssefound

    add rdx, r9

    jmp .sseloop

.ssefound:

    pmovmskb r8d, xmm0

    sub rdx, rax
    bsf eax, r8d
    add rax, rdx

    ret

.found:

    bsf eax, r8d
    ret

.np:

    xor eax, eax
    ret



; （窗口过程，类名）
; 自动获取当前句柄
kp_win32api_mini_register_class_ex_w_fastcall_win64:

    test rcx, rcx
    jz   .np
    test rdx, rdx
    jz   .np

    push rbp
    mov  rbp, rsp

    sub rsp, 80

    cld

    push rcx
    push rdx

    push rsi
    push rdi

    lea rsi, [wnd_class_data]
    lea rdi, [rbp-80]

    mov rcx, 80

    rep movsb

    pop rdi
    pop rsi

    pop rdx
    pop rcx

    ; 窗口过程
    mov [rbp-72], rcx
    ; 窗口类名
    mov [rbp-16], rdx

    adod

    sub rsp, 32

    call kp_win32api_get_current_handle_fastcall_win64

    pdod

    mov [rbp-56], rax

    adod

    sub rsp, 32

    xor ecx, ecx
    mov rdx, IDC_ARROW

    call LoadCursorW

    pdod

    ; 这个肯定成功
    mov [rbp-40], rax

    lea rcx, [rbp-80]

    adod

    sub rsp, 32

    call RegisterClassExW

    pdod

    pdod

    ret

.np:

    xor eax, eax
    ret



kp_exit_fastcall_win64:
    jmp ExitProcess


; （类名，标题，宽，高，样式，创建参数）
kp_create_window_ex_w_fastcall_win64:

    mov r11, [rsp+48]
    mov r10, [rsp+40]

    push r11
    push r10
    push r9
    push r8
    push rdx
    push rcx

    adod

    sub rsp, 32

    call kp_win32api_get_current_handle_fastcall_win64

    pdod

    pop rcx
    pop rdx
    pop r8
    pop r9
    pop r10
    pop r11

    adod

    push r11
    push rax

    ; 菜单
    push NULL
    ; 父窗口
    push NULL
    ; 高
    push r9
    ; 宽
    push r8
    ; y
    ; push dword CW_USEDEFAULT
    ; x
    ; push dword CW_USEDEFAULT
    mov  eax, CW_USEDEFAULT
    push rax
    push rax

    sub rsp, 32

    mov r9,  r10
    mov r8,  rdx
    mov rdx, rcx
    xor ecx, ecx

    call CreateWindowExW

    pdod

    ret











; sse2的strlen增强版爆改avx2
; rcx = src
kp_enhanced_avx2_strlen_fastcall_win64:

    test rcx, rcx
    jz   .np

    vpxor xmm1,xmm1,xmm1
    ; pxor xmm1, xmm1
    mov rax, rcx

    mov rdx, rcx
    ; mov r9,  32

    and rdx, -32
    cmp rdx, rcx
    ; 我真的不理解一百万个初学者都会犯的错：以为test之后je，实际上并不是相等的意思

    je .beforeavx

    sub rcx, rdx

    ; vmovdqa   ymm0, [rdx]
    ; vpcmpeqb ymm0,ymm0,ymm1
    ; vpmovmskb r8d,  ymm0

    vmovdqa   ymm0, [rdx]
    vpcmpeqb  ymm0,ymm0, ymm1
    vpmovmskb r8d,  ymm0

    shr r8d, cl

    test r8d, r8d
    jnz  .found

    add rdx, 32

    ; movdqa   xmm0, [rdx]
    ; pcmpeqb  xmm0, xmm1
    ; pmovmskb r8d,  xmm0

    ; test r8d, r8d
    ; jnz  .gofound

    ; add rdx, 16

.beforeavx:

    ; rax = src

    test rdx, 127
    je   .avxloop

    vmovdqa ymm0, [rdx]
    vpcmpeqb ymm0,ymm0,ymm1
    ; pmovmskb r8d,  xmm0

    ; vptest ymm0,ymm0
    vpmovmskb r8d, ymm0

    test r8d, r8d
    jnz  .avxfound

    ; add rdx, r9
    add rdx, 32

    jmp .beforeavx

.avxloop:

    vmovdqa ymm0, [rdx]
    vpcmpeqb ymm0,ymm0,ymm1
    ; pmovmskb r8d,  xmm0

    ; ptest xmm0, xmm0
    vpmovmskb r8d, ymm0

    test r8d, r8d
    jnz  .avxfound

    ; add rdx, r9

    vmovdqa ymm0, [rdx+32]
    vpcmpeqb ymm0,ymm0,ymm1
    ; pmovmskb r8d,  xmm0

    ; ptest xmm0, xmm0
    vpmovmskb r8d, ymm0

    test r8d, r8d
    jnz  .avxfound32

    ; add rdx, r9

    vmovdqa ymm0, [rdx+64]
    vpcmpeqb ymm0,ymm0,ymm1
    ; pmovmskb r8d,  xmm0

    ; ptest xmm0, xmm0
    vpmovmskb r8d, ymm0

    test r8d, r8d
    jnz  .avxfound64

    ; add rdx, r9

    vmovdqa ymm0, [rdx+96]
    vpcmpeqb ymm0,ymm0,ymm1
    ; pmovmskb r8d,  xmm0

    ; ptest xmm0, xmm0
    vpmovmskb r8d, ymm0

    test r8d, r8d
    jnz  .avxfound96

    add rdx, 128

    jmp .avxloop

.avxfound96:

    add rdx, 96
    jmp .avxfound

.avxfound64:

    add rdx, 64
    jmp .avxfound

.avxfound32:

    add rdx, 32

.avxfound:

    vzeroupper

    sub rdx, rax
    bsf eax, r8d
    add rax, rdx

    ret

; .gofound:

;     bsf eax, r8d
;     add rax, 16
;     sub rax, rcx
;     ret

.found:

    vzeroupper

    bsf eax, r8d
    ret

.np:

    xor eax, eax
    ret

; 字符串长度还得是glibc的强啊
; 精简检查版本的glibc的avx2的strlen
kp_kana_avx2_strlen_fastcall_win64:
    test      rcx, rcx
    jz        .np
    vpxor xmm1,xmm1,xmm1
    mov       rax, rcx
    mov       rdx, rcx
    and       rdx, -32
    ; cmp       rdx, rcx
    sub       rcx, rdx
    je        .beforeavx
    vpcmpeqb  ymm0,ymm1,[rdx]
    vpmovmskb r8d, ymm0
    shr       r8d, cl
    test      r8d, r8d
    jnz       .found
    add       rdx, 32

; align 32
.beforeavx:
    ; test      rdx, 127
    test      dl,  127
    je        .avxloop
    vpcmpeqb ymm0, ymm1, [rdx]
    vpmovmskb r8d, ymm0
    test      r8d, r8d
    jnz       .end
    add       rdx, 32
    jmp       .beforeavx

    align 32
.avxloop:
    vmovdqa   ymm2, [rdx]
    vpminub ymm3, ymm2, [rdx+32]
    vmovdqa   ymm4, [rdx+64]
    vpminub ymm5, ymm4, [rdx+96]
    vpminub ymm0, ymm3, ymm5
    vpcmpeqb ymm0, ymm0, ymm1
    vpmovmskb r8d,  ymm0
    add       rdx,  128
    test      r8d,  r8d
    jz        .avxloop
    sub       rdx,  128
    ; jmp .avxfound
.avxfound:
    vpcmpeqb ymm2, ymm1, [rdx]
    vpcmpeqb ymm3, ymm1, [rdx+32]
    vpmovmskb r8d, ymm2
    vpmovmskb r9d, ymm3
    shl       r9,  32
    or        r8,  r9
    test      r8,  r8
    jnz       .end
    vpcmpeqb ymm4, ymm1, [rdx+64]
    vpcmpeqb ymm5, ymm1, [rdx+96]
    vpmovmskb r8d, ymm4
    vpmovmskb r9d, ymm5
    shl       r9,  32
    or        r8,  r9
    add       rdx, 64
.end:
    vzeroupper
    sub rdx, rax
    bsf rax, r8
    add rax, rdx
    ret
.found:
    vzeroupper
    bsf eax, r8d
    ret
.np:
    xor eax, eax
    ret

; kana_avx2_strlen旧版留档
; 现在重写成了主循环照抄glibc的精简版
; 注意：它没有打赢真正的glibc，只是打赢了旧版实现，新版慢大约13%到25%，在我的电脑上（2026年10月24日）

    ; sse2的strlen增强版爆改kana_avx2
    ; rcx = src
    ; 这里把吉祥物（没有图，我yy的）名字放上去吧
    ; kana必须是个美少女啊，以后找个人给我吉祥物画本子
    ; 叫卡娜还是咔钠呢我还不知道（2026年10月17日）
    ; 咔钠做到了！她做到了！
    ; 今天我光荣的宣布，她在L1里面领先glibc约9%，往后性能几乎一样
kp_legacy_kana_avx2_strlen_fastcall_win64:

    test rcx, rcx
    jz   .np

    vpxor xmm1,xmm1,xmm1
    ; pxor xmm1, xmm1
    mov rax, rcx

    mov rdx, rcx
    ; mov r9,  32

    and rdx, -32
    cmp rdx, rcx
    ; 我真的不理解一百万个初学者都会犯的错：以为test之后je，实际上并不是相等的意思

    je .beforeavx

    sub rcx, rdx

    ; vmovdqa   ymm0, [rdx]
    ; vpcmpeqb ymm0,ymm0,ymm1
    ; vpmovmskb r8d,  ymm0

    vmovdqa   ymm0, [rdx]
    vpcmpeqb  ymm0,ymm0, ymm1
    vpmovmskb r8d,  ymm0

    shr r8d, cl

    test r8d, r8d
    jnz  .found

    add rdx, 32

.beforeavx:

    ; vpxor xmm0,xmm0,xmm0

    ; rax = src

    test rdx, 127
    je   .avxloop

    vmovdqa ymm0, [rdx]
    vpcmpeqb ymm0,ymm0,ymm1
    ; pmovmskb r8d,  xmm0

    ; vptest ymm0,ymm0
    vpmovmskb r8d, ymm0

    test r8d, r8d
    jnz  .end

    ; add rdx, r9
    add rdx, 32

    jmp .beforeavx

.avxloop:

    vpcmpeqb ymm2, ymm1, [rdx]
    vpcmpeqb ymm3, ymm1, [rdx+32]
    
    ; vpmovmskb r8d, ymm2
    ; vpmovmskb r9d, ymm3
    
    ; shl r9, 32
    ; or  r8, r9
    ; mov r9, r8

    vpcmpeqb ymm4, ymm1, [rdx+64]
    vpcmpeqb ymm5, ymm1, [rdx+96]

    ; vpmovmskb r10d, ymm4
    ; vpmovmskb r11d, ymm5


    ; shl r11, 32
    ; or  r10, r11
    ; or  r8,  r9
    ; mov r11, r10

    ; test r8, r8
    ; jnz  .avxfound

    ; test r10, r10
    ; jnz  .backward

    ; or   r8, r10
    ; test r8, r8

    vpor ymm0,ymm2,ymm3
    vpor ymm1,ymm4,ymm5
    vpor ymm0,ymm1,ymm0

    vpxor xmm1,xmm1,xmm1
    vptest ymm0, ymm0

    jnz .avxfound

    add rdx, 128
    jmp .avxloop

; .backward:

;     add rdx, 64
;     mov r8d, r10d

.avxfound:

    vpmovmskb r8d, ymm2
    vpmovmskb r9d, ymm3

    shl r9, 32
    or  r8, r9

    test r8, r8
    jnz  .end

    vpmovmskb r8d, ymm4
    vpmovmskb r9d, ymm5

    add rdx, 64
    shl r9,  32
    or  r8,  r9

.end:

    vzeroupper

    sub rdx, rax
    bsf rax, r8
    add rax, rdx

    ret

; .gofound:

;     bsf eax, r8d
;     add rax, 16
;     sub rax, rcx
;     ret

.found:

    vzeroupper

    bsf eax, r8d
    ret

.np:

    xor eax, eax
    ret

; 最后一个函数，返回rax 的值
kp_lgprax_fastcall_win64:
    ret







































































;   注意：  代码段结束（我真服了这nasm没有结束标志老是搞错）

WARNING_SIGN:

section kpstdlib

A_UNAVAILABLE_SIGN:

ksignlabel:
; KUSSA(KUSSA_LTSC)
    jmp ksignlabel
    db 'KUSSA_LTSC'



; 我要说的：

    ; KUSSA\KUSSA_LTSC\KUSSA-LTSC均为作者名字
    ; 来自作者的中文网名：枯飒、枯渢霂颯
    ; 枯渢霂飒原来是形容秋天的意思，没有任何特殊含义

; 喜怒哀樂

;来自另一个项目的内容：

        ;“我们做了个艰难的决定”：

            ;自从2026年9月6日起，这个教学demo不再遵循GPL协议，改用KUDOS
            ;原来已经用GPL协议发布的版本不受影响
            ;因为要使用闭源库或者是源码可见的库，不符合GPL要求

        ;2026年9月6日

    ;你必须要知道的：

        ;用的不是开源许可证，只是源码可见
        ;如果你是学生并且进行与工作无关的学习汇编出于爱好的话可以随便研究学习
        ;这个代码是免费的，不要拿去卖钱
        ;如果你付费获得的话，说明你被骗了一点点钱
        ;免费链接：https://github.com/KUSSA-LTSC/KUDOS-kpstdlib/

    ; 2026年9月11日

;接下来是这个文件的：

; 你必须要知道的：

    ; 这个库用的不是开源许可证，只是源码可见。
    ; 这不是 OSI 开源许可证。
    ;
    ; 这个代码是免费的，不要拿去卖钱。
    ; 如果你付费获得的话，说明你被骗了。
    ; 免费链接：https://github.com/KUSSA-LTSC/KUDOS-kpstdlib/
    ;
    ; 个人可以出于爱好、私人、非商业目的学习汇编。
    ; 学生可以学习，但仅限个人私人学习，或符合许可证定义的
    ; “允许的教育用途”：主流在线平台公开免费课程。
    ;
    ; 禁止把源代码、修改版、二进制文件分享给朋友、同学、同事、
    ; 学生、其他部门、子公司或任何第三方。
    ; 研究合作、同行评审、论文发表按许可证第 1.4 条执行。
    ;
    ; 配置文件可以公开，但不能包含源代码、脚本、二进制、
    ; 可执行逻辑或任何能重构软件的材料。
    ;
    ; 商业使用、营利实体使用、评估、测试、捆绑、AI 训练，
    ; 全部需要项目所有者（也就是我）事先纸质书面同意。

    ; 2026年9月12日（最后修改于2026年10月10日）

;以上，到此为止，以下，杂七杂八，注意，我习惯先写完内容，再注上时间，你也可以发现“今天是国庆节”的日期标注在它下面。

    ; 我去了我要累死了啊

; 2026年9月13日

    ; 高中是地狱吗？今天可是918记难日

; 2026年9月18日

    ; 中秋快乐
    ; 快乐个屁，共度作业
    ; 那个臃肿的filetime_to_realtime我迟早给它重写

    ; 我真的是累死了要
    ; 这臃肿的东西还有一堆没搞
    ; 甚至还有一堆指令集

    ; 技术上有一堆技术债
    ; 功能上有一堆未完成
    ; 注释也还差了一大大堆，AI写出来的注释就是狗屎，不像人写的

    ; 还是广井菊里我最喜欢的一个

; 2026年9月24日

    ; 人老了真是不中用了，今天就写了02个函数
    ; 九月的最后一天啊
    ; 作业咋能当凳子坐了啊

; 2026年9月30日

    ; 今天是10月01日国庆

    ; 在这个幸福的日子里，我诚心祝祖国生日快乐。
    ; 在這個幸福的日子裡，我誠心祝祖國生日快樂。

    ; 今天写了很多吧，比如avx2版本的strlen

    ; 代码破2000行了，但是大部分都是注释，O(∩_∩)O哈哈~
    ; 对对对，现在破3000行了（2026年10月4日）

; 2026年10月1日

    ; 我讨厌字符串格式化
    ; 真的服了这烦人玩意
    ; 作业啊，我写不完啊

; 2026年10月2日

    ; 补充了一些注释，并且因为身体不适不想写作业

; 2026年10月3日

    ; 重大更新：我把filetime_to_realtime坨狗屎重写啦（好耶），复制了两个函数并且赋予了全新的名字
    ; 但是我只重写了计算部分，并且改变了部分行为，所以我给了这重制函数一个新的标号
    ; 修复了许多未知问题，有些老函数加上空指针检查

; 2026年10月4日

    ; 今天写了什么我不知道，总之很烦
    ; 补充了单位一的注释，随后又新造了单位二十的屎山
    ; 修复一些重大漏洞，更改部分函数行为

; 2026年10月5日

    ; 没有大型更新，SSE2版本的strcpy延伸AVX2版本分支，但是性能可能还不如SSE2版本
    ; 改进了部分函数，修改和补充了一点注释，评估了mmx寄存器的利弊，目前还没有启用，很可能在下一个复杂控制流程并且有条件PUSH的函数中用来备份寄存器
    ; 国庆就要结束，这个文件也是差不多要有4000行了，但是代码有没1500行都是个问题，明天不会有更新了基本，明天就要回学习
    ; 新坑没开成，很可能考虑用C写后面的程序，汇编的控制流程太差，虽然我觉得Jcc比if、while、do之类的好用多了，但是汇编传参太麻烦，而且没有表达式，不是难写，是费时间
    ; 注释欠着吧，没空补

; 2026年10月6日

    ; 我去坑死我哩，一个bug害我dbg看3天
    ; 可恶的位移命令cl=0时候居然不会更新标志位
    ; 3天啊，新功能大部分砍掉了
    ; 就是那可恶的simd(SSE2,AVX2)的strlen在这么小的地方扑街啦
    ; 要回学校了，呜呜呜呜呜~

; 2026年10月7日

    ; 日志功能就留到两万年后吧，真不急
    ; 现在的话可能最主要的就是小修小补，挺忙的
    ; 我应该把更多心思放学习上，或者不，在学校待的够久了，回到家就啥也不想学
    ; 至于更新日志，我也在考虑要不要写
    ; 这份文件有没泄露什么隐私，或者版权内容呢，我也很好奇
    ; 如果有的话，我在得知后会尽快删除的
    ; 注释，对，我可以慢慢补充，现在可能很长一段时间不会写新功能
    ; 水分的话，挺多的，这4000行的东西里面绿色的（注释）一大片
    ; 取消导出了部分老函数，但是没有改变行为，如果需要的话，重新global就好
    ; 目前我没有维护任何头文件，我自己测试用的也是让AI写的
    ; 如果用头文件的话，推荐改一个短的别名，到时候名字变了，把别名的对象一起改了就行，代码不用动
    ; 接下来的话，可能会记录一些比较重要的更新记录
    ; 但是我绝对不会写特别详细的，没必要，我也懒得
    ; 如果需要使用的话，务必充分测试
    ; 目前我只能保证合法参数没有问题，当然也不能保证，那天的strlen就把我坑惨啦
    ; 新增了结尾版本的stredy，我叫它strddy
    ; 调整了排版，让文件更好读

; 2026年10月10日

    ; 新增了一部分技术注释
    ; 新增了一部分警告和提示
    ; 针对AI和.c代码和.h头文件优化了注释，并且写上了一些我认为十分重要的提醒
    ; 修复了一些未知问题
    ; 我真的懒得写更新了什么我自己也记不住
    ; 今天吃了好大一盆三文鱼喔，好几斤呢，爽到不行
    ; 想到学校饭堂那死贵的大号泡面我就难受，还有那外卖不如的预制菜
    ; 还是六块钱的桂林米粉爽，一大份还送豆浆，有骨头汤，一块钱就能加上一两粉
    ; 学校的食堂真是老牧师开的吧，粉不够吃，加粉没有就只能加面了，结果就那**云吞面跟**一样还要5块钱
    ; 对了，学校早餐的**云吞面也是5块钱，纯素面，啥都没有，就两片生菜，吃**呢
    ; 真的是老牧师，还有某些学生家长我真不理解，乱举报
    ; 什么叫不给学校统一订购校服啊，现在**你们满意了吧
    ; 自己买也是一样贵，还要跑东跑西的，还不一定买得到，天天缺货
    ; 真就以为学校订购就贪你的啦，现在自己造出来的屎让大家一起吃你们**
    ; Playing:《蒸気火鸡の塑料爱》
    ; 不写了不写了，去看我的波奇酱
    ; 算了算了再写一点点注释吧

; 2026年10月11日

    ; 加了个作者名字的声明
    ; 今天学校饭堂又是勾石吃，我真的服了，22块钱买回来一个不知道冰柜里面冻了多久的鸡扒饭，那米饭干得不行，煲仔饭都没它干，一口下去从清朝嚼到现在
    ; 我在考虑要不要移除有关学校的内容
    ; Playing:《Meet_Me_Half_Way》
    ; 修复了一些未知问题
    ; 新增了几个函数
    ; 又双叒叕写了两个strlen
    ; 不过我真正想要的东西还没做
    ; Playing:《青春コンプレックス》-結束バンド_-BTR-S_FLAC
    ; かき鳴らせ 交わるカルテット 革命を 成し遂げてみたいな
    ; 打ち鳴らせ 嘆きのフォルテ どうしよう？ 超奔放凶暴な本性を

; 2026年10月16日

    ; 终于开始封装窗口函数
    ; 加了个注册窗口类迷你版
    ; 加了点别的函数
    ; 现在好像有10个strlen
    ; 修复了一些未知问题
    ; 代码突破5300行啦
    ; 写了个最小的注册窗口类模板
    ; 修复了一些已知问题，并且在无人知晓的地方新增了一些未知的问题
    ; Playing：《月並みに輝け》-結束バンド_-BTR-S_FLAC

        ; 天才だって信じてた　バカみたいだ
        ; 小さな自信　溢れ落ちて割れた
        ; 偶然がなかったなら　わたしはまだ
        ; 孤独感と手を繋ぎ踊っていたかな
        
        ; いいな　いいなと　欲しがってたのに
        ; 夢は遠くて　現実ばっかで
        ; まだだ　まだだ　まだ足りないんだ
        ; 誰の胸にも届かない
        
        ; 一生存在証明　永遠（トワ）を超えていけ
        ; ちくしょう！どうやったって時は止まらない
        ; 間に合うかな　見知らぬ世界の果て
        ; いつか　どうか
        ; 秒速340mを超えていけ
        ; 誰も聞いたことない旋律は鳴り止まない
        ; 変われなくても　代わりはいないから
        ; 鏡を閉じて
        ; 革命寸前の未来を睨んだ
        
        ; 天才だって信じてた　気付かされた
        ; 違う音、呼吸重ね合わせ負けた
        ; 必然だって信じたい　わたしはもう
        ; 戻れないよ　無知で無敵だったヒーロー
        
        ; どうする？どうしよう？問いかけてみる
        ; わたしの中の　わたしが叫ぶ
        ; 「君は　君だ　誰かと同じ
        ; 未来なんて欲しくないでしょ」
        
        ; 一生全身全霊　限界を超えていけ
        ; 何回間違えたって　指を止めるなよ
        ; 叶わなくても　叶えたいと願って
        ; 奏で続ける
        ; 敗北宣言の未来を進んだ
        
        ; 「一生才能凡庸　天才じゃないからさ
        ; 何にもない何にもできない」なんて言い訳
        ; したくはないから　何度も挑んでやる
        ; ついてこいよ
        ; 秒速340mを超えていけ
        ; 誰も聞いたことない旋律は鳴り止まない
        ; 変われなくても　代わりはいないから
        ; 鏡を閉じて
        ; 革命寸前の未来だなんて
        ; 紛れもなく確かな希望だ
        
        ; 天才だって信じてた　それでもまだ

    ; 你还别说这波奇酱（其实是樋口愛）写的词是真牛逼
    ; 窗口实在是太复杂啦，注册窗口类和创建都快搞死我咯
    ; Playing：《冬の花》-AI东雪莲
    ; 沉迷电脑，导致了strlen革命，kana_avx2版本赢了gblic的！
    ; 我的天啊我都不知道写了多少个strlen

; 2026年10月17日

    ; 独立开源了kana_avx2_strlen
    ; 又要回学校了，但是我的作业只写了一点
    ; Playing：《我本将心向明月DJ》-AI東_雪蓮

    ; 修复了一些已知问题
    ; 修复了一些未知问题
    ; 优化了kana_avx2_strlen的性能，再次提升不到3%

; 2026年10月18日

    ; 今天学校校运会，我引体向上做了整整29个，手掌直接废掉了，爆皮
    ; 痛死我了我去，本来不是特别痛的，那个双氧水搞得我好像触电一样整个手掌都烧起来
    ; 还有，今天是kana_avx2_strlen的死日，虽然没有打赢，也是一次尝试吧
    ; 经验全部用来优化检查部分了，不过目前对齐部分还是慢一点
    ; 学汇编两个月了，结果还没啥反响，也是，台下十年功
    ; 小项目就是，每次都好像是大更新一样，实际上啥都不是

; 2026年10月24日

    ; 最后一个函数lgprax，只有一行ret，纪念这个库的终点。
    ; 我也不知道我写代码是为了什么啊，我其实更喜欢研究CPU的电路。
    ; 但是我的数学和物理什么的知识还是过于缺乏。
    ; 而且我现在学习也比较忙，我现在觉得我可以拿出来更多时间看番。
    ; 毕竟8年前到现在，看过的动漫也没有多少，还特别喜欢反复看。
    ; 总之，这个库的使命结束啦，明天它就会封上，我打算重写。
    ; 十月份的最后一天，它会从头开始，并且完全转变开发理念。
    ; 话说这段文字可能是为数不多有句号结尾的。
    ; 开源对我来讲其实没啥意义。
    ; 它还能用很久，会被迁移的。

; 2026年10月30日

    ; 神秘更新，给u8wc加上三行注释，维护用，移植到新库里了，我也没想到今天居然还有更新啊

; 2026年11月29日

;到底了，就这么多~