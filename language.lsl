initConfig(){
    defaultLanguage="English";
}
/*CONFIG END*/
/*
Name: Language
Author: JMRY
Description: A better language management system, use link_message to operate languages.

***更新记录***
- 1.0.15 20261223
    - 优化菜单语言显示功能。

- 1.0.14 20261216
    - 加入内存检测功能。
    - 优化内存占用。

- 1.0.13 20261123
    - 优化语言文件不存在或读取失败时的提示。
    - 修复读取语言时，有概率失败的bug。

- 1.0.12 20260807
    - 修复读取记事卡列表错误的bug。

- 1.0.11 20260428
    - 加入记录当前语言的名字的功能。

- 1.0.10 20260419
    - 加入\NL不进行语言匹配功能。

- 1.0.9 20260404
    - 加入脚本重置时，重新读取默认语言功能。

- 1.0.8 20260322
    - 优化代码结构和函数调用。

- 1.0.7 20260311
    - 优化性能和内存占用。
    - 优化记事卡读取速度。

- 1.0.6 20260228
    - 优化读取语言文本文件的逻辑。
    - 移除库存变更时重新读取语言的功能。

- 1.0.5 20251128
    - 加入指令显示菜单功能。

- 1.0.4 20251119
    - 加入按当前语言输出指定内容功能。

- 1.0.3 20251114
    - 修复语言系统失效的bug。

- 1.0.2 20250806
    - 优化内存占用。

- 1.0.1 20250627
    - 加入语言系统初始化及回调功能。

- 1.0 20250625
    - 从菜单模块迁移语言功能。
***更新记录***
*/

/*
TODO:
*/

/*
基础功能依赖函数
*/
integer includes(string src, string target){
    integer startPos = llSubStringIndex(src, target);
    if(~startPos){
        return TRUE;
    }else{
        return FALSE;
    }
}

string trim(string k){
    string t=k;
    integer i;
    list boolList=llParseStringKeepNulls(boolStrList,["|"],[""]);
    for(i=0; i<llGetListLength(boolList); i++){
        t=llReplaceSubString(t,llList2String(boolList, i)+" ", "", 0);
    }
    return llStringTrim(t, STRING_TRIM);
}

list strSplit(string m, string sp){
    list pl=llParseStringKeepNulls(m,[sp],[""]);
    list temp=[];
    integer i;
    for(i=0; i<llGetListLength(pl); i++){
        temp+=[trim(llList2String(pl, i))];
    }
    return temp;
}
string strJoin(list m, string sp){
    return llDumpList2String(m, sp);
}

// string bundleSplit="&&";
list bundle2List(string b){
    return strSplit(b, "&&");
}
string list2Bundle(list b){
    return strJoin(b, "&&");
}

// string messageSplit="|";
list msg2List(string m){
    return strSplit(m, "|");
}
string list2Msg(list m){
    return strJoin(m, "|");
}

// string dataSplit=";";
list data2List(string d){
    return strSplit(d, ";");
}
string list2Data(list d){
    return strJoin(d, ";");
}

/*
多语言通用方法。
设置语言（文字KEY，文字值），返回：当前语言的KEY对应文字
获取语言（文字KEY），返回：当前语言的KEY对应文字
*/

/*
请将如下脚本复制到需要语言功能的场合，并在语言发生变更（LANGUAGE.ACTIVE | LAN_NAME）时调用applyLanguage
*/
integer hasLanguage=FALSE;
initLanguage(){
    hasLanguage=FALSE;
    llMessageLinked(LINK_SET, LAN_MSG_NUM, "LANGUAGE.INIT", llGetOwner()); // 得到语言系统初始化确认时，将hasLanguage置为TRUE。
}

string lanLinkHeader="LAN_";
list clearLanguage(){
    return llLinksetDataDeleteFound(lanLinkHeader, "");
}

integer setLanguage(string k, string v){
    return llLinksetDataWrite(lanLinkHeader+k, v);
}

string getLanguage(string k){
    if(!hasLanguage){
        return llReplaceSubString(k, "\\NL", "", 0);
    }
    if(llGetSubString(k, 0, 2)=="\\NL"){
		return llReplaceSubString(k, "\\NL", "", 0);
	}
    k=llReplaceSubString(llReplaceSubString(k,"\\n","\n",0),"\n","\\n",0); // 替换换行符\n。将转义的\\n替换回去再替换
    string curVal=llLinksetDataRead(lanLinkHeader+k);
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
    integer curIndex=0;
    integer pageLimit=50;
    list lanKeyList;
    while(TRUE){
        lanKeyList=llLinksetDataListKeys(curIndex, pageLimit);
        if(lanKeyList==[]){
            return v;
        }
        integer i;
        for(i=0; i<llGetListLength(lanKeyList); i++){
            string curKey=llList2String(lanKeyList, i);
            if(llSubStringIndex(curKey, lanLinkHeader)==0){
                string curVal=llLinksetDataRead(curKey);
                if(curVal==v){
                    return llReplaceSubString(curKey, lanLinkHeader, "", 0);
                }
            }
        }
        curIndex+=pageLimit;
    }
    return v;
}

string getLanguageVar(string k){ // 拼接字符串方法，用于首尾拼接变量等内容。格式：Text text %1% %2%.%%var1;var2
    list ksp=llParseStringKeepNulls(k, ["%%;"], [""]); // ["Text text %1% %2%.", "var1;var2"]
    string text=getLanguage(trim(llList2String(ksp, 0)));
    list var=strSplit(llList2String(ksp, 1), ";"); // ["var1", "var2"]
    integer i;
    for(i=0; i<llGetListLength(var); i++){
        integer vi=i+1;
        text=llReplaceSubString(text, "%"+(string)vi+"%", getLanguage(llList2String(var, i)), 0);
        text=llReplaceSubString(text, "%b"+(string)vi+"%", getLanguageBool("["+llList2String(var, i)+"]"), 0);
    }
    return text;
}

string defaultBoolStrList="◇|◆";
string boolStrList=defaultBoolStrList;
string getLanguageBool(string k){ // 拼接字符串方法之开关，根据传入字符串来判断开关并显示。格式：[0/1]BUTTON_NAME，返回：◇ 按钮名 / ◆ 按钮名
    //return getLanguageVar(k, LVPOS_BEFORE, llList2String(boolStrList,bool));
    list boolList=strSplit(boolStrList, "|");
    integer bool=FALSE;
    if(includes(k, "[1]")){
        bool=TRUE;
    }else if(includes(k, "[0]")){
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

integer applyLanguage(){
    setLanguage("_CUR_LANGUAGE", "LANGUAGE_"+curLanName);
    string switchStr=getLanguage("ButtonSwitch"); // 更改开关样式。格式：关|开
    if(switchStr=="ButtonSwitch"){ // 如果返回的是buttonSwitch（即不存在此字段，则应用默认样式）
        boolStrList=defaultBoolStrList;
    }else{
        boolStrList=switchStr;
    }
    return TRUE;
}
/*
请将如上脚本复制到需要语言功能的场合，并在语言发生变更（LANGUAGE.ACTIVE | CN）时调用applyLanguage
*/

/*
读取语言记事卡通用方法
*/
string lanHeader="lan_"; // 语言文件名记事卡前缀lan_语言名（英文），如：lan_CN，lan_EN，lan_JP等
list getLanguageNotecards(){
    list lanList=[];
    integer count = llGetInventoryNumber(INVENTORY_NOTECARD);
    integer i;
    for (i=0; i<count; i++){
        string notecardName = llGetInventoryName(INVENTORY_NOTECARD, i);
        if(llGetSubString(notecardName, 0, llStringLength(lanHeader)-1)==lanHeader){
            lanList+=[llGetSubString(notecardName, llStringLength(lanHeader), -1)];
        }
    }
    return lanList;
}

string defaultLanguage="";
key readLanQuery=NULL_KEY;
integer readLanLine=0;
string readLanName="";
string curLanName="";
key curLanUser=NULL_KEY;
string readLanguageNotecards(string lname, key user){
    readLanLine=0;
    curLanName=lname;
    readLanName=lanHeader+lname;
    curLanUser=user;
    clearLanguage();
    if (llGetInventoryType(readLanName) == INVENTORY_NOTECARD) {
        // llRegionSayTo(showMenuUser, 0, "Begin reading language "+lname+".");
        llRegionSayTo(curLanUser, 0, getLanguageVar("Begin reading language %1%.%%;"+lname));
        readLanQuery=llGetNotecardLine(readLanName, readLanLine); // 通过给readLanQuery赋llGetNotecardLine的key，从而触发datasever事件
        // 后续功能交给下方datasever处理
        return lname;
    }else{
        llRegionSayTo(curLanUser, 0, getLanguageVar("Not found language %1%!%%;"+lname));
        applyLanguage();
        return lname+"_NOT_FOUND";
    }
}

string languageMenu="languageMenu";
showLanguageMenu(string parent, key user){
    string menuName=languageMenu;
    // string menuText="Set menu language, current: %1%.%%;"+llGetSubString(readLanName, 4, -1);
    string menuText="Set menu language, current: %1%.%%;"+llReplaceSubString(llLinksetDataRead("_CUR_LANGUAGE"), "LANGUAGE_", "", 0);
    list menuList=getLanguageNotecards();
    string menuParent=parent;
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN.RESET|"+menuName+"|"+menuText+"|"+list2Data(menuList)+"|"+menuParent, user);
    // registMenu(menuName, menuText, menuList, menuParent);
    // executeMenu(menuName, TRUE, user);
}

integer MENU_MSG_NUM=1000;
integer LAN_MSG_NUM=1003;
default{
    state_entry(){
        hasLanguage=TRUE;
        if(defaultLanguage!=""){
            llMessageLinked(LINK_SET, LAN_MSG_NUM, "LANGUAGE.CHANGE|"+defaultLanguage, llGetOwner());
        }
    }
    changed(integer change){
        if(change & CHANGED_OWNER){
            llResetScript();
        }
        // if(change & CHANGED_INVENTORY){
        //     hasLanguage=TRUE;
        //     if(curLanName=="") return;
        //     key user=llGetOwner();
        //     list lanChanList=[
        //         "LAN.CHANGE",
        //         curLanName
        //     ];
        //     llMessageLinked(LINK_SET, LAN_MSG_NUM, list2Msg(lanChanList), user);
        // }
    }
    link_message(integer sender_num, integer num, string msg, key user){
        if(num!=LAN_MSG_NUM && num!=MENU_MSG_NUM){
            return;
        }
        /*
        语言加载完毕回调
        LANGUAGE.ACTIVE | CN
        */

        list lanCmdList=msg2List(msg);
        string lanCmdStr=llList2String(lanCmdList, 0);
        list lanCmdGroup=llParseStringKeepNulls(lanCmdStr, ["."], [""]);

        string lanCmd=llList2String(lanCmdGroup, 0);
        string lanCmdSub=llList2String(lanCmdGroup, 1);
        string lanCmdExt=llList2String(lanCmdGroup, 2);

        string lanName=llList2String(lanCmdList, 1);
        string lanText=llList2String(lanCmdList, 2);
        string lanExt =llList2String(lanCmdList, 3);

        if((lanCmd=="LAN" || lanCmd=="LANGUAGE") && lanCmdSub!="EXEC"){
            string result="";
            /*
            初始化语言系统
            LAN.INIT
            LANGUAGE.INIT
            回调
            LANGUAGE.EXEC | LAN.INIT | 1
            */
            if(lanCmdSub=="INIT"){
                hasLanguage=TRUE;
                result=(string)TRUE;
            }
            /*
            加载语言
            LAN.LOAD | CN
            LANGUAGE.LOAD | CN
            切换语言
            LAN.CHANGE | CN
            LANGUAGE.CHANGE | CN
            回调：
            LANGUAGE.EXEC | LAN.LOAD | 1
            */
            if(lanCmdSub=="LOAD" || lanCmdSub=="CHANGE"){
                result=(string)readLanguageNotecards(lanName, user);
            }
            /*
            获取语言文本
            LAN.GET | Key1; Key2; Key3
            LAN.GETV | Key1; Key2; Key3
            LANGUAGE.GET | Key1; Key2; Key3
            LANGUAGE.GETV | Key1; Key2; Key3
            LANGUAGE.GETKEY | Lan1; Lan2; Lan3
            LANGUAGE.GETNAME
            回调：
            LANGUAGE.EXEC | LAN.LAN.GET | Lan1; Lan2; Lan3
            LANGUAGE.EXEC | LAN.LAN.GETV | Lan1; Lan2; Lan3
            LANGUAGE.EXEC | LAN.LAN.GETKEY | Key1; Key2; Key3
            LANGUAGE.EXEC | LAN.LAN.GETNAME | CN
            */
            else if(lanCmdSub=="GET"){
                list kList=data2List(lanName);
                integer count=llGetListLength(kList);
                if(count>0){
                    list lList=[];
                    integer i;
                    for(i=0; i<count; i++){
                        lList+=getLanguage(llList2String(kList,i)); // 此处获取的是原始的语言文本，不能拼接变量，因此用gl而不是glv
                    }
                    result=list2Data(lList);
                }else{
                    result=list2Data(kList); // GET参数为空时，返回所有语言key、val的list
                }
            }
            else if(lanCmdSub=="GETV"){
                list kList=data2List(lanName);
                list lList=[];
                integer count=llGetListLength(kList);
                integer i;
                for(i=0; i<count; i++){
                    lList+=getLanguageVar(llList2String(kList,i)); // 此处获取的是拼接变量的语言文本
                }
                result=list2Data(lList);
            }
            else if(lanCmdSub=="GETKEY"){
                list lList=data2List(lanName);
                list kList=[];
                integer count=llGetListLength(kList);
                integer i;
                for(i=0; i<count; i++){
                    kList+=getLanguageKey(llList2String(lList,i));
                }
                result=list2Data(kList);
            }
            else if(lanCmdSub=="GETNAME"){
                result=curLanName;
            }
            /*
            语言系统文本输出
            LAN.OUT.<TYPE> | TEXT | CHANNEL | USER
            LANGUAGE.OUTPUT.<TYPE> | TEXT | CHANNEL | USER
            */
            else if(lanCmdSub=="OUT" || lanCmdSub=="OUTPUT"){
                string outputText=getLanguageVar(lanName);
                integer outputChannel=(integer)lanText;
                key outputUser=(key)lanExt;
                if(lanCmdExt=="" || lanCmdExt=="OWNER" || lanCmdExt=="SELF"){
                    llOwnerSay(outputText);
                }else if(lanCmdExt=="SAY"){
                    llSay(outputChannel, outputText);
                }else if(lanCmdExt=="WHISPER"){
                    llWhisper(outputChannel, outputText);
                }else if(lanCmdExt=="SHOUT"){
                    llShout(outputChannel, outputText);
                }else if(lanCmdExt=="TO"){
                    llRegionSayTo(outputUser, outputChannel, outputText);
                }else if(lanCmdExt=="REGION"){
                    llRegionSay(outputChannel, outputText);
                }
            }
            /*
            获取内存占用信息
            LANGUAGE.MEMORY
            LANGUAGE.MEMORY.OUT
            返回：
            LANGUAGE.EXEC | LANGUAGE.MEMORY | 已用内存; 空闲内存; 可用内存
            LANGUAGE MEMORY USED: 已用内存/空闲内存 FREE: 可用内存
            */
            else if(lanCmdSub=="MEMORY"){
                result=(string)llGetUsedMemory()+";"+(string)(65536-llGetUsedMemory())+";"+(string)llGetFreeMemory();
                if(lanCmdExt=="OUT"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% MEMORY USED: %2%/%3% FREE: %4%%%;"+lanCmd+";"+result, user);
                }
            }
            else if(lanCmdSub=="MENU"){
                showLanguageMenu(lanName, user);
            }
            if(result!=""){
                llMessageLinked(LINK_SET, LAN_MSG_NUM, "LANGUAGE.EXEC|"+lanCmdStr+"|"+result, user); // 菜单处理完成后的回调
            }
        }
        else if(lanCmd=="MENU" && lanCmdSub=="ACTIVE"){
            if(lanText=="Language"){
                showLanguageMenu(lanName, user);
            }else if(lanName=="languageMenu" && lanText!=""){
                //readLanguageNotecards(menuText); // 由于需要语言的执行回调LANGUAGE.EXEC，因此不允许直接调用
                llMessageLinked(LINK_SET, LAN_MSG_NUM, "LANGUAGE.CHANGE|"+lanText, user);
            }
        }
    }
    dataserver(key query_id, string data){
        if (query_id == readLanQuery) { // 通过readLanguageNotecards触发读取记事卡事件，按行读取指定语言文本（readLanName）并设置语言。
            while(TRUE){
                string temp=llGetNotecardLineSync(readLanName, readLanLine);
                if(temp!=NAK){
                    data=temp;
                }
                if(data != EOF){
                    // data: language key=language value
                    list lanStrSp=llParseStringKeepNulls(data, ["="], []);
                    string lanKey=llList2String(lanStrSp,0);
                    string lanVal=llList2String(lanStrSp,1);
                    setLanguage(lanKey, lanVal);
                    // increment line count
                    ++readLanLine;
                    //request next line of notecard.
                    if(temp==NAK){
                        readLanQuery=llGetNotecardLine(readLanName, readLanLine);
                        jump end;
                    }
                }else{
                    // llRegionSayTo(showMenuUser, 0, "Finished reading language "+readLanName+".");
                    llRegionSayTo(curLanUser, 0, getLanguageVar("Finished reading language %1%.%%;"+curLanName));
                    applyLanguage();
                    llMessageLinked(LINK_SET, LAN_MSG_NUM, "LANGUAGE.ACTIVE|"+curLanName, curLanUser);
                    readLanQuery=NULL_KEY;
                    curLanUser=NULL_KEY;
                    jump end;
                }
            }
            @end;
        }
    }
}