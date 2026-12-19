/*
	Author: DairyProductsz

	Description:
		Set object variables to nil, reset public variables, and disconnect all event handlers.

	Parameter(s):
		None.

	Returns:
		TRUE - Successful execution.

    Examples:
		call NRAIC_fnc_cleanup;
*/

NRAIC_queue resize 0;
NRAIC_lowPriorityQueue resize 0;
NRAIC_sendIfQueuesClear resize 0;
NRAIC_nextAllowedSpeech = -1;

NRAIC_newContactReport resize 0;
NRAIC_nextContactReportUpdate = -1;

NRAIC_clientPreviouslyHadRadio = nil;
NRAIC_prevFormation = "";

["itemRemove", ["NRAIC_radiolessCommsLoop"]] call BIS_fnc_loop;

{ // Cleanup any vehicle speaker handling
    private _speaker = speaker _x;
    if (_x isEqualTo "novoice") then {
        private _originalSpeaker = _x getVariable ["originalSpeaker", "novoice"];
        _x setSpeaker _originalSpeaker;
    };

    _x setVariable ["prevBehaviour", nil];
    _x setVariable ["prevCombatMode", nil];
    _x setVariable ["prevCommand", nil];
    _x setVariable ["prevAssignedTarget", nil];
    _x setVariable ["prevInjured", nil];
    _x setVariable ["prevVehicleMoveCommand", nil];
    _x setVariable ["prevVehicleTargetCommand", nil];
    _x setVariable ["prevVehicleFuel", nil];
    _x setVariable ["handleVehicleSpeaker", nil];
    _x setVariable ["lastFriendlyFireWarning", nil];
    _x setVariable ["lastFriendlyFireWarningUnit", nil];
    _x setVariable ["originalSpeaker", nil];
} forEach (units NRAIC_currentGroup);
NRAIC_currentGroup = objNull;

{
    _object = _x select 0;
    _EHType = _x select 1;
    _EHIndex = _x select 2;
    _object removeEventHandler [_EHType, _EHIndex];
} forEach NRAIC_events;

{
    _x setVariable ["spotted", nil];
} forEach NRAIC_spottedHistory;

NRAIC_spottedHistory resize 0;

true;
