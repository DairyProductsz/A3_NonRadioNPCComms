["initialize"] call BIS_fnc_loop;

NRAIC_events = [];
NRAIC_currentGroup = objNull;

NRAIC_newContactReport = [];
NRAIC_spottedHistory = [];
NRAIC_nextContactReportUpdate = -1;

NRAIC_replyReadyWhenDone = ["MOVE", "HEAL SOLDIER", "HEAL SELF", "REPAIR VEHICLE", "REFUEL", "REARM", "SUPPORT", "GET IN", "GET OUT"];
NRAIC_prevFormation = "WEDGE";

NRAIC_queue = [];
NRAIC_lowPriorityQueue = [];
NRAIC_sendIfQueuesClear = [];
NRAIC_nextAllowedSpeech = -1;

NRAIC_clientPreviouslyHadRadio = false;

[group player] spawn NRAIC_fnc_connectRadiolessCommsToGroup;
