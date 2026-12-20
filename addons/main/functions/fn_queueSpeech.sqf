/*
	Author: DairyProductsz

	Description:
		Insert message into queue. Message may either be text, or a line for the unit to speak via directSay.

	Parameter(s):
		0: OBJECT - Speaking unit.
        1: BOOLEAN - Whether or not to force "highlight" the message (call globalChat instead of systemChat for subtitles).
                    Even if this is false, messages can still be highlighted if the speaking unit is the player.
        2: ARRAY - Array holding list of items for the full message text. If it's an empty array, the unit is made to say the line defined by _directSayFallback.
        3: STRING - If the unit uses directSay instead of displaying a subtitle, it will use the radio config defined by this string.
        4: NUMBER - Length in seconds for the message to play, for the queue.

	Returns:
		TRUE - Successful execution.

    Examples:
        // Queuing a message that orders a until to heal themselves.
        private _groupId = groupId _subordinate;
        private _highlight = _subordinate isEqualTo player;
        private _message =  [_groupId, " - Patch yourself up"];
        [_leader, _highlight, _message, "SentCmdHealSelf", 2] call NRAIC_fnc_queueSpeech;
*/

#define ONLY_SEND_IMMEDIATELY ["SentThrowingGrenade", "SentThrowingSmoke"]
#define LOW_PRIORITY ["SentEnemyContact", "SentHealthCritical"]

params ["_unit", "_forceHighlight", "_message", "_directSayFallback", "_speakingTime"];
private _groupId = groupId _unit;
private _speechData = [NRAIC_nextAllowedSpeech, _unit, _forceHighlight, _message, _directSayFallback];

if (_directSayFallback in ONLY_SEND_IMMEDIATELY) then {
    NRAIC_sendIfQueuesClear = _speechData;
} else {
    if (_directSayFallback in LOW_PRIORITY) then {
        NRAIC_lowPriorityQueue pushBack _speechData;
    } else {
        NRAIC_queue pushBack _speechData;
    };
};
NRAIC_nextAllowedSpeech = time + _speakingTime;

true;
