initConfig(){
    ownerList=[]; // 第0个元素始终为root，从1开始为owner
    trustList=[];
    blackList=[];
    publicMode=TRUE;
    groupMode=FALSE;
    hardcore=FALSE;
    autoLock=FALSE;
    globalExceptions=TRUE;
    // 同步linksetdata数据
    ownerList= llParseString2List(llLinksetDataRead(accessLinkHeader+"OWNER"), [";"], [""]);
    trustList= llParseString2List(llLinksetDataRead(accessLinkHeader+"TRUST"), [";"], [""]);
    blackList= llParseString2List(llLinksetDataRead(accessLinkHeader+"BLACK"), [";"], [""]);

    // 变量不能同步，否则如果linksetdata为空，则会覆盖默认设置全变成FALSE
    if(llLinksetDataRead(accessLinkHeader+"PUBLIC")   !="") publicMode=(integer)llLinksetDataRead(accessLinkHeader+"PUBLIC");
    if(llLinksetDataRead(accessLinkHeader+"GROUP")    !="") groupMode= (integer)llLinksetDataRead(accessLinkHeader+"GROUP");
    // if(llLinksetDataRead(accessLinkHeader+"HARDCORE") !="") hardcore=  (integer)llLinksetDataRead(accessLinkHeader+"HARDCORE"); // 硬核模式不继承，直接重置
    if(llLinksetDataRead(accessLinkHeader+"AUTOLOCK") !="") autoLock=  (integer)llLinksetDataRead(accessLinkHeader+"AUTOLOCK");
    if(llLinksetDataRead(accessLinkHeader+"EXCEPTION")!="") globalExceptions=(integer)llLinksetDataRead(accessLinkHeader+"EXCEPTION");
}
/*CONFIG END*/
/*
Name: Access
Author: JMRY
Description: A better access permission control system, use link_message to operate permissions.

***更新记录***
- 1.1.1 20261125
    - 加入修改权限时的提示文本。

- 1.1 20261122
    - 加入权限列表与linksetdata同步功能。
    - 优化代码结构和内存占用。
    - 优化例外模式的处理逻辑。

- 1.0.26 20260808
    - 优化权限列表输出逻辑。
    - 优化逃跑功能逻辑。
    - 优化内存占用。

- 1.0.25 20260629
    - 加入部分权限不足的提示。
    - 加入硬核模式下，禁止逃跑的提示。
    - 优化菜单显示内容和输出文本。

- 1.0.24 20260626
    - 加入例外模式开关。

- 1.0.23 20260416
    - 修复检测玩家时，按钮会超长的bug。
    - 修复周围没有玩家时，无法弹出选择玩家对话框的bug。

- 1.0.22 20260311
    - 优化文本提示。
    - 优化记事卡读取速度。

- 1.0.21 20260310
    - 加入获取初始化完成的指令。

- 1.0.20 20260228
    - 优化菜单用语。

- 1.0.19 20260211
    - 优化代码结构。
    - 修复重置无效的bug。

- 1.0.18 20260207
    - 优化文本提示。

- 1.0.17 20260204
    - 优化人物扫描逻辑。

- 1.0.16 20260203
    - 优化记事卡读取的回调逻辑，在没有记事卡时直接回调。

- 1.0.15 20260128
    - 优化内存占用。

- 1.0.14 20260121
    - 优化内存占用。
    - 优化RLV例外触发机制，提升性能。
    - 限制检测周围玩家的数量。

- 1.0.13 20260120
    - 加入自动锁定机制。

- 1.0.12 20260116
    - 优化RLV指令检测逻辑，自动重应用RLV例外。

- 1.0.11 20260111
    - 加入root和owner的RLV例外。

- 1.0.10 20260108
    - 加入权限变更时的文本通知。
    - 加入权限文本匹配语言功能。

- 1.0.9 20251204
    - 加入重置（逃跑）的通知。
    - 修复脚本重置后未发送权限变更通知的bug。

- 1.0.8 20251202
    - 加入主动读取记事卡的接口。
    - 修复读取记事卡错误的bug。

- 1.0.7 20251128
    - 加入指令显示菜单功能。

- 1.0.6 20251119
    - 优化菜单文本中权限状态的显示效果。
    - 修复owner菜单中有个空白按钮的bug。
    - 修复逃跑后未推送权限变更通知的bug。

- 1.0.5 20251118
    - 加入恢复Root权限时的权限变更通知。

- 1.0.4 20250806
    - 优化内存占用。

- 1.0.3 20250117
    - 调整公开、群组、硬核模式函数返回结果为更新后的结果。

- 1.0.2 20250115
    - 加入配置文件中忽略#注释功能。

- 1.0.1 20250112
    - 优化检测玩家的逻辑。
    - 优化添加删除owner、trust、black的逻辑。
    - 修复逻辑和菜单的bugs。

- 1.0 20250109
    - 完成管理菜单功能。

- 1.0 20250108
    - 完成功能接口。

- 1.0 20250102
    - 完成各功能模式、黑白名单管理功能。
    - 完成根据uuid获取权限结果功能。

- 1.0 20241231
    - 初步完成权限控制管理功能。
***更新记录***
*/

/*
TODO:
- ~~root和owner功能~~
- ~~所有者的增删改查功能~~
- ~~公开、群组、自我访问功能~~
- ~~黑白名单功能~~
- ~~管理菜单~~
- ~~各功能接口~~
    - ~~返回各种list~~
    - ~~权限管理和控制~~
    - ~~权限变更时广播~~
- ~~记事卡预载入配置（除非重置脚本，否则记事卡发生变化时，将与与现有内容合并）~~
- 内存和性能优化
*/

/*
基础功能依赖函数
*/
/*
根据用户UUID获取用户信息URL。
返回：带链接的 显示名称(用户名)
*/
string userInfo(key user){
    return "secondlife:///app/agent/"+(string)user+"/about";
}
// string userName(key user, integer type){
//     string username=llGetUsername(user);
//     string displayname=llGetDisplayName(user);
//     if(type==1){
//         return username;
//     }else if(type==2){
//         return displayname;
//     }else{
//         return displayname+" ("+username+")";
//     }
// }

// string replace(string src, string target, string replacement) {
//     return llReplaceSubString(src, target, replacement, 0);
// }

integer includes(string src, string target){
    integer startPos = llSubStringIndex(src, target);
    if(~startPos){
        return TRUE;
    }else{
        return FALSE;
    }
}

// string trim(string k){
//     return llStringTrim(k, STRING_TRIM);
// }

list strSplit(string m, string sp){
    list pl=llParseStringKeepNulls(m,[sp],[""]);
    list temp=[];
    integer i;
    for(i=0; i<llGetListLength(pl); i++){
        temp+=[llStringTrim(llList2String(pl, i), STRING_TRIM)];
    }
    return temp;
}
// string strJoin(list m, string sp){
//     return llDumpList2String(m, sp);
// }

// string messageSplit="|";
// list msg2List(string m){
//     return strSplit(m, "|");
// }
// string list2Msg(list m){
//     return strJoin(m, "|");
// }

// string dataSplit=";";
// list data2List(string d){
//     return strSplit(d, ";");
// }
// string list2Data(list d){
//     return llDumpList2String(d, ";");
// }

/*
授权操作的基础函数，不能直接调用，后面要判断权限
*/
/*
设置root
root不能为空，state_entry时，如果为空，则自动添加owner为root
*/
list ownerList=[]; // 第0个元素始终为root，从1开始为owner
integer setRootOwner(key user){
    if(user==NULL_KEY){
        user=llGetOwner();
    }
    if(llGetListLength(ownerList)==0){
        ownerList+=[(string)user];
    }else{
        applyRLVExcepts(FALSE, llList2Key(ownerList, 0)); // 移除当前Root的RLV例外
        integer oIndex=llListFindList(ownerList, [user]);
        if(oIndex>0){ // 大于0表示该用户存在于owner列表，因此要先删掉，再加root，防止重复
            addOwner(user, FALSE);
        }
        ownerList=llListReplaceList(ownerList, [(string)user], 0, 0);
    }
    return TRUE;
}
/*
查找owner，-1为不存在，0为root，大于0为owner
*/
// integer findOwner(key user){
//     return llListFindList(ownerList, [user]);
// }
/*
添加owner，列表中用户唯一，因此root和owner互斥不能共存
*/
integer addOwner(key user, integer bool){
    if(bool==TRUE){
        integer oIndex=llListFindList(ownerList, [(string)user]);
        if(!~oIndex){ // 未找到key时，插入并返回TRUE
            addTrust(user, FALSE); // 添加主人时，移除信任和黑名单
            addBlack(user, FALSE);
            ownerList+=[(string)user];
            return TRUE;
        }else{ // 找到key时，返回FALSE，包括root
            return FALSE;
        }
    }else{
        integer oIndex=llListFindList(ownerList, [(string)user]);
        if(oIndex<=0){ // 0不可以移除，-1未找到，都返回FALSE
            return FALSE;
        }else{
            applyRLVExcepts(FALSE, llList2Key(ownerList, oIndex));
            ownerList=llDeleteSubList(ownerList, oIndex, oIndex);
            return TRUE;
        }
    }
}
// integer removeOwner(key user){
//     integer oIndex=llListFindList(ownerList, [user]);
//     if(oIndex<=0){ // 0不可以移除，-1未找到，都返回FALSE
//         return FALSE;
//     }else{
//         applyRLVExcepts(FALSE, llList2Key(ownerList, oIndex));
//         ownerList=llDeleteSubList(ownerList, oIndex, oIndex);
//         return TRUE;
//     }
// }

/*
信任列表
*/
list trustList=[];
// integer findTrust(key user){
//     return llListFindList(trustList, [user]);
// }
integer addTrust(key user, integer bool){
    if(bool==TRUE){
        integer oIndex=llListFindList(ownerList, [(string)user]);
        if(~oIndex){
            return FALSE; // 已添加owner时，不能添加trust
        }
        integer tIndex=llListFindList(trustList, [(string)user]);
        if(!~tIndex){ // 未找到key时，插入并返回TRUE
            trustList+=[(string)user];
            addBlack(user, FALSE); // 加入信任列表时，移除黑名单
            return TRUE;
        }else{ // 找到key时，返回FALSE
            return FALSE;
        }
    }else{
        integer tIndex=llListFindList(trustList, [(string)user]);
        if(!~tIndex){
            return FALSE;
        }else{
            trustList=llDeleteSubList(trustList, tIndex, tIndex);
            return TRUE;
        }
    }
}
// integer removeTrust(key user){
//     integer tIndex=llListFindList(trustList, [user]);
//     if(!~tIndex){
//         return FALSE;
//     }else{
//         trustList=llDeleteSubList(trustList, tIndex, tIndex);
//         return TRUE;
//     }
// }

/*
黑名单
*/
list blackList=[];
// integer findBlack(key user){
//     return llListFindList(blackList, [user]);
// }
integer addBlack(key user, integer bool){
    if(bool==TRUE){
        integer bIndex=llListFindList(blackList, [(string)user]);
        if(!~bIndex){ // 未找到key时，插入并返回TRUE
            blackList+=[(string)user];
            addOwner(user, FALSE); // 加入黑名单时，移除owner权限
            addTrust(user, FALSE); // 加入黑名单时，移除信任权限
            return TRUE;
        }else{ // 找到key时，返回FALSE
            return FALSE;
        }
    }else{
        integer bIndex=llListFindList(blackList, [(string)user]);
        if(!~bIndex){
            return FALSE;
        }else{
            blackList=llDeleteSubList(blackList, bIndex, bIndex);
            return TRUE;
        }
    }
}
// integer removeBlack(key user){
//     integer bIndex=llListFindList(blackList, [user]);
//     if(!~bIndex){
//         return FALSE;
//     }else{
//         blackList=llDeleteSubList(blackList, bIndex, bIndex);
//         return TRUE;
//     }
// }

integer publicMode=TRUE;
integer groupMode=FALSE;
integer hardcore=FALSE;
integer autoLock=FALSE;
integer setAccessMode(string type, integer bool){
    if(type=="public"){
        if(bool==-1){
            publicMode=!publicMode;
        }else{
            publicMode=bool;
        }
        return publicMode;
    }
    else if(type=="group"){
        if(bool==-1){
            groupMode=!groupMode;
        }else{
            groupMode=bool;
        }
        return groupMode;
    }
    else if(type=="hardcore"){
        if(bool==-1){
            hardcore=!hardcore;
        }else{
            hardcore=bool;
        }
        return hardcore;
    }
    else if(type=="autoLock"){
        if(bool==-1){
            autoLock=!autoLock;
        }else{
            autoLock=bool;
        }
        llMessageLinked(LINK_SET, RLV_MSG_NUM, "RLV.LOCK|"+(string)autoLock, llList2Key(ownerList, 0)); // 发送RLV锁定指令，其锁定者为root
        return autoLock;
    }
    else if(type=="exceptions"){
        if(bool==-1){
            globalExceptions=!globalExceptions;
        }else{
            globalExceptions=bool;
        }
        applyRLVExcepts(globalExceptions, NULL_KEY);
        return globalExceptions;
    }
    else if(type=="escape"){
        if(hardcore==TRUE){
            return FALSE;
        }else{
            llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.EXEC|ACCESS.RESET|1", NULL_KEY);
            llSleep(1); // 发出逃跑通知后，等待1秒，给予其他脚本充分处理时间
            // llResetScript();
            if(llList2Key(ownerList, 0) != llGetOwner()){
                ownerList=[llGetOwner()]+ownerList; // 先将自己加入到list首位，即更新root为自己，然后调用setRootOwner排查重复
                setRootOwner(llGetOwner());
            }
            setAccessMode("autoLock", FALSE);
            notifyAccess();
            return TRUE;
        }
    }
    else if(type=="clear"){
        if(hardcore==TRUE){
            return FALSE;
        }else{
            llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.EXEC|ACCESS.RESET|1", NULL_KEY);
            llSleep(1); // 发出逃跑通知后，等待1秒，给予其他脚本充分处理时间
            llLinksetDataDeleteFound(accessLinkHeader, ""); // 重置，清空linksetdata数据
            llResetScript();
            return TRUE;
        }
    }
    else{
        return -1;
    }
}

/*
公开模式管理
*/

// integer setAccessMode("public", integer bool){
//     if(bool==-1){
//         if(publicMode==FALSE){
//             bool=TRUE;
//         }else{
//             bool=FALSE;
//         }
//     }
//     publicMode=bool;
//     return bool;
// }

/*
群组模式管理
*/

// integer setAccessMode("group", integer bool){
//     if(bool==-1){
//         if(groupMode==FALSE){
//             bool=TRUE;
//         }else{
//             bool=FALSE;
//         }
//     }
//     groupMode=bool;
//     return bool;
// }

/*
安全词系统和硬核模式
*/

// integer setAccessMode("hardcore", integer bool){
//     if(bool==-1){
//         if(hardcore==FALSE){
//             bool=TRUE;
//         }else{
//             bool=FALSE;
//         }
//     }
//     hardcore=bool;
//     return bool;
// }

// integer setEscape(){
//     if(hardcore==TRUE){
//         return FALSE;
//     }else{
//         llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.EXEC|ACCESS.RESET|1", NULL_KEY);
//         llSleep(1); // 发出逃跑通知后，等待1秒，给予其他脚本充分处理时间
//         // llResetScript();
//         if(llList2Key(ownerList, 0) != llGetOwner()){
//             ownerList=[llGetOwner()]+ownerList; // 先将自己加入到list首位，即更新root为自己，然后调用setRootOwner排查重复
//             setRootOwner(llGetOwner());
//         }
//         setAccessMode("autoLock", FALSE);
//         notifyAccess();
//         return TRUE;
//     }
// }

/*
自动锁定系统
*/

// integer setAccessMode("autoLock", integer bool){
//     if(bool==-1){
//         if(autoLock==FALSE){
//             bool=TRUE;
//         }else{
//             bool=FALSE;
//         }
//     }
//     autoLock=bool;
//     llMessageLinked(LINK_SET, RLV_MSG_NUM, "RLV.LOCK|"+(string)autoLock, llList2Key(ownerList, 0)); // 发送RLV锁定指令，其锁定者为root
//     return bool;
// }

/*
RLV例外
*/
integer globalExceptions=TRUE;
list rlvExcepts=["startim","sendim","recvim","recvchat","recvemote","tplure","accepttp"];
applyRLVExcepts(integer bool, key user){
    if(!globalExceptions){
        bool=FALSE;
    }
    if(bool==TRUE){ // 例外生效的情况
        integer i;
        integer r;
        for(i=0; i<llGetListLength(ownerList); i++){
            for(r=0; r<llGetListLength(rlvExcepts); r++){
                string curOwner=llList2String(ownerList, i);
                if(curOwner!=llGetOwner()){ // 自己本人不需要例外，因此过滤掉
                    llOwnerSay("@"+llList2String(rlvExcepts, r)+":"+curOwner+"=add");
                }
            }
        }
    }else{
        if(user!=NULL_KEY){ // 只移除一个主人的情况
            integer r;
            for(r=0; r<llGetListLength(rlvExcepts); r++){
                llOwnerSay("@"+llList2String(rlvExcepts, r)+":"+(string)user+"=rem");
            }
        }else{ // 全局例外禁用的情况
            integer i;
            integer r;
            for(i=0; i<llGetListLength(ownerList); i++){
                for(r=0; r<llGetListLength(rlvExcepts); r++){
                    string curOwner=llList2String(ownerList, i);
                    if(curOwner!=llGetOwner()){ // 自己本人不需要例外，因此过滤掉
                        llOwnerSay("@"+llList2String(rlvExcepts, r)+":"+curOwner+"=rem");
                    }
                }
            }
        }
    }
}
// removeRLVExcepts(key user){
//     integer r;
//     for(r=0; r<llGetListLength(rlvExcepts); r++){
//         llOwnerSay("@"+llList2String(rlvExcepts, r)+":"+(string)user+"=rem");
//     }
// }

/*
获取授权状态
传入：用户uuid
返回：对应权限
*/
integer ACCESS_NONE=-1;
integer ACCESS_ROOT=0;
integer ACCESS_GROUP=-1000;
integer ACCESS_PUBLIC=-2000;
integer ACCESS_TRUST=-3000;
integer ACCESS_BLACK=-4000;
integer getAccess(key user){
    if(user==NULL_KEY){
        return ACCESS_NONE;
    }else{
        integer owneri=llListFindList(ownerList, [(string)user]);
        if(~owneri){
            return owneri;
        }else if(~llListFindList(trustList, [(string)user])){
            return ACCESS_TRUST;
        }else if(~llListFindList(blackList, [(string)user])){
            return ACCESS_BLACK;
        }else if(publicMode==TRUE){
            return ACCESS_PUBLIC;
        }else if(groupMode==TRUE && llSameGroup((string)user)==TRUE){
            return ACCESS_GROUP;
        }else{
            return ACCESS_NONE;
        }
    }
}

/*
发送访问列表通知，其他脚本接收到后，根据列表处理权限状态
分别发送主人列表、信任列表、黑名单、模式列表
*/
string accessLinkHeader="ACCESS_";
integer notifyAccess(){
    llLinksetDataWrite(accessLinkHeader+"OWNER", llDumpList2String(ownerList, ";"));
    llLinksetDataWrite(accessLinkHeader+"TRUST", llDumpList2String(trustList, ";"));
    llLinksetDataWrite(accessLinkHeader+"BLACK", llDumpList2String(blackList, ";"));
    llLinksetDataWrite(accessLinkHeader+"PUBLIC",   (string)publicMode);
    llLinksetDataWrite(accessLinkHeader+"GROUP",    (string)groupMode);
    llLinksetDataWrite(accessLinkHeader+"HARDCORE", (string)hardcore);
    llLinksetDataWrite(accessLinkHeader+"AUTOLOCK", (string)autoLock);
    llLinksetDataWrite(accessLinkHeader+"EXCEPTION",(string)globalExceptions);
    llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.NOTIFY|OWNER|"+llDumpList2String(ownerList, ";"), "");
    llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.NOTIFY|TRUST|"+llDumpList2String(trustList, ";"), "");
    llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.NOTIFY|BLACK|"+llDumpList2String(blackList, ";"), "");
    llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.NOTIFY|MODE|" +llDumpList2String([publicMode, groupMode, hardcore, autoLock, globalExceptions], ";"),  "");
    applyRLVExcepts(TRUE, NULL_KEY);
    return TRUE;
}

key readAccessQuery=NULL_KEY;
integer readAccessLine=0;
string accessHeader="access_";
string readAccessName="";
string curAccessName="";
// integer readAccessNotecards(string aname){
//     readAccessLine=0;
//     curAccessName=aname;
//     readAccessName=accessHeader+aname;
//     if (llGetInventoryType(readAccessName) == INVENTORY_NOTECARD) {
//         llOwnerSay("Begin reading access settings: "+aname);
//         readAccessQuery=llGetNotecardLine(readAccessName, readAccessLine); // 通过给readAccessQuery赋llGetNotecardLine的key，从而触发datasever事件
//         // 后续功能交给下方datasever处理
//         return TRUE;
//     }else{
//         notifyAccess(); // 文件不存在时，直接发送权限变更通知
//         return FALSE;
//     }
// }

// list getAccessNotecards(){
//     list accessList=[];
//     integer count = llGetInventoryNumber(INVENTORY_NOTECARD);
//     integer i;
//     for (i=0; i<count; i++){
//         string notecardName = llGetInventoryName(INVENTORY_NOTECARD, i);
//         if(llGetSubString(notecardName, 0, llStringLength(accessHeader)-1)==accessHeader){
//             accessList+=[llGetSubString(notecardName, llStringLength(accessHeader), -1)];
//         }
//     }
//     return accessList;
// }

/*
权限菜单控制
*/
string accessMenuText="Access";
string accessMenuName="AccessMenu";
string accessParentMenuName="";
showAccessMenu(string parent, key user){
    accessParentMenuName=parent;
    integer userPerm=getAccess(user);
    list buttonList=[];
    /*
    ROOT WEARER:
    Root        AccessList    Escape
    Owner        Trust        Black
    []Public    []Group        []Hardcore
    []Exceptions

    ROOT OTHER:
    Root        AccessList    *
    Owner        Trust        Black
    []Public    []Group        []Hardcore
    []Exceptions

    OWNER WEARER:
    *            AccessList    Escape
    Owner        Trust        Black
    []Public    []Group        []Hardcore
    []Exceptions

    OWNER:
    Owner        Trust        Black
    []Public    []Group        []Hardcore
    []Exceptions

    WEARER:
    *            AccessList    Escape
    */
    if(userPerm==ACCESS_ROOT){
        buttonList+=["Root"];
    }else if(user==llGetOwner()){
        buttonList+=["×Root×"];
    }
    if(userPerm==ACCESS_ROOT || user==llGetOwner()){
        buttonList+=["AccessList"];
    }
    if(user==llGetOwner()){
        if(hardcore==FALSE){
            buttonList+=["Escape"];
        }else{
            buttonList+=["×Escape×"];
        }
    }else if(userPerm==ACCESS_ROOT){
        buttonList+=[" "];
    }
    
    if(userPerm>=ACCESS_ROOT){
        string hardcoreBu="["+(string)hardcore+"]Hardcore";
        if(userPerm>ACCESS_ROOT){
            hardcoreBu="["+(string)hardcore+"]×Hardcore×"; // 只有root才能修改硬核模式
        }
        buttonList+=["OwnerList", "TrustList", "BlackList", "["+(string)publicMode+"]Public", "["+(string)groupMode+"]Group", hardcoreBu, "["+(string)globalExceptions+"]Exceptions"];
        if(hardcore==FALSE){
            buttonList+=["ClearAll"];
        }
    }

    string menuText="This is access menu, you can manage who can access %1%'s %2%.\nPublic mode: %b3%\nGroup mode: %b4%\nHardcore mode: %b5%\nExceptions mode: %b6%%%;"+
        userInfo(llGetOwner())+";"+
        llGetObjectName()+";"+
        (string)publicMode+";"+
        (string)groupMode+";"+
        (string)hardcore+";"+
        (string)globalExceptions;
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+accessMenuName+"|"+menuText+"|"+llDumpList2String(buttonList, ";")+"|"+parent, user);
}

string accessSubMenuName="AccessSubMenu";
string accessActiveMenuName="AccessActiveMenu";
string accessActiveFlag="";
key accessCurUser=NULL_KEY;
showAccessSubMenu(string menuType, string button, key user){
    if(menuType=="sub"){
        integer userPerm=getAccess(user);
        if(userPerm<0 && user!=llGetOwner()){
            return;
        }
        string menuText="";
        list buttonList=[];

        // 禁用选项的前置处理
        if(button=="×Root×"){
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You don't have permission to set Root!", user);
            showAccessMenu(accessParentMenuName, user);
            return;
        }
        else if(button=="×Escape×"){
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You can't escape in Hardcore mode!", user);
            showAccessMenu(accessParentMenuName, user);
            return;
        }
        else if(button=="×Hardcore×"){
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You don't have permission to set Hardcore mode!", user);
            showAccessMenu(accessParentMenuName, user);
            return;
        }

        if(button=="Root" && userPerm==ACCESS_ROOT){
            menuText="Root owner has the highest permissions.\nCurrent Root: %1%. Click SetRoot to set new Root owner, click Restore to reset Root owner to wearer.%%;"+userInfo(llList2Key(ownerList, 0));
            buttonList+=["SetRoot", "Restore"];
        }
        else if(button=="OwnerList"){
            string rootText="Click AddOwner to add owner.\n";
            string ownerText="Click RemoveOwner to remove owner.";
            if(userPerm==ACCESS_ROOT){
                buttonList+=["AddOwner"];
            }else{
                rootText="";
            }
            buttonList+=["RemoveOwner"];
            menuText="%1%%2%%%;"+rootText+";"+ownerText;
        }
        else if(button=="TrustList"){
            if(userPerm>=ACCESS_ROOT){
                buttonList+=["AddTrust", "RemoveTrust"];
            }
            menuText="Click AddTrust to add trust user.\nClick RemoveTrust to remove trust user.";
        }
        else if(button=="BlackList"){
            if(userPerm>=ACCESS_ROOT){
                buttonList+=["AddBlack", "RemoveBlack"];
            }
            menuText="Click AddBlack to add black user.\nClick RemoveBlack to remove black user.";
        }
        else if(button=="Public"){
            setAccessMode("public", -1);
            notifyAccess();
            // llOwnerSay("Your public mode is set to "+(string)publicMode);
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT|Your public mode is set to %b1%.%%;"+(string)publicMode, user);
            showAccessMenu(accessParentMenuName, user);
            return;
        }
        else if(button=="Group"){
            setAccessMode("group", -1);
            notifyAccess();
            // llOwnerSay("Your group mode is set to "+(string)groupMode);
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT|Your group mode is set to %b1%.%%;"+(string)groupMode, user);
            showAccessMenu(accessParentMenuName, user);
            return;
        }
        else if(button=="Hardcore"){
            setAccessMode("hardcore", -1);
            notifyAccess();
            // llOwnerSay("Your hardcore mode is set to "+(string)hardcore);
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT|Your hardcore mode is set to %b1%.%%;"+(string)hardcore, user);
            showAccessMenu(accessParentMenuName, user);
            return;
        }
        else if(button=="Exceptions"){
            setAccessMode("exceptions", -1);
            notifyAccess();
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT|Your exceptions mode is set to %b1%.%%;"+(string)globalExceptions, user);
            showAccessMenu(accessParentMenuName, user);
            return;
        }
        else if(button=="Escape"){
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.CONFIRM|AccessEscape|Are you sure to escape? This will unlock your %1%, and restore Root to yourself.%%;"+llGetObjectName()+"|Yes;No", user);
            return;
        }
        else if(button=="ClearAll"){
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.CONFIRM|AccessClearAll|Are you sure to clear all access data? This will unlock your %1%, and reset everything of access.%%;"+llGetObjectName()+"|Yes;No", user);
            return;
        }
        else if(button=="AccessList"){
            integer i;
            // llRegionSayTo(user, 0, "Root:");
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Root:", user);
            for(i=0; i<llGetListLength(ownerList); i++){
                // llRegionSayTo(user, 0, userInfo(llList2Key(ownerList, i)));
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|"+userInfo(llList2Key(ownerList, i)), user);
                if(i==0){
                    // llRegionSayTo(user, 0, "Owners:");
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Owners:", user);
                    if(llGetListLength(ownerList)==1){
                        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|[Empty]", user);
                    }
                }
            }
            llSleep(0.1);
            // llRegionSayTo(user, 0, "Trust:");
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|TrustList:", user);
            if(llGetListLength(trustList)==0){
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|[Empty]", user);
            }else{
                for(i=0; i<llGetListLength(trustList); i++){
                    // llRegionSayTo(user, 0, userInfo(llList2Key(trustList, i)));
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|"+userInfo(llList2Key(trustList, i)), user);
                }
            }
            llSleep(0.1);
            // llRegionSayTo(user, 0, "Black:");
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|BlackList", user);
            if(llGetListLength(blackList)==0){
                llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|[Empty]", user);
            }else{
                for(i=0; i<llGetListLength(blackList); i++){
                    // llRegionSayTo(user, 0, userInfo(llList2Key(blackList, i)));
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|"+userInfo(llList2Key(blackList, i)), user);
                }
            }
            llSleep(0.1);
            // llRegionSayTo(user, 0, "Public mode: "+(string)publicMode);
            // llRegionSayTo(user, 0, "Group mode: "+(string)groupMode);
            // llRegionSayTo(user, 0, "Hardcore mode: "+(string)hardcore);
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Public mode: %b1%\nGroup mode: %b2%\nHardcore mode: %b3%\nExceptions mode: %b4%%%;"+(string)publicMode+";"+(string)groupMode+";"+(string)hardcore+";"+(string)globalExceptions, user);
            // llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Public mode: %b1%%%;"+(string)publicMode, user);
            // llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Group mode: %b1%%%;"+(string)groupMode, user);
            // llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Hardcore mode: %b1%%%;"+(string)hardcore, user);
            // llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Exceptions mode: %b1%%%;"+(string)globalExceptions, user);
            showAccessMenu(accessParentMenuName, user);
            return;
        }
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+accessSubMenuName+"|"+menuText+"|"+llDumpList2String(buttonList, ";")+"|"+accessMenuName, user);
    }
    else if(menuType=="active"){
        integer userPerm=getAccess(user);
        if(userPerm<0){
            return;
        }
        accessActiveFlag=button;
        string menuText="";
        list buttonList=[];
        if(button=="SetRoot" || button=="AddOwner" || button=="AddTrust" || button=="AddBlack"){
            menuText="Select user to %1%.%%;"+button;
            // list userList=[];
            integer i;
            for(i=0; i<9; i++){
                key uk=llList2Key(sensorUserList, i);
                if(uk){
                    // string un=userName(uk,1);
                    string un=llGetUsername(uk);
                    // userList+=[(string)(i+1) + ". " + un];
                    buttonList+=[llGetSubString((string)i + ". " + un, 0, 23)];
                }
            }
            // menuText+=[llDumpList2String(userList, "\n")];
        }
        else if(button=="RemoveOwner" || button=="RemoveTrust" || button=="RemoveBlack"){
            menuText="Select user to %1%.%%;"+button;
            list dataList=[];
            integer i=0;
            if(button=="RemoveOwner"){
                if(user==llList2Key(ownerList, 0)){
                    dataList=llDeleteSubList(ownerList,0,0);
                }else{
                    dataList=[user];
                }
            }else if(button=="RemoveTrust"){
                dataList=trustList;
            }else if(button=="RemoveBlack"){
                dataList=blackList;
            }
            
            for(i=0; i<llGetListLength(dataList); i++){
                key uk=llList2Key(dataList, i);
                if(uk!=NULL_KEY){
                    // string un=userName(uk,1);
                    string un=llGetUsername(uk);
                    buttonList+=[(string)(i+1) + ". " + un];
                }
            }
        }
        else if(button=="Restore"){
            setRootOwner(llGetOwner());
            notifyAccess();
            showAccessMenu(accessParentMenuName, user);
            return;
        }
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+accessActiveMenuName+"|"+menuText+"|"+llDumpList2String(buttonList, ";")+"|"+accessSubMenuName, user);
    }
}

integer REZ_MODE=FALSE;
integer MENU_MSG_NUM=1000;
integer RLV_MSG_NUM=1001;
integer ACCESS_MSG_NUM=1002;
list sensorUserList=[];
integer maxSensor=18;

default{
    state_entry(){
        initConfig();
        if(llGetListLength(ownerList)==0){
            setRootOwner(llGetOwner()); // 初始化时，设置玩家为root
        }
        setAccessMode("autoLock", autoLock);
        notifyAccess();
        // if(curAccessName!="" && readAccessName!=""){
        //     readAccessNotecards(readAccessName); // 读取记事卡应用权限
        // }
    }
    changed(integer change){
        // if(change & CHANGED_INVENTORY){
        //     if(curAccessName!="" && readAccessName!=""){
        //         readAccessNotecards(readAccessName);
        //     }
        // }
        if(change & CHANGED_OWNER){
            llLinksetDataDeleteFound(accessLinkHeader, ""); // 易手时，清空linksetdata数据
            llResetScript();
        }
    }
    attach(key user) {
        REZ_MODE=FALSE;
        if(user==llGetOwner()){
            notifyAccess();
        }
    }
    on_rez(integer start_param){
        REZ_MODE=TRUE;
        notifyAccess();
    }
    link_message(integer sender_num, integer num, string msg, key user){
        if(num!=ACCESS_MSG_NUM && num!=MENU_MSG_NUM && num!=RLV_MSG_NUM){
            return;
        }

        list msgList=strSplit(msg, "|");
        string msgHeader=llList2String(msgList, 0);
        list msgHeaderGroup=llParseStringKeepNulls(msgHeader, ["."], [""]);

        string headerMain=llList2String(msgHeaderGroup, 0);
        string headerSub=llList2String(msgHeaderGroup, 1);
        string headerExt=llList2String(msgHeaderGroup, 2);
        string headerExt2=llList2String(msgHeaderGroup, 3);

        string msg1=llList2String(msgList, 1);
        string msg2=llList2String(msgList, 2);

        if(headerMain=="ACCESS" && headerSub!="EXEC"){
            string result="";
            if(headerSub=="ADD"){
                /*
                添加主人：ACCESS.ADD.OWNER | UUID
                添加信任列表：ACCESS.ADD.TRUST | UUID
                添加黑名单：ACCESS.ADD.BLACK | UUID
                */
                if(headerExt=="OWNER"){
                    result=(string)addOwner((key)msg1, TRUE);
                }
                else if(headerExt=="TRUST"){
                    result=(string)addTrust((key)msg1, TRUE);
                }
                else if(headerExt=="BLACK"){
                    result=(string)addBlack((key)msg1, TRUE);
                }
            }
            else if(headerSub=="REM" || headerSub=="REMOVE"){
                /*
                删除主人
                ACCESS.REM.OWNER | UUID
                ACCESS.REMOVE.OWNER | UUID
                删除信任列表
                ACCESS.REM.TRUST | UUID
                ACCESS.REMOVE.TRUST | UUID
                删除黑名单
                ACCESS.REM.BLACK | UUID
                ACCESS.REMOVE.BLACK | UUID
                */
                if(headerExt=="OWNER"){
                    result=(string)addOwner((key)msg1, FALSE);
                }
                else if(headerExt=="TRUST"){
                    result=(string)addTrust((key)msg1, FALSE);
                }
                else if(headerExt=="BLACK"){
                    result=(string)addBlack((key)msg1, FALSE);
                }
            }
            else if(headerSub=="GET"){
                /*
                获取当前用户授权状态
                ACCESS.GET
                返回：
                ACCESS.EXEC | ACCESS.GET | 状态码
                状态码：0=ROOT；1~n=主人index；-1000=群组；-2000=公开；-3000=信任；-4000=黑名单；-1=无权限
                获取指定用户授权状态
                ACCESS.GET | UUID
                返回：
                ACCESS.EXEC | ACCESS.GET | 状态码
                状态码：0=ROOT；1~n=主人index；-1000=群组；-2000=公开；-3000=信任；-4000=黑名单；-1=无权限
                获取主人、信任、黑名单列表
                ACCESS.GET.OWNER
                ACCESS.GET.TRUST
                ACCESS.GET.BLACK
                返回：
                ACCESS.EXEC | ACCESS.GET.OWNER | UUID1; UUID2; ...
                ACCESS.EXEC | ACCESS.GET.TRUST | UUID1; UUID2; ...
                ACCESS.EXEC | ACCESS.GET.BLACK | UUID1; UUID2; ...
                请求访问数据通知
                ACCESS.GET.NOTIFY
                返回：
                ACCESS.NOTIFY | OWNER | UUID1; UUID2; ...
                ACCESS.NOTIFY | TRUST | UUID1; UUID2; ...
                ACCESS.NOTIFY | BLACK | UUID1; UUID2; ...
                ACCESS.NOTIFY | MODE | PUBLIC; GROUP; HARDCORE
                获取公开、群组、硬核模式状态
                ACCESS.GET.MODE
                ACCESS.GET.MODE | PUBLIC
                ACCESS.GET.MODE | GROUP
                ACCESS.GET.MODE | HARDCORE
                返回：
                ACCESS.EXEC | ACCESS.GET.MODE | PUBLIC; GROUP; HARDCORE
                ACCESS.EXEC | ACCESS.GET.MODE | PUBLIC
                ACCESS.EXEC | ACCESS.GET.MODE | GROUP
                ACCESS.EXEC | ACCESS.GET.MODE | HARDCORE
                */
                if(headerExt==""){
                    if(msg1==""){
                        msg1=(string)user;
                    }
                    result=(string)getAccess((key)msg1);
                }
                else if(headerExt=="READY"){
                    llMessageLinked(LINK_THIS, ACCESS_MSG_NUM, "ACCESS.READY", NULL_KEY);
                }
                else if(headerExt=="OWNER"){
                    result=llDumpList2String(ownerList, ";");
                }
                else if(headerExt=="TRUST"){
                    result=llDumpList2String(trustList, ";");
                }
                else if(headerExt=="BLACK"){
                    result=llDumpList2String(blackList, ";");
                }
                else if(headerExt=="NOTIFY"){
                    notifyAccess();
                }
                else if(headerExt=="MODE"){
                    if(msg1==""){
                        list modes=[
                            publicMode,
                            groupMode,
                            hardcore,
                            autoLock,
                            globalExceptions
                        ];
                        result=llDumpList2String(modes, ";");
                    }
                    else if(msg1=="PUBLIC"){
                        result=(string)publicMode;
                    }
                    else if(msg1=="GROUP"){
                        result=(string)groupMode;
                    }
                    else if(msg1=="HARDCORE"){
                        result=(string)hardcore;
                    }
                    else if(msg1=="AUTOLOCK"){
                        result=(string)autoLock;
                    }
                    else if(msg1=="EXCEPTIONS"){
                        result=(string)globalExceptions;
                    }
                }
            }
            else if(headerSub=="SET"){
                /*
                设置ROOT主人，格式：标头 | UUID
                ACCESS.SET.ROOT | UUID
                设置公开、群组、硬核模式
                ACCESS.SET.MODE | PUBLIC | 1/0
                ACCESS.SET.MODE | GROUP | 1/0
                ACCESS.SET.MODE | HARDCORE | 1/0
                */
                if(headerExt=="ROOT"){
                    if(headerExt2==""){
                        result=(string)setRootOwner((key)msg1);
                    }
                    else if(headerExt2=="KEEP"){
                        if(llList2Key(ownerList, 0) == NULL_KEY || llList2Key(ownerList, 0) == llGetOwner()){
                            result=(string)setRootOwner((key)msg1);
                        }
                    }
                }
                else if(headerExt=="MODE"){
                    if(msg1=="PUBLIC"){
                        result=(string)setAccessMode("public", (integer)msg2);
                    }
                    if(msg1=="GROUP"){
                        result=(string)setAccessMode("group", (integer)msg2);
                    }
                    if(msg1=="HARDCORE"){
                        result=(string)setAccessMode("hardcore", (integer)msg2);
                    }
                    if(msg1=="AUTOLOCK"){
                        result=(string)setAccessMode("autoLock", (integer)msg2);
                    }
                    if(msg1=="EXCEPTIONS"){
                        result=(string)setAccessMode("autoLock", (integer)msg2);
                        
                    }
                }
            }
            else if(headerSub=="RESET"){
                /*
                重置（逃跑）
                ACCESS.RESET
                */
                result=(string)setAccessMode("escape", 1);
            }
            else if(headerSub=="LOAD"){
                /*
                读取Access记事卡
                ACCESS.LOAD | file1
                回调：
                ACCESS.EXEC | ACCESS.LOAD | 1
                读取记事卡成功后的回调
                ACCESS.LOAD.NOTECARD | file1 | 1
                */
                if(headerExt==""){
                    // result=(string)readAccessNotecards(msg1);
                    readAccessLine=0;
                    curAccessName=msg1;
                    readAccessName=accessHeader+msg1;
                    if (llGetInventoryType(readAccessName) == INVENTORY_NOTECARD) {
                        llOwnerSay("Begin reading access settings: "+msg1);
                        readAccessQuery=llGetNotecardLine(readAccessName, readAccessLine); // 通过给readAccessQuery赋llGetNotecardLine的key，从而触发datasever事件
                        // 后续功能交给下方datasever处理
                        result="1";
                    }else{
                        llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.LOAD.NOTECARD|"+msg1+"|0", NULL_KEY);
                        notifyAccess(); // 文件不存在时，直接发送权限变更通知
                        result="0";
                    }
                }
                /*
                读取Access记事卡列表
                ACCESS.LOAD.LIST
                回调：
                ACCESS.EXEC | ACCESS.LOAD.LIST | access_a1, access_a2, access_a3, ...
                */
                if(headerExt=="LIST"){
                    // result=(string)list2Data(getAccessNotecards());
                    list accessList=[];
                    integer count = llGetInventoryNumber(INVENTORY_NOTECARD);
                    integer i;
                    for (i=0; i<count; i++){
                        string notecardName = llGetInventoryName(INVENTORY_NOTECARD, i);
                        if(llGetSubString(notecardName, 0, llStringLength(accessHeader)-1)==accessHeader){
                            accessList+=[llGetSubString(notecardName, llStringLength(accessHeader), -1)];
                        }
                    }
                    result=llDumpList2String(accessList, ";");
                }
            }
            else if(headerSub=="MENU"){
                /*
                显示菜单
                ACCESS.MENU | 上级菜单名
                */
                showAccessMenu(msg1, user);
            }
            if(result!=""){
                llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.EXEC|"+msgHeader+"|"+result, user);
                notifyAccess();
            }
        }
        else if(headerMain == "MENU" && headerSub == "ACTIVE") {
            if(msg2==accessMenuText){
                // llSensor("", NULL_KEY, AGENT, 96.0, PI);
                showAccessMenu(msg1, user);
            }
            else if(msg1==accessMenuName && msg2!=""){
                // llSensor("", NULL_KEY, AGENT, 96.0, PI);
                showAccessSubMenu("sub", msg2, user);
            }
            else if(msg1==accessSubMenuName && msg2!=""){
                // 设置主人、信任、黑名单时，先扫描再打开菜单
                if(msg2=="SetRoot" || msg2=="AddOwner" || msg2=="AddTrust" || msg2=="AddBlack"){
                    accessActiveFlag=msg2;
                    accessCurUser=user;
                    llSensor("", NULL_KEY, AGENT, 96.0, PI);
                }else{
                    showAccessSubMenu("active", msg2, user);
                }
            }
            else if(msg1==accessActiveMenuName && msg2!=""){
                integer menuActiveFlag=-999;
                list buList=llParseStringKeepNulls(msg2,[". "],[""]);
                integer buIndex=llList2Integer(buList,0);
                string buName=llList2String(buList,1);
                key buUser=NULL_KEY;
                if(accessActiveFlag=="SetRoot"){
                    buUser=llList2Key(sensorUserList, ((integer)buIndex));
                    menuActiveFlag=setRootOwner(buUser);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Your %1% is set to %2%.%%;Root;"+userInfo(buUser), user);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% has set you as %2%.%%;"+userInfo(user)+";Root", buUser);
                    sensorUserList=[];
                }
                else if(accessActiveFlag=="AddOwner"){
                    buUser=llList2Key(sensorUserList, ((integer)buIndex));
                    menuActiveFlag=addOwner(buUser, TRUE);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You have added %1% to %2%.%%;"+userInfo(buUser)+";OwnerList", user);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% has added you to %2%.%%;"+userInfo(user)+";OwnerList", buUser);
                    sensorUserList=[];
                }
                else if(accessActiveFlag=="AddTrust"){
                    buUser=llList2Key(sensorUserList, ((integer)buIndex));
                    menuActiveFlag=addTrust(buUser, TRUE);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You have added %1% to %2%.%%;"+userInfo(buUser)+";TrustList", user);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% has added you to %2%.%%;."+userInfo(user)+";TrustList", buUser);
                    sensorUserList=[];
                }
                else if(accessActiveFlag=="AddBlack"){
                    buUser=llList2Key(sensorUserList, ((integer)buIndex));
                    menuActiveFlag=addBlack(buUser, TRUE);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You have added %1% to %2%.%%;"+userInfo(buUser)+";BlackList", user);
                    sensorUserList=[];
                }
                else if(accessActiveFlag=="RemoveOwner"){
                    //key u=llList2Key(ownerList, (integer)buIndex); // Owner从1开始，第0个是root，因此不减1
                    //removeOwner(u);
                    // owner只能删除自己，因此从ownerList中找到用户名并删除
                    integer u;
                    for(u=1; u<llGetListLength(ownerList); u++){
                        buUser=llList2Key(ownerList, u);
                        // string name=userName(buUser,1);
                        string name=llGetUsername(buUser);
                        if(name==buName){
                            menuActiveFlag=addOwner(buUser, FALSE);
                        }
                    }
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You have removed %1% from %2%.%%;"+userInfo(buUser)+";OwnerList", user);
                }
                else if(accessActiveFlag=="RemoveTrust"){
                    buUser=llList2Key(trustList, ((integer)buIndex)-1);
                    menuActiveFlag=addTrust(buUser, FALSE);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You have removed %1% from %2%.%%;"+userInfo(buUser)+";TrustList", user);
                }
                else if(accessActiveFlag=="RemoveBlack"){
                    buUser=llList2Key(blackList, ((integer)buIndex)-1);
                    menuActiveFlag=addBlack(buUser, FALSE);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|You have removed %1% from %2%.%%;"+userInfo(buUser)+";BlackList", user);
                }
                showAccessMenu(accessParentMenuName, user);
                if(menuActiveFlag!=-999){
                    string buUserName="";
                    if(buUser!=NULL_KEY){
                        buUserName=" "+userInfo(buUser);
                    }
                    // llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT|%1% %2% success!%%;"+accessActiveFlag+";"+buUserName, user);
                    notifyAccess();
                }
            }
            else if(msg1=="AccessEscape"){
                if(msg2=="Yes"){
                    // llOwnerSay("You have escaped successful.");
                    if(setAccessMode("escape", 1)){
                        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT|You have escaped successful.", user);
                    }
                }else{
                    showAccessMenu(accessParentMenuName, user);
                }
            }
            else if(msg1=="AccessClearAll"){
                if(msg2=="Yes"){
                    // llOwnerSay("You have escaped successful.");
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT|Your access data are all cleared and reset.", user);
                    setAccessMode("clear", 1);
                }else{
                    showAccessMenu(accessParentMenuName, user);
                }
            }
        }
        else if (headerMain == "RLV" && includes(msgHeader, "EXEC") && (includes(msgHeader, "CLEAR") || includes(msgHeader, "APPLY.ALL"))) {
            applyRLVExcepts(TRUE, NULL_KEY);
        }
        // llSleep(0.01);
        // llOwnerSay("Access Memory Used: "+(string)llGetUsedMemory()+"/"+(string)(65536-llGetUsedMemory())+" Free: "+(string)llGetFreeMemory());
    }

    sensor(integer detected) {
        sensorUserList=[];
        if(REZ_MODE==FALSE){
            sensorUserList+=[llGetOwner()]; // 穿在身上时，添加自己
        }
        integer i;
        for (i = 0; i < detected && i<maxSensor; i++) {
            key uuid = llDetectedKey(i);
            sensorUserList+=uuid;
        }
        showAccessSubMenu("active", accessActiveFlag, accessCurUser);
    }
    no_sensor(){
        sensorUserList=[];
        if(REZ_MODE==FALSE){
            sensorUserList+=[llGetOwner()]; // 穿在身上时，添加自己
        }
        showAccessSubMenu("active", accessActiveFlag, accessCurUser);
    }

    dataserver(key query_id, string data){
        if (query_id == readAccessQuery) { // 通过readAccessNotecards触发读取记事卡事件，按行读取配置并应用。
            while(TRUE){
                string temp=llGetNotecardLineSync(readAccessName, readAccessLine);
                if(temp!=NAK){
                    data=temp;
                }
                if (data == EOF) {
                    llOwnerSay("Finished reading access config: "+curAccessName);
                    llMessageLinked(LINK_SET, ACCESS_MSG_NUM, "ACCESS.LOAD.NOTECARD|"+curAccessName+"|1", NULL_KEY); // 成功读取记事卡后回调
                    notifyAccess();
                    readAccessQuery=NULL_KEY;
                    jump end;
                } else {
                    /*
                    root=uuid
                    owner=uuid1;uuid2;uuid3;...
                    trust=uuid1;uuid2;uuid3;...
                    black=uuid1;uuid2;uuid3;...
                    public=1
                    group=0
                    hardcore=0
                    lock=1
                    */
                    if(data!="" && llGetSubString(data,0,0)!="#"){
                        list accStrSp=llParseStringKeepNulls(data, ["="], []);
                        string accName=llList2String(accStrSp,0);
                        list accData=strSplit(llList2String(accStrSp,1), ";");

                        if(accName=="root"){
                            // 当库存发生变化时，会读取access文件。为了防止修改其他数据影响rootOwner，因此只有在脚本重置后，root为玩家自己时，才应用此项
                            if(llList2Key(ownerList, 0) == NULL_KEY || llList2Key(ownerList, 0) == llGetOwner()){
                                setRootOwner(llList2Key(accData, 0));
                            }
                        }
                        else if(accName=="owner"){
                            integer i;
                            for(i=0; i<llGetListLength(accData); i++){
                                addOwner(llList2Key(accData, i), TRUE);
                            }
                        }
                        else if(accName=="trust"){
                            integer i;
                            for(i=0; i<llGetListLength(accData); i++){
                                addTrust(llList2Key(accData, i), TRUE);
                            }
                        }
                        else if(accName=="black"){
                            integer i;
                            for(i=0; i<llGetListLength(accData); i++){
                                addBlack(llList2Key(accData, i), TRUE);
                            }
                        }
                        else if(accName=="public"){
                            setAccessMode("public", llList2Integer(accData, 0));
                        }
                        else if(accName=="group"){
                            setAccessMode("group", llList2Integer(accData, 0));
                        }
                        else if(accName=="hardcore"){
                            setAccessMode("hardcore", llList2Integer(accData, 0));
                        }
                        else if(accName=="lock"){
                            setAccessMode("autoLock", llList2Integer(accData, 0));
                        }
                    }

                    // increment line count
                    ++readAccessLine;
                    //request next line of notecard.
                    if(temp==NAK){
                        readAccessQuery=llGetNotecardLine(readAccessName, readAccessLine);
                        jump end;
                    }
                }
            }
            @end;
        }
    }
}