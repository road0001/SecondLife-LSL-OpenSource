/*
Name: Menu
Author: JMRY
Description: A better menu management system, use link_message to operate menus.

***更新记录***
- 1.4 20261222
    - 加入新的语言反查机制。
    - 优化内存占用。
    - 修复语言文本中开关标识不生效的bug。

- 1.3.2 20261216
    - 加入内存检测功能。
    - 修复菜单内容较多时，有可能崩溃的bug。

- 1.3.1 20261204
    - 加入获取菜单就绪状态功能。

- 1.3 20260811
    - 加入选项式菜单功能（菜单描述中显示条目，数字按钮选择）。
    - 优化部分函数逻辑算法。
    - 优化内存占用。

- 1.2.1 20260419
    - 加入\NL不进行语言匹配功能。

- 1.2 20260402
    - 去除按钮文字超长裁剪机制getMenuButtonStr。
    - 重构菜单消息传递逻辑。
    - 优化内存占用。

- 1.1.22 20260324
    - 调整菜单生成算法，当当菜单项数为10~11时，显示在单页。

- 1.1.21 20260311
    - 优化性能和内存占用。
    - 优化输出文本内容的逻辑，当目标UUID为空时，使用llMessageLinked传递的user。

- 1.1.20 20260228
    - 修复菜单按钮点击无反应的bug。

- 1.1.19 20260211
    - 优化清空菜单的逻辑。

- 1.1.18 20260203
    - 优化菜单关闭和超时的逻辑。

- 1.1.17 20260130
    - 优化菜单处理的性能。

- 1.1.16 20260128
    - 优化内存占用。

- 1.1.15 20260119
    - 修复语言系统回调判定错误的bug。

- 1.1.14 20260111
    - 修复重新注册菜单时，页面数据被覆盖的bug。

- 1.1.13 20260108
    - 加入按当前语言输出指定内容功能。

- 1.1.12 20251122
    - 优化菜单注册列表长度判断算法。

- 1.1.11 20251120
    - 修复菜单监听频道随机数错误的bug。

- 1.1.10 20251119
    - 优化菜单生成算法，修复菜单名超长报错的bug。
    - 修复文本中包含TRUE、FALSE开关的符号时，显示错误的bug。

- 1.1.9 20251115
    - 修复当上级菜单名与新菜单名同名时，无法正常打开此菜单的bug。

- 1.1.8 20251113
    - 修复多个菜单索引错误的bug。
    - 修复开关按钮失效的bug。
    - 修复反查语言Key带LAN_前缀的bug。

- 1.1.7 20250826
    - 优化菜单性能和内存占用。
    - 修复菜单报错的bug。

- 1.1.6 20250825
    - 修复菜单报错的bug。

- 1.1.5 20250806
    - 优化菜单性能和内存占用。

- 1.1.4 20250702
    - 修复报错的bug。

- 1.1.3 20250701
    - 加入多级菜单翻页记忆功能。

- 1.1.2 20250627
    - 调整语言系统算法，当语言系统不存在时，跳过语言功能。

- 1.1.1 20250626
    - 修复菜单系统报错的bug。
    - 修复页数会多次显示的bug。

- 1.1 20250625
    - 加入菜单页数显示。
    - 分离语言处理功能，使用LinkSetData处理语言。
    - 修复使用过简易菜单后，正常菜单失效的bug。

- 1.0.14 20250618
    - 优化菜单端口，现在只会随机生成一次端口号。
    - 修复菜单按钮文字超长而报错的bug。
    - 修复部分情况下，菜单监听失效的bug。
    
- 1.0.13 20250122
    - 加入语言变量拼接嵌套。
    - 加入获取所有语言数据接口。
    - 加入拼接变量显示开关功能。
    - 优化按钮开关状态显示算法。
    - 调整语言变量拼接字符。

- 1.0.12 20250115
    - 合并菜单、简易菜单、输入框功能函数。
    - 去除不必要的函数以节省内存。

- 1.0.11 20250114
    - 修复修改配置文件时重置脚本的bug。

- 1.0.10 20250113
    - 优化内存占用。

- 1.0.9 20250112
    - 修复页数计算错误的bug。
    - 修复comfirm菜单会报错的bug。

- 1.0.8 20250109
    - 调整语言文本拼接变量格式（%%→%%;）。

- 1.0.7 20250108
    - 为菜单功能添加消息识别ID。

- 1.0.6 20250103
    - 优化语言载入逻辑。

- 1.0.5 20250102
    - 加入简易菜单和输入框功能。

- 1.0.4 20241228
    - 修复bugs。

- 1.0.3 20241227
    - 优化菜单和MessageLinked处理逻辑。
    - 优化变量拼接功能，变量可再匹配一次语言。

- 1.0.2 20241224
    - 加入批量执行菜单指令并批量返回结果功能。
    - 加入获取拼接变量的语言文本功能。
    - 加入语言中自定义开关样式功能。
    - 修复result类型错误的bug。

- 1.0.1 20241223
    - 添加获取菜单语言文本功能（正查、反查）。
    - 提升菜单性能。
    
- 1.0 20241221
    - 完成菜单功能（需要测试）。
    - 修复部分bugs。

- 1.0 20241121
    - 加入多语言功能。
    - 加入执行菜单时不重置页数功能（用于重新显示菜单当前页）。

- 1.0 20241115
    - 完成菜单管理功能。
***更新记录***
*/

/*
TODO:
- 内存和性能优化
*/

/*
基础功能依赖函数
*/
string trim(string t){
    integer i;
    // list boolList=llParseStringKeepNulls(boolStrList,["|"],[""]);
    for(i=0; i<llGetListLength(boolList); i++){
        t=llReplaceSubString(t,llList2String(boolList, i)+" ", "", 0);
    }
    return llStringTrim(t, STRING_TRIM);
}

// list strSplit(string m, string sp){
//     list pl=llParseStringKeepNulls(m,[sp],[""]);
//     list temp=[];
//     integer i;
//     for(i=0; i<llGetListLength(pl); i++){
//         temp+=[trim(llList2String(pl, i))];
//     }
//     return temp;
// }

/*
菜单多语言通用方法。
设置语言（文字KEY，文字值），返回：当前语言的KEY对应文字
获取语言（文字KEY），返回：当前语言的KEY对应文字
*/
integer hasLanguage=FALSE;
// initLanguage(){
//     hasLanguage=FALSE;
//     llMessageLinked(LINK_SET, LAN_MSG_NUM, "LANGUAGE.INIT", llGetOwner()); // 得到语言系统初始化确认时，将hasLanguage置为TRUE。
// }

// string lanLinkHeader="LAN_";
string getLanguage(string k){
    if(!hasLanguage){
        return llReplaceSubString(k, "\\NL", "", 0);
    }
    if(llGetSubString(k, 0, 2)=="\\NL"){
		return llReplaceSubString(k, "\\NL", "", 0);
	}
    k=llReplaceSubString(llReplaceSubString(k,"\\n","\n",0),"\n","\\n",0); // 替换换行符\n。将转义的\\n替换回去再替换
    string curVal=llLinksetDataRead("LAN_"+k);
    if(curVal){
        return llReplaceSubString(curVal,"\\n","\n",0);
    }else{
        return llReplaceSubString(k,"\\n","\n",0);
    }
}

string getLanguageKey(string v){
    if(!hasLanguage){
        return v;
    }
    integer curIndex;
    if(llGetListLength(showMenuKeyVal)>0){
        curIndex=llListFindList(showMenuKeyVal, ["_VAL_"+v]);
        if(~curIndex){
            return llList2String(showMenuKeyVal, curIndex-1);
        }
    }
    // else{
    //     curIndex=0;
    //     integer pageLimit=50;
    //     list lanKeyList;
    //     while(TRUE){
    //         lanKeyList=llLinksetDataListKeys(curIndex, pageLimit);
    //         if(lanKeyList==[]){
    //             return v;
    //         }
    //         integer i;
    //         for(i=0; i<llGetListLength(lanKeyList); i++){
    //             string curKey=llList2String(lanKeyList, i);
    //             if(llSubStringIndex(curKey, "LAN_")==0){
    //                 string curVal=llLinksetDataRead(curKey);
    //                 if(curVal==v){
    //                     return llReplaceSubString(curKey, "LAN_", "", 0);
    //                 }
    //             }
    //         }
    //         curIndex+=pageLimit;
    //     }
    // }
    return v;
}

string getLanguageVar(string k){ // 拼接字符串方法，用于首尾拼接变量等内容。格式：Text text %1% %2%.%%var1;var2
    list ksp=llParseStringKeepNulls(k, ["%%;"], [""]); // ["Text text %1% %2%.", "var1;var2"]
    string text=getLanguage(trim(llList2String(ksp, 0)));
    list var=llParseStringKeepNulls(llList2String(ksp, 1), [";"], [""]); // ["var1", "var2"]
    // list var=strSplit(llList2String(ksp, 1), ";"); // ["var1", "var2"]
    integer i;
    for(i=0; i<llGetListLength(var); i++){
        integer vi=i+1;
        text=llReplaceSubString(text, "%"+(string)vi+"%", getLanguage(llList2String(var, i)), 0);
        text=llReplaceSubString(text, "%b"+(string)vi+"%", getLanguageBool("["+llList2String(var, i)+"]"), 0);
    }
    return text;
}

// string defaultBoolStrList="◇|◆";
list boolList;
// string boolStrList=defaultBoolStrList;
string getLanguageBool(string k){ // 拼接字符串方法之开关，根据传入字符串来判断开关并显示。格式：[0/1]BUTTON_NAME，返回：◇ 按钮名 / ◆ 按钮名
    //return getLanguageVar(k, LVPOS_BEFORE, llList2String(boolStrList,bool));
    // list boolList=msg2List(boolStrList);
    if(llGetListLength(boolList)<=0){
        boolList=["◇", "◆"];
        // boolList=strSplit("◇|◆", "|");
    }
    integer bool=FALSE;
    if(~llSubStringIndex(k, "[1]")){
        bool=TRUE;
    }else if(~llSubStringIndex(k, "[0]")){
        bool=FALSE;
    }else{
        bool=-1;
    }
    if(~bool){
        return llList2String(boolList, bool) + " " + getLanguage(llReplaceSubString(llReplaceSubString(k, "[1]", "", 0), "[0]", "", 0));
    }else{
        return getLanguage(k);
    }
}

// integer applyLanguage(){
//     string switchStr=getLanguage("ButtonSwitch"); // 更改开关样式。格式：关|开
//     if(switchStr=="ButtonSwitch"){ // 如果返回的是buttonSwitch（即不存在此字段，则应用默认样式）
//         boolList=strSplit(defaultBoolStrList, "|");
//         // boolStrList=defaultBoolStrList;
//     }else{
//         boolList=strSplit(switchStr, "|");
//         // boolStrList=switchStr;
//     }
//     return TRUE;
// }

/*
注册菜单通用方法。
参数：菜单名，菜单文字，菜单按钮表，父级菜单名（顶层菜单用空字符串）
*/
string parentHeader="P::";
list menuRegistList=[]; // mname, mtext, mlist, mparent, mtype, mpage。由于list里不能嵌套list，因此mlist保持字符串原形
integer menuRegistLength=6;
integer findMenu(string mname){
    integer menuIndex=llListFindList(menuRegistList, [mname]);
    if(menuIndex%menuRegistLength==0){
        return menuIndex;
    }else{
        return -1;
    }
}
integer registMenu(string mname, string mtext, string mlist, string mparent, integer mtype){
    integer menuIndex=findMenu(mname);
    if(mtext!="MENU.REMOVE"){
        // string menuItem=list2Data(mlist);
        if(~menuIndex){ // 菜单名存在时，覆盖 ~menuIndex等价于menuIndex!=-1，速度更快
            menuRegistList = llListReplaceList(menuRegistList, [mtext, mlist, parentHeader+mparent, mtype], menuIndex+1, menuIndex+menuRegistLength-2); // 此处更新的list长度比正常短一个，此位置是翻页的保留位，不覆盖
        }else{ // 菜单名不存在时，插入
            menuRegistList+=[mname, mtext, mlist, parentHeader+mparent, mtype, 1];
        }
        return TRUE;
    }else{
        if(~menuIndex){
            menuRegistList=llDeleteSubList(menuRegistList, menuIndex, menuIndex+menuRegistLength-1);
            return TRUE;
        }else{
            return FALSE;
        }
    }
}

// integer removeMenu(string mname){
//     // setShowMenuPageList(mname,-1);
//     integer menuIndex=findMenu(mname);
//     if(~menuIndex){
//         menuRegistList=llDeleteSubList(menuRegistList, menuIndex, menuIndex+menuRegistLength-1);
//         return TRUE;
//     }else{
//         return FALSE;
//     }
// }

integer executeMenu(string mname, integer reset, key user){
    if(mname==""){
        mname=llList2String(showMenuData,0);
    }
    mname=llReplaceSubString(mname, parentHeader, "", 0);
    integer menuIndex=findMenu(mname);
    if(~menuIndex){
        if(reset>0){ // reset=FALSE用于reshow菜单
            showMenuPage=reset; // 执行菜单时，重置页数
            setShowMenuPageList(mname, reset);
        }else{
            // showMenuPage=getShowMenuPageList(mname);
            showMenuPage=llList2Integer(menuRegistList, findMenu(mname)+menuRegistLength-1);
            if(!~showMenuPage){
                showMenuPage=1;
                setShowMenuPageList(mname, showMenuPage);
            }
        }
        // showMenuName, showMenuText, showMenuListStr, showMenuParent, showMenuType, showMenuUser
        showMenu(mname, llList2String(menuRegistList, menuIndex+1), llList2String(menuRegistList, menuIndex+2), llList2String(menuRegistList, menuIndex+3), llList2Integer(menuRegistList, menuIndex+4), user); // menuType必须传TRUE，不然会回到原生菜单
        return TRUE;
    }else{
        return FALSE;
    }
}

// list showMenuPageList=[];
integer setShowMenuPageList(string mname, integer mpage){
    integer menuIndex=findMenu(mname);
    if(~menuIndex){
        menuRegistList=llListReplaceList(menuRegistList, [mpage], menuIndex+menuRegistLength-1, menuIndex+menuRegistLength-1); // 页数大于0时，修改
        return mpage;
    }else{
        return -1;
    }
}

// integer getShowMenuPageList(string mname){
//     integer menuIndex=findMenu(mname);
//     if(~menuIndex){
//         return llList2Integer(menuRegistList, menuIndex+menuRegistLength-1);
//     }else{
//         return -1;
//     }
// }

// string getMenuButtonStr(string s){
//     return llGetSubString(getLanguageBool(s), 0, 23);
// }
/*
显示菜单通用方法。
参数：菜单名（用于重显示菜单），菜单文字，菜单按钮表，用户
自动重排：传入菜单按从上到下顺序，显示菜单按从下到上顺序，因此进行重排
*/
integer menuListenHandle;
integer menuChannel=-1;
list pageBu=["←","→","BACK","CLOSE"]; // 上一页，下一页，返回，关闭的文本
// string pageBuStr="←|→|BACK|CLOSE"; // 上一页，下一页，返回，关闭的文本
list showMenuData=["", "", "", "", TRUE, NULL_KEY]; // showMenuName, showMenuText, showMenuListStr, showMenuParent, showMenuType, showMenuUser
list showMenuKeyVal=[];
integer showMenuPage=1;
integer showMenu(string mname, string mtext, string mlist, string mparent, integer mtype, key user){
    showMenuData=[mname, mtext, mlist, mparent, mtype, user];
    llListenRemove(menuListenHandle);
    llSetTimerEvent(0);
    if(mname==""){
        return FALSE;
    }
    if(!~menuChannel){
        menuChannel=-100000 - (integer)llFrand(900000.0);
        // menuChannel=(integer)(llFrand(-1000000000.0) - 1000000000.0);
    }
    menuListenHandle=llListen(menuChannel, "", user, "");

    string showMenuTextInner=getLanguageVar(mtext);
    // showMenuType>0时为菜单，小于等于0时为输入框
    if(mtype>0){
        // 初始化菜单列表，根据页数载入9个
        list menuItems=[];
        // 正常菜单，处理翻页情况
        if(mtype==1 || mtype==2){
            list showMenuList=llParseStringKeepNulls(mlist, [";"], [""]);
            // list showMenuList=strSplit(mlist, ";");
            // 计算总页数（向上取整）和偏移数（从0开始计算（0~8，9~17……）
            integer buttonsPerPage=9;
            integer totalPages=llCeil((float)llGetListLength(showMenuList) / (float)buttonsPerPage); // 向上取整，需要将数值转换成float再算

            //llOwnerSay("Total page: "+(string)totalPages+" CurPage: "+(string)showMenuPage+" Items: "+(string)llGetListLength(showMenuList)+" Calc: "+(string)(llGetListLength(showMenuList) / buttonsPerPage + 1));

            integer offset=(showMenuPage - 1) * buttonsPerPage;
            // 生成翻页和返回按钮
            string prev=" ";
            string next=" ";
            string back=" ";
            // list pageBu=msg2List(pageBuStr);
            if(showMenuPage>1){
                prev=llList2String(pageBu,0);
            }
            if(showMenuPage<totalPages){
                next=llList2String(pageBu,1);
            }
            if(mparent!="" && mparent!=parentHeader){
                back=llList2String(pageBu,2);
            }else{
                back=llList2String(pageBu,3);
            }

            // 按钮数量为10~11时，限制在一页内
            if(mtype==1 && llGetListLength(showMenuList)>=buttonsPerPage+1 && llGetListLength(showMenuList)<=buttonsPerPage+2){
                prev=llList2String(showMenuList, buttonsPerPage);
                next=llList2String(showMenuList, buttonsPerPage+1);
                totalPages=1;
                if(prev==""){
                    prev=" ";
                }
                if(next==""){
                    next=" ";
                }
            }

            if(hasLanguage){
                showMenuKeyVal=[prev, "_VAL_"+getLanguageBool(prev), back, "_VAL_"+getLanguageBool(back), next, "_VAL_"+getLanguageBool(next)];
            }else{
                showMenuKeyVal=[];
            }
            
            integer i;
            for(i=0; i<buttonsPerPage; i++){
                string curMenu=llList2String(showMenuList,i+offset);
                if(curMenu!=""){
                    // 普通菜单的处理
                    if(mtype==1){
                        menuItems+=curMenu;
                        if(hasLanguage){
                            showMenuKeyVal+=[llReplaceSubString(llReplaceSubString(curMenu, "[0]", "", 0), "[1]", "", 0), "_VAL_"+trim(getLanguageBool(curMenu))]; // 使用反查列表代替语言反查
                        }
                    }
                    // 选项式菜单的处理
                    else if(mtype==2){
                        showMenuTextInner+="\n"+(string)(i+offset+1)+". "+getLanguageBool(curMenu);
                        if(~llSubStringIndex(curMenu,"[1]")){
                            menuItems+=[getLanguageBool("\\NL[1]"+(string)(i+offset+1))]; // 纯数字按钮，不得匹配语言
                        }else if(~llSubStringIndex(curMenu,"[0]")){
                            menuItems+=[getLanguageBool("\\NL[0]"+(string)(i+offset+1))]; // 纯数字按钮，不得匹配语言
                        }else{
                            menuItems+=["\\NL"+(string)(i+offset+1)]; // 纯数字按钮，不得匹配语言
                        }
                    }
                }else{
                    menuItems+=[" "]; // 对于超出索引的部分，返回空字符串，但在对话框中需要加一个空格
                }
            }

            // 有多页时，描述中显示页数
            if(totalPages>1){
                showMenuTextInner=showMenuTextInner+"\n"+(string)showMenuPage+" / "+(string)totalPages;
            }

            // 根据菜单按钮规则重新排序并添加翻页和返回按钮
            menuItems=[
                getLanguageBool(prev), getLanguageBool(back), getLanguageBool(next), // 第四行
                getLanguageBool(llList2String(menuItems,6)), getLanguageBool(llList2String(menuItems,7)), getLanguageBool(llList2String(menuItems,8)), // 第三行
                getLanguageBool(llList2String(menuItems,3)), getLanguageBool(llList2String(menuItems,4)), getLanguageBool(llList2String(menuItems,5)), // 第二行
                getLanguageBool(llList2String(menuItems,0)), getLanguageBool(llList2String(menuItems,1)), getLanguageBool(llList2String(menuItems,2))  // 第一行
            ];
            // for(i=0; i<llGetListLength(menuItems); i++){ // 截断菜单按钮长度，防止超长
            //     llListReplaceList(menuItems, [llGetSubString(llList2String(menuItems, i), 0, 23)], i, i);
            // }
        }
        // 简易菜单，只处理按钮的语言
        else if(mtype==3){
            menuItems=llParseStringKeepNulls(mlist, [";"], [""]);
            // menuItems=strSplit(mlist, ";");
            integer menuCount=llGetListLength(menuItems);
            if(menuCount==1 && llList2String(menuItems,0)==""){
                menuItems=["OK"];
            }
            integer i;
            for(i=0; i<menuCount; i++){
                showMenuKeyVal+=[llReplaceSubString(llReplaceSubString(llList2String(menuItems, i), "[0]", "", 0), "[1]", "", 0), "_VAL_"+getLanguageBool(llList2String(menuItems, i))];
                menuItems=llListReplaceList(menuItems,[getLanguageBool(llList2String(menuItems, i))], i, i);
            }
        }
        llDialog(user, showMenuTextInner, menuItems, menuChannel);
    }else{
        llTextBox(user, showMenuTextInner, menuChannel);
    }
    llSetTimerEvent(60);
    return TRUE;
}

integer MENU_MSG_NUM=1000;
integer LAN_MSG_NUM=1003;
default{
    state_entry(){
        hasLanguage=FALSE;
        llMessageLinked(LINK_SET, LAN_MSG_NUM, "LANGUAGE.INIT", llGetOwner()); // 得到语言系统初始化确认时，将hasLanguage置为TRUE。
    }
    changed(integer change){
        if(change & CHANGED_OWNER){
            llResetScript();
        }
        if(change & CHANGED_INVENTORY){
            llSleep(1);
            llResetScript();
            // hasLanguage=FALSE;
            // llMessageLinked(LINK_SET, LAN_MSG_NUM, "LANGUAGE.INIT", llGetOwner()); // 得到语言系统初始化确认时，将hasLanguage置为TRUE。
        }
    }

    listen(integer channel, string name, key user, string message){
        if(channel==menuChannel){ // 监听菜单按钮并调用相关函数
            // showMenuHandle(message, user);
            // list pageBu=msg2List(pageBuStr);
            string showMenuName=llList2String(showMenuData,0);
            integer showMenuType=llList2Integer(showMenuData,4);
            if(showMenuType>0 && message == " "){
                // showMenu(showMenuName, showMenuText, showMenuListStr, showMenuParent, showMenuType, user);
                showMenu(showMenuName, llList2String(showMenuData,1), llList2String(showMenuData,2), llList2String(showMenuData,3), showMenuType, llList2Key(showMenuData,5));
                return;
            }
            if(showMenuType>0){
                message=getLanguageKey(trim(message));
                if(showMenuType==2 && !~llListFindList(pageBu, [message])){ // 选项菜单，无须反查语言，直接根据messageIndex查找菜单按钮文本并返回
                    integer messageIndex=(integer)message;
                    list showMenuList=llParseStringKeepNulls(llList2String(showMenuData,2), [";"], [""]);
                    // list showMenuList=strSplit(llList2String(showMenuData,2), ";");
                    message=llReplaceSubString(llReplaceSubString(llReplaceSubString(llList2String(showMenuList, messageIndex-1), "[0]", "", 0), "[1]", "", 0), "\\NL", "", 0);
                }
            }else{
                message=llStringTrim(message,STRING_TRIM); // trim会做一些别的事情，因此使用LL函数trim字符串
            }

            if (showMenuType>0 && message == llList2String(pageBu,0)){ // 上一页
                showMenuPage--;
                setShowMenuPageList(showMenuName,showMenuPage);
                showMenu(showMenuName, llList2String(showMenuData,1), llList2String(showMenuData,2), llList2String(showMenuData,3), showMenuType, llList2Key(showMenuData,5));
                // showMenu(showMenuName, showMenuText, showMenuListStr, showMenuParent, showMenuType, user);
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.PREV", user);
            }
            else if (showMenuType>0 && message == llList2String(pageBu,1)){ // 下一页
                showMenuPage++;
                setShowMenuPageList(showMenuName,showMenuPage);
                showMenu(showMenuName, llList2String(showMenuData,1), llList2String(showMenuData,2), llList2String(showMenuData,3), showMenuType, llList2Key(showMenuData,5));
                // showMenu(showMenuName, showMenuText, showMenuListStr, showMenuParent, showMenuType, user);
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.NEXT", user);
            }
            else if(showMenuType>0 && message == llList2String(pageBu,2)){ // 返回
                // removeMenu(showMenuName); // 返回上级菜单时，移除当前菜单
                registMenu(showMenuName, "MENU.REMOVE", "", "", 0); // 返回上级菜单时，移除当前菜单
                executeMenu(llList2String(showMenuData,3), FALSE, user);
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.BACK", user);
            }
            else if(showMenuType>0 && message == llList2String(pageBu,3)){ // 关闭
                showMenu("", "", "", "", TRUE, NULL_KEY);
                menuRegistList=[]; // 关闭菜单时，清空菜单
                llListenRemove(menuListenHandle);
                llSetTimerEvent(0);
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.CLOSE", user);
            }else{
                /*
                按钮激活格式：llMessageLinked(LINK_SET, 1000, 指令, 操作者UUID)
                MENU.ACTIVE | mainMenu | Button 1
                MENU.ACTIVE | confirmMenu | OK
                MENU.ACTIVE | inputMenu | Inputed something
                */
                // MENU.ACTIVE|MainMenu|Button 1
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.ACTIVE|"+showMenuName+"|"+message, user);
                // list menuCmdList=[
                //     "MENU.ACTIVE",
                //     showMenuName,
                //     message
                // ];
                // // MENU.ACTIVE|MainMenu|Button 1
                // llMessageLinked(LINK_SET, MENU_MSG_NUM, llDumpList2String(menuCmdList, "|"), user);
            }
        }
    }

    timer(){ // 超时关闭菜单并重置
        showMenu("", "", "", "", TRUE, NULL_KEY);
        menuRegistList=[];
        llListenRemove(menuListenHandle);
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.CLOSE", NULL_KEY);
    }

    link_message(integer sender_num, integer num, string msg, key user){
        if(num!=MENU_MSG_NUM && num!=LAN_MSG_NUM){
            return;
        }

        // list msgList=strSplit(msg, "|");
        list msgList=llParseStringKeepNulls(msg, ["|"], [""]);
        string msgHeader=llList2String(msgList, 0);
        list msgHeaderGroup=llParseStringKeepNulls(msgHeader, ["."], [""]);

        string menuCmd=llList2String(msgHeaderGroup, 0);
        string menuCmdSub=llList2String(msgHeaderGroup, 1);
        string menuCmdExt=llList2String(msgHeaderGroup, 2);
        string menuCmdExt2=llList2String(msgHeaderGroup, 3);
        msgHeaderGroup=[];

        string menuName=llList2String(msgList, 1);
        string menuText=llList2String(msgList, 2);
        string menuButtons=llList2String(msgList, 3);
        string menuParent=llList2String(msgList, 4);
        integer menuType=llList2Integer(msgList, 5);

        if(llList2String(msgList, 5)==""){
            menuType=TRUE;
        }

        if (menuCmd == "MENU" && menuCmdSub != "EXEC") {
            string result="";
            /*
            注册菜单，格式：标头 | 菜单名 | 菜单文本 | 菜单按钮1; 菜单按钮2; ... | 上级菜单（可选） | 菜单类型（可选，0为输入，1为正常，2为选项，3为原生）
            MENU.REGIST | mainMenu | Main menu desc | Button 1; Button 2; Button 3
            MENU.REG | subMenu | Sub menu desc | Button 1; Button 2; Button 3 | mainMenu | 1
            注册并显示菜单，格式和上面相同
            MENU.REGIST.OPEN | mainMenu | Main menu desc | Button 1; Button 2; Button 3
            MENU.REG.OPEN | subMenu | Sub menu desc | Button 1; Button 2; Button 3 | mainMenu
            MENU.REG.OPEN.1 | subMenu | Sub menu desc | Button 1; Button 2; Button 3 | mainMenu
            MENU.REG.OPEN.RESET | subMenu | Sub menu desc | Button 1; Button 2; Button 3 | mainMenu
            菜单文本拼接变量
            MENU.REG.OPEN | subMenu | Sub menu desc %1% %2% %%;val1;val2 | Button 1; Button 2; Button 3 | mainMenu
            */
            if(menuCmdSub=="REG" || menuCmdSub=="REGIST"){
                result=(string)registMenu(menuName, menuText, menuButtons, menuParent, menuType);
                if(menuCmdExt=="OPEN"){
                    integer reset=FALSE;
                    if(menuCmdExt2!=""){
                        if(menuCmdExt2=="RESET"){
                            reset=1;
                        }else{
                            reset=(integer)menuCmdExt2;
                        }
                    }
                    result=(string)executeMenu(menuName, reset, user);
                }
            }
            /*
            简易菜单（用于提示、确认事项等），格式：标头 | 菜单名 | 菜单文本 | 菜单按钮1; 菜单按钮2; ...（可选，留空为OK）
            MENU.CONFIRM | confirmMenu | Are you confirm desc %1% %2% %%;val1;val2
            MENU.CONFIRM | confirmMenu | Are you confirm desc %1% %2% %%;val1;val2 | OK; Wait; Cancel
            MENU.CONFIRM | confirmMenu | Are you confirm desc %1% %2% %%;val1;val2 | OK; Wait; Cancel; BACK | mainMenu
            */
            else if(menuCmdSub=="CONFIRM"){
                result=(string)showMenu(menuName, menuText, menuButtons, menuParent, 3, user);
            }
            /*
            文本输入，格式：标头 | 菜单名 | 菜单文本
            MENU.INPUT | inputMenu | Please input something %1% %2% %%;val1;val2
            */
            else if(menuCmdSub=="INPUT"){
                result=(string)showMenu(menuName, menuText, "", "", 0, user);
            }
            /*
            打开菜单，格式：标头 | 菜单名 | 重置页数（可选）
            默认不reshow菜单，在有需要reshow的场合，重新调用同名菜单即可。
            MENU.OPEN | mainMenu
            MENU.OPEN.1 | mainMenu
            MENU.OPEN.RESET | subMenu
            */
            else if(menuCmdSub=="OPEN"){
                integer reset=FALSE;
                if(menuCmdExt!=""){
                    if(menuCmdExt=="RESET"){
                        reset=1;
                    }else{
                        reset=(integer)menuCmdExt;
                    }
                }
                result=(string)executeMenu(menuName, reset, user);
            }
            /*
            移除菜单，格式：标头 | 菜单名
            MENU.REM | subMenu
            MENU.REMOVE | subMenu
            */
            else if(menuCmdSub=="REM" || menuCmdSub=="REMOVE"){
                // result=(string)removeMenu(menuName);
                result=(string)registMenu(menuName, "MENU.REMOVE", "", "", 0);
            }
            /*
            清空菜单，格式：标头
            MENU.CLEAR
            */
            else if(menuCmdSub=="CLEAR"){
                menuRegistList=[];
                llListenRemove(menuListenHandle);
                llSetTimerEvent(0);
                result="1";
            }
            /*
            关闭菜单
            MENU.CLOSE
            */
            else if(menuCmdSub=="CLOSE"){
                llResetScript();
            }
            /*
            输出文本内容
            MENU.OUT | Your text here. // 使用llOwnerSay发送
            MENU.OUT.OWNER | Your text here. // 使用llOwnerSay发送
            MENU.OUT.SELF | Your text here. // 使用llOwnerSay发送
            MENU.OUT.SAY | Your text here. | N // 使用llSay发送到频道N，频道可省略，默认为0
            MENU.OUT.WHISPER | Your text here. | N // 使用llWhisper发送到频道N，频道可省略，默认为0
            MENU.OUT.SHOUT | Your text here. | N // 使用llShout发送到频道N，频道可省略，默认为0
            MENU.OUT.TO | Your text here. | N | UUID // 使用llRegionSayTo发送到指定用户的频道N，频道和用户可省略。频道默认为0，用户默认为传递此消息的用户UUID。
            MENU.OUT.REGION | Your text here. | N // 使用llRegionSay发送到全sim用户的频道N，频道可省略，默认为0
            */
            else if(menuCmdSub=="OUT" || menuCmdSub=="OUTPUT"){
                string outputText=getLanguageVar(menuName);
                integer outputChannel=(integer)menuText;
                key outputUser=(key)menuButtons;
                if(outputUser=="" || outputUser==NULL_KEY){
                    outputUser=user;
                }
                if(menuCmdExt=="" || menuCmdExt=="OWNER" || menuCmdExt=="SELF"){
                    llOwnerSay(outputText);
                }else if(menuCmdExt=="SAY"){
                    llSay(outputChannel, outputText);
                }else if(menuCmdExt=="WHISPER"){
                    llWhisper(outputChannel, outputText);
                }else if(menuCmdExt=="SHOUT"){
                    llShout(outputChannel, outputText);
                }else if(menuCmdExt=="TO"){
                    llRegionSayTo(outputUser, outputChannel, outputText);
                }else if(menuCmdExt=="REGION"){
                    llRegionSay(outputChannel, outputText);
                }
                // outputMessage(menuCmdExt, menuName, menuText, menuButtons);
            }
            /*
            获取Menu就绪状态
            MENU.GET.READY
            回调：
            MENU.READY
            */
            else if(menuCmdSub=="GET"){
                if(menuCmdExt=="READY"){
                    llMessageLinked(LINK_THIS, MENU_MSG_NUM, "MENU.READY", user);
                }
            }
            /*
            获取内存占用信息
            MENU.MEMORY
            MENU.MEMORY.OUT
            返回：
            MENU.EXEC | MENU.MEMORY | 已用内存; 空闲内存; 可用内存
            MENU MEMORY USED: 已用内存/空闲内存 FREE: 可用内存
            */
            else if(menuCmdSub=="MEMORY"){
                result=(string)llGetUsedMemory()+";"+(string)(65536-llGetUsedMemory())+";"+(string)llGetFreeMemory();
                if(menuCmdExt=="OUT"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% MEMORY USED: %2%/%3% FREE: %4%%%;"+menuCmd+";"+result, user);
                }
            }
            /*
            菜单执行后，会发送执行结果回调，格式：
            MENU.EXEC | MENU.REG.OPEN.RESET | 1 // 1=成功，0=失败，或其他结果字符串
            */
            if(result!=""){
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.EXEC|"+msgHeader+"|"+result, user);
            }
        }
        else if(menuCmd =="LANGUAGE"){
            if (msgHeader == "LANGUAGE.EXEC" && ~llSubStringIndex(msg, "INIT")) { // 接收语言系统INIT回调，并启用语言功能
                hasLanguage=TRUE;
            }
            if (~llSubStringIndex(msg, "INIT") || msgHeader == "LANGUAGE.ACTIVE") { // 接收语言系统ACTIVE回调，并应用语言数据
                // applyLanguage();
                string switchStr=getLanguage("ButtonSwitch"); // 更改开关样式。格式：关|开
                if(switchStr!="ButtonSwitch"){ // 如果返回的是buttonSwitch（即不存在此字段，则应用默认样式）
                    boolList=llParseStringKeepNulls(switchStr, ["|"], [""]);
                    // boolList=strSplit(switchStr, "|");
                    // boolStrList=switchStr;
                }else{
                    boolList=[];
                    // boolList=strSplit(defaultBoolStrList, "|");
                    // boolStrList=defaultBoolStrList;
                }
            }
        }
        // llSleep(0.01);
        // llOwnerSay("Menu Memory Used: "+(string)llGetUsedMemory()+"/"+(string)(65536-llGetUsedMemory())+" Free: "+(string)llGetFreeMemory());
    }
}