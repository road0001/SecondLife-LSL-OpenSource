initMain(){
	mainScriptList=[
		"MAIN", 	MAIN_MSG_NUM,
		"MENU", 	MENU_MSG_NUM,
		"RLV",  	RLV_MSG_NUM,
		"RENAMER", 	RENAMER_MSG_NUM,
		"RLVEXT", 	RLVEXT_MSG_NUM,
		"RLVSUB", 	RLVSUB_MSG_NUM,
		"ACCESS", 	ACCESS_MSG_NUM,
		"LANGUAGE",	LAN_MSG_NUM,
		"TIMER", 	TIMER_MSG_NUM,
		"LEASH", 	LEASH_MSG_NUM,
		"ANIM", 	ANIM_MSG_NUM,
		"STRUGGLE", STRUGGLE_MSG_NUM,
		"TEXT", 	TEXT_MSG_NUM,
		"CAPTURE", 	CAPTURE_MSG_NUM
	];
	appScriptList=[
		"AROUSAL", 		AROUSAL_MSG_NUM,
		"TITLE", 		TITLE_MSG_NUM,
		"REMOTE", 		REMOTE_MSG_NUM,
		"PUNISH", 		PUNISH_MSG_NUM,
		"SOUND", 		SOUND_MSG_NUM,
		"MUSIC", 		MUSIC_MSG_NUM,
		"RLVATTACH",	RLVATTACH_MSG_NUM
	];
}
/*CONFIG END*/

/*
Name: Health
Author: JMRY
Description: A health check for restraint items.

***更新记录***
- 1.0 20261217
    - 完成主要功能。
***更新记录***
*/

list strSplit(string m, string sp){
    list pl=llParseStringKeepNulls(m,[sp],[""]);
    list temp=[];
    integer i;
    for(i=0; i<llGetListLength(pl); i++){
        temp+=[llStringTrim(llList2String(pl, i), STRING_TRIM)];
    }
    return temp;
}

list mainScriptList=[];
list appScriptList=[];
list registScriptList=[];
integer dataLength=2;
checkScriptHealth(key user, string name, integer num){
	if(name==""){
		integer i;
		integer count;
		count=llGetListLength(mainScriptList);
		if(count>0){
			llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Main Scripts Health:", user);
			llSleep(0.1);
			for(i=0; i<count; i+=dataLength){
				name=llList2String(mainScriptList, i);
				num=llList2Integer(mainScriptList, i+1);
				llMessageLinked(LINK_SET, num, name+".MEMORY.OUT", user);
				llSleep(0.1);
			}
			llSleep(1);
		}
		
		count=llGetListLength(appScriptList);
		if(count>0){
			llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|App Scripts Health:", user);
			llSleep(0.1);
			for(i=0; i<count; i+=dataLength){
				name=llList2String(appScriptList, i);
				num=llList2Integer(appScriptList, i+1);
				llMessageLinked(LINK_SET, num, name+".MEMORY.OUT", user);
				llSleep(0.1);
			}
			llSleep(1);
		}
		
		count=llGetListLength(registScriptList);
		if(count>0){
			llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Regist Scripts Health:", user);
			llSleep(0.1);
			for(i=0; i<count; i+=dataLength){
				name=llList2String(registScriptList, i);
				num=llList2Integer(registScriptList, i+1);
				llMessageLinked(LINK_SET, num, name+".MEMORY.OUT", user);
				llSleep(0.1);
			}
			llSleep(1);
		}

		llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Linkset Data Health:", user);
		llSleep(0.1);
		llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% USED: %2% FREE: %3% COUNT: %4%%%;LSDATA;"+(string)(131072-llLinksetDataAvailable())+";"+(string)llLinksetDataAvailable()+";"+(string)llLinksetDataCountKeys(), user);
	}else if(llToUpper(name)=="LINKSETDATA"){
		llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% USED: %2% FREE: %3% COUNT: %4%%%;LSDATA;"+(string)(131072-llLinksetDataAvailable())+";"+(string)llLinksetDataAvailable()+";"+(string)llLinksetDataCountKeys(), user);
	}else{
		llMessageLinked(LINK_SET, num, llToUpper(name)+".MEMORY.OUT", user);
	}
}

registScripthealth(string name, integer num){
	integer i=llListFindList(registScriptList, [name]);
	if(~i){
		registScriptList=llListReplaceList(registScriptList, [num], i+1, i+1);
	}else{
		registScriptList+=[name, num];
	}
}
removeScriptHealth(string name){
	integer i=llListFindList(registScriptList, [name]);
	if(~i){
		registScriptList=llDeleteSubList(registScriptList, i, i+dataLength-1);
	}
}

// Main Interfaces
integer MAIN_MSG_NUM=9000;
integer CONF_MSG_NUM=8000;
integer MENU_MSG_NUM=1000;
integer RLV_MSG_NUM=1001;
integer RENAMER_MSG_NUM=10011;
integer RLVEXT_MSG_NUM=10012;
integer RLVSUB_MSG_NUM=10010;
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
integer HEALTH_MSG_NUM=90008;

default{
	state_entry() {
		initMain();
	}
	link_message(integer sender_num, integer num, string msg, key user) {
		if(num!=MAIN_MSG_NUM && num!=MENU_MSG_NUM && num!=HEALTH_MSG_NUM){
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

		if(headerMain=="HEALTH" && headerSub!="EXEC"){
			string result;
			/*
			注册脚本
			HEALTH.REG | Name | Num
			HEALTH.REGIST | Name | Num
			*/
			if(headerSub=="REG" || headerSub=="REGIST"){
				registScripthealth(msg1, (integer)msg2);
			}
			/*
			移除注册脚本
			HEALTH.REM | Name
			HEALTH.REMOVE | Name
			*/
			else if(headerSub=="REM" || headerSub=="REMOVE"){
				removeScriptHealth(msg1);
			}
			/*
			输出健康信息
			HEALTH.CHECK
			HEALTH.CHECK | MAIN | 9000
			HEALTH.CHECK | LINKSETDATA
			*/
			else if(headerSub=="CHECK"){
				checkScriptHealth(user, msg1, (integer)msg2);
			}
			/*
            获取内存占用信息
            HEALTH.MEMORY
            HEALTH.MEMORY.OUT
            返回：
            HEALTH.EXEC | HEALTH.MEMORY | 已用内存; 空闲内存; 可用内存
            HEALTH MEMORY USED: 已用内存/空闲内存 FREE: 可用内存
            */
            if(headerSub=="MEMORY"){
                result=(string)llGetUsedMemory()+";"+(string)(65536-llGetUsedMemory())+";"+(string)llGetFreeMemory();
                if(headerExt=="OUT"){
                    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|%1% MEMORY USED: %2%/%3% FREE: %4%%%;"+headerMain+";"+result, user);
                }
            }
			if(result!=""){
                llMessageLinked(LINK_SET, AROUSAL_MSG_NUM, "HEALTH.EXEC|"+msgHeader+"|"+result, user);
            }
		}
		else if(headerMain=="MAIN" && headerSub=="INIT"){
			llSleep(5);
            llMessageLinked(LINK_SET, MAIN_MSG_NUM, "FEATURE.REG|Health||settingMenu", user);
        }
		else if(headerMain=="MENU" && headerSub=="ACTIVE"){
			if(msg1=="settingMenu" && msg2=="Health"){
                checkScriptHealth(user, "", 0);
            }
		}
	}
}