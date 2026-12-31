/*
	Author: DairyProductsz

	Description:
		Set object variables to nil, reset public variables, and disconnect all event handlers.

	Parameter(s):
		None.

	Returns:
		TRUE - Successful execution.

    Examples:
		call NRNC_fnc_cleanup;
*/

NRNC_queue resize 0;
NRNC_sendIfQueuesClear resize 0;
NRNC_nextAllowedSpeech = -1;

NRNC_newContactReport resize 0;

NRNC_prevCanQueueSubtitles = nil;
NRNC_prevFormation = nil;

["itemRemove", ["NRNC_mainCommsLoop"]] call BIS_fnc_loop;
["itemRemove", ["NRNC_contactCommsLoop"]] call BIS_fnc_loop;

{ // Cleanup any vehicle speaker handling
    private _unit = _x;

    private _speaker = speaker _unit;
    if (_speaker isEqualTo "novoice") then {
        private _originalSpeaker = _unit getVariable ["originalSpeaker", "novoice"];
        _unit setSpeaker _originalSpeaker;
    };

    _unit setVariable ["prevBehaviour", nil];
    _unit setVariable ["prevCombatMode", nil];
    _unit setVariable ["prevCommand", nil];
    _unit setVariable ["prevAssignedTarget", nil];
    _unit setVariable ["prevInjured", nil];
    _unit setVariable ["prevVehicleMoveCommand", nil];
    _unit setVariable ["prevVehicleTargetCommand", nil];
    _unit setVariable ["prevVehicleFuel", nil];
    _unit setVariable ["prevVehicleManualFire", nil];
    _unit setVariable ["handleVehicleSpeaker", nil];
    _unit setVariable ["lastFriendlyFireWarning", nil];
    _unit setVariable ["lastFriendlyFireWarningUnit", nil];
    _unit setVariable ["originalSpeaker", nil];
} forEach (units NRNC_currentGroup);
NRNC_currentGroup = objNull;

NRNC_injuredQueue resize 0;

{
    private _handlerData = _x;
    private _handlerObject = _handlerData select 0;
    private _handlerType = _handlerData select 1;
    private _handlerIndex = _handlerData select 2;
    _handlerObject removeEventHandler [_handlerType, _handlerIndex];
} forEach NRNC_events;

{
    private _target = _x;
    _target setVariable ["spotted", nil];
} forEach NRNC_spottedHistory;
NRNC_spottedHistory resize 0;

true;
