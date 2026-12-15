initConfig(){
	RLVSUB_LISTEN_CHANNEL=0;
}
/*CONFIG END*/
/*
Name: RLV Sub
Author: JMRY
Description: A RLV emitter for sub prim or objects.

***更新记录***
- 1.0 20241226
    - 初步完成RLV Sub功能。
***更新记录***
*/

integer RLVRS=-1812221819; // default relay channel
integer RLVSUB_MSG_NUM=10010;
integer RLVSUB_LISTEN_CHANNEL=0;
integer RLV_MODE=0;
key VICTIM_UUID=NULL_KEY;
integer listenHandle;

default{
	state_entry(){
		initConfig();
		if(RLVSUB_LISTEN_CHANNEL!=0){
			listenHandle=llListen(RLVSUB_LISTEN_CHANNEL, "", NULL_KEY, "");
		}
        if(llGetAttached()){
            RLV_MODE=0;
        }else{
            RLV_MODE=1;
        }
    }
	changed(integer change){
        if(change & CHANGED_OWNER){
            llResetScript();
        }
        if (change & CHANGED_LINK) {
            llSleep(0.1);
            RLV_MODE=1;
            VICTIM_UUID = llAvatarOnSitTarget();
        }
    }
	attach(key user) {
        RLV_MODE=0;
        VICTIM_UUID=user;
    }
	on_rez(integer start_param){
        integer attached=llGetAttached();
        if(attached!=0){
            RLV_MODE=0;
            VICTIM_UUID=llGetOwner();
        }else{
            RLV_MODE=1;
        }
    }
    object_rez(key user){
        RLV_MODE=1;
        VICTIM_UUID=NULL_KEY;
    }
	link_message(integer sender_num, integer num, string str, key id) {
		if(num!=RLVSUB_MSG_NUM){
			return;
		}
		/*
		llMessageLinked(LINK_NUM, 10010, "@detach=n", NULL_KEY); // 其他prim脚本发出，由本脚本所在prim响应此RLV指令。此用途应放入子prim中。
		llSay(100101, "@detach=n") // 其他物件向约定好的频道发出，由本脚本所在prim响应此RLV指令。此用途应放入根prim中。
		*/
		integer curLinkNum=llGetLinkNumber();
		string rlv=llReplaceSubString(str, "@", "", 0);
		if(id!=NULL_KEY){
			rlv=llReplaceSubString(str, "%user%", (string)llGetOwnerKey(id), 0);
			rlv=llReplaceSubString(str, "%id%", (string)id, 0);
		}
		rlv="@"+rlv;
		if(RLV_MODE==0){
			llOwnerSay(rlv);
		}else{
			string rlvExecStr="RLV_EXECUTE_"+llGetObjectName()+"_"+(string)curLinkNum+","+(string)VICTIM_UUID+","+rlv;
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
	}
	listen(integer channel, string name, key id, string msg) {
		if(channel == RLVSUB_LISTEN_CHANNEL){
			llMessageLinked(LINK_THIS, 10010, msg, id);
		}
	}
}