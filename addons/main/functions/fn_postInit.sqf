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

NRNC_antistasiCompat = isClass (missionConfigFile/"A3A");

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

NRNC_speakingTimes = createHashMapFromArray [
    ["SentBehaviourAware", 1],
    ["SentBehaviourCombat", 1],
    ["SentBehaviourSafe", 1],
    ["SentBehaviourStealth", 1],
    ["SentCeaseFire", 2],
    ["SentClear", 0.5],
    ["SentCmdAction", 1],
    ["SentCmdGetIn", 1],
    ["SentCmdGetOut", 1],
    ["SentCmdHealSelf", 2],
    ["SentCmdHealSomeone", 2],
    ["SentCmdHide", 1],
    ["SentCmdRearm", 1],
    ["SentCmdRefuel", 2],
    ["SentCmdRepair", 2],
    ["SentCmdStop", 1],
    ["SentCmdSupport", 1],
    ["SentCmdSuppress", 1],
    ["SentCommandCompleted", 0.5],
    ["SentConfirmOther", 0.5],
    ["SentConfirmSuppress", 1],
    ["SentContact", 0.5],
    ["SentCmdDeactivateMine", 1],
    ["SentEnemyContact", 2],
    ["SentEngageNoTarget", 1],
    ["SentFormColumn", 1],
    ["SentFormDiamond", 1],
    ["SentFormEcholonLeft", 1],
    ["SentFormEcholonRight", 1],
    ["SentFormFile", 1],
    ["SentFormLine", 1],
    ["SentFormPosAdvance", 1], // stand-in for "Move" commands
    ["SentFormStaggeredColumn", 1],
    ["SentFormVee", 1],
    ["SentFormWedge", 1],
    ["SentFuelCritical", 0.5],
    ["SentFuelLow", 0.5],
    ["SentHealthCritical", 0.5],
    ["SentHoldFire", 2],
    ["SentIsLeader", 2],
    ["SentKeepFormation", 2],
    ["SentLooseFormation", 2],
    ["SentNotifyAttack", 1],
    ["SentOpenFire", 2],
    ["SentThrowingGrenade", 0.6],
    ["SentThrowingSmoke", 0.6],
    ["SentUnitKilled", 1],
    ["SentWatchTgt", 3], // stand-in for "Target" commands
    ["VehicleCancelManualFire", 0.5],
    ["VehicleJoin", 0.5],
    ["VehicleManualFire", 0.5],
    ["VehicleNoTarget", 0.5],
    ["VehicleStop", 0.5],
    ["VehicleWatchTgt", 0.5]
];

// Handle player lines for vehicle commands
addUserActionEventHandler ["commandLeft", "Activate", {
	params ["_activated"];

    private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
    if (!_processCommandSpeech) exitWith {};

    [player, false, [], "VehicleLeft"] call NRNC_fnc_queueSpeech;
}];

addUserActionEventHandler ["commandRight", "Activate", {
	params ["_activated"];

    private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
    if (!_processCommandSpeech) exitWith {};

    [player, false, [], "VehicleRight"] call NRNC_fnc_queueSpeech;
}];

addUserActionEventHandler ["commandForward", "Activate", {
	params ["_activated"];

    private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
    if (!_processCommandSpeech) exitWith {};

    [player, false, [], "VehicleForward"] call NRNC_fnc_queueSpeech;
}];

addUserActionEventHandler ["commandBack", "Activate", {
	params ["_activated"];

    private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
    if (!_processCommandSpeech) exitWith {};

    [player, false, [], "VehicleBackward"] call NRNC_fnc_queueSpeech;
}];


addUserActionEventHandler ["commandFast", "Activate", {
	params ["_activated"];

    private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
    if (!_processCommandSpeech) exitWith {};

    [player, false, [], "VehicleFaster"] call NRNC_fnc_queueSpeech;
}];

addUserActionEventHandler ["commandSlow", "Activate", {
	params ["_activated"];

    private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
    if (!_processCommandSpeech) exitWith {};

    [player, false, [], "VehicleSlower"] call NRNC_fnc_queueSpeech;
}];

addUserActionEventHandler ["fire", "Activate", {
	params ["_activated"];

    private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
    if (!_processCommandSpeech) exitWith {};

	private _vehicle = objectParent player;
    if (isNull _vehicle) exitWith {};

	private _weapon = _vehicle currentWeaponTurret [0];
	private _autoFire = getNumber(configFile >> "CfgWeapons" >> _weapon >> "autoFire");

	if (_autoFire isEqualTo 0) then {
		[player, false, [], "VehicleDirectFire"] call NRNC_fnc_queueSpeech;
	};
}];

call NRNC_fnc_connectToGroup;

true;
