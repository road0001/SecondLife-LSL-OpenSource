initMain(){
    installChannel=910001;
    installObjPin=randInt(100000, 999999);
    llSetRemoteScriptAccessPin(installObjPin);
}
/*CONFIG END*/

/*
Name: Installer
Author: JMRY
Description: An installer request for installer.

***更新记录***
- 1.0 20261202
    - 完成主要功能。
***更新记录***
*/

integer randInt(integer min, integer max){
    return min + (integer)llFrand(max - min);
}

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

checkInstall(integer installScriptCount, integer sendObjectCount){
    integer invScriptCount=llGetInventoryNumber(INVENTORY_SCRIPT);
    integer invObjectCount=0;
    integer i;
    for(i=0; i<llGetInventoryNumber(INVENTORY_ALL); i++){
        string objectName=llGetInventoryName(INVENTORY_ALL, i);
        if(llGetInventoryType(objectName) != INVENTORY_SCRIPT){
            invObjectCount++;
        }
    }
    if(invScriptCount >= installScriptCount && invObjectCount >= sendObjectCount){
        activeScripts();
        removeInstaller();
    }else{
        checkIncomplete();
        llOwnerSay("The scripts or inventory objects is incomplete, please reinstall!");
    }
}

list installScriptList=[];
list sendObjectList=[];
checkIncomplete(){
    list incompScriptList=[];
    list incompObjectList=[];
    integer i;
    string name;
    // check scripts
    for(i=0; i<llGetListLength(installScriptList); i++){
        name=llList2String(installScriptList, i);
        if(llGetInventoryType(name) == INVENTORY_NONE || llGetInventoryType(name) != INVENTORY_SCRIPT){
            incompScriptList+=[name];
        }
    }
    llOwnerSay("Incomplete scripts: "+llDumpList2String(incompScriptList, "; "));
    // check objects
    for(i=0; i<llGetListLength(sendObjectList); i++){
        name=llList2String(sendObjectList, i);
        if(llGetInventoryType(name) == INVENTORY_NONE || llGetInventoryType(name) == INVENTORY_SCRIPT){
            incompObjectList+=[name];
        }
    }
    llOwnerSay("Incomplete objects: "+llDumpList2String(incompObjectList, "; "));
}

activeScripts(){
    list mainScriptList=[];
    string scriptName;
    integer i;
    for(i=0; i<llGetInventoryNumber(INVENTORY_SCRIPT); i++){
        scriptName=llGetInventoryName(INVENTORY_SCRIPT, i);
        if(!includes(scriptName, "main")){
            llOwnerSay("Activing script: "+scriptName);
            llSetScriptState(scriptName, TRUE);
        }else{
            mainScriptList+=[scriptName];
        }
    }
    // 激活main脚本
    for(i=0; i<llGetListLength(mainScriptList); i++){
        scriptName=llList2String(mainScriptList, i);
        llOwnerSay("Activing script: "+scriptName);
        llSetScriptState(scriptName, TRUE);
    }
}

removeInstaller(){
    llOwnerSay("Install completed! Enjoy!");
    llRemoveInventory(llGetScriptName());
}

integer listenHandle;
integer installChannel=910001;
integer installObjPin=0;

default{
    state_entry() {
        initMain();
        listenHandle=llListen(installChannel, "", NULL_KEY, "");
        llOwnerSay("Installer is ready! Touch to install!");
    }
    changed(integer change){
        if(change & CHANGED_OWNER){
            llResetScript();
        }
    }
    on_rez(integer start_param){
        listenHandle=llListen(listenHandle, "", NULL_KEY, "");
	}
    touch_start(integer num_detected) {
        llOwnerSay("Requesting install...");
        llRegionSay(installChannel, "INSTALL.REQUEST|"+(string)llGetKey()+"|"+(string)installObjPin);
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
                if(headerSub=="FINISH"){
                    checkInstall((integer)msg1, (integer)msg2);
                }
                else if(headerSub=="SCRIPTS"){
                    installScriptList=llParseStringKeepNulls(msg1, [";"], [""]);
                }
                else if(headerSub=="OBJECTS"){
                    sendObjectList=llParseStringKeepNulls(msg1, [";"], [""]);
                }
            }
        }
    }
}