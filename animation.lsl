initConfig(){
    standalone=FALSE;
    autoReload=TRUE;
    allowStopAnim=TRUE;
    allowRezAdjust=TRUE;
    allowDefaultSitAnim=FALSE;
    allowMultiAnims=FALSE;

    animConfigList=[]; // name, animName;interval;floatHeight;Adjust;MultiPlayer;MultiPlayerSelfAnim;Ext5..., class, auto
    multiAnimsPlaying=[];
    integer count = llGetInventoryNumber(INVENTORY_ANIMATION);
    integer i;
    for (i=0; i<count; i++){
        string animName = llGetInventoryName(INVENTORY_ANIMATION, i);
        integer auto=FALSE;
        if(i==0){
            auto=TRUE;
        }
        animConfigList+=[animName, animName+";10;0;<0.0,0.0,0.0>;0", "Animation", auto];
        if(allowMultiAnims==TRUE){
            multiAnimsPlaying+=[animName, auto];
        }
    }
}
/*CONFIG END*/
/*
Name: Animation
Author: JMRY
Description: A better animation control system, use link_message to operate animations.

***更新记录***
- 1.3.5 20261216
    - 加入内存检测功能。
    - 优化内存占用。

- 1.3.4 20261207
    - 加入多个动画同时播放功能。

- 1.3.3 20260806
    - 优化REZ模式下播放动画的逻辑，禁止默认坐下动画时，先停止默认的坐下动画再播放新动画。

- 1.3.2 20260611
    - 加入多人非对称动画功能。
    - 优化多人动画逻辑。

- 1.3.1 20260610
    - 优化多人动画逻辑。

- 1.3 20260527
    - 加入多人动画功能。

- 1.2.4 20260430
    - 加入可独立使用功能。

- 1.2.3 20260419
    - 优化.开头的class和动画名的隐藏逻辑。

- 1.2.2 20260416
    - 加入.开头的class为隐藏类别功能。
    - 修复悬浮高度无法使用负值的bug。

- 1.2.1 20260406
    - 优化REZ模式下，玩家UUID的识别效果。

- 1.2 20260323
    - 加入REZ模式下，动画调整位置功能。

- 1.1.11 20260319
    - 加入PLAY、PLAY.PARAMS、PLAY.FILE的参数为空时，播放之前正在播放的动画功能。

- 1.1.10 20260317
    - 优化默认加载动画时重播的逻辑。

- 1.1.9 20260311
    - 优化记事卡读取速度。

- 1.1.8 20260310
    - 加入获取初始化完成的指令。
    - 加入库存变更时，自动重载配置功能。

- 1.1.7 20260301
    - 优化初始化逻辑。
    - 优化自动播放动画的逻辑。

- 1.1.6 20260226
    - 优化动画重播逻辑。

- 1.1.5 20260213
    - 加入自动读取库存中动画的功能。

- 1.1.4 20260212
    - 修复已停止动画的情况下，重新穿戴仍然会播放动画的bug。

- 1.1.3 20260211
    - 优化动画播放逻辑，当动画停止时，重新穿戴不再播放动画。
    - 优化数据结构。
    - 优化初始化逻辑。

- 1.1.2 20260210
    - 修复脚本重置后，无法播放动画的bug。

- 1.1.1 20260203
    - 优化记事卡读取的回调逻辑，在没有记事卡时直接回调。

- 1.1 2026130
    - 优化播放、停止动画的申请权限逻辑。

- 1.0.2 20260128
    - 优化内存占用。

- 1.0.1 20260116
    - 优化停止动画的逻辑，提升流畅度。

- 1.0 20260115
    - 初步完成动画功能。
***更新记录***
*/

/*
TODO:
- 多人交互动画
- 随机动画切换
- 动画播放列表
*/

// string replace(string src, string target, string replacement) {
//     return llReplaceSubString(src, target, replacement, 0);
// }

// integer includes(string src, string target){
//     integer startPos = llSubStringIndex(src, target);
//     if(~startPos){
//         return TRUE;
//     }else{
//         return FALSE;
//     }
// }

// string trim(string k){
//     return llStringTrim(k, STRING_TRIM);
// }

// list strSplit(string m, string sp){
//     list pl=llParseStringKeepNulls(m,[sp],[""]);
//     list temp=[];
//     integer i;
//     for(i=0; i<llGetListLength(pl); i++){
//         temp+=[llStringTrim(llList2String(pl, i), STRING_TRIM)];
//     }
//     return temp;
// }
// string strJoin(list m, string sp){
//     return llDumpList2String(m, sp);
// }

// // string bundleSplit="&&";
// list bundle2List(string b){
//     return strSplit(b, "&&");
// }
// string list2Bundle(list b){
//     return strJoin(b, "&&");
// }

// // string messageSplit="|";
// list msg2List(string m){
//     return strSplit(m, "|");
// }
// string list2Msg(list m){
//     return strJoin(m, "|");
// }

// // string dataSplit=";";
// list data2List(string d){
//     return strSplit(d, ";");
// }
// string list2Data(list d){
//     return llDumpList2String(d, ";");
// }
// string list2RlvData(list d){
//     return strJoin(d, ",");
// }

list animConfigList=[]; // name, animName;interval;floatHeight;Ext1;Ext2;..., class, auto
integer animConfigLength=4; // name,params,class,auto
integer setAnimConfig(string name, string params, string class, integer auto){ // params: animName;interval;floatHeight;Ext1;Ext2;......
    integer rIndex=llListFindList(animConfigList, [name]);
    if(~rIndex){
        animConfigList=llListReplaceList(animConfigList, [params, class, auto], rIndex+1, rIndex+animConfigLength-1);
    }else{
        animConfigList+=[name, params, class, auto];
    }
    return TRUE;
}


string curPlayingAnimName="";
integer playAnimationByName(string name){
    integer rIndex=llListFindList(animConfigList, [name]);
    if(~rIndex){
        return playAnimationByParams(llList2String(animConfigList, rIndex+1), name);
    }
    return FALSE;
}

list getAnimationParamsByName(string name){
    integer rIndex=llListFindList(animConfigList, [name]);
    if(~rIndex){
        return llParseStringKeepNulls(llList2String(animConfigList, rIndex+1), ['";"'], [""]);
    }
    return [];
}

string curPlayingAnimParams="";
integer playAnimationByParams(string params, string name){
    if(params){
        curPlayingAnimName=name;
        curPlayingAnimParams=params;
        list animParams=llParseStringKeepNulls(params, [";"], [""]);
        // animName;interval;floatHeight;Adjust;MultiPlayer;Ext3...
        playAnimInterval=(float)llList2String(animParams, 1);
        if(playAnimInterval<=0.0){ // 重播间隔小于等于0时，说明参数解析错误，因此将其修正。
            playAnimInterval=0.0;
        }
        playAnimFloatHeight=(float)llList2String(animParams, 2);
        // if(playAnimFloatHeight<=0.0){
        //     playAnimFloatHeight=0.0;
        // }
        playAnimAdjust=(vector)llList2String(animParams, 3);
        playAnimMultiPlayer=llList2Integer(animParams, 4);
        if(!playAnimMultiPlayer){ // 不允许多人的动画，将uuid置空防止bug
            playAnimMultiPlayerId=NULL_KEY;
        }
        curPlayingAnimMultiFileName=llList2String(animParams, 5);
        // curPlayingAnimFileName=llList2String(animParams, 0);
        playAnimation(llList2String(animParams, 0), TRUE);
        // playAnimation(curPlayingAnimFileName, TRUE);
        // if(allowPlayAnim==TRUE){ // 不在playAnimation申请权限，防止死循环
        //     playAnimation(curPlayingAnimFileName, TRUE);
        // }else{
        //     playAnimationFlag=2;
        //     llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
        // }
        return TRUE;
    }else{
        return FALSE;
    }
}

string curPlayingAnimFileName="";
string lastPlayingAnimFileName="";
integer allowPlayAnim=FALSE;

float playAnimInterval=10;
float playAnimFloatHeight=0;
vector playAnimAdjust=ZERO_VECTOR;

integer playAnimMultiPlayer=FALSE;
integer lastPlayAnimMultiPlayer=FALSE;
key playAnimMultiPlayerId=NULL_KEY;
key lastPlayAnimMultiPlayerId=NULL_KEY;

string curPlayingAnimMultiFileName="";
string lastPlayingAnimMultiFileName="";

integer playAnimationFlag=FALSE;
integer playAnimation(string name, integer stop){
    curPlayingAnimFileName=name;
    if(animPlayer==NULL_KEY) return FALSE;
    if(stop==TRUE){
        playAnimationFlag=2;
    }else{
        playAnimationFlag=TRUE;
    }
    
    /*
    多人权限申请逻辑：先申请对方的权限，对方同意后，在回调中申请自己的权限，这样能做到动画的同步
    多人权限不允许同时申请自己的和对方的权限
    */
    if(playAnimMultiPlayer==TRUE && playAnimMultiPlayerId!=NULL_KEY){
        llRequestPermissions(playAnimMultiPlayerId,PERMISSION_TRIGGER_ANIMATION);
    }else{
        llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
    }

    return playAnimationFlag;
}

integer stopAnimation(string type, integer bool){
    if(type==""){
        if(animPlayer==NULL_KEY) return FALSE;
        if(lastPlayAnimMultiPlayer==TRUE && lastPlayAnimMultiPlayerId!=NULL_KEY && playAnimationFlag>=TRUE){ // 多人动画必须先申请权限再重置flag
            llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
            llRequestPermissions(lastPlayAnimMultiPlayerId,PERMISSION_TRIGGER_ANIMATION);
        }else{
            llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
        }
        playAnimationFlag=FALSE;
        if(bool==TRUE){
            curPlayingAnimName="";
            curPlayingAnimParams="";
            curPlayingAnimFileName="";
            integer i;
            for(i=1; i<llGetListLength(multiAnimsPlaying); i+=2){
                integer curMulPlaying=llList2Integer(multiAnimsPlaying, i);
                if(curMulPlaying==TRUE){
                    multiAnimsPlaying=llListReplaceList(multiAnimsPlaying, [FALSE], i, i);
                }
            }
        }
        return playAnimationFlag;
    }else if(type=="all"){
        if(animPlayer==NULL_KEY) return FALSE;
        playAnimationFlag=-1;
        if(bool==TRUE){
            curPlayingAnimName="";
            curPlayingAnimParams="";
            curPlayingAnimFileName="";
        }
        llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
        return playAnimationFlag;
    }else{
        return playAnimationFlag;
    }
}

// integer stopAllAnimation(integer bool){
//     if(animPlayer==NULL_KEY) return FALSE;
//     playAnimationFlag=-1;
//     if(bool==TRUE){
//         curPlayingAnimName="";
//         curPlayingAnimParams="";
//         curPlayingAnimFileName="";
//     }
//     llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
//     return playAnimationFlag;
// }

list animAdjustData=[]; // user, anim, pos
integer animAdjustDataLength=3;
integer animAdjustMemLimit=20;
float animAdjustStep=0.1;
vector animAdjustTemp=ZERO_VECTOR;
vector getAnimAdjust(string params, key user){
    integer i;
    for(i=0; i<llGetListLength(animAdjustData); i+=animAdjustDataLength){
        if(llList2Key(animAdjustData, i) == user && llList2String(animAdjustData, i+1) == params){ // 找到符合user和params的调整位置，返回
            return llList2Vector(animAdjustData, i+2);
        }
    }
    return ZERO_VECTOR; // 找不到时，返回默认
}

vector setAnimAdjust(vector pos, string params, key user){
    integer i;
    for(i=0; i<llGetListLength(animAdjustData); i+=animAdjustDataLength){
        if(llList2Key(animAdjustData, i) == user && llList2String(animAdjustData, i+1) == params){ // 找到符合user和params的调整位置，修改
            animAdjustData=llListReplaceList(animAdjustData, [pos], i+2, i+2);
            return pos;
        }
    }
    animAdjustData+=[user, params, pos]; // 找不到时，添加
    if(llGetListLength(animAdjustData)>animAdjustMemLimit*animAdjustDataLength){ // 超过记忆容量时，删除最前面的
        animAdjustData=llList2List(animAdjustData, animAdjustDataLength, -1);
    }
    return pos;
}

applyAnimAdjust(vector pos, key user){
    if(user!=NULL_KEY){
        integer linkNum = llGetNumberOfPrims();
        integer i;
        for(i=0; i<=linkNum; i++){
            if (user == llGetLinkKey(i)){
                llSetLinkPrimitiveParams(linkNum, [PRIM_POS_LOCAL, pos]);
            }
        }
    }
}
// integer playAnimation(string name, integer stop){
//     playAnimationFlag=TRUE;
//     if(allowPlayAnim==TRUE){
//         if(stop==TRUE || curPlayingAnimFileName==""){
//             stopAnimation();
//         }
//         if(name!=""){
//             llStartAnimation(name);
//             curPlayingAnimFileName=name;
//             llSetTimerEvent(playAnimInterval);
        
//             if(allowAutoAdjustHeight==TRUE && playAnimFloatHeight!=0){
//                 llOwnerSay("@adjustheight:"+(string)playAnimFloatHeight+"=force");
//             };
//         }
//     }else{
//         // llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
//     }
//     return allowPlayAnim;
// }

// integer stopAnimation(){
//     playAnimationFlag=FALSE;
//     if(allowPlayAnim==TRUE){
//         if(curPlayingAnimFileName!=""){
//             llStopAnimation(lastPlayingAnimFileName);
//             // llStartAnimation("stand");
//             // curPlayingAnimName="";
//             // curPlayingAnimFileName="";
//         }
//         llSetTimerEvent(0);
//         if(allowAutoAdjustHeight==TRUE && playAnimFloatHeight!=0){
//             llOwnerSay("@adjustheight:0=force");
//             // playAnimFloatHeight=0;
//         };
//     }else{
//         // llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
//     }
//     return allowPlayAnim;
// }

// integer stopAllAnimation(){
//     if(allowPlayAnim){
//         list allAnimList=llGetAnimationList(llGetOwner());
//         llSetTimerEvent(0);
//         if(allowAutoAdjustHeight==TRUE){
//             llOwnerSay("@adjustheight:0=force");
//         };
//         integer i;
//         for(i=0; i<llGetListLength(allAnimList); i++){
//             llStopAnimation(llList2String(allAnimList, i));
//         }
//         llSleep(0.1);
//         llStartAnimation("stand");
//     }
//     return allowPlayAnim;
// }

/*
配置文件读取
*/
string notecardHeader="anim_";
string readNotecardName="";
string curNotecardName="";
key readNotecardQuery=NULL_KEY;
integer readNotecardLine=0;
// integer readNotecards(string name){
//     /*Clear Current Data*/
//     readNotecardLine=0;
//     curNotecardName=name;
//     readNotecardName=notecardHeader+name;
//     if (llGetInventoryType(readNotecardName) == INVENTORY_NOTECARD) {
//         llOwnerSay("Begin reading animation settings: "+name);
//         animConfigList=[];
//         readNotecardQuery=llGetNotecardLine(readNotecardName, readNotecardLine); // 通过给readNotecardQuery赋llGetNotecardLine的key，从而触发datasever事件
//         // 后续功能交给下方datasever处理
//         return TRUE;
//     }else{
//         llMessageLinked(LINK_SET, ANIM_MSG_NUM, "ANIM.LOAD.NOTECARD|"+name+"|"+(string)llGetListLength(animConfigList), NULL_KEY);
//         return FALSE;
//     }
// }

// list getNotecardsList(){
//     list notecardList=[];
//     integer count = llGetInventoryNumber(INVENTORY_NOTECARD);
//     integer i;
//     for (i=0; i<count; i++){
//         string notecardName = llGetInventoryName(INVENTORY_NOTECARD, i);
//         if(llGetSubString(notecardName, 0, llStringLength(notecardHeader)-1)==notecardHeader){
//             notecardList+=[llGetSubString(notecardName, llStringLength(notecardHeader), -1)];
//         }
//     }
//     return notecardList;
// }

string animMenuText="Animation";
string animMenuName="AnimationMenu";
string animParentMenuName="";
showAnimMenu(string parent, key user){
    list animClassList=[];
    string curClass="";
    integer i;
    for(i=0; i<llGetListLength(animConfigList); i+=animConfigLength){
        string class=llList2String(animConfigList, i+2);
        if(class!="" && llGetSubString(class, 0, 1)!="." && curClass != class){
            animClassList+=[class];
            curClass=class;
        }
    }
    if(llGetListLength(animClassList)<=1){
        showAnimSubMenu(parent, curClass, user);
    }else{
        animParentMenuName=parent;
        list menuList=[];
        if(allowStopAnim==TRUE){
            menuList+=["[STOP]"];
        }
        // if(allowRezAdjust==TRUE && REZ_MODE==TRUE){
        //     menuList+=["[Adjust]"];
        // }
        menuList+=animClassList;
        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+animMenuName+"|Animation Menu\nCurrent Playing: %1%%%;"+curPlayingAnimName+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
    }
    // llMessageLinked(LINK_SET, MENU_MSG_NUM, list2Msg([
    //     "MENU.REG.OPEN",
    //     animMenuName,
    //     "Animation Menu\nCurrent Playing: %1%%%;"+curPlayingAnimName,
    //     list2Data(menuList),
    //     parent
    // ]), user);
}

string animSubMenuName="AnimationSubMenu";
string curAnimSubMenu="";
string animParentSubMenuName="";
showAnimSubMenu(string parent, string class, key user){
    animParentSubMenuName=parent;
    curAnimSubMenu=class;
    string animSubDesc="This is Animation [%1%] menu.\nCurrent Playing: %2%%%;"+class+";"+curPlayingAnimName;
    list animCmdList=[];
    if(allowStopAnim==TRUE){
        animCmdList+=["[STOP]"];
    }
    if(allowRezAdjust==TRUE && REZ_MODE==TRUE){
        animCmdList+=["[Adjust]"];
    }
    integer animCmdCount=llGetListLength(animConfigList);
    integer i;
    for(i=0; i<animCmdCount; i+=animConfigLength){
        string curName=llList2String(animConfigList, i);
        string curClass=llList2String(animConfigList, i+2);
        if(curClass==class && llGetSubString(curClass, 0, 0)!="." && llGetSubString(curName, 0, 0)!="."){
            if(allowMultiAnims==TRUE){
                integer curAnimPlayingMulti=llList2Integer(multiAnimsPlaying, llListFindList(multiAnimsPlaying, [curName])+1);
                animCmdList+=["["+(string)curAnimPlayingMulti+"]"+curName];
            }else{
                animCmdList+=["["+(string)(curName == curPlayingAnimName)+"]"+curName];
            }
        }
    }
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+animSubMenuName+"|"+animSubDesc+"|"+llDumpList2String(animCmdList, ";")+"|"+parent, user);
}

string animAdjustMenuName="AnimationAdjustMenu";
string animParentAdjustMenuName="";
showAdjustMenu(string parent, key user){
    animParentAdjustMenuName=parent;
    string animAdjustDesc="This is Animation [Adjust] menu.\nCurrent User: %1%\nCurrent Anim: %2%\nCurrent Pos: %3%%%;"+"secondlife:///app/agent/"+(string)user+"/about"+";"+curPlayingAnimName+";"+(string)animAdjustTemp;
    list menuList=[
        "X+", "Y+", "Z+",
        "X-", "Y-", "Z-",
        animAdjustStep, "[Save]", "[Restore]"
    ];
    llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+animAdjustMenuName+"|"+animAdjustDesc+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
}

string animSensorMenuName="AnimationSensorMenu";
string animParentSensorMenuName="";
string animSensorPlayName="";
key curMenuUser=NULL_KEY;
showSensorMenu(string parent, key user){
    animParentSensorMenuName=parent;
    string menuText="Select user to %1%.%%;Play animation";
	list menuList=[];
	integer i;
	for(i=0; i<llGetListLength(sensorUserList); i++){
		key uk=llList2Key(sensorUserList, i);
		if(uk){
			menuList+=[llGetSubString((string)(i+1) + ". " + llGetUsername(uk), 0, 23)];
		}
	}
	llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.REG.OPEN|"+animSensorMenuName+"|"+menuText+"|"+llDumpList2String(menuList, ";")+"|"+parent, user);
}

integer REZ_MODE=FALSE;
key animPlayer=NULL_KEY;
integer autoReload=FALSE;

integer MENU_MSG_NUM=1000;
integer ANIM_MSG_NUM=1006;

integer allowAutoAdjustHeight=TRUE;
integer allowStopAnim=TRUE;
integer allowRezAdjust=TRUE;
integer allowDefaultSitAnim=FALSE;
integer allowMultiAnims=FALSE;
integer changedLinks=FALSE;
list multiAnimsPlaying=[];
string curAnimClass="";

list sensorUserList;
integer maxSensor=18;


integer standalone=FALSE;
default{
    state_entry(){
        initConfig();
        if(llGetAttached()){
            REZ_MODE=FALSE;
            animPlayer=llGetOwner();
        }else{
            REZ_MODE=TRUE;
            animPlayer=NULL_KEY;
        }
        integer i;
        for(i=0; i<llGetListLength(animConfigList); i+=animConfigLength){
            if(llList2Integer(animConfigList, i+3)==TRUE){
                playAnimationByName(llList2String(animConfigList,i));
                jump autoPlayEnd;
            }
        }
        @autoPlayEnd;
    }
    timer(){
        playAnimation(curPlayingAnimFileName, TRUE);
    }
    changed(integer change){
        if(change & CHANGED_OWNER){
            llResetScript();
        }
        if(change & CHANGED_INVENTORY){ // 库存变更，初始化
            if(autoReload==TRUE){
                initConfig();
            }
        }
        if(change & CHANGED_LINK){
            llSleep(0.01);
            changedLinks=TRUE;
            animPlayer=llAvatarOnSitTarget();
            if(animPlayer!=NULL_KEY){
                playAnimation(curPlayingAnimFileName, FALSE);
                // llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
            }
        }
    }
    attach(key user){
        REZ_MODE=FALSE;
        animPlayer=user;
        if(user!=NULL_KEY){
            if(playAnimationFlag>=TRUE){
                playAnimation(curPlayingAnimFileName, playAnimationFlag);
            }
            // llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION);
        }else if(allowAutoAdjustHeight==TRUE && playAnimFloatHeight!=0 && REZ_MODE==FALSE){
            llOwnerSay("@adjustheight:0=force");
        }
    }
    object_rez(key user){
        if(llGetAttached()){
            REZ_MODE=FALSE;
            animPlayer=llGetOwner();
        }else{
            REZ_MODE=TRUE;
            animPlayer=NULL_KEY;
        }
    }
    touch_start(integer num_detected){
		if(standalone==TRUE){
			showAnimMenu("", llDetectedKey(0));
		}
	}
    run_time_permissions(integer perm) {
        if(perm & PERMISSION_TRIGGER_ANIMATION){
            key curPermUser=llGetPermissionsKey();
            if(REZ_MODE==TRUE && allowDefaultSitAnim==FALSE && changedLinks==TRUE){
                list allAnimList=llGetAnimationList(llGetOwner());
                integer i;
                for(i=0; i<llGetListLength(allAnimList); i++){
                    llStopAnimation(llList2String(allAnimList, i));
                }
                llSleep(0.1);
                llStartAnimation("stand");
                changedLinks=FALSE;
            }
            if(playAnimationFlag>=TRUE){
                if(playAnimationFlag>TRUE && lastPlayingAnimFileName!="" && allowMultiAnims==FALSE){
                    if(!playAnimMultiPlayer){
                        // 单人动画的情况，只需要停止自己的动画
                        llStopAnimation(lastPlayingAnimFileName);
                    }else{
                        // 多人动画的情况，根据授权的id分情况调用动画逻辑
                        if(curPermUser==animPlayer){ // 授权为自己时，停止自己的动画
                            llStopAnimation(lastPlayingAnimFileName);
                        }else if(lastPlayingAnimMultiFileName!="" && llGetInventoryType(lastPlayingAnimMultiFileName) == INVENTORY_ANIMATION){ // 授权为别人时，检测文件是否存在，如果存在则停止
                            llStopAnimation(lastPlayingAnimMultiFileName);
                        }
                    }
                }
                if(curPlayingAnimFileName==""){
                    return;
                }

                if(!playAnimMultiPlayer){
                    if(allowMultiAnims==TRUE){
                        integer curPlayingMultiIndex=llListFindList(multiAnimsPlaying, [curPlayingAnimFileName]);
                        if(~curPlayingMultiIndex){
                            integer curPlayingMultiBool=llList2Integer(multiAnimsPlaying, curPlayingMultiIndex+1);
                            if(curPlayingMultiBool){
                                llStartAnimation(curPlayingAnimFileName);
                            }else{
                                llStopAnimation(curPlayingAnimFileName);
                            }
                        }
                    }else{
                        // 单人动画时，只需要播放并更新last
                        llStartAnimation(curPlayingAnimFileName);
                    }
                    lastPlayingAnimFileName=curPlayingAnimFileName;
                }else{
                    // 多人动画时，根据授权的id分情况调用动画逻辑
                    if(curPermUser==animPlayer){ // 授权为自己时，播放自己的动画
                        llStartAnimation(curPlayingAnimFileName);
                        lastPlayingAnimFileName=curPlayingAnimFileName;
                    }else{ // 授权为别人时，播放参数中别人的动画
                        if(curPlayingAnimMultiFileName=="" || llGetInventoryType(curPlayingAnimMultiFileName) != INVENTORY_ANIMATION){
                            // 如果参数中的对方动画为空或不存在，则将其改为自己的动画，即播放相同动画，否则播放参数中配置的对方动画
                            curPlayingAnimMultiFileName=curPlayingAnimFileName;
                        }
                        llStartAnimation(curPlayingAnimMultiFileName);
                        lastPlayingAnimMultiFileName=curPlayingAnimMultiFileName;
                    }
                }
                if(allowMultiAnims==FALSE){
                    llSetTimerEvent(playAnimInterval);
                }
                if(allowAutoAdjustHeight==TRUE && playAnimFloatHeight!=0 && REZ_MODE==FALSE){
                    llOwnerSay("@adjustheight:"+(string)playAnimFloatHeight+"=force");
                }
                else if(allowRezAdjust==TRUE && curPlayingAnimParams!="" && REZ_MODE==TRUE){
                    if(animAdjustTemp!=ZERO_VECTOR){
                        applyAnimAdjust(animAdjustTemp, animPlayer);
                    }else{
                        vector curAnimAdjust=getAnimAdjust(curPlayingAnimParams, animPlayer);
                        if(curAnimAdjust!=ZERO_VECTOR){
                            applyAnimAdjust(curAnimAdjust, animPlayer);
                        }else if(playAnimAdjust!=ZERO_VECTOR){
                            applyAnimAdjust(playAnimAdjust, animPlayer);
                        }
                    }
                }
            }else if(playAnimationFlag==FALSE){
                if(lastPlayingAnimFileName==""){
                    return;
                }

                if(!playAnimMultiPlayer){
                    llStopAnimation(lastPlayingAnimFileName);
                }else{
                    if(curPermUser==animPlayer){ // 授权为自己时，停止自己的动画
                        llStopAnimation(lastPlayingAnimFileName);
                    }else if(lastPlayingAnimMultiFileName!="" && llGetInventoryType(lastPlayingAnimMultiFileName) == INVENTORY_ANIMATION){ // 授权为别人时，检测文件是否存在，如果存在则停止
                        llStopAnimation(lastPlayingAnimMultiFileName);
                    }
                }
                
                llSetTimerEvent(0);
                if(allowAutoAdjustHeight==TRUE && playAnimFloatHeight!=0 && REZ_MODE==FALSE){
                    llOwnerSay("@adjustheight:0=force");
                };
            }else if(playAnimationFlag==-1){
                llSetTimerEvent(0);
                list allAnimList=llGetAnimationList(llGetOwner());
                integer i;
                for(i=0; i<llGetListLength(allAnimList); i++){
                    llStopAnimation(llList2String(allAnimList, i));
                }
                if(allowAutoAdjustHeight==TRUE && playAnimFloatHeight!=0 && REZ_MODE==FALSE){
                    llOwnerSay("@adjustheight:0=force");
                };
                llSleep(0.1);
                llStartAnimation("stand");
            }

            if(playAnimMultiPlayer==TRUE){
                lastPlayAnimMultiPlayer=playAnimMultiPlayer;
                lastPlayAnimMultiPlayerId=playAnimMultiPlayerId;
                lastPlayingAnimMultiFileName=curPlayingAnimMultiFileName;

                if(curPermUser!=animPlayer && playAnimationFlag>=TRUE){ // 申请权限的id不为自己，且动画flag为播放时，向对方移动之后再申请自己的权限
                    llMoveToTarget(llList2Vector(llGetObjectDetails(playAnimMultiPlayerId, [OBJECT_POS]), 0), 0.8);
                    llSleep(1.0);
                    llStopMoveToTarget();
                    llRequestPermissions(animPlayer,PERMISSION_TRIGGER_ANIMATION); // 只有开始动画时，才在走向对方之后申请自己的权限。停止动画时，前面的调用中已同时申请自己和对方的权限。
                }
            }else{
                lastPlayAnimMultiPlayer=FALSE;
                lastPlayAnimMultiPlayerId=NULL_KEY;
                lastPlayingAnimMultiFileName="";
            }
        }
    }
    // run_time_permissions(integer perm) {
    //     if(perm & PERMISSION_TRIGGER_ANIMATION){
    //         allowPlayAnim=TRUE;
    //         if(playAnimationFlag>=TRUE){
    //             if(playAnimationFlag>TRUE){
    //                 stopAnimation();
    //             }
    //             playAnimation(curPlayingAnimFileName,TRUE);
    //         }else{
    //             stopAnimation();
    //         }
    //     }
    // }
    link_message(integer sender_num, integer num, string msg, key user){
        if(num!=ANIM_MSG_NUM && num!=MENU_MSG_NUM){
            return;
        }

        list msgList=llParseStringKeepNulls(msg, ["|"], [""]);
        string msgHeader=llList2String(msgList, 0);
        list msgHeaderGroup=llParseStringKeepNulls(msgHeader, ["."], [""]);

        string headerMain=llList2String(msgHeaderGroup, 0);
        string headerSub=llList2String(msgHeaderGroup, 1);
        string headerExt=llList2String(msgHeaderGroup, 2);

        string msgName=llList2String(msgList, 1);
        string msgSub=llList2String(msgList, 2);
        string msgExt=llList2String(msgList, 3);
        string msgExt2=llList2String(msgList, 3);

        if(headerMain=="ANIM" && headerSub!="EXEC"){
            string result="";

            if(headerSub=="SET"){
                if(headerExt==""){
                    /*
                    添加动画：ANIM.SET | AnimName | AnimParams | AnimClass | AutoPlay
                    */
                    result=(string)setAnimConfig(msgName, msgSub, msgExt, (integer)msgExt2);
                    if((integer)msgExt2==TRUE){
                        playAnimationByName(msgName);
                    }
                }
                else if(headerExt=="AUTOHEIGHT"){
                    /*
                    添加Class：ANIM.SET.AUTOHEIGHT | 1
                    */
                    allowAutoAdjustHeight=(integer)msgName;
                    result=(string)allowAutoAdjustHeight;
                }
                else if(headerExt=="ALLOWSTOP"){
                    /*
                    添加Class：ANIM.SET.AUTOHEIGHT | 1
                    */
                    allowStopAnim=(integer)msgName;
                    result=(string)allowStopAnim;
                }
            }

            else if(headerSub=="GET"){
                if(headerExt==""){
                    /*
                    获取动画列表：ANIM.GET
                    返回：
                    ANIM.EXEC | ANIM.GET | AnimName1; AnimParams1; AnimClass1; AnimAutoPlay1; AnimName2; ...
                    */
                    result=llDumpList2String(animConfigList, "|");
                }
                else if(headerExt=="READY"){
                    standalone=FALSE;
                    llMessageLinked(LINK_THIS, ANIM_MSG_NUM, "ANIM.READY", NULL_KEY);
                }
                else if(headerExt=="PLAYING"){
                    /*
                    获取正在播放的动画：ANIM.GET.PLAYING
                    返回：
                    ANIM.EXEC | ANIM.GET.PLAYING | AnimName1
                    */
                    result=curPlayingAnimName;
                }
                else if(headerExt=="PLAYING.PARAMS"){
                    /*
                    获取正在播放的动画：ANIM.GET.PLAYING.PARAMS
                    返回：
                    ANIM.EXEC | ANIM.GET.PLAYING | AnimParams1
                    */
                    result=curPlayingAnimParams;
                }
                else if(headerExt=="PLAYING.FILE"){
                    /*
                    获取正在播放的动画：ANIM.GET.PLAYING.FILE
                    返回：
                    ANIM.EXEC | ANIM.GET.PLAYING | AnimFileName1
                    */
                    result=curPlayingAnimFileName;
                }
            }

            else if(headerSub=="LOAD"){
                /*
                读取记事卡
                ANIM.LOAD | file1
                回调：
                ANIM.EXEC | ANIM.LOAD | 1
                读取记事卡成功后的回调
                ANIM.LOAD.NOTECARD | file1 | 1
                */
                standalone=FALSE;
                if(headerExt==""){
                    // result=(string)readNotecards(msgName);
                    readNotecardLine=0;
                    curNotecardName=msgName;
                    readNotecardName=notecardHeader+msgName;
                    if (llGetInventoryType(readNotecardName) == INVENTORY_NOTECARD) {
                        llOwnerSay("Begin reading animation settings: "+msgName);
                        animConfigList=[];
                        readNotecardQuery=llGetNotecardLine(readNotecardName, readNotecardLine); // 通过给readNotecardQuery赋llGetNotecardLine的key，从而触发datasever事件
                        // 后续功能交给下方datasever处理
                        result="1";
                    }else{
                        llMessageLinked(LINK_SET, ANIM_MSG_NUM, "ANIM.LOAD.NOTECARD|"+msgName+"|"+(string)llGetListLength(animConfigList), NULL_KEY);
                        result="0";
                    }
                }
                /*
                读取Anim记事卡列表
                ANIM.LOAD.LIST
                回调：
                ANIM.EXEC | ANIM.LOAD.LIST | anim_1, anim_2, anim_3, ...
                */
                if(headerExt=="LIST"){
                    // result=(string)llDumpList2String(getNotecardsList(), ";");
                    list notecardList=[];
                    integer count = llGetInventoryNumber(INVENTORY_NOTECARD);
                    integer i;
                    for (i=0; i<count; i++){
                        string notecardName = llGetInventoryName(INVENTORY_NOTECARD, i);
                        if(llGetSubString(notecardName, 0, llStringLength(notecardHeader)-1)==notecardHeader){
                            notecardList+=[llGetSubString(notecardName, llStringLength(notecardHeader), -1)];
                        }
                    }
                    result=(string)llDumpList2String(notecardList, ";");
                }
            }

            else if(headerSub=="PLAY"){
                if(headerExt==""){
                    /*
                    播放动画：ANIM.PLAY | AnimName1
                    */
                    if(msgName==""){
                        msgName=curPlayingAnimName;
                    }
                    if(user!=NULL_KEY){
                        playAnimMultiPlayerId=user; // 此处需要传入多人动作的对方uuid，只有动画允许多人动画时才有效
                    }
                    result=(string)playAnimationByName(msgName);
                }
                else if(headerExt=="PARAMS"){
                    /*
                    按参数播放动画：ANIM.PLAY.PARAMS | AnimParams1
                    */
                    if(msgName==""){
                        msgName=curPlayingAnimParams;
                    }
                    if(user!=NULL_KEY){
                        playAnimMultiPlayerId=user; // 此处需要传入多人动作的对方uuid，只有动画允许多人动画时才有效
                    }
                    result=(string)playAnimationByParams(msgName, "");
                }
                else if(headerExt=="FILE"){
                    /*
                    直接播放动画文件：ANIM.PLAY.FILE | AnimFileName1
                    */
                    curPlayingAnimParams="";
                    if(msgName==""){
                        msgName=curPlayingAnimFileName;
                    }
                    result=(string)playAnimation(msgName, (integer)msgSub);
                }
            }
            /*
            停止播放动画：ANIM.STOP | 1
            */
            else if(headerSub=="STOP"){
                if(user!=NULL_KEY){
                    playAnimMultiPlayerId=user;
                }
                result=(string)stopAnimation("", (integer)msgName);
            }
            /*
            停止播放所有动画：ANIM.STOPALL | 1
            */
            else if(headerSub=="STOPALL"){
                if(user!=NULL_KEY){
                    playAnimMultiPlayerId=user;
                }
                result=(string)stopAnimation("all", (integer)msgName);
            }
            /*
            获取内存占用信息
            ANIM.MEMORY
            ANIM.MEMORY.OUT
            返回：
            ANIM.EXEC | ANIM.MEMORY | 已用内存; 空闲内存; 可用内存
            ANIM MEMORY USED: 已用内存/空闲内存 FREE: 可用内存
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
                ANIM.MENU | 上级菜单名
                */
                showAnimMenu(msgName, user);
            }

            if(result!=""){
                llMessageLinked(LINK_SET, ANIM_MSG_NUM, headerMain+".EXEC|"+msgHeader+"|"+result, user); // 处理完成后的回调
            }
        }
        else if(headerMain=="MENU" && headerSub=="ACTIVE"){
            // 动画菜单入口
            if(msgSub==animMenuText){
                showAnimMenu(msgName, user);
            }
            // 动画主菜单（Class菜单）
            else if(msgName==animMenuName && msgSub!=""){ // MENU.ACTIVE | Class | Class1
                if(msgSub=="[STOP]"){
                    stopAnimation("", TRUE);
                    showAnimMenu(animParentMenuName, user);
                }
                else if(msgSub=="[Adjust]"){
                    animAdjustTemp=getAnimAdjust(curPlayingAnimParams, animPlayer); // 点Adjust时，给临时变量赋值
                    if(animAdjustTemp==ZERO_VECTOR){
                        animAdjustTemp=playAnimAdjust;
                    }
                    showAdjustMenu(animMenuName, user);
                }
                else{
                    showAnimSubMenu(animMenuName, msgSub, user);
                }
            }
            // 动画子菜单（Sub菜单）
            else if(msgName==animSubMenuName && msgSub!=""){ // MENU.ACTIVE | Class1 | [1]Anim1
                if(msgSub=="[STOP]"){
                    stopAnimation("", TRUE);
                    showAnimSubMenu(animParentSubMenuName, curAnimSubMenu, user);
                }
                else if(msgSub=="[Adjust]"){
                    animAdjustTemp=getAnimAdjust(curPlayingAnimParams, animPlayer); // 点Adjust时，给临时变量赋值
                    if(animAdjustTemp==ZERO_VECTOR){
                        animAdjustTemp=playAnimAdjust;
                    }
                    showAdjustMenu(animSubMenuName, user);
                }
                else{
                    if(playAnimMultiPlayer==TRUE && playAnimationFlag>=TRUE){ // 多人正在播放动画时，不允许播放别的动画，必须先停止
                        llMessageLinked(LINK_SET, MENU_MSG_NUM, "MENU.OUT.TO|Playing multiplayer animation, must STOP first!", user);
                        // stopAnimation(FALSE);
                        return;
                    }
                    // 检测动画多人状态，如果为多人且操作者为自己，则显示多人目标菜单
                    list animParamsData=getAnimationParamsByName(msgSub);
                    if(user==animPlayer && llList2Integer(animParamsData, 4)==TRUE){
                        animSensorPlayName=msgSub;
                        animParentSensorMenuName=animSubMenuName;
                        curMenuUser=user;
                        llSensor("", NULL_KEY, AGENT, 96, PI);
                        // 后续内容交给Sensor菜单处理
                    }else{
                        playAnimMultiPlayerId=user; // 将操作菜单的玩家id赋给多人id，方便后续申请权限使用
                        if(allowMultiAnims==TRUE){
                            integer curPlayingMultiIndex=llListFindList(multiAnimsPlaying, [msgSub]);
                            if(~curPlayingMultiIndex){
                                integer curPlayingMultiBool=llList2Integer(multiAnimsPlaying, curPlayingMultiIndex+1);
                                multiAnimsPlaying=llListReplaceList(multiAnimsPlaying, [!curPlayingMultiBool], curPlayingMultiIndex+1, curPlayingMultiIndex+1);
                                playAnimationByName(msgSub);
                            }
                        }else{
                            playAnimationByName(msgSub);
                        }
                        if(llList2Integer(animParamsData, 4)!=TRUE){ // 多人动画时，不reshow菜单，为申请权限对话框留出空间
                            showAnimSubMenu(animParentSubMenuName, curAnimSubMenu, user);
                        }
                    }
                }
            }
            else if(msgName==animSensorMenuName && msgSub!=""){
                list buList=llParseStringKeepNulls(msgSub,[". "],[""]);
                integer buIndex=llList2Integer(buList,0);
                key buUser=llList2Key(sensorUserList, ((integer)(buIndex-1)));
                if(buUser!=NULL_KEY){
                    playAnimMultiPlayerId=buUser; // 将操作菜单的玩家id赋给多人id，方便后续申请权限使用
                    playAnimationByName(animSensorPlayName);
                }
            }
            // 动画定位菜单
            else if(msgName==animAdjustMenuName && msgSub!=""){
                integer adjustFlag=-1;
                if(msgSub=="X+"){
                    animAdjustTemp.x+=animAdjustStep;
                    adjustFlag=0;
                }
                else if(msgSub=="X-"){
                    animAdjustTemp.x-=animAdjustStep;
                    adjustFlag=0;
                }
                else if(msgSub=="Y+"){
                    animAdjustTemp.y+=animAdjustStep;
                    adjustFlag=0;
                }
                else if(msgSub=="Y-"){
                    animAdjustTemp.y-=animAdjustStep;
                    adjustFlag=0;
                }
                else if(msgSub=="Z+"){
                    animAdjustTemp.z+=animAdjustStep;
                    adjustFlag=0;
                }
                else if(msgSub=="Z-"){
                    animAdjustTemp.z-=animAdjustStep;
                    adjustFlag=0;
                }
                else if(msgSub=="0.100000"){
                    animAdjustStep=0.5;
                    adjustFlag=0;
                }
                else if(msgSub=="0.500000"){
                    animAdjustStep=0.01;
                    adjustFlag=0;
                }
                else if(msgSub=="0.010000"){
                    animAdjustStep=0.05;
                    adjustFlag=0;
                }
                else if(msgSub=="0.050000"){
                    animAdjustStep=0.1;
                    adjustFlag=0;
                }
                else if(msgSub=="[Save]"){
                    setAnimAdjust(animAdjustTemp, curPlayingAnimParams, animPlayer);
                    applyAnimAdjust(animAdjustTemp, animPlayer);
                    animAdjustTemp=ZERO_VECTOR;
                    adjustFlag=-1;
                }
                else if(msgSub=="[Restore]"){
                    animAdjustTemp=ZERO_VECTOR;
                    adjustFlag=0;
                }
                if(~adjustFlag){
                    applyAnimAdjust(animAdjustTemp, animPlayer);
                    showAdjustMenu(animParentAdjustMenuName, user);
                }
            }
        }
        else if(headerMain=="MENU" && headerSub=="CLOSE"){
            animAdjustTemp=ZERO_VECTOR;
        }
        // llSleep(0.01);
        // llOwnerSay("Animation Memory Used: "+(string)llGetUsedMemory()+"/"+(string)(65536-llGetUsedMemory())+" Free: "+(string)llGetFreeMemory());
    }
    sensor(integer detected) {
        sensorUserList=[];
        integer i;
        for (i = 0; i < detected && i<maxSensor; i++) {
            key uuid = llDetectedKey(i);
            sensorUserList+=uuid;
        }
        showSensorMenu(animParentSensorMenuName, curMenuUser);
    }
    no_sensor(){
        sensorUserList=[];
        showSensorMenu(animParentSensorMenuName, curMenuUser);
    }
    dataserver(key query_id, string data){
        if (query_id == readNotecardQuery) { // 通过readNotecardNotecards触发读取记事卡事件，按行读取配置并应用。
            while(TRUE){
                string temp=llGetNotecardLineSync(readNotecardName, readNotecardLine);
                if(temp!=NAK){
                    data=temp;
                }
                if (data == EOF) {
                    llOwnerSay("Finished reading animation config: "+curNotecardName);
                    llMessageLinked(LINK_SET, ANIM_MSG_NUM, "ANIM.LOAD.NOTECARD|"+curNotecardName+"|1", NULL_KEY); // 成功读取记事卡后回调
                    readNotecardQuery=NULL_KEY;

                    if(curPlayingAnimName!=""){
                        playAnimationByName(curPlayingAnimName);
                    }
                    jump end;
                } else {
                    if(data!="" && llGetSubString(data,0,0)!="#"){
                        if(llGetSubString(data,0,0)=="[" && llGetSubString(data,-1,-1)=="]"){
                            curAnimClass=llGetSubString(data,1,-2);
                        }else{
                            list animStrSp=llParseStringKeepNulls(data, ["="], []);
                            string animName=llList2String(animStrSp,0);
                            string animParams=llList2String(animStrSp, 1);
                            integer animAutoPlay=FALSE;
                            if(llGetSubString(animName, 0, 0)=="*"){
                                animAutoPlay=TRUE;
                                animName=llGetSubString(animName, 1, -1);
                                curPlayingAnimName=animName;
                            }
                            setAnimConfig(animName, animParams, curAnimClass, animAutoPlay);
                        }
                    }
                    ++readNotecardLine;
                    if(temp==NAK){
                        readNotecardQuery=llGetNotecardLine(readNotecardName, readNotecardLine);
                        jump end;
                    }
                }
            }
            @end;
        }
    }
}