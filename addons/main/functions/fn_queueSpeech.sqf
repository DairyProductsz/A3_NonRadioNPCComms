/*
	Author: DairyProductsz

	Description:
		Insert message into queue. Message may either be text, or a line for the unit to speak via directSay.

	Parameter(s):
		0: OBJECT - Speaking unit for most speech. For KIA reports, this references the killed unit since a later calculation is needed to find who's talking.
        1: BOOLEAN - Whether or not to force "highlight" the message (call globalChat instead of systemChat for subtitles).
                    Even if this is false, messages can still be highlighted if the speaking unit is the player.
        2: ARRAY - Array holding list of items for the full message text. If it's an empty array, the unit is made to say the line defined by _directSayFallback.
        3: STRING - If the unit uses directSay instead of displaying a subtitle, it will use the radio config defined by this string.

	Returns:
		TRUE - Successful execution.

    Examples:
        // Queuing a message that orders a until to heal themselves.
        private _groupId = groupId _subordinate;
        private _highlight = _subordinate isEqualTo player;
        private _message =  [_groupId, " - Patch yourself up"];
        [_leader, _highlight, _message, "SentCmdHealSelf"] call NRNC_fnc_queueSpeech;
*/

#define ONLY_SEND_IMMEDIATELY ["SentThrowingGrenade", "SentThrowingSmoke", "SentConfirmOther", "SentNotifyAttack"]

params ["_unit", "_forceHighlight", "_message", "_directSayFallback"];

private _speaker = speaker _unit;
private _originalSpeaker = _unit getVariable ["originalSpeaker", "NIL"];
if ((_speaker isEqualTo "novoice") && (_originalSpeaker isEqualTo "novoice")) exitWith {
    true;
};

private _speechData = [NRNC_nextAllowedSpeech, _unit, _forceHighlight, _message, _directSayFallback];

if (_directSayFallback in ONLY_SEND_IMMEDIATELY) then {
    NRNC_sendIfQueuesClear = _speechData;
} else {
    NRNC_queue pushBack _speechData;
};

true;
