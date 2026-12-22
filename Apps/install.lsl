initMain(){
    installChannel=910001;
    textColor=<1.0, 1.0, 1.0>;
    blackList=[
        llGetScriptName(),
        "star"
    ];
    presetList=[
        "Collar","jms_capture","",
        "Attachment","jms_capture","INVENTORY_ANIMATION;INVENTORY_OBJECT",
        "Furniture","jms_leash;jms_struggle",""
    ];// PresetName, DisableScript, DisableInvObj
    initScriptsList();
    initInvList();
}
/*CONFIG END*/

/*
Name: Install
Author: JMRY
Description: A script installer for restraint items.

***更新记录***
- 1.0.1 20261218
    - 加入预设通配符和物品类型以筛选。

- 1.0 20261202
    - 完成主要功能。
***更新记录***
*/

integer includes(string src, string target){
    integer startPos = llSubStringIndex(src, target);
    if(~startPos){
        return TRUE;
    }else{
        return FALSE;
    }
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

string progressBar(integer cur, integer total, integer real){
    if(total==0) total=1;
    integer totalLength=10;
    integer p=(integer)((float)cur / (float)total * 10);
    if(real==TRUE){
        totalLength=total;
        p=cur;
    }
    integer i;
    string progress="";
    for(i=1; i<=totalLength; i++){
        if(i <= p){
            progress+="◆";
        }else{
            progress+="◇";
        }
    }
    return progress;
}
list invTypeMap=[
    "INVENTORY_NONE",     INVENTORY_NONE,
    "INVENTORY_ALL",      INVENTORY_ALL,
    "INVENTORY_TEXTURE",  INVENTORY_TEXTURE,
    "INVENTORY_SOUND",    INVENTORY_SOUND,
    "INVENTORY_LANDMARK", INVENTORY_LANDMARK,
    "INVENTORY_CLOTHING", INVENTORY_CLOTHING,
    "INVENTORY_OBJECT",   INVENTORY_OBJECT,
    "INVENTORY_NOTECARD", INVENTORY_NOTECARD,
    "INVENTORY_SCRIPT",   INVENTORY_SCRIPT,
    "INVENTORY_BODYPART", INVENTORY_BODYPART,
    "INVENTORY_ANIMATION",INVENTORY_ANIMATION,
    "INVENTORY_GESTURE",  INVENTORY_GESTURE,
    "INVENTORY_SETTING",  INVENTORY_SETTING,
    "INVENTORY_MATERIAL", INVENTORY_MATERIAL
];
integer getInvTypeInt(string invType){
    integer i=llListFindList(invTypeMap, [invType]);
    if(~i){
        return llList2Integer(invTypeMap, i+1);
    }else{
        return -1;
    }
}

string getInvTypeStr(integer invType){
    integer i=llListFindList(invTypeMap, [invType]);
    if(~i){
        return llList2String(invTypeMap, i-1);
    }else{
        return "INVENTORY_NONE";
    }
}

integer listenHandle;
integer installChannel=910001;

list blackList=[];
list scriptsList=[];
initScriptsList(){
    scriptsList=[];
    integer i;
    list appScriptList=[];
    // 插入主脚本
    for(i=0; i<llGetInventoryNumber(INVENTORY_SCRIPT); i++){
        string scriptName=llGetInventoryName(INVENTORY_SCRIPT, i);
        if(!~llListFindList(blackList, [scriptName])){ // 过滤install本体
            llSetScriptState(scriptName, TRUE);
            if(includes(scriptName, "main")){ // main脚本在最前面，默认不激活，安装完成后才激活
                scriptsList=[scriptName, TRUE]+scriptsList;
                llSetScriptState(scriptName, FALSE);
            }else if(includes(scriptName, "app_")){ // App脚本在最后面
                appScriptList+=[scriptName, TRUE];
            }else{
                scriptsList+=[scriptName, TRUE];
            }
        }
    }
    scriptsList=scriptsList+appScriptList;
}

list invObjectList=[];
initInvList(){
    invObjectList=[];
    integer i;
    for(i=0; i<llGetInventoryNumber(INVENTORY_ALL); i++){
        string objectName=llGetInventoryName(INVENTORY_ALL, i);
        if(!~llListFindList(blackList, [objectName]) && llGetInventoryType(objectName) != INVENTORY_SCRIPT){
            invObjectList+=[objectName, TRUE];
        }
    }
}

integer enabledScriptCount=0;
integer enabledObjectCount=0;
calcEnabledCount(){
    enabledScriptCount=0;
    integer i;
    for(i=1; i<llGetListLength(scriptsList); i+=2){
        if(llList2Integer(scriptsList, i) == TRUE){
            enabledScriptCount++;
        }
    }
    enabledObjectCount=0;
    for(i=1; i<llGetListLength(invObjectList); i+=2){
        if(llList2Integer(invObjectList, i) == TRUE){
            enabledObjectCount++;
        }
    }
}

list presetList=[];
setPresets(string preset, key user){
    integer pr=llListFindList(presetList, [preset]);
    if(~pr){
        list disableScriptList=llParseStringKeepNulls(llList2String(presetList, pr+1), [";"], [""]);
        list disableObjectList=llParseStringKeepNulls(llList2String(presetList, pr+2), [";"], [""]);

        // 处理禁用脚本
        integer i;
        for(i=0; i<llGetListLength(scriptsList); i+=2){
            string curScript=llList2String(scriptsList, i);
            integer si=llListFindList(disableScriptList, [curScript]);
            if(~si || ~llListFindList(disableScriptList, ["*"])){
                scriptsList=llListReplaceList(scriptsList, [FALSE], i+1, i+1);
            }else if(llList2Integer(scriptsList, i+1) == FALSE){
                scriptsList=llListReplaceList(scriptsList, [TRUE], i+1, i+1);
            }
        }
        // 处理禁用物品
        for(i=0; i<llGetListLength(invObjectList); i+=2){
            string curObject=llList2String(invObjectList, i);
            string curObjectType=getInvTypeStr(llGetInventoryType(curObject));
            integer si=llListFindList(disableObjectList, [curObject]);
            if(~si || ~llListFindList(disableObjectList, ["*"]) || ~llListFindList(disableObjectList, [curObjectType])){
                invObjectList=llListReplaceList(invObjectList, [FALSE], i+1, i+1);
            }else if(llList2Integer(invObjectList, i+1) == FALSE){
                invObjectList=llListReplaceList(invObjectList, [TRUE], i+1, i+1);
            }
        }
        calcEnabledCount();
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Presets are set to %1%.%%;"+preset, user);
    }
}

vector textColor=<0.5, 0.0, 1.0>;
key installObjUUID=NULL_KEY;
integer installObjPin=0;
integer installRunning=FALSE;
integer installStartParam=0;
list installScriptList=[];
installScripts(key user){
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Prepare to install scripts!", user);
    calcEnabledCount();
    integer i;
    integer j=1;
    for(i=0; i<llGetListLength(scriptsList); i+=2){
        string name=llList2String(scriptsList, i);
        integer enabled=llList2Integer(scriptsList, i+1);
        if(enabled==TRUE){
            llSetText("Installing script ["+(string)j+"/"+(string)enabledScriptCount+"]: "+name+"\n"+progressBar(j, enabledScriptCount, TRUE), textColor, 1.0);
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Installing script [%1%/%2%]: %3%%%;"+(string)j+";"+(string)enabledScriptCount+";"+name, user);
            llRemoteLoadScriptPin(installObjUUID, name, installObjPin, installRunning, installStartParam);
            installScriptList+=[name];
            j++;
        }
    }
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Scripts install complete!", user);
}

list sendObjectList=[];
sendInvObjects(key user){
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Prepare to send inventory objects!", user);
    calcEnabledCount();
    integer i;
    integer j=1;
    for(i=0; i<llGetListLength(invObjectList); i+=2){
        string name=llList2String(invObjectList, i);
        integer enabled=llList2Integer(invObjectList, i+1);
        if(enabled==TRUE){
            llSetText("Installing script ["+(string)j+"/"+(string)enabledObjectCount+"]: "+name+"\n"+progressBar(j, enabledObjectCount, TRUE), textColor, 1.0);
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Sending inventory object [%1%/%2%]: %3%%%;"+(string)j+";"+(string)enabledObjectCount+";"+name, user);
            llGiveInventory(installObjUUID, name);
            sendObjectList+=[name];
            j++;
        }
    }
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Inventory objects send complete!", user);
}

showInstallParticles(integer bool){
    list particle=[
        // --- 1. 系统行为标志 ---
        PSYS_PART_FLAGS, (
            PSYS_PART_TARGET_LINEAR_MASK    // 核心：让粒子沿直线飞向目标
            | PSYS_PART_EMISSIVE_MASK       // 自发光，不受环境光影响
            | PSYS_PART_INTERP_SCALE_MASK   // 大小从开始到结束平滑过渡
            | PSYS_PART_INTERP_COLOR_MASK   // 颜色从开始到结束平滑过渡
        ),
        // --- 2. 外观 ---
        PSYS_SRC_TEXTURE, "star",               // 粒子纹理（四角星图片）
        PSYS_PART_START_COLOR, <1.0, 1.0, 1.0>, // 开始颜色：白色
        PSYS_PART_END_COLOR, <1.0, 1.0, 1.0>,   // 结束颜色：白色（可改为淡出效果）
        PSYS_PART_START_SCALE, <0.3, 0.3, 0.0>, // 开始大小（米）
        PSYS_PART_END_SCALE, <0.3, 0.3, 0.0>,   // 结束大小（逐渐变小消失）
        // --- 3. 运动与生命周期 ---
        PSYS_SRC_PATTERN, PSYS_SRC_PATTERN_ANGLE,// 使用角度模式配合直线飞行
        PSYS_SRC_TARGET_KEY, installObjUUID,     // 目标B的UUID
        PSYS_PART_MAX_AGE, 6.0,                  // 每个粒子的寿命（秒），控制飞行速度
        PSYS_SRC_BURST_RATE, 0.5 ,               // 发射间隔（秒），控制星星的疏密
        PSYS_SRC_BURST_PART_COUNT, 1,            // 每次发射的粒子数量
        PSYS_SRC_BURST_RADIUS, 0.01,             // 发射半径尽量小，让粒子从A点附近出发
        // --- 4. 速度相关（在直线目标模式下部分参数会被忽略，但保留以防万一） ---
        PSYS_SRC_BURST_SPEED_MIN, 0.1,
        PSYS_SRC_BURST_SPEED_MAX, 0.2
    ];
    if(bool==TRUE){
        llParticleSystem(particle);
    }else{
        llParticleSystem([]);
    }
}

string appName="Install";
string menuName="InstallMenu";
string menuParent="";
showMenu(string parent, key user){
    menuParent=parent;
    integer i;

    string menuText="This is install menu. You can choice scripts and inventory objects to install / send.";
    list menuList=[
        "I:SelectScripts", "I:SelectInventory", "I:Install", "I:Presets"
    ];
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+menuName+"|"+menuText+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
}

string subMenuName="";
string subMenuParent="";
showSubMenu(string name, string parent, key user){
    subMenuName=name;
    subMenuParent=parent;
    string menuText="";
    list menuList=[];
    integer i;
    if(name=="I:SelectScriptsMenu"){
        calcEnabledCount();
        menuText="Select to Enable / Disable scripts to install.\nInstalling scripts: %1%%%;"+(string)enabledScriptCount;
        for(i=0; i<llGetListLength(scriptsList); i+=2){
            menuList+=["["+llList2String(scriptsList, i+1)+"]"+llList2String(scriptsList, i)];
        }
    }
    else if(name=="I:SelectInventoryMenu"){
        calcEnabledCount();
        menuText="Select to Enable / Disable inventory objects to send.\nSending inventory objects: %1%%%;"+(string)enabledObjectCount;
        for(i=0; i<llGetListLength(invObjectList); i+=2){
            menuList+=["["+llList2String(invObjectList, i+1)+"]"+llList2String(invObjectList, i)];
        }
    }
    else if(name=="I:PresetsMenu"){
        menuText="Select a preset to apply.";
        for(i=0; i<llGetListLength(presetList); i+=3){
            menuList+=[llList2String(presetList, i)];
        }
    }
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+subMenuName+"|"+menuText+"|"+llDumpList2String(menuList, ";")+"|"+parent+"|2", user);
}

integer MAIN_MSG_NUM=9000;
integer MENU_MSG_NUM=1000;

default{
	state_entry() {
		initMain();
        showInstallParticles(FALSE);
        llSetText("", textColor, 1.0);
		listenHandle=llListen(installChannel, "", NULL_KEY, "");
	}
	changed(integer change){
        if(change & CHANGED_OWNER){
            llResetScript();
        }
    }
    touch_start(integer num_detected) {
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Installer ready! Put [%1%] script into your object, then touch to request for installation!%%;script_installer", llDetectedKey(0));
    }
    attach(key user){
		llResetScript();
	}
	on_rez(integer start_param){
        llResetScript();
	}
	listen(integer channel, string name, key id, string msg){
        key user=llGetOwnerKey(id);
		if(channel==installChannel && user==llGetOwner()){
            list msgList=strSplit(msg, "|");
            string msgHeader=llList2String(msgList, 0);
            list msgHeaderGroup=llParseStringKeepNulls(msgHeader, ["."], [""]);

            string headerMain=llList2String(msgHeaderGroup, 0);
            string headerSub=llList2String(msgHeaderGroup, 1);
            string headerExt=llList2String(msgHeaderGroup, 2);

            string msg1=llList2String(msgList, 1);
            string msg2=llList2String(msgList, 2);
            string msg3=llList2String(msgList, 3);
            string msg4=llList2String(msgList, 4);

            if(headerMain=="INSTALL"){
                // Installer request install
                // INSTALL.REQUEST | ObjUUID | ObjPin | isRunning | StartParam
                if(headerSub=="REQUEST"){
                    if(msg1==""){
                        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Install failed: %1% is EMPTY!%%;Object UUID", user);
                        return;
                    }
                    if(msg2==""){
                        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Install failed: %1% is EMPTY!%%;Object Pin", user);
                        return;
                    }
                    if(msg3==""){
                        msg3="0";
                    }
                    if(msg4==""){
                        msg3="0";
                    }
                    installObjUUID=(key)msg1;
                    installObjPin=(integer)msg2;
                    installRunning=(integer)msg3;
                    installStartParam=(integer)msg4;
                    initScriptsList();
                    initInvList();
                    showMenu("", user);
                }
            }
		}
	}
    link_message(integer sender_num, integer num, string msg, key user){
        if(num!=MAIN_MSG_NUM && num!=MENU_MSG_NUM){
            return;
        }
        list msgList=strSplit(msg, "|");
        string msgHeader=llList2String(msgList, 0);
        list msgHeaderGroup=llParseStringKeepNulls(msgHeader, ["."], [""]);

        string headerMain=llList2String(msgHeaderGroup, 0);
        string headerSub=llList2String(msgHeaderGroup, 1);
        string headerExt=llList2String(msgHeaderGroup, 2);

        string msg1=llList2String(msgList, 1);
        string msg2=llList2String(msgList, 2);
        string msg3=llList2String(msgList, 3);
        string msg4=llList2String(msgList, 4);

        if(headerMain=="MENU" && headerSub=="ACTIVE"){
            if(msg1==menuName){
                if(msg2=="I:SelectScripts" || msg2=="I:SelectInventory" || msg2=="I:Presets"){
                    showSubMenu(msg2+"Menu", menuName, user);
                }
                else if(msg2=="I:Install"){
                    showInstallParticles(TRUE);
                    installScripts(user);
                    sendInvObjects(user);
                    llRegionSayTo(installObjUUID, installChannel, "INSTALL.SCRIPTS|"+llDumpList2String(installScriptList, ";"));
                    llRegionSayTo(installObjUUID, installChannel, "INSTALL.OBJECTS|"+llDumpList2String(sendObjectList, ";"));
                    llSleep(3);
                    llRegionSayTo(installObjUUID, installChannel, "INSTALL.FINISH|"+(string)enabledScriptCount+"|"+(string)enabledObjectCount);
                    llResetScript();
                }
            }
            else if(msg1=="I:SelectScriptsMenu"){
                integer i=llListFindList(scriptsList, [msg2]);
                if(~i){
                    integer cur=llList2Integer(scriptsList, i+1);
                    scriptsList=llListReplaceList(scriptsList, [!cur], i+1, i+1);
                }
                showSubMenu(subMenuName, subMenuParent, user);
            }
            else if(msg1=="I:SelectInventoryMenu"){
                integer i=llListFindList(invObjectList, [msg2]);
                if(~i){
                    integer cur=llList2Integer(invObjectList, i+1);
                    invObjectList=llListReplaceList(invObjectList, [!cur], i+1, i+1);
                }
                showSubMenu(subMenuName, subMenuParent, user);
            }
            else if(msg1=="I:PresetsMenu"){
                setPresets(msg2, user);
                showSubMenu(subMenuName, subMenuParent, user);
            }
        }
    }
}