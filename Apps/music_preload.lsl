integer MUSIC_MSG_NUM=90006;
default{
	state_entry() {}
	link_message(integer sender_num, integer num, string msg, key id) {
		if(num!=MUSIC_MSG_NUM){
            return;
        }
		list msgList=llParseStringKeepNulls(msg,["|"],[""]);
        string msgHeader=llList2String(msgList, 0);
        string msg1=llList2String(msgList, 1);

		if(msgHeader=="MUSIC.PRELOAD"){
			list musicList=llParseString2List(msg1, [";"], [""]);
			integer i;
			for(i=0; i<llGetListLength(musicList); i++){
				string curMusic=llList2String(musicList, i);
				if(curMusic!=""){
					llPreloadSound(curMusic);
				}
			}
		}
	}
}