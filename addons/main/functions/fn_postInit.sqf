/*
	Author: DairyProductsz

	Description:
		Initialize public variables and call NRNC_fnc_connectToGroup.
        Called by config.cpp.

	Parameter(s):
		None.

	Returns:
		TRUE - Successful execution.
*/

["initialize"] call BIS_fnc_loop;

NRNC_events = [];
NRNC_currentGroup = objNull;

NRNC_newContactReport = [];
NRNC_spottedHistory = [];
NRNC_nextContactReportUpdate = -1;

NRNC_replyReadyWhenDone = ["MOVE", "HEAL SOLDIER", "HEAL SELF", "REPAIR VEHICLE", "REFUEL", "REARM", "SUPPORT", "GET IN", "GET OUT"];
NRNC_prevFormation = nil;

NRNC_queue = [];
NRNC_lowPriorityQueue = [];
NRNC_sendIfQueuesClear = [];
NRNC_nextAllowedSpeech = -1;

NRNC_prevCanQueueSubtitles = nil;

if (isNil "NRNC_maxSubtitleRange") then {
	NRNC_maxSubtitleRange = 50;
};

NRNC_injuredCallout = 0.5;

call NRNC_fnc_connectToGroup;

true;
