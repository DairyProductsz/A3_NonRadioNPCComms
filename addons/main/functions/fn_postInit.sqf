/*
	Author: DairyProductsz

	Description:
		Initialize public variables and call NRAIC_fnc_connectToGroup.
        Called by config.cpp.

	Parameter(s):
		None.

	Returns:
		TRUE - Successful execution.
*/

["initialize"] call BIS_fnc_loop;

NRAIC_events = [];
NRAIC_currentGroup = objNull;

NRAIC_newContactReport = [];
NRAIC_spottedHistory = [];
NRAIC_nextContactReportUpdate = -1;

NRAIC_replyReadyWhenDone = ["MOVE", "HEAL SOLDIER", "HEAL SELF", "REPAIR VEHICLE", "REFUEL", "REARM", "SUPPORT", "GET IN", "GET OUT"];
NRAIC_prevFormation = nil;

NRAIC_queue = [];
NRAIC_lowPriorityQueue = [];
NRAIC_sendIfQueuesClear = [];
NRAIC_nextAllowedSpeech = -1;

NRAIC_prevCanQueueSubtitles = nil;

if (isNil "NRAIC_maxSubtitleRange") then {
	NRAIC_maxSubtitleRange = 50;
};

call NRAIC_fnc_connectToGroup;

true;
