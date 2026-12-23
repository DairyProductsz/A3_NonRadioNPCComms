/*
	Author: DairyProductsz

	Description:
		Connects all the communication logic to the player's current group. Subtitles will appear based on each unit's actions/commands.

	Parameter(s):
		None.

	Returns:
		TRUE - Successful execution.

    Examples:
		call NRNC_fnc_connectToGroup;
*/

#define LOOP_UPDATE_RATE 0.2
#define LOW_FUEL_CALLOUT 0.3
#define NO_FUEL_CALLOUT 0.1


call NRNC_fnc_cleanup;

NRNC_currentGroup = group player;
NRNC_prevFormation = formation NRNC_currentGroup;
NRNC_prevCanQueueSubtitles = call NRNC_fnc_canQueueSubtitles;

private _handlerUnitJoined = NRNC_currentGroup addEventHandler ["UnitJoined", {
    params ["_group", "_newUnit"];
    [_newUnit] call NRNC_fnc_onUnitGroupJoin;
}];
NRNC_events pushBack [NRNC_currentGroup, "UnitJoined", _handlerUnitJoined];

private _handlerUnitLeft = NRNC_currentGroup addEventHandler ["UnitLeft", {
    params ["_group", "_oldUnit"];

    private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;
    private _leader = leader _group;

    if (_canQueueSubtitles && !alive _oldUnit) then {
        private _oldUnitGroupId = groupId _oldUnit;

        private _text = localize "str_a3___1_1___kia";
        _text = _text regexReplace ["1\.1", "1"];
        _text = format [_text, _oldUnitGroupId];

        [_oldUnit, false, [_text], "SentUnitKilled"] call NRNC_fnc_queueSpeech;
    };
    
    {
        private _handlerData = _x;
        private _handlerObject = _handlerData select 0;
        if (_handlerObject isEqualTo _oldUnit) then {
            private _handlerType = _handlerData select 1;
            private _handlerIndex = _handlerData select 2;
            _handlerObject removeEventHandler [_handlerType, _handlerIndex];
        };
    } forEach NRNC_events;
}];
NRNC_events pushBack [NRNC_currentGroup, "UnitLeft", _handlerUnitLeft];

private _handlerLeaderChanged = NRNC_currentGroup addEventHandler ["LeaderChanged", {
    params ["_group", "_newLeader"];

    private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;

    if (_canQueueSubtitles && (alive _newLeader) && (count (units _group) > 1)) then {
        private _newLeaderGroupId = groupId _newLeader;

        private _text = localize "str_a3___1___taking_command";
        _text = format [_text, _newLeaderGroupId];

        [_newLeader, false, [_text], "SentIsLeader"] call NRNC_fnc_queueSpeech;
    };
}];
NRNC_events pushBack [NRNC_currentGroup, "LeaderChanged", _handlerLeaderChanged];

private _handlerKnowsAboutChanged = NRNC_currentGroup addEventHandler ["KnowsAboutChanged", {
	params ["_group", "_targetUnit", "_newKnowsAbout", "_oldKnowsAbout"];

    private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;
    if (!_canQueueSubtitles) exitWith {};

    if (_targetUnit getVariable ["spotted", false]) exitWith {};
    if (count (units _group) <= 1) exitWith {};

    private _isEnemy = [side _group, side _targetUnit] call BIS_fnc_sideIsEnemy;
    if (!_isEnemy) exitWith {};
    if ((_newKnowsAbout <= _oldKnowsAbout) || (_newKnowsAbout < 1.5)) exitWith {};

    NRNC_newContactReport pushBack _targetUnit;
    NRNC_spottedHistory pushBack _targetUnit;
}];

NRNC_events pushBack [NRNC_currentGroup, "KnowsAboutChanged", _handlerKnowsAboutChanged];
// Not the same as direct combat mode commands. This usually only changes when NPC leader calls out "contact" or "area clear"
private _handlerCombatModeChanged = NRNC_currentGroup addEventHandler ["CombatModeChanged", {
    params ["_group", "_newMode"];

    private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;

    if (_canQueueSubtitles && (count (units _group) > 1)) then {
        private _leader = leader _group;
        private _speech = ["SentClear", "SentContact"] select (_newMode isEqualTo "COMBAT");
        [_leader, false, [], _speech] call NRNC_fnc_queueSpeech;
    };
}];
NRNC_events pushBack [NRNC_currentGroup, "CombatModeChanged", _handlerCombatModeChanged];

// Per unit inits
{
    private _unit = _x;
    [_unit] call NRNC_fnc_onUnitGroupJoin;
} forEach units NRNC_currentGroup;

private _getInEvent = {
    params ["_unit", "_role", "_vehicle", "_turret"];
    private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;
    if (_canQueueSubtitles) then {
        _unit setVariable ["originalSpeaker", speaker _unit];
        _unit setSpeaker "novoice";
    };
};

private _getOutEvent = {
    params ["_unit", "_role", "_vehicle", "_turret", "_isEject"];
    private _speaker = speaker _unit; // Incase another script sets speaker
    if (_speaker isEqualTo "novoice") then {
        private _originalSpeaker = _unit getVariable ["originalSpeaker", "novoice"];
        _unit setSpeaker _originalSpeaker;
        _unit setVariable ["handleVehicleSpeaker", false];
    };
};

private _handlerGetIn = player addEventHandler ["GetInMan", _getInEvent];
private _handlerGetOut = player addEventHandler ["GetOutMan", _getOutEvent];
NRNC_events pushBack [player, "GetInMan", _handlerGetIn];
NRNC_events pushBack [player, "GetOutMan", _handlerGetOut];

private _vehicle = objectParent player;
private _inVehicle = !(isNull _vehicle);
if (_inVehicle) then {
    [player, "", _vehicle, ""] call _getInEvent;
};

// Main loop

["itemAdd", ["NRNC_radiolessCommsLoop", {
    if ((group player) isNotEqualTo NRNC_currentGroup) then {
        call NRNC_fnc_connectToGroup;
        continue;
    };

    private _units = units NRNC_currentGroup;
    private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;
    private _canQueueSubtitlesChanged = _canQueueSubtitles isNotEqualTo NRNC_prevCanQueueSubtitles;

    {
        private _unit = _x;

        if (_canQueueSubtitlesChanged) then {
            [_unit] call NRNC_fnc_resetCommVariables;
        };

        private _handleVehicleSpeaker = _unit getVariable ["handleVehicleSpeaker", false];
        if (_handleVehicleSpeaker) then {
            _unit setVariable ["handleVehicleSpeaker", false];
        };

        private _vehicle = objectParent _unit;
        private _inVehicle = !(isNull _vehicle);

        if (!_inVehicle) then { continue };

        private _isEffectiveCommander = _unit isEqualTo (effectiveCommander _vehicle);
        if (_isEffectiveCommander) then {
            private _vehicleMoveInfo = vehicleMoveInfo _vehicle;
            private _currentVehicleMoveCommand = _vehicleMoveInfo select 0;

            private _prevVehicleMoveCommand = _unit getVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];
            if (_currentVehicleMoveCommand isNotEqualTo _prevVehicleMoveCommand) then {
                _unit setVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];

                if (!_canQueueSubtitles) exitWith {};

                private _driver = driver _vehicle;
                if (_driver isEqualTo objNull) exitWith {};
                if (_unit isEqualTo _driver) exitWith {};
                
                private _highlight = player isEqualTo (_driver);
                if (_currentVehicleMoveCommand isEqualTo "FORMATION") exitWith {
                    private _text = localize "str_a3_keep_formation";
                    [_unit, _highlight, [_text], "VehicleJoin"] call NRNC_fnc_queueSpeech;
                };
                if (_currentVehicleMoveCommand isEqualTo "STOP") exitWith {
                    private _text = localize "str_a3_stop";
                    [_unit, _highlight, [_text], "VehicleStop"] call NRNC_fnc_queueSpeech;
                };
                if (_currentVehicleMoveCommand isEqualTo "MOVE") exitWith {
                    private _expectedDestinationData = expectedDestination _driver;
                    private _planningMode = _expectedDestinationData select 1;
                    if (!(_planningMode in ["LEADER PLANNED", "VEHICLE PLANNED"])) exitWith {};

                    private _text = "";
                    private _position = _expectedDestinationData select 0;
                    private _distanceMessage = [_unit, _position] call NRNC_fnc_getDistanceOrGrid;
                    private _distanceText = _distanceMessage select 0;
                    private _reportAsGrid = _distanceMessage select 1;
                    if (_reportAsGrid) then {
                        _text = localize "str_a3__munit___move___grid___mgrid";
                        _text = format[_text, groupId _driver, _distanceText];
                    } else {
                        private _directionText = [_unit, _position, false] call NRNC_fnc_getDirection;
                        if (_distanceText isEqualTo "ZERO") then {
                            _text = localize "str_a3__munit___move____mgrpdir_1";
                            _text = _text regexReplace ["4\.1", "2"];
                            _text = format[_text, groupId _driver, _directionText];
                        } else {
                            _text = localize "str_a3__munit___move____mgrpdis_abs____mgrpdir_1";
                            _text = _text regexReplace ["3\.101", "2"];
                            _text = _text regexReplace ["4\.1", "3"];
                            _text = format[_text, groupId _driver, _distanceText, _directionText];
                        };
                    };

                    private _highlight = player isEqualTo _driver;
                    [_unit, _highlight, [_text], "SentFormPosAdvance"] call NRNC_fnc_queueSpeech;
                };
            };

            private _currentVehicleTargetCommand = getAttackTarget _vehicle;
            private _prevVehicleTargetCommand = _unit getVariable ["prevVehicleTargetCommand", objNull];
            if (_currentVehicleTargetCommand isNotEqualTo _prevVehicleTargetCommand) then {
                _unit setVariable ["prevVehicleTargetCommand", _currentVehicleTargetCommand];

                if (!_canQueueSubtitles) exitWith {};

                private _gunner = gunner _vehicle;
                if (_gunner isEqualTo objNull) exitWith {};
                if (_unit isEqualTo _gunner) exitWith {};
                
                private _highlight = player isEqualTo (_gunner);
                private _cancelTarget = _currentVehicleTargetCommand isEqualTo objNull;

                private _targetDisplayName = [configOf _currentVehicleTargetCommand] call BIS_fnc_displayName;
                if (_targetDisplayName isEqualTo "suppressTarget") exitWith {};

                private _assignedTargetsMessage = [];
                if (!_cancelTarget) then {
                    private _text = "";
                    private _targetPos = getPos _currentVehicleTargetCommand;
                    private _distanceMessage = [_unit, _targetPos] call NRNC_fnc_getDistanceOrGrid;
                    private _distanceText = _distanceMessage select 0;
                    private _reportAsGrid = _distanceMessage select 1;
                    if (_reportAsGrid) then {
                        _text = localize "str_a3_target____1___grid___3";
                        _text = _text regexReplace ["3", "2"];
                        _text = format[_text, _targetDisplayName, _distanceText];
                    } else {
                        private _directionText = [_unit, _targetPos, false] call NRNC_fnc_getDirection;

                        if (_distanceText isEqualTo "ZERO") then {
                            _text = localize "str_a3_target____1____2";
                            _text = format[_text, _targetDisplayName, _directionText];
                        } else {
                            _text = localize "str_a3_target____1____6_abs____7_cmps";
                            _text = _text regexReplace ["6\.101", "2"];
                            _text = _text regexReplace ["7\.101", "3"];
                            _text = format[_text, _targetDisplayName, _distanceText, _directionText];
                        };
                    };

                    _assignedTargetsMessage = [_text];
                };

                private _directSayConfig = ["VehicleWatchTgt", "VehicleNoTarget"] select (_cancelTarget);
                [_unit, _highlight, _assignedTargetsMessage, _directSayConfig] call NRNC_fnc_queueSpeech;
            };

            private _currentVehicleFuel = fuel _vehicle;
            private _prevVehicleFuel = _unit getVariable ["prevVehicleFuel", _currentVehicleFuel];
            if (_currentVehicleFuel isNotEqualTo _prevVehicleFuel) then {
                _unit setVariable ["prevVehicleFuel", _currentVehicleFuel];

                if (!_canQueueSubtitles) exitWith {};

                if ((_prevVehicleFuel >= LOW_FUEL_CALLOUT) && (_currentVehicleFuel < LOW_FUEL_CALLOUT)) then {
                    private _text = localize "str_a3_low_fuel";
                    [_unit, false, [_text], "SentFuelLow"] call NRNC_fnc_queueSpeech;
                } else {
                    if ((_prevVehicleFuel >= NO_FUEL_CALLOUT) && (_currentVehicleFuel < NO_FUEL_CALLOUT)) then {
                        private _text = localize "str_a3_no_fuel";
                        [_unit, false, [_text], "SentFuelCritical"] call NRNC_fnc_queueSpeech;
                    };
                };
            };

            private _currentVehicleManualFire = isManualFire _vehicle;
            private _prevVehicleManualFire = _unit getVariable ["prevVehicleManualFire", _currentVehicleManualFire];
            if (_currentVehicleManualFire isNotEqualTo _prevVehicleManualFire) then {
                _unit setVariable ["prevVehicleManualFire", _currentVehicleManualFire];

                if (!_canQueueSubtitles) exitWith {};

                private _gunner = gunner _vehicle;
                if (_gunner isEqualTo objNull) exitWith {};
                private _highlight = player isEqualTo (_gunner);

                private _directSayConfig = ["VehicleCancelManualFire", "VehicleManualFire"] select (_currentVehicleManualFire);
                private _text = [localize "str_a3_cancel_manual_fire", localize "str_a3_manual_fire"] select (_currentVehicleManualFire);
                [_unit, _highlight, [_text], _directSayConfig] call NRNC_fnc_queueSpeech;
            };
        };

        if ((_handleVehicleSpeaker || _canQueueSubtitlesChanged) && (_unit isEqualTo player)) then {
            private _speaker = speaker _unit;
            private _speakerChanged = _speaker isNotEqualTo "novoice"; // Incase another script changes speaker
            if (_canQueueSubtitles) then {
                if (_speakerChanged) then {
                    _unit setVariable ["originalSpeaker", _speaker];
                };
                _unit setSpeaker "novoice";
            } else {
                if (_speakerChanged) then {
                    _unit setVariable ["originalSpeaker", _speaker];
                } else {
                    private _originalSpeaker = _unit getVariable ["originalSpeaker", "novoice"];
                    _unit setSpeaker _originalSpeaker;
                };
            };
        };
    } forEach _units;

    if (!_canQueueSubtitles) then {
        NRNC_prevCanQueueSubtitles = _canQueueSubtitles;
        continue;
    };

    // Check for any delta in the below parameters to determine if unit was given an order and/or doing an action that they verbally respond to
    private _combatBehaviours = [
        [],[],[],[] // Safe, Aware, Combat, Stealth
    ];

    private _combatModesFire = [
        [],[] // Hold fire, Open fire
    ];
    private _combatModesEngage = [
        [],[] // Disengage, Free to engage
    ];
    
    private _actions = [];
    
    private _engaging = [];
    private _hiding = [];
    private _moving = [];
    private _gettingIn = [];
    private _gettingOut = [];
    private _stopping = [];
    private _suppressing = [];

    private _assignedTargets = [];

    private _leader = leader NRNC_currentGroup;

    {
        private _unit = _x;

        private _currentInjured = (damage _unit) >= NRNC_injuredCallout;
        private _prevInjured = _unit getVariable ["prevInjured", ""];
        if (_currentInjured isNotEqualTo _prevInjured) then {
            _unit setVariable ["prevInjured", _currentInjured];
            if (_currentInjured) then {
                NRNC_injuredQueue pushBack [_unit, time + 5];
            } else {
                {
                    private _injuredSpeechData = _x;
                    private _injuredUnit = _injuredSpeechData select 0;
                    if (_injuredUnit isEqualTo _unit) exitWith {
                        NRNC_injuredQueue deleteAt _forEachIndex;
                    };
                } forEach NRNC_injuredQueue;
            };
        };

        if (_unit isEqualTo _leader) then { continue };

        private _groupId = groupId _unit;

        private _currentBehaviour = combatBehaviour _unit;
        private _prevBehaviour = _unit getVariable ["prevBehaviour", ""];
        if (_currentBehaviour isNotEqualTo _prevBehaviour) then {
            _unit setVariable ["prevBehaviour", _currentBehaviour];
            switch (_currentBehaviour) do {
                case "CARELESS": {
                    (_combatBehaviours select 0) pushBack _unit;
                };
                case "SAFE": {
                    (_combatBehaviours select 0) pushBack _unit;
                };
                case "AWARE": {
                    (_combatBehaviours select 1) pushBack _unit;
                };
                case "COMBAT": {
                    (_combatBehaviours select 2) pushBack _unit;
                };
                case "STEALTH": {
                    (_combatBehaviours select 3) pushBack _unit;
                };
            };
        };

        private _currentCombatMode = unitCombatMode _unit;
        private _prevCombatMode = _unit getVariable ["prevCombatMode", ""];
        if (_currentCombatMode isNotEqualTo _prevCombatMode) then {
            _unit setVariable ["prevCombatMode", _currentCombatMode];

            private _prevHoldFire = false;
            private _prevEngageAtWill = false;

            switch (_prevCombatMode) do {
                case "BLUE": {
                    _prevHoldFire = true;
                };
                case "GREEN": {
                    _prevHoldFire = true;
                };
                case "WHITE": {
                    _prevHoldFire = true;
                    _prevEngageAtWill = true;
                };
                case "RED": {
                    _prevEngageAtWill = true;
                };
            };

            private _currentHoldFire = false;
            private _currentEngageAtWill = false;
            switch (_currentCombatMode) do {
                case "BLUE": {
                    _currentHoldFire = true;
                };
                case "GREEN": {
                    _currentHoldFire = true;
                };
                case "WHITE": {
                    _currentHoldFire = true;
                    _currentEngageAtWill = true;
                };
                case "RED": {
                    _currentEngageAtWill = true;
                };
            };

            if (_currentHoldFire isNotEqualTo _prevHoldFire) then {
                switch (_currentCombatMode) do {
                    case "BLUE": {
                        (_combatModesFire select 0) pushBack _unit;
                    };
                    case "GREEN": {
                        (_combatModesFire select 0) pushBack _unit;
                    };
                    case "WHITE": {
                        (_combatModesFire select 0) pushBack _unit;
                    };
                    case "YELLOW": {
                        (_combatModesFire select 1) pushBack _unit;
                    };
                    case "RED": {
                        (_combatModesFire select 1) pushBack _unit;
                    };
                };
            };

            if (_currentEngageAtWill isNotEqualTo _prevEngageAtWill) then {
                switch (_currentCombatMode) do {
                    case "BLUE": {
                        (_combatModesEngage select 0) pushBack _unit;
                    };
                    case "GREEN": {
                        (_combatModesEngage select 0) pushBack _unit;
                    };
                    case "WHITE": {
                        (_combatModesEngage select 1) pushBack _unit;
                    };
                    case "YELLOW": {
                        (_combatModesEngage select 0) pushBack _unit;
                    };
                    case "RED": {
                        (_combatModesEngage select 1) pushBack _unit;
                    };
                };
            };
        };

        private _currentCommand = currentCommand _unit;
        private _prevCommand = _unit getVariable ["prevCommand", ""];
        if (_currentCommand isNotEqualTo _prevCommand) then {
            _unit setVariable ["prevCommand", _currentCommand];
            switch (_currentCommand) do {
                case "ATTACK": { // "Engage" order
                    _engaging pushBack _unit;
                };
                case "DISABLE MINE": {
                    private _highlight = _unit isEqualTo player;

                    private _text = localize "str_a3___1_1___disarm_mine";
                    _text = _text regexReplace ["1\.1", "1"];
                    _text = format [_text, _groupId];

                    [_leader, _highlight, [_text], "SentCmdDeactivateMine"] call NRNC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
                };
                case "HIDE": { // "Take cover" order
                    _hiding pushBack _unit;
                };
                case "MOVE": {
                    private _cancel = false;
                    if (NRNC_antistasiCompat) then {
                        // Check for Antistasi variables that indicate use of doMove
                        private _a3aHelping = _unit getVariable ["helping", false];
                        private _a3aManeuvering = _unit getVariable ["maneuvering", false];
                        private _a3aRearming = _unit getVariable ["rearming", false];
                        if (_a3aHelping || _a3aManeuvering || _a3aRearming) exitWith {
                            _cancel = true;
                        };
                    };
                    if (_cancel) exitWith {};
                    _moving pushBack _unit;
                };
                case "HEAL SOLDIER": {
                    private _highlight = _unit isEqualTo player;

                    private _text = localize "str_a3___1_1___heal____2";
                    _text = _text regexReplace ["1\.1", "1"];
                    _text = format [_text, _groupId, ""];

                    [_leader, _highlight, [_text], "SentCmdHealSomeone"] call NRNC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
                };
                case "HEAL SELF": {
                    private _highlight = _unit isEqualTo player;

                    private _text = localize "str_a3___1_1___patch_yourself_up";
                    _text = _text regexReplace ["1\.1", "1"];
                    _text = format [_text, _groupId];

                    [_leader, _highlight, [_text], "SentCmdHealSelf"] call NRNC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
                };
                case "REPAIR VEHICLE": {
                    private _highlight = _unit isEqualTo player;

                    private _text = localize "str_a3___1___repair____2";
                    _text = format [_text, _groupId, ""];

                    [_leader, _highlight, [_text], "SentCmdRepair"] call NRNC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
                };
                case "REFUEL": {
                    private _highlight = _unit isEqualTo player;

                    private _text = localize "str_a3___1_1___refuel_vehicle____2____3";
                    _text = _text regexReplace ["1\.1", "1"];
                    _text = format [_text, _groupId, "", ""];

                    [_leader, _highlight, [_text], "SentCmdRefuel"] call NRNC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
                };
                case "REARM": {
                    private _highlight = _unit isEqualTo player;

                    private _text = localize "str_a3___1_1___rearm____2____3";
                    _text = _text regexReplace ["1\.1", "1"];
                    _text = format [_text, _groupId, "", ""];

                    [_leader, _highlight, [_text], "SentCmdRearm"] call NRNC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
                };
                case "SUPPORT": {
                    private _highlight = _unit isEqualTo player;

                    private _text = localize "str_a3___1_1___get_support____2____3";
                    _text = _text regexReplace ["1\.1", "1"];
                    _text = format [_text, _groupId, "", ""];

                    [_leader, _highlight, [_text], "SentCmdSupport"] call NRNC_fnc_queueSpeech;
                };
                case "GET IN": {
                    _gettingIn pushBack _unit;
                };
                case "GET OUT": {
                    _gettingOut pushBack _unit;
                };
                case "STOP": {
                    _stopping pushBack _unit;
                };
                case "Suppress": {
                    _suppressing pushBack _unit;
                };
                case "ACTION": {
                    _actions pushBack _unit;
                };
                case "": {
                    if (_prevCommand in NRNC_replyReadyWhenDone) then {
                        [_unit, false, [], "SentCommandCompleted"] call NRNC_fnc_queueSpeech;
                    };
                };
            };
        };

        private _currentAssignedTarget = assignedTarget _unit;
        private _prevAssignedTarget = _unit getVariable ["prevAssignedTarget", objNull];
        if (_currentAssignedTarget isNotEqualTo _prevAssignedTarget) then {
            _unit setVariable ["prevAssignedTarget", _currentAssignedTarget];
            if (_currentAssignedTarget isEqualTo objNull) exitWith {};

            private _cancel = false;
            if (NRNC_antistasiCompat) then {
                // Rough check for if A3A_fnc_chargewithSmoke called recently, which uses doTarget
                private _a3aSmokeUsed = _unit getVariable ["smokeUsed",time - 1];
                if ((_a3aSmokeUsed - 55) > time) exitWith {
                    _cancel = true;
                };
            };
            if (_cancel) exitWith {};

            _assignedTargets pushBack _unit;
        };
    } forEach _units;

    {
        private _combatBehaviour = _x;
        if (_combatBehaviour isEqualTo []) then { continue };

        private _orderPrefix = [_combatBehaviour] call NRNC_fnc_getOrderPrefixMessage;
        private _text = "";

        private _directSayConfig = "";
        switch (_forEachIndex) do {
            case 0: {
                _text = localize "str_a3___1___relax";
                _directSayConfig = "SentBehaviourSafe";
            };
            case 1: {
                _text = localize "str_a3___1___aware";
                _directSayConfig = "SentBehaviourAware";
            };
            case 2: {
                _text = localize "str_a3___1___combat";
                _directSayConfig = "SentBehaviourCombat";
            };
            case 3: {
                _text = localize "str_a3___1___stealth";
                _directSayConfig = "SentBehaviourStealth";
            };
        };

        _text = format [_text, _orderPrefix];

        private _highlight = player in _combatBehaviour;
        [_leader, _highlight, [_text], _directSayConfig] call NRNC_fnc_queueSpeech;
    } forEach _combatBehaviours;

    {
        private _combatModeFire = _x;
        if (_combatModeFire isEqualTo []) then { continue };

        private _holdFire = _forEachIndex isEqualTo 0;

        private _orderPrefix = [_combatModeFire] call NRNC_fnc_getOrderPrefixMessage;
        private _text = "";
        if (_holdFire) then {
            _text = localize "str_a3___1_1___hold_fire";
        } else {
            _text = localize "str_a3___1_1___open_fire";
        };
        _text = _text regexReplace ["1\.1", "1"];
        _text = format [_text, _orderPrefix];

        private _directSayConfig = ["SentOpenFire", "SentHoldFire"] select (_holdFire);

        private _highlight = player in _combatModeFire;
        [_leader, _highlight,  [_text], _directSayConfig] call NRNC_fnc_queueSpeech;
    } forEach _combatModesFire;

    {
        private _combatModeEngage = _x;
        if (_combatModeEngage isEqualTo []) then { continue };

        private _disengage = _forEachIndex isEqualTo 0;

        private _orderPrefix = [_combatModeEngage] call NRNC_fnc_getOrderPrefixMessage;
        private _text = "";
        if (_disengage) then {
            _text = localize "str_a3___1_1___disengage";
        } else {
            _text = localize "str_a3___1_1___free_to_engage";
        };
        _text = _text regexReplace ["1\.1", "1"];
        _text = format [_text, _orderPrefix];

        private _directSayConfig = ["SentLooseFormation", "SentKeepFormation"] select (_disengage);

        private _highlight = player in _combatModeEngage;
        [_leader, _highlight, [_text], _directSayConfig] call NRNC_fnc_queueSpeech;
    } forEach _combatModesEngage;

    if (_engaging isNotEqualTo []) then {
        if (_leader isEqualTo player) then { // "Engage" order only comes from player manually
            private _orderPrefix = [_engaging] call NRNC_fnc_getOrderPrefixMessage;

            private _text = localize "str_a3___1___engage";
            _text = format [_text, _orderPrefix];

            [_leader, true, [_text], "SentEngageNoTarget"] call NRNC_fnc_queueSpeech;
        };

        private _acknowledgingUnit = _engaging select 0;
        private _assignedTarget = assignedTarget _acknowledgingUnit;

        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentNotifyAttack"] call NRNC_fnc_queueSpeech;
        };

        private _targetContactReportIndex = NRNC_newContactReport find _assignedTarget;
        if (_targetContactReportIndex isNotEqualTo -1) then {
            _assignedTarget setVariable ["spotted", true];
            private _onTargetKilled = _assignedTarget addEventHandler ["Killed", {
                params ["_unit", "_killer", "_instigator", "_useEffects", "_shot", "_real"];
                _unit setVariable ["spotted", nil];

                private _spottedHistoryIndex = NRNC_spottedHistory find _unit;
                if (_spottedHistoryIndex isNotEqualTo -1) then {
                    NRNC_spottedHistory deleteAt _spottedHistoryIndex;
                };
            }];
            NRNC_newContactReport deleteAt _targetContactReportIndex;
        };
    };

    if (_hiding isNotEqualTo []) then {
        private _orderPrefix = [_hiding] call NRNC_fnc_getOrderPrefixMessage;

        private _text = localize "str_a3___1___take_cover";
        _text = format [_text, _orderPrefix];

        private _highlight = player in _hiding;
        [_leader, _highlight, [_text], "SentCmdHide"] call NRNC_fnc_queueSpeech;

        private _acknowledgingUnit = _hiding select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
        };
    };

    private _movingCount = count _moving;
    if (_movingCount > 0) then {
        private _expectedDestinationData = [];
        private _planningMode = "";

        {
            private _unit = _x;
            _expectedDestinationData = expectedDestination (_unit);
            _planningMode = _expectedDestinationData select 1;
            if (_planningMode isEqualTo "LEADER PLANNED") exitWith {};
        } forEach _moving;

        if (_planningMode isNotEqualTo "LEADER PLANNED") exitWith {};

        private _movingMessage = [];

        private _orderPrefix = "";
        private _allMove = _movingCount >= ((count _units) - 1);
        if (_allMove && (_movingCount > 1)) then {
            _orderPrefix = localize "str_word_allgroup";
        } else {
            _orderPrefix = [_moving] call NRNC_fnc_getOrderPrefixMessage;
        };

        private _text = "";
        private _position = _expectedDestinationData select 0;
        private _distanceMessage = [_leader, _position] call NRNC_fnc_getDistanceOrGrid;
        private _distanceText = _distanceMessage select 0;
        private _reportAsGrid = _distanceMessage select 1;
        if (_reportAsGrid) then {
            _text = localize "str_a3__munit___move___grid___mgrid";
            _text = format[_text, _orderPrefix, _distanceText];
        } else {
            private _directionText = [_leader, _position, false] call NRNC_fnc_getDirection;

            if (_distanceText isEqualTo "ZERO") then {
                _text = localize "str_a3__munit___move____mgrpdir_1";
                _text = _text regexReplace ["4\.1", "2"];
                _text = format[_text, _orderPrefix, _directionText];
            } else {
                _text = localize "str_a3__munit___move____mgrpdis_abs____mgrpdir_1";
                _text = _text regexReplace ["3\.101", "2"];
                _text = _text regexReplace ["4\.1", "3"];
                _text = format[_text, _orderPrefix, _distanceText, _directionText];
            };
        };

        private _highlight = ((!_allMove) && (player in _moving));

        [_leader, _highlight, [_text], "SentFormPosAdvance"] call NRNC_fnc_queueSpeech;
    };

    if (_gettingIn isNotEqualTo []) then {
        private _orderPrefix = [_gettingIn] call NRNC_fnc_getOrderPrefixMessage;

        private _text = localize "str_a3___1_1___get_in";
        _text = _text regexReplace ["1\.1", "1"];
        _text = format [_text, _orderPrefix];

        private _highlight = player in _gettingIn;
        [_leader, _highlight, [_text], "SentCmdGetIn"] call NRNC_fnc_queueSpeech;

        private _acknowledgingUnit = _gettingIn select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
        };
    };

    if (_gettingOut isNotEqualTo []) then {
        private _orderPrefix = [_gettingOut] call NRNC_fnc_getOrderPrefixMessage;

        private _text = localize "str_a3___1_1___dismount";
        _text = _text regexReplace ["1\.1", "1"];
        _text = format [_text, _orderPrefix];

        private _highlight = player in _gettingOut;
        [_leader, _highlight, [_text], "SentCmdGetOut"] call NRNC_fnc_queueSpeech;

        private _acknowledgingUnit = _gettingOut select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
        };
    };

    if (_stopping isNotEqualTo []) then {
        private _orderPrefix = [_stopping] call NRNC_fnc_getOrderPrefixMessage;

        private _text = localize "str_a3___1_1___stop";
        _text = _text regexReplace ["1\.1", "1"];
        _text = format [_text, _orderPrefix];

        private _highlight = player in _stopping;
        [_leader, _highlight, [_text], "SentCmdStop"] call NRNC_fnc_queueSpeech;

        private _acknowledgingUnit = _stopping select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
        };
    };

    if (_actions isNotEqualTo []) then {
        //TODO
        private _orderPrefix = [_stopping] call NRNC_fnc_getOrderPrefixMessage;

        private _actionsMessage = [];
        _actionsMessage pushBack _orderPrefix;
        _actionsMessage pushBack " - Action";

        private _highlight = player in _actions;
        [_leader, _highlight, _actionsMessage, "SentCmdAction"] call NRNC_fnc_queueSpeech;

        private _acknowledgingUnit = _actions select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther"] call NRNC_fnc_queueSpeech;
        };
    };

    if (_suppressing isNotEqualTo []) then {
        private _highlight = player in _suppressing;
        private _text = localize "str_a3_suppressive_fire_";
        [_leader, _highlight, [_text], "SentCmdSuppress"] call NRNC_fnc_queueSpeech;

        private _acknowledgingUnit = _suppressing select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmSuppress"] call NRNC_fnc_queueSpeech;
        };
    };

    if (_assignedTargets isNotEqualTo []) then {
        private _assignedTarget = assignedTarget (_assignedTargets select 0);
        private _targetDisplayName = [configOf _assignedTarget] call BIS_fnc_displayName;

        if (_targetDisplayName isEqualTo "suppressTarget") exitWith {};

        private _orderPrefix = [_assignedTargets] call NRNC_fnc_getOrderPrefixMessage;

        private _leaderInCombat = behaviour _leader isEqualTo "COMBAT";

        private _text = "";
        private _targetPosition = getPos _assignedTarget;

        if (_leaderInCombat) then {
            private _distanceMessage = [_leader, _targetPosition] call NRNC_fnc_getDistanceOrGrid;
            private _distanceText = _distanceMessage select 0;
            private _reportAsGrid = _distanceMessage select 1;
            if (_reportAsGrid) then {
                _text = localize "str_a3___1___engage_____2___grid___4";
                _text = _text regexReplace ["4", "3"];
                _text = format[_text, _orderPrefix, _targetDisplayName, _distanceText];
            } else {
                private _directionText = [_leader, _targetPosition, false] call NRNC_fnc_getDirection;

                if (_distanceText isEqualTo "ZERO") then {
                    _text = localize "str_a3___1___engage_____2";
                    _text = format[_text, _orderPrefix, _targetDisplayName];
                } else {
                    _text = localize "str_a3___1___engage_____2____6";
                    _text = _text regexReplace ["6", "3"];
                    _text = format[_text, _orderPrefix, _targetDisplayName, _directionText];
                };
            };
        } else {
            private _distanceMessage = [_leader, _targetPosition] call NRNC_fnc_getDistanceOrGrid;
            private _distanceText = _distanceMessage select 0;
            private _reportAsGrid = _distanceMessage select 1;
            if (_reportAsGrid) then {
                _text = localize "str_a3___1___target_____2___grid___4";
                _text = _text regexReplace ["4", "3"];
                _text = format[_text, _orderPrefix, _targetDisplayName, _distanceText];
            } else {
                private _directionText = [_leader, _targetPosition, false] call NRNC_fnc_getDirection;

                if (_distanceText isEqualTo "ZERO") then {
                    _text = localize "str_a3___1___target_____2";
                    _text = format[_text, _orderPrefix, _targetDisplayName];
                } else {
                    _text = localize "str_a3___1___target_____2____6";
                    _text = _text regexReplace ["6", "3"];
                    _text = format[_text, _orderPrefix, _targetDisplayName, _directionText];
                };
            };
        };

        private _highlight = player in _assignedTargets;
        [_leader, _highlight, [_text], "SentWatchTgt"] call NRNC_fnc_queueSpeech;

        private _targetContactReportIndex = NRNC_newContactReport find _assignedTarget;
        if (_targetContactReportIndex isNotEqualTo -1) then {
            _assignedTarget setVariable ["spotted", true];
            private _onTargetKilled = _assignedTarget addEventHandler ["Killed", {
                params ["_unit", "_killer", "_instigator", "_useEffects", "_shot", "_real"];
                _unit setVariable ["spotted", nil];

                private _spottedHistoryIndex = NRNC_spottedHistory find _unit;
                if (_spottedHistoryIndex isNotEqualTo -1) then {
                    NRNC_spottedHistory deleteAt _spottedHistoryIndex;
                };
            }];
            NRNC_newContactReport deleteAt _targetContactReportIndex;
        };
    };

    private _currentFormation = formation NRNC_currentGroup;
    if (_currentFormation isNotEqualTo NRNC_prevFormation) then {
        private _formationText = [];
        private _playerIsLeader = player isEqualTo _leader;

        private _directSayConfig = "SentForm";
        switch (_currentFormation) do {
            case "COLUMN": {
                _directSayConfig = _directSayConfig + "Column";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___column");
                };
            };
            case "STAG COLUMN": {
                _directSayConfig = _directSayConfig + "StaggeredColumn";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___staggered_col_");
                };
            };
            case "WEDGE": {
                _directSayConfig = _directSayConfig + "Wedge";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___wedge");
                };
            };
            case "ECH LEFT": {
                _directSayConfig = _directSayConfig + "EcholonLeft";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___echelon_l_");
                };
            };
            case "ECH RIGHT": {
                _directSayConfig = _directSayConfig + "EcholonRight";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___echelon_r_");
                };
            };
            case "VEE": {
                _directSayConfig = _directSayConfig + "Vee";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___vee");
                };
            };
            case "LINE": {
                _directSayConfig = _directSayConfig + "Line";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___line");
                };
            };
            case "FILE": {
                _directSayConfig = _directSayConfig + "File";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___file");
                };
            };
            case "DIAMOND": {
                _directSayConfig = _directSayConfig + "Diamond";
                if (_playerIsLeader) then {
                    _formationText pushBack (localize "str_a3_formation___diamond");
                };
            };
        };

        [_leader, false, _formationText, _directSayConfig] call NRNC_fnc_queueSpeech;

        NRNC_prevFormation = _currentFormation;
    };

    if (NRNC_newContactReport isNotEqualTo []) then {
        private _target = objNull;

        private _makeContactReport = false;
        private _reportingUnit = _leader;
        private _deleteFromReport = [];

        // Explanation: once contact reported voiceline plays, targetKnowledge[1] is true for all units
        {
            if (_makeContactReport) then {
                private _otherTarget = _x;
                private _includeInReport = true;
                {
                    private _unit = _x;

                    private _seen = (alive _unit) && ((_unit targetKnowledge _otherTarget) select 1);
                    if (!_seen) exitWith {
                        _includeInReport = false;
                    };
                } forEach _units;

                if (_includeInReport) then {
                    _deleteFromReport pushBack _forEachIndex;
                };
            } else {
                _target = _x;
                _makeContactReport = true;
                _reportingUnit = player;
                {
                    private _unit = _x;

                    private _seen = (alive _unit) && ((_unit targetKnowledge _target) select 1);
                    if (!_seen) exitWith {
                        _makeContactReport = false;
                    };

                    if (_unit isEqualTo _reportingUnit) then { continue };

                    private _thisUnitLastSeen = -1;
                    private _latestSeenSoFar = -1;

                    _thisUnitLastSeen = (_unit targetKnowledge _target) select 2;
                    if (alive _reportingUnit) then {
                        _latestSeenSoFar = (_reportingUnit targetKnowledge _target) select 2;
                    };

                    if (_thisUnitLastSeen > _latestSeenSoFar) then {
                        _reportingUnit = _unit;
                    };
                } forEach _units;

                if (_makeContactReport) then {
                    _deleteFromReport pushBack _forEachIndex;
                };
            };
        } forEach NRNC_newContactReport;

        if (!_makeContactReport) exitWith {};

        _target setVariable ["spotted", true];

        private _onTargetKilled = _target addEventHandler ["Killed", {
            params ["_unit", "_killer", "_instigator", "_useEffects", "_shot", "_real"];
            _unit setVariable ["spotted", nil];

            private _spottedHistoryIndex = NRNC_spottedHistory find _unit;
            if (_spottedHistoryIndex isNotEqualTo -1) then {
                NRNC_spottedHistory deleteAt _spottedHistoryIndex;
            };
        }];
        NRNC_events pushBack [_target, "Killed", _onTargetKilled];

        private _targetDisplayName = "infantry";
        private _isInfantryTarget = _target isKindOf "Man";
        private _multipleContactsReported = (count _deleteFromReport) > 1;

        private _textType = ["textSingular", "textPlural"] select (_multipleContactsReported);
        if (!(_multipleContactsReported && _isInfantryTarget)) then {
            _targetDisplayName = getText (configOf(_target) >> _textType);
        };

        private _text = "";
        private _contactPos = getPos _target;
        private _distanceMessage = [_reportingUnit, _contactPos] call NRNC_fnc_getDistanceOrGrid;
        private _distanceText = _distanceMessage select 0;
        private _reportAsGrid = _distanceMessage select 1;
        if (_reportAsGrid) then {
            _text = localize "str_a3_contact____etargets___grid___egrid";
            _text = _text regexReplace ["2", "1"];
            _text = _text regexReplace ["3", "2"];
            _text = format[_text, _targetDisplayName, _distanceText];
        } else {
            private _directionText = [_reportingUnit, _contactPos, true] call NRNC_fnc_getDirection;

            if (_distanceText isEqualTo "ZERO") then {
                _text = localize "str_a3_contact____etargets";
                _text = _text regexReplace ["2", "1"];
                _text = format[_text, _targetDisplayName];
            } else {
                _text = localize "str_a3_contact____etargets____esenderdis_abs____esenderdir_1";
                _text = _text regexReplace ["2", "1"];
                _text = _text regexReplace ["7\.101", "2"];
                _text = _text regexReplace ["8\.1", "3"];
                _text = format[_text, _targetDisplayName, _distanceText, _directionText];
            };
        };

        [_reportingUnit, false, [_text], "SentEnemyContact"] call NRNC_fnc_queueSpeech;
        NRNC_newContactReport deleteAt _deleteFromReport;
    };

    private _clearFromInjuredQueue = [];
    {
        private _injuredSpeechData = _x;
        private _injuredUnit = _injuredSpeechData select 0;
        private _injuredCalloutTime = _injuredSpeechData select 1;
        if (time < _injuredCalloutTime) then {
            continue;
        };

        [_injuredUnit, false, [], "SentHealthCritical"] call NRNC_fnc_queueSpeech;
        _clearFromInjuredQueue pushBack _forEachIndex;
    } forEach NRNC_injuredQueue;
    if (_clearFromInjuredQueue isNotEqualTo []) then {
        NRNC_injuredQueue deleteAt _clearFromInjuredQueue;
    };

    // Speech queue
    private _nextSpeechData = objNull;
    private _speechQueueType = 0; // 0 = main, 1 = low priority, 2 = only send if previous queues clear
    if (NRNC_queue isNotEqualTo []) then {
        _nextSpeechData = NRNC_queue select 0;
        NRNC_sendIfQueuesClear resize 0;
    } else {
        if (NRNC_lowPriorityQueue isNotEqualTo []) then {
            _nextSpeechData = NRNC_lowPriorityQueue select 0;
            _speechQueueType = 1;
            NRNC_sendIfQueuesClear resize 0;
        } else {
            if (NRNC_sendIfQueuesClear isNotEqualTo []) then {
                _nextSpeechData = NRNC_sendIfQueuesClear;
                _speechQueueType = 2;
            };
        };
    };

    if (_nextSpeechData isNotEqualTo objNull) then {
        private _speakTime = _nextSpeechData select 0;
        if (time < _speakTime) exitWith {};

        private _lineSpoken = false;
        private _unit = objNull;
        private _directSayFallback = _nextSpeechData select 4;
        private _kiaVoiceline = _directSayFallback isEqualTo "SentUnitKilled";

        if (_kiaVoiceline) then {
            private _oldUnit = _nextSpeechData select 1;

            _unit = _leader;
            {
                private _otherUnit = _x;

                if (_otherUnit isEqualTo _unit) then {
                    continue;
                };

                private _otherUnitLastSeen = -1;
                private _latestSeenSoFar = -1;

                if (alive _otherUnit) then {
                    _otherUnitLastSeen = (_otherUnit targetKnowledge _oldUnit) select 2;
                }; 
                if (alive _unit) then {
                    _latestSeenSoFar = (_unit targetKnowledge _oldUnit) select 2;
                };

                if (_otherUnitLastSeen > _latestSeenSoFar) then {
                    _unit = _otherUnit;
                };
            } forEach (_units);
        } else {
            _unit = _nextSpeechData select 1;
        };

        if (alive _unit && !_canQueueSubtitlesChanged) then {
            _lineSpoken = true;
            private _isPlayer = _unit isEqualTo player;
            private _highlight = (_nextSpeechData select 2) || _isPlayer;
            private _message = _nextSpeechData select 3;

            private _vehicle = objectParent _unit;
            private _inVehicle = !(isNull _vehicle);
            private _showSubtitle = _message isNotEqualTo [];

            private _finalMessage = [];

            if (_showSubtitle) then {
                if (_isPlayer) then {
                    _finalMessage = _message joinString "";
                } else {
                    _finalMessage pushBack groupId _unit;
                    _finalMessage pushBack ":  ";
                    _finalMessage append _message;
                    _finalMessage = _finalMessage joinString "";
                };

                if (_isPlayer || (player distance _unit <= NRNC_maxSubtitleRange)) then {
                    if (_highlight) then {
                        _unit globalChat _finalMessage;
                    } else {
                        systemChat _finalMessage;
                    };
                };
            };

            if (_inVehicle && _isPlayer) then {
                private _originalSpeaker = _unit getVariable ["originalSpeaker", "novoice"];
                _unit setSpeaker _originalSpeaker;
                _unit directSay _directSayFallback;
                _unit setVariable ["handleVehicleSpeaker", true];
            } else {
                if (!_isPlayer && (_kiaVoiceline || !_showSubtitle)) then {
                    _unit directSay _directSayFallback;
                };
            };
        };

        switch (_speechQueueType) do {
            case 0: {
                NRNC_queue deleteAt 0;
            };
            case 1: {
                NRNC_lowPriorityQueue deleteAt 0;
            };
            case 2: {
                NRNC_sendIfQueuesClear resize 0;
            };
        };

        if (_lineSpoken) then {
            private _speakingTime = NRNC_speakingTimes getOrDefault [_directSayFallback, 1];
            private _nextAllowedSpeech = time + _speakingTime;
            if (NRNC_queue isNotEqualTo []) exitWith {
                private _nextSpeech = NRNC_queue select 0;
                _nextSpeech set [0, _nextAllowedSpeech];
                NRNC_queue set [0, _nextSpeech];
            };
            if (NRNC_lowPriorityQueue isNotEqualTo []) exitWith {
                private _nextSpeech = NRNC_lowPriorityQueue select 0;
                _nextSpeech set [0, _nextAllowedSpeech];
                NRNC_lowPriorityQueue set [0, _nextSpeech];
            };

            NRNC_nextAllowedSpeech = _nextAllowedSpeech;
        };
    };

    NRNC_prevCanQueueSubtitles = _canQueueSubtitles;
}, LOOP_UPDATE_RATE]] call BIS_fnc_loop;

true;
