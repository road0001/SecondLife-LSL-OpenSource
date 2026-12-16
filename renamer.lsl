initConfig(){
    standalone=FALSE;
    renamerBool=FALSE;
    renamerChannel=(integer)(99999999 - llFrand(10000000));
    renamerName=RENAMER_FULL_NAME;
    confusionReplaceEn=["f", "h", "m", "n"];
    confusionReplaceCn=["咕", "呜", "唔", "姆"];
    renamerConfusion="None"; // None, Loose, Middle, Strict, Muffle
    renamerConfusionMuffleText="";
    renamerConfusionOOC=TRUE;
    allowHive=FALSE;
    renamerHive=FALSE;
    renamerPrimary=TRUE;
    renamerVoice="";
    renamerVolume=1.0;
    renamerType=0; // 0: Say; 1: Whisper; 2: Shour; 3: RegionSay
}
/*CONFIG END*/
/*
Name: Renamer
Author: JMRY
Description: A better RLV Renamer management system, use link_message to operate Renamer restraints.

***更新记录***
- 1.2 20261216
    - 加入内存检测功能。
    - 加入功能开关的提示文本。
    - 优化代码结构和内存占用。
    - 修复一些bugs。

- 1.1.15 20261102
    - 修复声音使用UUID时无法播放的bug。

- 1.1.14 20260828
    - 加入为其他Renamer让步的机制。
    - 加入Renamer优先级功能。

- 1.1.13 20260807
    - 修复读取记事卡列表错误的bug。

- 1.1.12 20260430
    - 加入可独立使用功能。

- 1.1.11 20260428
    - 修复报错。

- 1.1.10 20260427
    - 加入自定义混淆替换文字功能。

- 1.1.9 20260406
    - 优化REZ模式下，玩家UUID的识别效果。

- 1.1.8 20260402
    - 加入音频检测是否存在功能。
    - 修复REZ模式下，转发的说话内容显示错误的bug。

- 1.1.7 20260330
    - 优化Renamer开关和联动锁检测逻辑。
    - 优化REZ模式下的说话效果。

- 1.1.6 20260327
    - 调整声音触发逻辑，发送/me手势时不触发声音。

- 1.1.5 20260319
    - 加入Renamer说话通知。
    - 加入随机音效白名单功能。

- 1.1.4 20260313
    - 加入消音时自动说的文字。
    - 修复消音文本名字错误的bug。

- 1.1.3 20260311
    - 优化记事卡读取速度。
    - 修复Renamer读取记事卡回调错误的bug。

- 1.1.2 20260310
    - 加入获取初始化完成的指令。

- 1.1.1 20260301
    - 优化初始化流程。

- 1.1 20260224
    - 加入读取记事卡功能。
    - 加入自定义配置功能。
    - 加入自定义配置混淆功能。

- 1.0.9 20260207
    - 优化文本提示。
    - 优化全名的显示逻辑。

- 1.0.8 20260202
    - 加入说话模式切换（正常、低语）功能。

- 1.0.7 20260130
    - 修复在Rez模式下，输出异常指令的bug。

- 1.0.6 20260128
    - 加入随机播放声音功能。
    - 优化大写字母混淆算法。
    - 优化内存占用。
    - 修复单字输出两个混淆字符的bug。

- 1.0.5 20260127
    - 加入Hive开关以禁用/启用Hive功能。
    - 优化Hive模式和说话混淆的逻辑。

- 1.0.4 20260126
    - 加入说话混淆功能。
    - 加入Hive私有频道功能。
    - 调整默认名字为玩家Legacy名。

- 1.0.3 20260111
    - 加入接收到RLV清空通知（@clear）时，恢复Renamer的RLV状态功能。

- 1.0.2 20260108
    - 加入改名后的文本通知。

- 1.0.1 20251203
    - 加入说话时触发音效功能和菜单。

- 1.0 20241226
    - 从RLV迁移Renamer功能。
***更新记录***
*/

/*
TODO:
- ~混淆模式~
- ~Renamer触发声音~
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
    return "secondlife:///app/agent/"+(string)user+"/inspect";
}

list strSplit(string m, string sp){
    list pl=llParseStringKeepNulls(m,[sp],[""]);
    list temp=[];
    integer i;
    for(i=0; i<llGetListLength(pl); i++){
        temp+=[llStringTrim(llList2String(pl, i), STRING_TRIM)];
    }
    return temp;
}

/*
设置RLV，参数：RLV指令，RLV值
*/
integer RLVRS=-1812221819; // default relay channel
integer RLV_MODE=0; // 0： wear mode；1：rez mode say；2：rez mode whisper；3：rez mode shout；else：rez mode regionSayTo
key VICTIM_UUID=NULL_KEY;

integer executeRLV(string rlv){
    rlv="@"+llReplaceSubString(rlv, "@", "", 0); // 去除@开头
    if(RLV_MODE==0){
        llOwnerSay(rlv);
    }else{
        string rlvCmdName="RENAMER_EXECUTE_" + llGetObjectName();
        list rlvExecList =[rlvCmdName, VICTIM_UUID, llReplaceSubString(rlv,",","|",0)];
        string rlvExecStr=llDumpList2String(rlvExecList, ",");
        if(RLV_MODE==1){
            llSay(RLVRS,rlvExecStr);
        }else if(RLV_MODE==2){
            llWhisper(RLVRS,rlvExecStr);
        }else if(RLV_MODE==3){
            llShout(RLVRS,rlvExecStr);
        }else{
            llRegionSay(RLVRS,rlvExecStr);
        }
    }
    return RLV_MODE;
}

integer isLocked=FALSE;
key lockUser=NULL_KEY;
integer lockRLVConnect=TRUE;
integer curRenamerBool;
integer setLock(integer bool, key user){
    if(bool==-1){
        if(isLocked==FALSE){
            bool=TRUE;
        }else{
            bool=FALSE;
        }
    }
    if(bool==0){
        lockUser=NULL_KEY;
        if(lockRLVConnect==TRUE){ // 锁和Renamer联动时，解锁清空所有限制，但保留Renamer状态
            curRenamerBool=renamerBool;
            renamerEnabled(FALSE);
        }
    }else{
        lockUser=user;
        if(lockRLVConnect==TRUE){ // 锁和RLV联动时，锁定即应用之前的Renamer
            renamerEnabled(curRenamerBool);
        }
    }
    isLocked=bool;
    return bool;
}

/*
Renamer功能
*/
integer renamerChannel;
integer renamerListenHandle;
integer renamerNotifyListenHandle;
integer renamerStatusListenHandle;

integer renamerBool;
integer renamerOverlap=FALSE;
integer renamerPrimary=FALSE;
integer renamerEnabled(integer bool){
    if(bool==-1){
        if(renamerBool==FALSE){
            bool=TRUE;
        }else{
            bool=FALSE;
        }
    }
    renamerOverlap=FALSE;
    if(bool==TRUE){
        renamerListenHandle=llListen(renamerChannel, "", NULL_KEY, "");
        renamerNotifyListenHandle=llListen(renamerChannel+1, "", NULL_KEY, "");
        renamerStatusListenHandle=llListen(renamerChannel+2, "", NULL_KEY, "");
        executeRLV("redirchat:"+(string)renamerChannel+"=add");
        executeRLV("rediremote:"+(string)renamerChannel+"=add");
        executeRLV("notify:"+(string)(renamerChannel+1)+";redir=add");
        executeRLV("emote=add");
    }else{
        executeRLV("redirchat:"+(string)renamerChannel+"=rem");
        executeRLV("rediremote:"+(string)renamerChannel+"=rem");
        executeRLV("notify:"+(string)(renamerChannel+1)+";redir=rem");
        executeRLV("emote=rem");
        llListenRemove(renamerListenHandle);
        llListenRemove(renamerNotifyListenHandle);
        llListenRemove(renamerStatusListenHandle);
    }
    renamerBool=bool;
    return bool;
}

string RENAMER_DISPLAY_NAME="RENAMER_DISPLAY_NAME";
string RENAMER_FULL_NAME="RENAMER_FULL_NAME";
string RENAMER_USER_NAME="RENAMER_USER_NAME";
string RENAMER_OBJECT_NAME="RENAMER_OBJECT_NAME";

list confusionReplaceEn=[];
list confusionReplaceCn=[];

string objectName=":";
string renamerName="";
string renamerConfusion="";
string renamerConfusionMuffleText="";
integer renamerConfusionOOC=TRUE;
float renamerConfusionProb=0.00;
integer renamerHive=FALSE;
string renamerVoice="";
float renamerVolume=1.0;
integer renamerType=0; // 0: Say; 1: Whisper; 2: Shour; 3: RegionSay
integer renamerSay(string name, string msg, integer type) {
    if(renamerPrimary<= TRUE && renamerOverlap==TRUE){ // 优先级为低或高时，renamer被其他脚本覆盖时，不执行操作，直接返回FALSE。优先级最高（>=2）时，忽略此设定
        return FALSE;
    }
    string omsg=msg;
    // Renamer voice
    if(renamerVoice!="" && !~llSubStringIndex(omsg, "/me")){
        list voiceList=strSplit(renamerVoice, ",");
        integer rand = (integer)llFrand(llGetListLength(voiceList));
        string voiceName=llList2String(voiceList, rand);
        if(llGetInventoryType(voiceName)==INVENTORY_SOUND || llStringLength(voiceName)==36){
            llTriggerSound(voiceName, renamerVolume); // 使用TriggerSound兼容hud时的音效可在世界播放。缺点：无法跟踪人物实时定位
        }
    }

    // Renamer name
    string oname = llGetObjectName();
    if(name==RENAMER_DISPLAY_NAME){
        if(VICTIM_UUID!=NULL_KEY){
            name=llGetDisplayName(VICTIM_UUID);
        }else{
            name=llGetDisplayName(llGetOwner());
        }
    }
    else if(name==RENAMER_FULL_NAME){
        if(VICTIM_UUID!=NULL_KEY){
            name=userInfo(VICTIM_UUID);
        }else{
            name=userInfo(llGetOwner());
        }
    }
    else if(name==RENAMER_USER_NAME){
        if(VICTIM_UUID!=NULL_KEY){
            name=llKey2Name(VICTIM_UUID);
        }else{
            name=llKey2Name(llGetOwner());
        }
    }
    else if(name==RENAMER_OBJECT_NAME){
        name=oname;
    }

    // Renamer confusion
    if(renamerConfusion=="None"){
        renamerConfusionProb=0.00;
    }
    else if(renamerConfusion=="Loose"){
        renamerConfusionProb=0.25;
    }
    else if(renamerConfusion=="Middle"){
        renamerConfusionProb=0.50;
    }
    else if(renamerConfusion=="Strict"){
        renamerConfusionProb=0.75;
    }
    else if(renamerConfusion=="Muffle"){
        renamerConfusionProb=1.00;
    }
    if(~llSubStringIndex(msg, "/me")){
        renamerConfusionProb=0; // /me表情不混淆
    }
    if(renamerConfusionProb>0.0 && renamerConfusionProb<1.0){
        string confusionWhitelist="`~!@#$%^&*()_+-=[]\\{}|;':\",./<>?·！￥…（）—【】、；‘’：“”，。《》？";
        integer i;
        for(i=0; i<llStringLength(msg); i++){
            float cProb=llFrand(1);
            if(cProb < renamerConfusionProb){
                string cur=llGetSubString(msg, i, i);
                if(!~llSubStringIndex(confusionWhitelist, cur)){
                    integer curi=llOrd(cur, 0);
                    integer isReplaced=FALSE;
                    if(cur!=" "){
                        if((curi>=48 && curi<=57) || (curi>=97 && curi<=122)){ // 数字和小写字母
                            integer pos=(integer)llFrand(llGetListLength(confusionReplaceEn));
                            cur=llList2String(confusionReplaceEn, pos);
                            isReplaced=TRUE;
                        }else if(curi>=65 && curi<=90){ // 大写字母
                            integer pos=(integer)llFrand(llGetListLength(confusionReplaceEn));
                            cur=llToUpper(llList2String(confusionReplaceEn, pos));
                            isReplaced=TRUE;
                        }else if(curi>=128){ // 中文
                            integer pos=(integer)llFrand(llGetListLength(confusionReplaceCn));
                            cur=llList2String(confusionReplaceCn, pos);
                            isReplaced=TRUE;
                        }
                        if(isReplaced){
                            if(llStringLength(msg)<=1){
                                msg=cur;
                            }else if(i==0){
                                msg=cur + llGetSubString(msg, i+1, -1);
                            }else if(i==llStringLength(msg)-1){
                                msg=llGetSubString(msg, 0, i-1) + cur;
                            }else{
                                msg=llGetSubString(msg, 0, i-1) + cur + llGetSubString(msg, i+1, -1);
                            }
                            if(llStringLength(cur)>1){
                                i+=llStringLength(cur)-1;
                            }
                        }
                    }
                }
            }
        }
    }else if(renamerConfusionProb>=1.0 && renamerHive==FALSE){
        if(renamerConfusionMuffleText!=""){
            msg=renamerConfusionMuffleText;
            jump speak;
        }else{
            llMessageLinked(LINK_SET, RENAMER_MSG_NUM, "RENAMER.SPEAK|"+(string)type+"|"+name+"||"+omsg, NULL_KEY);
            return FALSE;
        }
    }

    @speak;
    
    if(RLV_MODE==0){ // 只有穿戴模式才改名
        llSetObjectName(objectName); // llSetObjectName不支持中文，因此将remaer名字拼接到字符串中来显示。
    }
    string renamerMsg;
    string renamerOMsg;
    if(llGetSubString(msg, 0, 2) == "/me"){
        renamerMsg="/me "+name+" "+llStringTrim(llGetSubString(msg,3,-1), STRING_TRIM);
        renamerOMsg="/me "+name+" "+llStringTrim(llGetSubString(omsg,3,-1), STRING_TRIM);
    }else{
        renamerMsg=name+": "+msg;
        renamerOMsg=name+": "+omsg;
    }

    if(renamerConfusionOOC==TRUE && renamerConfusionProb>0.0 && renamerConfusionProb<1.0){
        renamerMsg+=" (( "+omsg+" ))";
    }
    
    if(renamerConfusionProb<1.0 || renamerConfusionMuffleText!=""){
        if(type==0){
            llSay(0,renamerMsg);
        }else if(type==1){
            llWhisper(0,renamerMsg);
        }else if(type==2){
            llShout(0,renamerMsg);
        }else if(type==3){
            llRegionSay(0, renamerMsg);
        }
    }
    
    if(renamerHive==TRUE){ // Hive self speak
        llRegionSayTo(llGetOwner(), 0, renamerOMsg);
        llRegionSay(renamerChannel, renamerOMsg);
    }
    llSetObjectName(oname);
    llMessageLinked(LINK_SET, RENAMER_MSG_NUM, "RENAMER.SPEAK|"+(string)type+"|"+name+"|"+renamerMsg+"|"+omsg, NULL_KEY);
    return TRUE;
}

string renamerHeader="renamer_";
key readRenamerQuery=NULL_KEY;
integer readRenamerLine=0;
string readRenamerName="";
string curRenamerName="";

/*
RLV菜单控制
*/
string renamerMenuText="Renamer";
string renamerMenuName="RLVRenamerMenu";
string curRenamerSubMenu="";
integer allowHive=FALSE;
showRenamerMenu(string type, string parent, key user){
    curRenamerSubMenu=parent;
    string menuText;
    list menuList;
    if(type=="Main"){
        menuText="This is Renamer menu.\nCurrent name: %1%%%;\\NL"+renamerName;
        menuList=[
            "["+(string)curRenamerBool+"]Enabled", "SetName", "Confusion", 
            "Voice"
        ];
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+renamerMenuName+"|"+menuText+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
    }
    else if(type=="Voice"){
        menuText="This is Renamer voice menu.\nCurrent voice: %1%, volume: %2%.%%;";
        if(renamerVoice==""){ // None
            menuText+="None"+";"+(string)renamerVolume;
        }else if(~llSubStringIndex(renamerVoice, ",")){ // multiple voices using , separate
            menuText+="Multiple random"+";"+(string)renamerVolume;
        }else if(llStringLength((key)renamerVoice)>=36){ // uuid and too long voice
            menuText+="Too long"+";"+(string)renamerVolume;
        }else{
            menuText+=renamerVoice+";"+(string)renamerVolume;
        }

        menuList=[
            "None", "Volume", "Random", 
            "Input"
        ];
        integer i;
        for (i=0; i<llGetInventoryNumber(INVENTORY_SOUND); i++){
            menuList+=[llGetInventoryName(INVENTORY_SOUND, i)];
        }
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|RLVRenamerVoiceMenu|"+menuText+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
    }
    else if(type=="Confusion"){
        menuText="This is Renamer confusion menu.\nCurrent confusion: %1%.%%;"+renamerConfusion;
        menuList=[
            "["+(string)(renamerConfusion=="None")+"]None", 
            "["+(string)(renamerConfusion=="Loose")+"]Loose", 
            "["+(string)(renamerConfusion=="Middle")+"]Middle", 

            "["+(string)(renamerConfusion=="Strict")+"]Strict", 
            "["+(string)(renamerConfusion=="Muffle")+"]Muffle",
            "["+(string)(renamerConfusionOOC==TRUE)+"]OOC",

            "["+(string)(renamerType==TRUE)+"]Whisper",
            "ConfusionWords",
            "ConfusionOthers",

            "MuffleText"
        ];
        if(allowHive==TRUE){
            menuList+=[
                "["+(string)(renamerHive==TRUE)+"]Hive",
                "HiveChannel"
            ];
        }
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|RLVRenamerConfusionMenu|"+menuText+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
    }
}

integer MENU_MSG_NUM=1000;
integer RLV_MSG_NUM=1001;
integer RENAMER_MSG_NUM=10011;
key currentUser=NULL_KEY;

integer standalone=FALSE;
default{
    state_entry(){
        initConfig();
        if(llGetAttached()){
            VICTIM_UUID=llGetOwner();
            RLV_MODE=0;
        }else{
            RLV_MODE=1;
        }
        curRenamerBool=renamerBool;
        renamerEnabled(renamerBool);
    }
    changed(integer change){
        if(change & CHANGED_OWNER){
            llResetScript();
        }
        if (change & CHANGED_LINK) {
            llSleep(0.1);
            key avatar = llAvatarOnSitTarget();
            if (avatar != NULL_KEY){
                RLV_MODE=1;
                VICTIM_UUID=avatar;
                renamerEnabled(curRenamerBool);
                // runRLV();
            }else{
                executeRLV("@clear");
                VICTIM_UUID=NULL_KEY;
            }
        }
    }
    listen(integer channel, string name, key user, string message){
        if(channel==renamerChannel){
            if(llGetOwnerKey(user) == llGetOwner() || llGetOwnerKey(user) == VICTIM_UUID){
                renamerSay(renamerName, message, renamerType);
            }
            else if(renamerHive==TRUE){
                string oname = llGetObjectName();
                llSetObjectName(objectName);
                llRegionSayTo(llGetOwner(), 0, message);
                llSetObjectName(oname);
            }
        }
        // Renamer notify
        else if(channel==renamerChannel+1){
            if(~llSubStringIndex(message, "redirchat") || ~llSubStringIndex(message, "rediremote")){
                if(~llSubStringIndex(message, (string)renamerChannel)){ // 检测到自己的频道，根据优先级处理
                    if(renamerPrimary>=TRUE){ // 优先模式时，视为高优先级，主动恢复Overlap。否则视为低优先级，不主动恢复Overlap（如果其他道具未发出rem，可能会无法恢复，重新开关Renamer可重置）
                        renamerOverlap=FALSE;
                    }
                }else if(~llSubStringIndex(message, "add")){ // 检测到add，禁用Renamer
                    renamerOverlap=TRUE;
                }else if(~llSubStringIndex(message, "rem")){ // 检测到rem，启用Renamer
                    renamerOverlap=FALSE;
                }
            }
        }
        // get status
        else if(channel==renamerChannel+2){
            llOwnerSay("STATUS: "+message);
            if(~llSubStringIndex(message, "redirchat") || ~llSubStringIndex(message, "rediremote")){
                renamerOverlap=TRUE;
            }else{
                renamerOverlap=FALSE;
            }
        }
    }
    attach(key user) {
        RLV_MODE=0;
        if(user!=NULL_KEY){
            VICTIM_UUID=user;
            renamerEnabled(curRenamerBool);
        }else{
            executeRLV("@redirchat:"+(string)renamerChannel+"=rem"); // 脱下时，重复声明redirchat等rem，让其他脚本的Renamer恢复运行
            executeRLV("@rediremote:"+(string)renamerChannel+"=rem");
            executeRLV("@notify:"+(string)(renamerChannel+1)+";redir"+"=rem");
            executeRLV("@clear"); // 脱下时，仅清除RLV状态，不清空列表，下次穿戴时重新应用
        }
    }
    on_rez(integer start_param){
        // 登录、穿戴时也会触发on_rez，并且比attach更早触发。有时候登录时不触发attach，因此将attach的部分也添加到这里。
        integer attached=llGetAttached();
        if(attached>0){
            RLV_MODE=0;
        }else{
            RLV_MODE=1;
        }
    }
    object_rez(key user){
        RLV_MODE=1;
        VICTIM_UUID=NULL_KEY;
    }
    touch_start(integer num_detected){
		if(standalone==TRUE){
			showRenamerMenu("Main", "", llDetectedKey(0));
		}
	}
    link_message(integer sender_num, integer num, string msg, key user){
        if(num!=RENAMER_MSG_NUM && num!=RLV_MSG_NUM && num!=MENU_MSG_NUM){
            return;
        }

        currentUser=user;
        list renamerMsgList=strSplit(msg, "|");
        string renamerMsgStr=llList2String(renamerMsgList, 0);
        list renamerMsgGroup=llParseStringKeepNulls(renamerMsgStr, ["."], [""]);

        string renamerMsg=llList2String(renamerMsgGroup, 0);
        string renamerMsgSub=llList2String(renamerMsgGroup, 1);
        string renamerMsgExt=llList2String(renamerMsgGroup, 2);

        if(renamerMsg=="RENAMER" && renamerMsgSub!="EXEC"){
            string renamerMsgData=llList2String(renamerMsgList, 1);
            list renamerMsgDataList=strSplit(renamerMsgData, ";");
            
            string renamerMsgEnabled=llList2String(renamerMsgDataList, 0);
            string renamerMsgName=llList2String(renamerMsgDataList, 1);
            string renamerMsgConfusion=llList2String(renamerMsgDataList, 2);
            string renamerMsgVoice=llList2String(renamerMsgDataList, 3);
            string renamerMsgHive=llList2String(renamerMsgDataList, 4);

            string result="";
            if(renamerMsgSub=="SET"){
                /*
                重命名器
                RENAMER.SET | 1; Name; Confusion; Voice; Hive
                RENAMER.SET | 0
                返回：
                RENAMER.EXEC | RENAMER.SET | 1; name; confusion; voice // 1=启用，0=关闭
                */
                if(renamerMsgExt==""){
                    if(renamerMsgEnabled!=""){
                        renamerEnabled((integer)renamerMsgData);
                    }
                    if(renamerMsgName!=""){
                        renamerName=renamerMsgName;
                    }
                    if(renamerMsgConfusion!=""){
                        renamerConfusion=renamerMsgConfusion;
                    }
                    if(renamerMsgVoice!=""){
                        renamerVoice=renamerMsgVoice;
                    }
                    if(renamerMsgHive!=""){
                        renamerHive=(integer)renamerMsgHive;
                    }
                    renamerEnabled(renamerBool);
                    curRenamerBool=renamerBool;
                    result=llDumpList2String([renamerBool, renamerName, renamerConfusion, renamerVoice, renamerHive], ";");
                }
                /*
                重命名器混淆-英文
                RENAMER.SET.CONFUSION | EN | Conf1; Conf2; Conf3; ...
                重命名器混淆-中文
                RENAMER.SET.CONFUSION | CN | Conf1; Conf2; Conf3; ...
                返回：
                RENAMER.EXEC | RENAMER.SET.CONFUSION | EN | Conf1; Conf2; Conf3; ...
                */
                else if(renamerMsgExt=="CONFUSION"){
                    if(renamerMsgData=="EN"){
                        confusionReplaceEn=strSplit(llList2String(renamerMsgList, 2), ";");
                        result=renamerMsgData+"|"+llDumpList2String(confusionReplaceEn, ";");
                    }
                    else if(renamerMsgData=="CN"){
                        confusionReplaceCn=strSplit(llList2String(renamerMsgList, 2), ";");
                        result=renamerMsgData+"|"+llDumpList2String(confusionReplaceCn, ";");
                    }
                }
                /*
                重命名器频道
                RENAMER.SET.CHANNEL | Channel
                */
                else if(renamerMsgExt=="CHANNEL"){
                    if(renamerMsgEnabled!=""){
                        renamerChannel=(integer)renamerMsgEnabled;
                        renamerEnabled(renamerBool);
                        result=(string)renamerChannel;
                    }
                }
                /*
                是否启用Hive
                RENAMER.SET.ALLOWHIVE | 1
                */
                else if(renamerMsgExt=="ALLOWHIVE"){
                    if(renamerMsgEnabled!=""){
                        allowHive=(integer)renamerMsgEnabled;
                        result=(string)allowHive;
                    }
                }
                /*
                重命名器与RLV锁联动
                RENAMER.SET.CONNECT | 1
                RENAMER.SET.CONNECT | 0
                返回：
                RENAMER.EXEC | RENAMER.SET.CONNECT | 1
                */
                else if(renamerMsgExt=="CONNECT"){
                    lockRLVConnect=(integer)renamerMsgData;
                    result=(string)lockRLVConnect;
                }
            }
            else if(renamerMsgSub=="GET"){
                /*
                获取重命名器状态
                RENAMER.GET
                返回：
                RENAMER.EXEC | RENAMER.GET | 1; Name; channel; 1
                */
                if(renamerMsgExt==""){
                    result=llDumpList2String([renamerBool, renamerName, renamerConfusion, renamerVoice, renamerHive], ";");
                }
                else if(renamerMsgExt=="READY"){
                    standalone=FALSE;
                    llMessageLinked(LINK_THIS, RENAMER_MSG_NUM, "RENAMER.READY", NULL_KEY);
                }
                /*
                重命名器混淆-英文
                RENAMER.GET.CONFUSION | EN
                重命名器混淆-中文
                RENAMER.GET.CONFUSION | CN
                返回：
                RENAMER.EXEC | RENAMER.GET.CONFUSION | EN | Conf1; Conf2; Conf3; ...
                */
                else if(renamerMsgExt=="CONFUSION"){
                    if(renamerMsgData=="EN"){
                        result=renamerMsgData+"|"+llDumpList2String(confusionReplaceEn, ";");
                    }
                    else if(renamerMsgData=="CN"){
                        result=renamerMsgData+"|"+llDumpList2String(confusionReplaceCn, ";");
                    }
                }
                /*
                重命名器频道
                RENAMER.GET.CHANNEL
                返回：
                RENAMER.EXEC | RENAMER.GET.CHANNEL | 10000
                */
                else if(renamerMsgExt=="CHANNEL"){
                    result=(string)renamerChannel;
                }
                /*
                是否启用Hive
                RENAMER.GET.ALLOWHIVE
                返回：
                RENAMER.EXEC | RENAMER.GET.ALLOWHIVE | 1
                */
                else if(renamerMsgExt=="ALLOWHIVE"){
                    result=(string)allowHive;
                }
                /*
                获取重命名器与RLV锁联动状态
                RENAMER.GET.CONNECT
                返回：
                RENAMER.EXEC | RENAMER.GET.CONNECT | 1
                */
                else if(renamerMsgExt=="CONNECT"){
                    result=(string)lockRLVConnect;
                }
            }
            else if(renamerMsgSub=="RUN"){
                /*
                执行全部Renamer限制
                RENAMER.RUN
                返回：
                RENAMER.EXEC | RENAMER.RUN | 1
                */
                // result=(string)runRLV();
                result=(string)renamerEnabled(curRenamerBool);
            }
            else if(renamerMsgSub=="LOAD"){
                /*
                读取RLV记事卡（将覆盖现有的RLV数据）
                RENAMER.LOAD | renamer1
                返回：
                RENAMER.EXEC | RENAMER.LOAD | renamer1 | 1
                */
                standalone=FALSE;
                if(renamerMsgExt==""){
                    // result=(string)readRLVNotecards(msgName);
                    readRenamerLine=0;
                    curRenamerName=renamerMsgData;
                    readRenamerName=renamerHeader+renamerMsgData;
                    if (llGetInventoryType(readRenamerName) == INVENTORY_NOTECARD) {
                        llOwnerSay("Begin reading Renamer settings: "+renamerMsgData);
                        readRenamerQuery=llGetNotecardLine(readRenamerName, readRenamerLine); // 通过给readRLVQuery赋llGetNotecardLine的key，从而触发datasever事件
                        // 后续功能交给下方datasever处理
                        result=(string)TRUE;
                    }else{
                        llMessageLinked(LINK_SET, RENAMER_MSG_NUM, "RENAMER.LOAD.NOTECARD|"+renamerMsgData+"|0", NULL_KEY); // RLV成功读取记事卡后回调
                        if(llGetAttached()){
                            renamerEnabled(renamerBool);
                        }
                        result=(string)FALSE;
                    }
                }
                /*
                读取RLV记事卡列表
                RENAMER.LOAD.LIST
                返回：
                RENAMER.EXEC | RENAMER.LOAD.LIST | renamer1; renamer2; renamer3; ...
                */
                else if(renamerMsgExt=="LIST"){
                    list renamerNotecardList=[];
                    integer count = llGetInventoryNumber(INVENTORY_NOTECARD);
                    integer i;
                    for (i=0; i<count; i++){
                        string notecardName = llGetInventoryName(INVENTORY_NOTECARD, i);
                        if(llGetSubString(notecardName, 0, llStringLength(renamerHeader)-1)==renamerHeader){
                            renamerNotecardList+=[llGetSubString(notecardName, llStringLength(renamerHeader), -1)];
                        }
                    }
                    result=(string)llDumpList2String(renamerNotecardList, ";");
                }
            }
            else if(renamerMsgSub=="MEMORY"){
                /*
                获取内存占用信息
                RENAMER.MEMORY
                RENAMER.MEMORY.OUT
                返回：
                RENAMER.EXEC | RENAMER.MEMORY | 已用内存; 空闲内存; 可用内存
                输出：RENAMER MEMORY USED: 已用内存/空闲内存 FREE: 可用内存
                */
                result=(string)llGetUsedMemory()+";"+(string)(65536-llGetUsedMemory())+";"+(string)llGetFreeMemory();
                if(renamerMsgExt=="OUT"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% MEMORY USED: %2%/%3% FREE: %4%%%;"+renamerMsg+";"+result, user);
                }
            }
            else if(renamerMsgSub=="MENU"){
                /*
                显示Renamer菜单
                RENAMER.MENU | 上级菜单名
                */
                showRenamerMenu("Main", renamerMsgData, user);
            }
            if(result!=""){
                llMessageLinked(LINK_SET, RENAMER_MSG_NUM, renamerMsg+".EXEC|"+renamerMsgStr+"|"+result, user); // RLV处理完成后的回调
            }
        }
        else if(renamerMsg=="RLV" && renamerMsgSub=="EXEC"){
            string rlvMsgName=llList2String(renamerMsgList, 1);
            string rlvMsgCmd=llList2String(renamerMsgList, 2);
            string rlvMsgClass=llList2String(renamerMsgList, 3);
            string rlvMsgClass2=llList2String(renamerMsgList, 4);

            if(rlvMsgName=="RLV.CLEAR"){
                /*
                从RLV回调接受清空RLV的状态，并适时恢复RLV限制
                */
                // runRLV();
                renamerEnabled(curRenamerBool);
            }

            if(rlvMsgName=="RLV.LOCK"){
                /*
                从RLV回调接收RLV锁状态
                RLV.EXEC | RLV.LOCK | 1
                */
                setLock((integer)rlvMsgCmd, user);
            }
        }
        else if(renamerMsg=="MENU" && renamerMsgSub=="ACTIVE"){
            string menuName=llList2String(renamerMsgList, 1);
            string menuButton=llList2String(renamerMsgList, 2);

            if(menuButton==renamerMenuText){
                /*
                菜单按钮激活
                MENU.ACTIVE | 菜单名 | Renamer
                */
                showRenamerMenu("Main", menuName, user);
            }
            
            if(menuName==renamerMenuName && menuButton!=""){ // MENU.ACTIVE | RLVRenamerMenu | Button1
                if(menuButton=="Enabled"){
                    renamerBool=curRenamerBool;
                    renamerEnabled(-1);
                    curRenamerBool=renamerBool;
                    showRenamerMenu("Main", curRenamerSubMenu, user);
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Your %1% is set to %b2%.%%;"+"Renamer"+";"+(string)renamerBool, VICTIM_UUID);
                }
                else if(menuButton=="SetName"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.INPUT|RenamerInput|Input Renamer name (Current: %1%):\nDisplay Name: %2%\nFull Name: %3%\nUser Name: %4%\nObject Name: %5%%%;\\NL"+renamerName+";\\NL"+RENAMER_DISPLAY_NAME+";\\NL"+RENAMER_FULL_NAME+";\\NL"+RENAMER_USER_NAME+";\\NL"+RENAMER_OBJECT_NAME, user);
                    // 后续交由RenamerInput处理
                }
                else if(menuButton=="Confusion" || menuButton=="Voice"){
                    showRenamerMenu(menuButton, renamerMenuName, user);
                }
            }
            else if(menuName=="RLVRenamerVoiceMenu" && menuButton!=""){
                if(menuButton=="None"){ // 无声
                    renamerVoice="";
                }
                else if(menuButton=="Volume"){ // 音量（切换）
                    // switchRenamerVolume();
                    renamerVolume+=0.1;
                    if(renamerVolume>=1.1){
                        renamerVolume=0;
                    }
                }
                else if(menuButton=="Random"){ // 随机播放
                    list invVoiceList=[];
                    integer count = llGetInventoryNumber(INVENTORY_SOUND);
                    integer i;
                    for (i=0; i<count; i++){
                        string curSound=llGetInventoryName(INVENTORY_SOUND, i);
                        if(~llSubStringIndex(curSound, renamerHeader)){
                            invVoiceList+=[curSound];
                        }
                    }
                    renamerVoice=llDumpList2String(invVoiceList, ",");
                }
                else if(menuButton=="Input"){ // 输入文件名或uuid
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.INPUT|RenamerVoiceInput|Input voice name or uuid, multiple voices using [,] to separate:", user);
                    // 后续交由RenamerVoiceInput处理
                    return;
                }else{ // 选择检测到的声音文件（不能超过20个字符）
                    renamerVoice=menuButton;
                }
                showRenamerMenu("Voice", curRenamerSubMenu, user);
            }
            else if(menuName=="RLVRenamerConfusionMenu" && menuButton!=""){
                if(menuButton=="OOC"){
                    renamerConfusionOOC=!renamerConfusionOOC;
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Your %1% is set to %b2%.%%;"+menuButton+";"+(string)renamerConfusionOOC, VICTIM_UUID);
                }
                else if(menuButton=="Whisper"){
                    renamerType=!renamerType;
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Your %1% is set to %b2%.%%;"+menuButton+";"+(string)renamerType, VICTIM_UUID);
                }
                else if(menuButton=="ConfusionWords"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.INPUT|RenamerConfusionWordsInput|Input Confusion words, separate with \";\", blank to off (Current: %1%):%%;"+llDumpList2String(confusionReplaceEn, ","), user);
                    // 后续交由RenamerMuffleTextInput处理
                    return;
                }
                else if(menuButton=="ConfusionOthers"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.INPUT|RenamerConfusionOthersInput|Input Confusion words for other languages, separate with \";\", blank to off (Current: %1%):%%;"+llDumpList2String(confusionReplaceCn, ","), user);
                    // 后续交由RenamerMuffleTextInput处理
                    return;
                }
                else if(menuButton=="MuffleText"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.INPUT|RenamerMuffleTextInput|Input Muffle text, blank to off (Current: %1%):%%;"+(string)renamerConfusionMuffleText, user);
                    // 后续交由RenamerMuffleTextInput处理
                    return;
                }
                else if(menuButton=="Hive"){
                    renamerHive=!renamerHive;
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Your %1% is set to %b2%.%%;"+menuButton+";"+(string)renamerHive, VICTIM_UUID);
                }
                else if(menuButton=="HiveChannel"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.INPUT|RenamerChannelInput|Input Hive channel (Current: %1%):%%;"+(string)renamerChannel, user);
                    // 后续交由RenamerVoiceInput处理
                    return;
                }
                else{
                    renamerConfusion=menuButton;
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Your %1% is set to %2%.%%;Confusion;"+renamerConfusion, VICTIM_UUID);
                }
                showRenamerMenu("Confusion", curRenamerSubMenu, user);
            }
            else if(menuName=="RenamerInput"){ // MENU.ACTIVE | RenamerInput | Renamer
                if(menuButton!=""){
                    renamerName=menuButton;
                    if(!~llSubStringIndex(menuButton, "RENAMER_")){
                        menuButton="\\NL"+menuButton;
                    }
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.SAY|%1%'s name is changed to %2%.%%;"+userInfo(VICTIM_UUID)+";"+menuButton, user);
                }else{
                    // 留空时不改名
                    // renamerName=RENAMER_DISPLAY_NAME; // 设置空名字时，默认为玩家的显示名
                }
                showRenamerMenu("Main", curRenamerSubMenu, user);
            }
            else if(menuName=="RenamerVoiceInput"){ // MENU.ACTIVE | RenamerVoiceInput | Name
                if(menuButton!=""){
                    renamerVoice=menuButton;
                }
                showRenamerMenu("Voice", curRenamerSubMenu, user);
            }
            else if(menuName=="RenamerConfusionWordsInput"){ // MENU.ACTIVE | RenamerConfusionWordsInput | Text1;Text2
                confusionReplaceEn=llParseStringKeepNulls(menuButton, [";"], [""]);
                showRenamerMenu("Confusion", curRenamerSubMenu, user);
            }
            else if(menuName=="RenamerConfusionOthersInput"){ // MENU.ACTIVE | RenamerConfusionOthersInput | Text1;Text2
                confusionReplaceCn=llParseStringKeepNulls(menuButton, [";"], [""]);
                showRenamerMenu("Confusion", curRenamerSubMenu, user);
            }
            else if(menuName=="RenamerMuffleTextInput"){ // MENU.ACTIVE | RenamerMuffleTextInput | Text
                renamerConfusionMuffleText=menuButton;
                showRenamerMenu("Confusion", curRenamerSubMenu, user);
            }
            else if(menuName=="RenamerChannelInput"){ // MENU.ACTIVE | RenamerVoiceInput | Name
                if(menuButton!="" && (integer)menuButton!=0){
                    renamerEnabled(FALSE);
                    renamerChannel=(integer)menuButton;
                    llSleep(0.1);
                    renamerEnabled(TRUE);
                }
                showRenamerMenu("Confusion", curRenamerSubMenu, user);
            }
        }
        // llSleep(0.01);
        // llOwnerSay("Renamer Memory Used: "+(string)llGetUsedMemory()+"/"+(string)(65536-llGetUsedMemory())+" Free: "+(string)llGetFreeMemory());
    }

    dataserver(key query_id, string data){
        if (query_id == readRenamerQuery) { // 通过readRLVNotecards触发读取记事卡事件，按行读取指定RLV（readRLVQuery）并设置相关数据。
            while(TRUE){
                string temp=llGetNotecardLineSync(readRenamerName, readRenamerLine);
                if(temp!=NAK){
                    data=temp;
                }
                if (data == EOF) {
                    llOwnerSay("Finished reading Renamer settings: "+curRenamerName);
                    llMessageLinked(LINK_SET, RENAMER_MSG_NUM, "RENAMER.LOAD.NOTECARD|"+curRenamerName+"|1", NULL_KEY); // RLV成功读取记事卡后回调
                    readRenamerQuery=NULL_KEY;
                    if(llGetAttached()){
                        curRenamerBool=renamerBool;
                        renamerEnabled(renamerBool);
                    }
                    jump end;
                } else {
                    /*
                    configName=configValue
                    */
                    if(data!="" && llGetSubString(data,0,0)!="#"){
                        list renamerStrSp=llParseStringKeepNulls(data, ["="], []);
                        string renamerName=llList2String(renamerStrSp,0);
                        string renamerData=llList2String(renamerStrSp,1);

                        if(renamerName=="renamerBool"){renamerBool=(integer)renamerData;}
                        else if(renamerName=="renamerChannel"){renamerChannel=(integer)renamerData;}
                        else if(renamerName=="renamerName"){renamerName=renamerData;}
                        else if(renamerName=="confusionReplaceEn"){confusionReplaceEn=strSplit(renamerData, ",");}
                        else if(renamerName=="confusionReplaceCn"){confusionReplaceCn=strSplit(renamerData, ",");}
                        else if(renamerName=="renamerConfusion"){renamerConfusion=renamerData;}
                        else if(renamerName=="renamerConfusionOOC"){renamerConfusionOOC=(integer)renamerData;}
                        else if(renamerName=="renamerConfusionProb"){renamerConfusionProb=(float)renamerData;}
                        else if(renamerName=="allowHive"){allowHive=(integer)renamerData;}
                        else if(renamerName=="renamerHive"){renamerHive=(integer)renamerData;}
                        else if(renamerName=="renamerVoice"){renamerVoice=renamerData;}
                        else if(renamerName=="renamerVolume"){renamerVolume=(float)renamerData;}
                        else if(renamerName=="renamerType"){renamerType=(integer)renamerData;}
                    }

                    // increment line count
                    ++readRenamerLine;
                    //request next line of notecard.
                    if(temp==NAK){
                        readRenamerQuery=llGetNotecardLine(readRenamerName, readRenamerLine);
                        jump end;
                    }
                }
            }
            @end;
        }
    }
}