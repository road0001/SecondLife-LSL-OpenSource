initMain(){
    standalone=FALSE;
	RLVATT_OBJECT_HEADER="Header";
	RLVATT_OBJECT_NAME="Items";
	RLVATT_OBJECT_VERSION="20261204";
	RLVATT_OBJECT_INV=["Object"];

	RLVATT_LISTEN_CHANNEL=131795;
	RLVRS_LISTEN_CHANNEL=131796;
	RLVATT_SEND_CONFIG=TRUE;
    targetTimeout=10;

	rlvConfigList=[
		"R:SetOwner",  ACCESS_MSG_NUM, "ACCESS.SET.ROOT|%user%", TRUE,
		"R:SetPublic", ACCESS_MSG_NUM, "ACCESS.SET.MODE|PUBLIC|1", TRUE,
		"R:SetGroup", ACCESS_MSG_NUM, "ACCESS.SET.MODE|GROUP|1", TRUE,
		"R:SetHardcore", ACCESS_MSG_NUM, "ACCESS.SET.MODE|HARDCORE|1", FALSE,
		"R:SetAutoLock",  ACCESS_MSG_NUM, "ACCESS.SET.MODE|AUTOLOCK|1", TRUE,
		"R:SetAutoLeash", LEASH_MSG_NUM, "LEASH.TO|%user%", FALSE
	]; // Name, msgNum, msgContent, enabled
    // #RLV/~Header/Items.User.20261204/Object
    rlvGiveInvPath="~"+RLVATT_OBJECT_HEADER+"/"+RLVATT_OBJECT_NAME+"."+(string)RLVATT_OBJECT_VERSION+"."+llGetUsername(llGetOwner());
}
/*CONFIG END*/

/*
Name: RLV Attach
Author: JMRY
Description: A RLV Attach App for restraint items.

***更新记录***
- 1.0.1 20261216
    - 加入内存检测功能。

- 1.0 20261204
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

list rlvConfigList=[];
integer rlvConfigDataLength=4;
key rlvAttachTarget=NULL_KEY;
integer timerCount=0;
integer targetTimeout=10;
integer rlvAttachFlag=FALSE;
rlvAttachToTarget(key user){
    rlvAttachTarget=user;
    timerCount=0;
    integer i;
    for(i=0; i<llGetListLength(RLVATT_OBJECT_INV); i++){
        if(llGetInventoryType(llList2String(RLVATT_OBJECT_INV, i)) == INVENTORY_NONE){
            llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.OWNER|Capture Error: %1% doen't in inventory!%%;"+llList2String(RLVATT_OBJECT_INV, i), user);
            return;
        }
    }
    rlvAttListenHandle=llListen(RLVATT_LISTEN_CHANNEL, "", NULL_KEY, "");
    rlvRsListenHandle=llListen(RLVRS_LISTEN_CHANNEL, "", NULL_KEY, "");
    llSay(RLVRS, "RLV_EXECUTE_"+RLVATT_OBJECT_NAME+"_"+llGetObjectName()+","+(string)rlvAttachTarget+","+"@getinv:~"+RLVATT_OBJECT_HEADER+"="+(string)RLVRS_LISTEN_CHANNEL);
    rlvAttachFlag=TRUE;
    llSetTimerEvent(1);
    // 后续交给listen和timer执行
    // listen接收RLVRS返回的物品列表，判断是否有目标物品，没有时给予
    // timer用于检测玩家身上是否已穿戴目标物品，若未穿戴，则发送RLV指令使其穿戴
}

integer rlvCheckAttached(list objList){
    integer isChecked=TRUE;
    list attachList = llGetAttachedList(rlvAttachTarget);
    list attachNameList=[];
    if(llGetListEntryType(attachList, 0) == TYPE_STRING){
        return FALSE; // 如果返回 "NOT ON REGION" 或 "NOT FOUND"，则无法检测
    }
    integer i;
    for(i=0; i<llGetListLength(attachList); i++){
        key itemUUID = llList2Key(attachList, i);
        list details = llGetObjectDetails(itemUUID, [OBJECT_NAME]);
        attachNameList+=[llList2String(details, 0)];
    }
    for(i=0; i<llGetListLength(objList); i++){
        string curObjName=llList2String(objList, i);
        if(!~llListFindList(attachNameList, [curObjName])){
            isChecked=FALSE;
        }
    }
    return isChecked;
}

string getConfigData(string k, integer force){
    list configList;
    string sendType="SEND";
    if(force==TRUE){
        sendType="SEND.FORCE";
    }
    if(k==""){
        configList=[RLVATT_OBJECT_NAME+"."+sendType, "CONFIG", rlvAttachTarget];
        integer i;
        for(i=0; i<llGetListLength(rlvConfigList); i+=rlvConfigDataLength){
            string configName=llList2String(rlvConfigList, i);
            integer configNum=llList2Integer(rlvConfigList, i+1);
            string configData=llList2String(rlvConfigList, i+2);
            integer configEnabled=llList2Integer(rlvConfigList, i+3);
            if(configEnabled==TRUE){
                configData=llReplaceSubString(configData, "%user%", llGetOwner(), 0);
                configList+=[configName, configNum, configData];
            }
        }
    }else{
        integer i=llListFindList(rlvConfigList, [k]);
        if(~i){
            configList=llList2List(rlvConfigList, i, i+rlvConfigDataLength-1);
        }
    }
    return llDumpList2String(configList, "||");
}

setConfigEnabled(string k, integer bool){
    integer i=llListFindList(rlvConfigList, [k]);
    if(~i){
        if(bool==-1){
            integer curBool=llList2Integer(rlvConfigList, i+rlvConfigDataLength-1);
            bool=!curBool;
        }
        rlvConfigList=llListReplaceList(rlvConfigList, [bool], i+rlvConfigDataLength-1, i+rlvConfigDataLength-1);
    }
}


string appName="RLVAttach";
string menuName="RLVAttachMenu";
string menuParent="";
showMenu(string parent, key user){
    menuParent=parent;
    
    string menuText="This is RLVAttach menu.";
    list menuList=[
        "R:AttachTo", "R:Config"
    ];
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+menuName+"|"+menuText+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
}

string subMenuName="";
string subMenuParent="";
key menuUser=NULL_KEY;
showSubMenu(string name, string parent, key user){
    subMenuName=name;
    subMenuParent=parent;
    string menuText="";
    list menuList=[];
    integer i;
    if(name=="R:AttachToMenu"){
        menuText="Select user to attach.";
        integer i;
        for(i=0; i<llGetListLength(sensorUserList); i++){
            key uk=llList2Key(sensorUserList, i);
            if(uk){
                menuList+=[(string)(i+1) + ". " + llGetUsername(uk)];
            }
        }
    }
    else if(name=="R:ConfigMenu"){
        menuText="This is RLVAttach config menu, enable or disable RLVAttach configs.";
        for(i=0; i<llGetListLength(rlvConfigList); i+=rlvConfigDataLength){
            string rName=llList2String(rlvConfigList, i);
            integer rEnable=llList2Integer(rlvConfigList, i+rlvConfigDataLength-1);
            menuList+=["["+(string)rEnable+"]"+rName];
        }
    }
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+subMenuName+"|"+menuText+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
}


integer RLVATT_SEND_CONFIG=TRUE;
integer RLVRS=-1812221819;
integer RLVRS_LISTEN_CHANNEL=131796;
integer RLVATT_LISTEN_CHANNEL=131795;
string RLVATT_OBJECT_HEADER="";
string RLVATT_OBJECT_NAME="";
string RLVATT_OBJECT_VERSION="";
list RLVATT_OBJECT_INV=[];
string rlvGiveInvPath="";

// Main Interfaces
integer MAIN_MSG_NUM=9000;
integer CONF_MSG_NUM=8000;
integer MENU_MSG_NUM=1000;
integer RLV_MSG_NUM=1001;
integer RENAMER_MSG_NUM=10011;
integer RLVEXT_MSG_NUM=10012;
integer ACCESS_MSG_NUM=1002;
integer LAN_MSG_NUM=1003;
integer TIMER_MSG_NUM=1004;
integer LEASH_MSG_NUM=1005;
integer ANIM_MSG_NUM=1006;
integer STRUGGLE_MSG_NUM=1007;
integer TEXT_MSG_NUM=1008;
integer CAPTURE_MSG_NUM=1009;

// App Interfaces
integer AROUSAL_MSG_NUM=90001;
integer TITLE_MSG_NUM=90002;
integer REMOTE_MSG_NUM=90003;
integer PUNISH_MSG_NUM=90004;
integer SOUND_MSG_NUM=90005;
integer MUSIC_MSG_NUM=90006;
integer RLVATTACH_MSG_NUM=90007;

integer standalone=FALSE;
integer rlvAttListenHandle;
integer rlvRsListenHandle;
integer REZ_MODE=FALSE;
key VICTIM_UUID=NULL_KEY;
list sensorUserList=[];
integer maxSensor=18;

default{
	state_entry(){
        initMain();
		if(llGetAttached()){
            REZ_MODE=FALSE;
            VICTIM_UUID=llGetOwner();
        }else{
            REZ_MODE=TRUE;
            VICTIM_UUID=NULL_KEY;
        }
    }
	changed(integer change){
        if(change & CHANGED_OWNER){
            llResetScript();
        }
		if (change & CHANGED_LINK) {
            llSleep(0.1);
            REZ_MODE=TRUE;
			VICTIM_UUID=llAvatarOnSitTarget();
        }
		if(change & CHANGED_INVENTORY){
            initMain();
        }
    }
	attach(key user){
		REZ_MODE=FALSE;
		if(user!=NULL_KEY){
			VICTIM_UUID=llGetOwner();
		}
	}
	on_rez(integer start_param){
		integer attached=llGetAttached();
        if(attached){
            REZ_MODE=FALSE;
            VICTIM_UUID=llGetOwner();
        }else{
            REZ_MODE=TRUE;
            VICTIM_UUID=NULL_KEY;
        }
	}
	object_rez(key id){
        REZ_MODE=TRUE;
        VICTIM_UUID=NULL_KEY;
    }
    touch_start(integer num_detected){
		if(standalone==TRUE){
			showMenu("", llDetectedKey(0));
		}
	}
    timer(){
        if(rlvAttachFlag==TRUE){
            if(!rlvCheckAttached(RLVATT_OBJECT_INV)){
                llSay(RLVRS, "RLV_EXECUTE_"+RLVATT_OBJECT_NAME+"_"+llGetObjectName()+","+(string)rlvAttachTarget+","+"@attachover:"+rlvGiveInvPath+"=force");
            }
        }
        if(RLVATT_SEND_CONFIG==TRUE){
            llRegionSayTo(rlvAttachTarget, RLVATT_LISTEN_CHANNEL, getConfigData("", FALSE));
        }
        if(timerCount>0 && timerCount%targetTimeout==0){
            rlvAttachFlag=FALSE;
            rlvAttachTarget=NULL_KEY;
            llListenRemove(rlvAttListenHandle);
            llListenRemove(rlvRsListenHandle);
            llSetTimerEvent(0);
        }
        timerCount++;
    }
	listen(integer channel, string name, key id, string message){
        key user=llGetOwnerKey(id);
        if(channel==RLVATT_LISTEN_CHANNEL){
            list msgList=strSplit(message, "||");
            if(llList2String(msgList, 0) == RLVATT_OBJECT_NAME+".REPLY"){
                // OBJECT_NAME.REPLY || CONFIG || SELF_UUID || OWNER_LIST
                if(llList2String(msgList, 1) == "CONFIG"){
                    key curUser=llList2Key(msgList, 2);
                    if(curUser == rlvAttachTarget){ // 检测到目标用户接收到配置时，即已经穿戴成功，将RLV穿戴flag置为FALSE
                        llMessageLinked(LINK_SET, RLVATTACH_MSG_NUM, "RLVATTACH.ATTACH|"+(string)curUser+"|"+llList2String(msgList, 3), curUser); // 穿戴成功并写入配置后，发送linkMessage
                        rlvAttachFlag=FALSE;
                        rlvAttachTarget=NULL_KEY;
                        llListenRemove(rlvAttListenHandle);
                        llListenRemove(rlvRsListenHandle);
                        llSetTimerEvent(0);
                    }
                }
            }
        }
        else if(channel==RLVRS_LISTEN_CHANNEL){
            list rlvObjList=strSplit(message, ","); // Obj1,Obj2,Obj3,...
            integer isObjExist=FALSE;
            integer i;
            for(i=0; i<llGetListLength(rlvObjList); i++){
                if(llList2String(rlvObjList, i) == RLVATT_OBJECT_NAME+"."+(string)RLVATT_OBJECT_VERSION+"."+llGetUsername(llGetOwner()) ){
                    isObjExist=TRUE;
                }
            }
            if(!isObjExist){
                llGiveInventoryList(user, "#RLV/"+rlvGiveInvPath, RLVATT_OBJECT_INV);
            }
        }
	}
	link_message(integer sender_num, integer num, string msg, key user){
		if(num!=MAIN_MSG_NUM && num!=MENU_MSG_NUM && num!=RLVATTACH_MSG_NUM){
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

		if(headerMain=="RLVATTACH" && headerSub!="EXEC"){
			string result="";
            if(headerSub=="TARGET"){
                /*
                向指定玩家附加道具
                RLVATTACH.TARGET | UUID
                RLVATTACH.TARGET | UUID | Force
                */
                if(msg1!=""){
                    rlvAttachToTarget((key)msg1);
                }
            }
            else if(headerSub=="GIVE"){
                /*
                将道具给予指定玩家
                参数1：目标UUID
                参数2：给予物品列表（为空则以配置中道具为准）
                RLVATTACH.GIVE | UUID
                RLVATTACH.GIVE | UUID | ObjectName1; ObjectName2; ...
                */
                if(msg1!=""){
                    if(msg2==""){
                        llGiveInventoryList((key)msg1, "#RLV/"+rlvGiveInvPath, RLVATT_OBJECT_INV);
                    }else{
                        llGiveInventoryList((key)msg1, "#RLV/"+rlvGiveInvPath, llParseString2List(msg2, [";"], [""]));
                    }
                }
            }
            else if(headerSub=="CHECK"){
                /*
                检查玩家是否穿戴指定道具
                参数1：目标UUID
                参数2：检查物品列表（为空则以配置中道具为准）
                RLVATTACH.CHECK | UUID | ObjectName1; ObjectName2; ...
                */
                if(msg1!=""){
                    if(msg2==""){
                        result=(string)rlvCheckAttached(RLVATT_OBJECT_INV);
                    }else{
                        result=(string)rlvCheckAttached(llParseString2List(msg2, [";"], [""]));
                    }
                }
            }
            else if(headerSub=="WRITE"){
                /*
                向道具写入配置
                参数1：目标UUID
                参数2：是否强制写入
                RLVATTACH.WRITE | UUID
                RLVATTACH.WRITE | UUID | 1
                */
                if(msg1!=""){
                    llRegionSayTo((key)msg1, RLVATT_LISTEN_CHANNEL, getConfigData("", (integer)msg2));
                }
            }
            else if(headerSub=="GET"){
                /*
                获取配置列表
                参数1：配置名（可省略，省略则获得全部数据）
                RLVATTACH.GET | ConfigName
                */
                result=llReplaceSubString(getConfigData(msg1, FALSE), "||", "&&", 0);
            }
            else if(headerSub=="SET"){
                /*
                更改配置启用
                RLVATTACH.SET | ConfigName | Bool
                */
                if(msg1!=""){
                    setConfigEnabled(msg1, (integer)msg2);
                }
            }
            /*
            获取内存占用信息
            RLVATTACH.MEMORY
            RLVATTACH.MEMORY.OUT
            返回：
            RLVATTACH.EXEC | RLVATTACH.MEMORY | 已用内存; 空闲内存; 可用内存
            RLVATTACH MEMORY USED: 已用内存/空闲内存 FREE: 可用内存
            */
            else if(headerSub=="MEMORY"){
                result=(string)llGetUsedMemory()+";"+(string)(65536-llGetUsedMemory())+";"+(string)llGetFreeMemory();
                if(headerExt=="OUT"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% MEMORY USED: %2%/%3% FREE: %4%%%;"+headerMain+";"+result, user);
                }
            }
            else if(headerSub=="MENU"){
				/*
				显示菜单
				RLVATTACH.MENU | Parent
				*/
				showMenu(msg1,user);
			}
			if(result!=""){
                llMessageLinked(LINK_THIS, REMOTE_MSG_NUM, "RLVATTACH.EXEC|"+msgHeader+"|"+result, user);
            }
        }
		else if(headerMain=="MAIN" && headerSub=="INIT"){
            standalone=FALSE;
            llMessageLinked(LINK_THIS, MAIN_MSG_NUM, "FEATURE.REG|"+appName, user);
        }
        else if(headerMain=="MENU" && headerSub=="ACTIVE"){
            if(msg2==appName){
                showMenu(msg1, user);
            }
            if(msg1==menuName){
                if(msg2=="R:AttachTo"){
                    subMenuName="R:AttachToMenu";
                    subMenuParent=menuName;
                    menuUser=user;
                    llSensor("", NULL_KEY, AGENT, 96.0, PI);
                }
                else if(msg2=="R:Config"){
                    showSubMenu("R:ConfigMenu", menuName, user);
                }
            }
            else if(msg1=="R:AttachToMenu"){
                list buList=llParseStringKeepNulls(msg2,[". "],[""]);
                integer buIndex=llList2Integer(buList,0);
                string buName=llList2String(buList,1);
                key buUser=llList2Key(sensorUserList, ((integer)(buIndex-1)));
                rlvAttachToTarget(buUser);
                sensorUserList=[];
            }
            else if(msg1=="R:ConfigMenu"){
                setConfigEnabled(msg2, -1);
                showSubMenu(subMenuName, subMenuParent, user);
            }
        }
	}
    sensor(integer detected) {
        if(REZ_MODE==FALSE){
            sensorUserList=[llGetOwner()]; // 穿在身上时，添加自己
        }else{
            sensorUserList=[];
        }
        integer i;
        for (i = 0; i<detected && i<maxSensor; i++) {
            key uuid = llDetectedKey(i);
            sensorUserList+=uuid;
        }
        showSubMenu(subMenuName, subMenuParent, menuUser);
    }
    no_sensor(){
        sensorUserList=[];
        if(REZ_MODE==FALSE){
            sensorUserList+=[llGetOwner()]; // 穿在身上时，添加自己
        }
        showSubMenu(subMenuName, subMenuParent, menuUser);
    }
}