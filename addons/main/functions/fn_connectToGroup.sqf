/*
	Author: DairyProductsz

	Description:
		Connects all the communication logic to the player's current group. Subtitles will appear based on each unit's actions/commands.

	Parameter(s):
		None.

	Returns:
		TRUE - Successful execution.

    Examples:
		call NRAIC_fnc_connectToGroup;
*/


#define LOOP_UPDATE_RATE 0.2
#define CONTACT_REPORT_RATE 2
#define MAX_RANGE 50 // Consistent with max range for directSay. TODO make adjustable via CBA?
#define LOW_FUEL_CALLOUT 0.3
#define NO_FUEL_CALLOUT 0.1
#define INJURED_CALLOUT 0.5

private _group = group player;

call NRAIC_fnc_cleanup;

NRAIC_currentGroup = _group;
NRAIC_prevFormation = formation NRAIC_currentGroup;
NRAIC_clientPreviouslyHadRadio = call NRAIC_fnc_clientHasRadio;

private _EH_checkUnitKIA = NRAIC_currentGroup addEventHandler ["UnitLeft", {
    params ["_group", "_oldUnit"];

    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;
    private _leader = leader _group;

    if (!_clientHasRadio && !alive _oldUnit) then {
        private _oldUnitGroupId = groupId _oldUnit;

        private _reportingUnit = _leader;
        {
            if (_x isEqualTo _leader) then { continue };

            private _thisUnitLastSeen = -1;
            private _latestSeenSoFar = -1;

            if (alive _x) then {
                _thisUnitLastSeen = (_x targetKnowledge _oldUnit) select 2;
            };
            if (alive _reportingUnit) then {
                _latestSeenSoFar = (_reportingUnit targetKnowledge _oldUnit) select 2;
            };

            if (_thisUnitLastSeen > _latestSeenSoFar) then {
                _reportingUnit = _x;
            };
        } forEach (units _group);

        [_reportingUnit, false, str _oldUnitGroupId + " - KIA", "SentUnitKilled", 1] call NRAIC_fnc_queueSpeech;
    };
    
    {
        _object = _x select 0;
        if (_object isEqualTo _oldUnit) then {
            _EHType = _x select 1;
            _EHIndex = _x select 2;
            _object removeEventHandler [_EHType, _EHIndex];
        };
    } forEach NRAIC_events;
}];
NRAIC_events pushBack [NRAIC_currentGroup, "UnitLeft", _EH_checkUnitKIA];

private _EH_checkLeaderChanged = NRAIC_currentGroup addEventHandler ["LeaderChanged", {
    params ["_group", "_newLeader"];

    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;

    if (!_clientHasRadio && (alive _newLeader) && (count (units _group) > 1)) then {
        private _newLeaderGroupId = groupId _newLeader;
        [_newLeader, false, str _newLeaderGroupId + " - Taking command", "SentIsLeader", 2] call NRAIC_fnc_queueSpeech;
    };
}];
NRAIC_events pushBack [NRAIC_currentGroup, "LeaderChanged", _EH_checkLeaderChanged];

private _EH_enemyDetected = NRAIC_currentGroup addEventHandler ["EnemyDetected", {
    params ["_group", "_newTarget"];

    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;

    if (!_clientHasRadio && (count (units _group) > 1) && !(_newTarget getVariable ["spotted", false])) then {
        _newTarget setVariable ["spotted", true];
        NRAIC_newContactReport pushBack _newTarget;
        NRAIC_spottedHistory pushBack _newTarget;

        _newTarget addEventHandler ["Killed", {
            params ["_unit", "_killer", "_instigator", "_useEffects", "_shot", "_real"];
            _unit setVariable ["spotted", false];

            private _spottedHistoryIndex = NRAIC_spottedHistory find _unit;
            if (_spottedHistoryIndex isNotEqualTo -1) then {
                NRAIC_spottedHistory deleteAt _spottedHistoryIndex;
            };
        }];
    };
}];
NRAIC_events pushBack [NRAIC_currentGroup, "EnemyDetected", _EH_enemyDetected];

// Not the same as direct combat mode commands. This usually only changes when NPC leader calls out "contact" or "area clear"
private _EH_combatModeChanged = NRAIC_currentGroup addEventHandler ["CombatModeChanged", {
    params ["_group", "_newMode"];

    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;

    if (!_clientHasRadio && (count (units _group) > 1)) then {
        private _leader = leader _group;
        if (_newMode == "COMBAT") then {
            [_leader, false, "_DIRECTSAY", "SentContact", 0.5] call NRAIC_fnc_queueSpeech;
        } else {
            [_leader, false, "_DIRECTSAY", "SentClear", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };
}];
NRAIC_events pushBack [NRAIC_currentGroup, "CombatModeChanged", _EH_combatModeChanged];

// Per unit inits
{
    private _EH_onUnitHit = _x addEventHandler ["Hit", {
        params ["_unit", "_source", "_damage", "_instigator"];
        if (_unit isNotEqualTo player && _unit isNotEqualTo _instigator) then {
            private _instigatorGroup = group _instigator;

            if ((NRAIC_currentGroup isEqualTo _instigatorGroup) && _damage > 0.05) then {
                // There is a cooldown for warnings from a specific unit and for friendly fire warnings in general
                private _lastFriendlyFireWarningUnit = time - (_unit getVariable ["lastFriendlyFireWarningUnit", -10]);
                private _lastFriendlyFireWarning = time - (_instigator getVariable ["lastFriendlyFireWarning", -10]);
                if (_lastFriendlyFireWarningUnit > 1.5 && _lastFriendlyFireWarning > 5) then {
                    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;

                    private _leader = leader NRAIC_currentGroup;
                    private _instigatorGroupId = groupId _instigator;
                    private _highlight = _instigator isEqualTo player;

                    if (alive _unit) then {
                        _instigator setVariable ["lastFriendlyFireWarning", time];
                        _unit setVariable ["lastFriendlyFireWarningUnit", time];

                        if (!_clientHasRadio) then {
                            if (behaviour _unit isEqualTo "COMBAT") then {
                                [_unit, _highlight, str _instigatorGroupId + " - Hold fire", "SentCeaseFire", 2] call NRAIC_fnc_queueSpeech;
                            } else {
                                [_unit, _highlight, str _instigatorGroupId + " - Cease fire", "SentCeaseFire", 2] call NRAIC_fnc_queueSpeech;
                            };
                        };
                    } else { // If subordinate killed, leader warns hold fire
                        if (alive _leader && _leader isNotEqualTo player && !_clientHasRadio) then {
                            _instigator setVariable ["lastFriendlyFireWarning", time];
                            if (behaviour _leader isEqualTo "COMBAT") then {
                                [_leader, _highlight, str _instigatorGroupId + " - Hold fire", "SentCeaseFire", 2] call NRAIC_fnc_queueSpeech;
                            } else {
                                [_leader, _highlight, str _instigatorGroupId + " - Cease fire", "SentCeaseFire", 2] call NRAIC_fnc_queueSpeech;
                            };
                        };
                    };
                };
            };
        };
    }];
    NRAIC_events pushBack [_x, "Hit", _EH_onUnitHit];

    private _EH_onUnitFiring = _x addEventHandler ["Fired", {
        params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo", "_magazine", "_projectile", "_gunner"];
        private _clientHasRadio = call NRAIC_fnc_clientHasRadio;

        if (!_clientHasRadio && (behaviour _unit isEqualTo "COMBAT") && (_weapon isEqualTo "Throw")) then {
            if (toLower _ammo find "grenade" isNotEqualTo -1) then {
                [_unit, false, "Frag out", "SentThrowingGrenade", 1] call NRAIC_fnc_queueSpeech;
            } else {
                if (toLower _ammo find "smoke" isNotEqualTo -1) then {
                    [_unit, false, "Smoke out", "SentThrowingSmoke", 0.5] call NRAIC_fnc_queueSpeech;
                };
            };
        };
    }];
    NRAIC_events pushBack [_x, "Fired", _EH_onUnitFiring];

    private _getInEvent = {
        params ["_unit", "_role", "_vehicle", "_turret"];
        private _clientHasRadio = call NRAIC_fnc_clientHasRadio;
        if (!_clientHasRadio) then {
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

    private _EH_getIn = _x addEventHandler ["GetInMan", _getInEvent];
    private _EH_getOut = _x addEventHandler ["GetOutMan", _getOutEvent];
    NRAIC_events pushBack [_x, "GetInMan", _EH_getIn];
    NRAIC_events pushBack [_x, "GetOutMan", _EH_getOut];

    private _unitVehicle = vehicle _x;
    private _unitInVehicle = _unitVehicle isNotEqualTo _x;
    if (_unitInVehicle) then {
        [_x, "", _unitVehicle, ""] call _getInEvent;
    };

    private _currentBehaviour = combatBehaviour _x;
    _x setVariable ["prevBehaviour", _currentBehaviour];

    private _currentCombatMode = unitCombatMode _x;
    _x setVariable ["prevCombatMode", _currentCombatMode];

    private _currentCommand = currentCommand _x;
    _x setVariable ["prevCommand", _currentCommand];

    private _currentAssignedTarget = assignedTarget _x;
    _x setVariable ["prevAssignedTarget", _currentAssignedTarget];

    private _currentInjured = (damage _x) >= INJURED_CALLOUT;
    _x setVariable ["prevInjured", _currentInjured];
    
    _x setVariable ["prevVehicleMoveCommand", ""];
    _x setVariable ["prevVehicleTargetCommand", objNull];
    _x setVariable ["prevVehicleFuel", 1];

    _x setVariable ["handleVehicleSpeaker", false];
} forEach units NRAIC_currentGroup;

// Main loop

["itemAdd", ["NRAIC_radiolessCommsLoop", {
    if (group player isNotEqualTo NRAIC_currentGroup) then {
        call NRAIC_fnc_connectToGroup;
        continue;
    };

    private _units = units NRAIC_currentGroup;
    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;
    private _clientRadioStateChanged = _clientHasRadio isNotEqualTo NRAIC_clientPreviouslyHadRadio;

    {
        private _handleVehicleSpeaker = _x getVariable ["handleVehicleSpeaker", false];
        if (_handleVehicleSpeaker) then {
            _x setVariable ["handleVehicleSpeaker", false];
        };

        private _vehicle = vehicle _x;
        private _unitInVehicle = _vehicle isNotEqualTo _x;
        if (_unitInVehicle) then {
            private _effectiveCommander = effectiveCommander _vehicle;
            if (_x isEqualTo _effectiveCommander) then {
                private _vehicleMoveInfo = vehicleMoveInfo _vehicle;
                private _moveInfo = _vehicleMoveInfo select 0;
                private _prevVehicleMoveCommand = _x getVariable ["prevVehicleMoveCommand", ""];
                
                if (_moveInfo isEqualTo "DirectByComander") then {
                    private _currentVehicleMoveCommand = _vehicleMoveInfo select 1;
                    if (_clientRadioStateChanged) then {
                        _prevVehicleMoveCommand = _currentVehicleMoveCommand;
                        _x setVariable ["prevVehicleMoveCommand", _prevVehicleMoveCommand];
                    };

                    if (_currentVehicleMoveCommand isNotEqualTo _prevVehicleMoveCommand) then {
                        _x setVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];

                        if (!_clientHasRadio) then {
                            switch (_currentVehicleMoveCommand) do {
                                case "LEFT": {
                                    [_x, false, "_DIRECTSAY", "VehicleLeft", 0.5] call NRAIC_fnc_queueSpeech;
                                };
                                case "RIGHT": {
                                    [_x, false, "_DIRECTSAY", "VehicleRight", 0.5] call NRAIC_fnc_queueSpeech;
                                };
                            };
                        };
                    };
                } else {
                    private _currentVehicleMoveCommand = _moveInfo;
                    if (_clientRadioStateChanged) then {
                        _prevVehicleMoveCommand = _currentVehicleMoveCommand;
                        _x setVariable ["prevVehicleMoveCommand", _prevVehicleMoveCommand];
                    };

                    if (_currentVehicleMoveCommand isNotEqualTo _prevVehicleMoveCommand) then {
                        _x setVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];

                        if (!_clientHasRadio) then {
                            switch (_currentVehicleMoveCommand) do {
                                case "FORMATION": {
                                    [_x, false, "_DIRECTSAY", "VehicleJoin", 0.5] call NRAIC_fnc_queueSpeech;
                                };
                                case "MOVE": {
                                    [_x, false, "_DIRECTSAY", "SentFormPosAdvance", 0.5] call NRAIC_fnc_queueSpeech;
                                };
                                case "STOP": {
                                    [_x, false, "_DIRECTSAY", "VehicleStop", 0.5] call NRAIC_fnc_queueSpeech;
                                };
                            };
                        };
                    };
                };

                private _currentVehicleTargetCommand = getAttackTarget _vehicle;
                private _prevVehicleTargetCommand = _x getVariable ["prevVehicleTargetCommand", objNull];
                if (_clientRadioStateChanged) then {
                    _prevVehicleTargetCommand = _currentVehicleTargetCommand;
                    _x setVariable ["prevVehicleTargetCommand", _prevVehicleTargetCommand];
                };

                if (_currentVehicleTargetCommand isNotEqualTo _prevVehicleTargetCommand) then {
                    _x setVariable ["prevVehicleTargetCommand", _currentVehicleTargetCommand];

                    if (!_clientHasRadio) then {
                        if (_currentVehicleTargetCommand isEqualTo objNull) then {
                            [_x, false, "_DIRECTSAY", "VehicleNoTarget", 0.5] call NRAIC_fnc_queueSpeech;
                        } else {
                            [_x, false, "_DIRECTSAY", "VehicleWatchTgt", 0.5] call NRAIC_fnc_queueSpeech;
                        };
                    };
                };

                private _currentVehicleFuel = fuel _vehicle;
                private _prevVehicleFuel = _x getVariable ["prevVehicleFuel", objNull];
                if (_clientRadioStateChanged) then {
                    _prevVehicleFuel = _currentVehicleFuel;
                    _x setVariable ["prevVehicleFuel", _prevVehicleFuel];
                };

                if (_currentVehicleFuel isNotEqualTo _prevVehicleFuel) then {
                    _x setVariable ["prevVehicleFuel", _currentVehicleFuel];

                    if (!_clientHasRadio) then {
                        if ((_prevVehicleFuel >= LOW_FUEL_CALLOUT) && (_currentVehicleFuel < LOW_FUEL_CALLOUT)) then {
                            [_x, false, "_DIRECTSAY", "SentFuelLow", 0.5] call NRAIC_fnc_queueSpeech;
                        } else {
                            if ((_prevVehicleFuel >= NO_FUEL_CALLOUT) && (_currentVehicleFuel < NO_FUEL_CALLOUT)) then {
                                [_x, false, "_DIRECTSAY", "SentFuelCritical", 0.5] call NRAIC_fnc_queueSpeech;
                            };
                        };
                    };
                };
            };

            if (_handleVehicleSpeaker || _clientRadioStateChanged) then {
                private _speaker = speaker _x;
                private _speakerChanged = _speaker isNotEqualTo "novoice"; // Incase another script changes speaker
                if (!_clientHasRadio) then {
                    if (_speakerChanged) then {
                        _x setVariable ["originalSpeaker", _speaker];
                    };
                    _x setSpeaker "novoice";
                } else {
                    if (_speakerChanged) then {
                        _x setVariable ["originalSpeaker", _speaker];
                    } else {
                        private _originalSpeaker = _x getVariable ["originalSpeaker", "novoice"];
                        _x setSpeaker _originalSpeaker;
                    };
                };
            };
        };
    } forEach _units;

    if (_clientHasRadio) then {
        NRAIC_clientPreviouslyHadRadio = _clientHasRadio;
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
    private _suppressOrder = [false, objNull];

    private _assignedTargets = [];

    private _leader = leader NRAIC_currentGroup;

    {
        private _currentInjured = (damage _x) >= INJURED_CALLOUT;
        private _prevInjured = _x getVariable ["prevInjured", ""];
        if (_currentInjured isNotEqualTo _prevInjured) then {
            _x setVariable ["prevInjured", _currentInjured];
            if (_currentInjured) then {
                [_x, false, "_DIRECTSAY", "SentHealthCritical", 0.5] call NRAIC_fnc_queueSpeech;
            };
        };

        if (_x isEqualTo _leader) then { continue };

        _groupId = groupId _x;

        private _currentBehaviour = combatBehaviour _x;
        private _prevBehaviour = _x getVariable ["prevBehaviour", ""];
        if (_clientRadioStateChanged) then {
            _prevBehaviour = _currentBehaviour;
            _x setVariable ["prevBehaviour", _prevBehaviour];
        };

        if (_currentBehaviour isNotEqualTo _prevBehaviour) then {
            _x setVariable ["prevBehaviour", _currentBehaviour];
            switch (_currentBehaviour) do {
                case "CARELESS": {
                    (_combatBehaviours select 0) pushBack _x;
                };
                case "SAFE": {
                    (_combatBehaviours select 0) pushBack _x;
                };
                case "AWARE": {
                    (_combatBehaviours select 1) pushBack _x;
                };
                case "COMBAT": {
                    (_combatBehaviours select 2) pushBack _x;
                };
                case "STEALTH": {
                    (_combatBehaviours select 3) pushBack _x;
                };
            };
        };

        private _currentCombatMode = unitCombatMode _x;
        private _prevCombatMode = _x getVariable ["prevCombatMode", ""];
        if (_clientRadioStateChanged) then {
            _prevCombatMode = _currentCombatMode;
            _x setVariable ["prevCombatMode", _prevCombatMode];
        };

        if (_currentCombatMode isNotEqualTo _prevCombatMode) then {
            _x setVariable ["prevCombatMode", _currentCombatMode];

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
                        (_combatModesFire select 0) pushBack _x;
                    };
                    case "GREEN": {
                        (_combatModesFire select 0) pushBack _x;
                    };
                    case "WHITE": {
                        (_combatModesFire select 0) pushBack _x;
                    };
                    case "YELLOW": {
                        (_combatModesFire select 1) pushBack _x;
                    };
                    case "RED": {
                        (_combatModesFire select 1) pushBack _x;
                    };
                };
            };

            if (_currentEngageAtWill isNotEqualTo _prevEngageAtWill) then {
                switch (_currentCombatMode) do {
                    case "BLUE": {
                        (_combatModesEngage select 0) pushBack _x;
                    };
                    case "GREEN": {
                        (_combatModesEngage select 0) pushBack _x;
                    };
                    case "WHITE": {
                        (_combatModesEngage select 1) pushBack _x;
                    };
                    case "YELLOW": {
                        (_combatModesEngage select 0) pushBack _x;
                    };
                    case "RED": {
                        (_combatModesEngage select 1) pushBack _x;
                    };
                };
            };
        };

        private _currentCommand = currentCommand _x;
        private _prevCommand = _x getVariable ["prevCommand", ""];
        if (_clientRadioStateChanged) then {
            _prevCommand = _currentCommand;
            _x setVariable ["prevCommand", _prevCommand];
        };

        if (_currentCommand isNotEqualTo _prevCommand) then {
            _x setVariable ["prevCommand", _currentCommand];
            switch (_currentCommand) do {
                case "ATTACK": { // "Engage" order
                    _engaging pushBack _x;
                };
                case "HIDE": { // "Take cover" order
                    _hiding pushBack _x;
                };
                case "MOVE": {
                    _moving pushBack _x;
                };
                case "HEAL SOLDIER": {
                    private _highlight = _x isEqualTo player;
                    [_leader, _highlight, (str _groupId) + " - Heal", "SentCmdHealSomeone", 2] call NRAIC_fnc_queueSpeech;
                    [_x, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "HEAL SELF": {
                    private _highlight = _x isEqualTo player;
                    [_leader, _highlight, (str _groupId) + " - Patch yourself up", "SentCmdHealSelf", 2] call NRAIC_fnc_queueSpeech;
                    [_x, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "REPAIR VEHICLE": {
                    private _highlight = _x isEqualTo player;
                    [_leader, _highlight, (str _groupId) + " - Repair", "SentCmdRepair", 2] call NRAIC_fnc_queueSpeech;
                    [_x, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "REFUEL": {
                    private _highlight = _x isEqualTo player;
                    [_leader, _highlight, (str _groupId) + " - Refuel vehicle", "SentCmdRefuel", 2] call NRAIC_fnc_queueSpeech;
                    [_x, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "REARM": {
                    private _highlight = _x isEqualTo player;
                    [_leader, _highlight, (str _groupId) + " - Rearm", "SentCmdRearm", 1] call NRAIC_fnc_queueSpeech;
                    [_x, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "SUPPORT": {
                    private _highlight = _x isEqualTo player;
                    [_leader, _highlight, (str _groupId) + " - Get support", "SentCmdSupport", 1] call NRAIC_fnc_queueSpeech;
                };
                case "GET IN": {
                    _gettingIn pushBack _x;
                };
                case "GET OUT": {
                    _gettingOut pushBack _x;
                };
                case "STOP": {
                    _stopping pushBack _x;
                };
                case "Suppress": {
                    if (!(_suppressOrder select 0)) then {
                        _suppressOrder = [true, _x];
                    };
                };
                case "ACTION": {
                    _actions pushBack _x;
                };
                case "": {
                    if ((NRAIC_replyReadyWhenDone find _prevCommand) isNotEqualTo -1) then {
                        [_x, false, "_DIRECTSAY", "SentCommandCompleted", 0.5] call NRAIC_fnc_queueSpeech;
                    };
                };
            };
        };

        private _currentAssignedTarget = assignedTarget _x;
        private _prevAssignedTarget = _x getVariable ["prevAssignedTarget", objNull];
        if (_clientRadioStateChanged) then {
            _prevAssignedTarget = _currentAssignedTarget;
            _x setVariable ["prevAssignedTarget", _prevAssignedTarget];
        };

        if (_currentAssignedTarget isNotEqualTo _prevAssignedTarget) then {
            _x setVariable ["prevAssignedTarget", _currentAssignedTarget];
            if (_currentAssignedTarget isNotEqualTo objNull) then {
                _assignedTargets pushBack _x;
            };
        };
    } forEach _units;

    {
        if (_x isNotEqualTo []) then {
            private _combatBehaviourText = [_x] call NRAIC_fnc_formatOrderTextPrefix;
            private _directSayConfig = "";
            switch (_forEachIndex) do {
                case 0: {
                    _combatBehaviourText = _combatBehaviourText + "- Relax";
                    _directSayConfig = "SentBehaviourSafe";
                };
                case 1: {
                    _combatBehaviourText = _combatBehaviourText + "- Aware";
                    _directSayConfig = "SentBehaviourAware";
                };
                case 2: {
                    _combatBehaviourText = _combatBehaviourText + "- Combat";
                    _directSayConfig = "SentBehaviourCombat";
                };
                case 3: {
                    _combatBehaviourText = _combatBehaviourText + "- Stealth";
                    _directSayConfig = "SentBehaviourStealth";
                };
            };

            private _highlight = (_x find player) isNotEqualTo -1;
            [_leader, _highlight, _combatBehaviourText, _directSayConfig, 1] call NRAIC_fnc_queueSpeech;
        };
    } forEach _combatBehaviours;

    {
        if (_x isNotEqualTo []) then {
            private _combatModeText = [_x] call NRAIC_fnc_formatOrderTextPrefix;
            private _directSayConfig = "";
            switch (_forEachIndex) do {
                case 0: {
                    _combatModeText = _combatModeText + "- Hold fire";
                    _directSayConfig = "SentHoldFire";
                };
                case 1: {
                    _combatModeText = _combatModeText + "- Open fire";
                    _directSayConfig = "SentOpenFire";
                };
            };

            private _highlight = (_x find player) isNotEqualTo -1;
            [_leader, _highlight,  _combatModeText, _directSayConfig, 2] call NRAIC_fnc_queueSpeech;
        };
    } forEach _combatModesFire;

    {
        if (_x isNotEqualTo []) then {
            private _combatModeText = [_x] call NRAIC_fnc_formatOrderTextPrefix;
            private _directSayConfig = "";
            switch (_forEachIndex) do {
                case 0: {
                    _combatModeText = _combatModeText + "- Disengage";
                    _directSayConfig = "SentKeepFormation";
                };
                case 1: {
                    _combatModeText = _combatModeText + "- Free to engage";
                    _directSayConfig = "SentLooseFormation";
                };
            };

            private _highlight = (_x find player) isNotEqualTo -1;
            [_leader, _highlight, _combatModeText, _directSayConfig, 2] call NRAIC_fnc_queueSpeech;
        };
    } forEach _combatModesEngage;

    if (_engaging isNotEqualTo []) then {
        if (_leader isEqualTo player) then { // "Engage" order only comes from player manually
            private _engageOrderText = [_engaging] call NRAIC_fnc_formatOrderTextPrefix;
            _engageOrderText = _engageOrderText + " - Engage";

            [_leader, true, _engageOrderText, "SentEngageNoTarget", 1] call NRAIC_fnc_queueSpeech;
        };

        private _acknowledgingUnit = _engaging select 0;
        private _assignedTarget = assignedTarget _acknowledgingUnit;

        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, "_DIRECTSAY", "SentNotifyAttack", 1] call NRAIC_fnc_queueSpeech;
        };

        if ((NRAIC_newContactReport find _assignedTarget) isNotEqualTo -1) then {
            NRAIC_newContactReport resize 0;
        };
    };

    if (_hiding isNotEqualTo []) then {
        private _hidingText = [_hiding] call NRAIC_fnc_formatOrderTextPrefix;
        _hidingText = _hidingText + "- Take cover";

        private _highlight = (_hiding find player) isNotEqualTo -1;
        [_leader, _highlight, _hidingText, "SentCmdHide", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _hiding select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    private _movingCount = count _moving;
    if (_movingCount > 0) then {
        private _expectedDestinationData = expectedDestination (_moving select 0);
        private _planningMode = _expectedDestinationData select 1;

        if (_planningMode isEqualTo "LEADER PLANNED") then {
            private _movingText = "Group ";
            private _allMove = _movingCount >= ((count _units) - 1);
            if (!_allMove) then {
                _movingText = [_moving] call NRAIC_fnc_formatOrderTextPrefix;
            };

            private _highlight = ((!_allMove) && ((_moving find player) isNotEqualTo -1));

            private _position = _expectedDestinationData select 0;
            _movingText = _movingText + "- Move" + ([_leader, _position, false] call NRAIC_fnc_getDistanceDirectionText);
            [_leader, _highlight, _movingText, "SentFormPosAdvance", 1] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_gettingIn isNotEqualTo []) then {
        private _gettingInText = [_gettingIn] call NRAIC_fnc_formatOrderTextPrefix;
        _gettingInText = _gettingInText + "- Get in";

        private _highlight = (_gettingIn find player) isNotEqualTo -1;
        [_leader, _highlight, _gettingInText, "SentCmdGetIn", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _gettingIn select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_gettingOut isNotEqualTo []) then {
        private _gettingOutText = [_gettingOut] call NRAIC_fnc_formatOrderTextPrefix;
        _gettingOutText = _gettingOutText + "- Dismount";

        private _highlight = (_gettingOut find player) isNotEqualTo -1;
        [_leader, _highlight, _gettingOutText, "SentCmdGetOut", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _gettingOut select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_stopping isNotEqualTo []) then {
        private _stoppingText = [_stopping] call NRAIC_fnc_formatOrderTextPrefix;
        _stoppingText = _stoppingText + "- Stop";

        private _highlight = (_stopping find player) isNotEqualTo -1;
        [_leader, _highlight, _stoppingText, "SentCmdStop", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _stopping select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_actions isNotEqualTo []) then {
        private _actionsText = [_actions] call NRAIC_fnc_formatOrderTextPrefix;
        _actionsText = _actionsText + "- Action";

        private _highlight = (_actions find player) isNotEqualTo -1;
        [_leader, _highlight, _actionsText, "SentCmdAction", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _actions select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, "_DIRECTSAY", "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_suppressOrder select 0) then {
        private _acknowledgingUnit = _suppressOrder select 1;
        private _highlight = _acknowledgingUnit isEqualTo player;

        [_leader, _highlight, "Suppressive fire", "SentCmdSuppress", 1] call NRAIC_fnc_queueSpeech;

        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, "_DIRECTSAY", "SentConfirmSuppress", 1] call NRAIC_fnc_queueSpeech;
        };
    } else {
        if (_assignedTargets isNotEqualTo []) then {
            private _assignedTargetsText = [_assignedTargets] call NRAIC_fnc_formatOrderTextPrefix;
            private _assignedTarget = assignedTarget (_assignedTargets select 0);
            private _targetDisplayName = [configOf _assignedTarget] call BIS_fnc_displayName;

            private _leaderInCombat = behaviour _leader isEqualTo "COMBAT";

            private _middleText = "- Target - ";
            if (_leaderInCombat) then {
                _middleText = "- Engage - ";
            };
            _assignedTargetsText = _assignedTargetsText + _middleText + _targetDisplayName + ([_leader, getPos _assignedTarget, true] call NRAIC_fnc_getDistanceDirectionText);
            
            private _highlight = (_assignedTargets find player) isNotEqualTo -1;
            [_leader, _highlight, _assignedTargetsText, "SentWatchTgt", 3] call NRAIC_fnc_queueSpeech;

            if ((NRAIC_newContactReport find _assignedTarget) isNotEqualTo -1) then {
                NRAIC_newContactReport resize 0;
            };
        };
    };

    private _currentFormation = formation NRAIC_currentGroup;
    if (_currentFormation isNotEqualTo NRAIC_prevFormation) then {
        private _directSayConfig = "SentForm";
        switch (_currentFormation) do {
            case "COLUMN": {
                _directSayConfig = _directSayConfig + "Column";
            };
            case "STAG COLUMN": {
                _directSayConfig = _directSayConfig + "StaggeredColumn";
            };
            case "WEDGE": {
                _directSayConfig = _directSayConfig + "Wedge";
            };
            case "ECH LEFT": {
                _directSayConfig = _directSayConfig + "EcholonLeft";
            };
            case "ECH RIGHT": {
                _directSayConfig = _directSayConfig + "EcholoNRCght";
            };
            case "VEE": {
                _directSayConfig = _directSayConfig + "Vee";
            };
            case "LINE": {
                _directSayConfig = _directSayConfig + "Line";
            };
            case "FILE": {
                _directSayConfig = _directSayConfig + "File";
            };
            case "DIAMOND": {
                _directSayConfig = _directSayConfig + "Diamond";
            };
        };

        [_leader, false, "_DIRECTSAY", _directSayConfig, 1] call NRAIC_fnc_queueSpeech;

        NRAIC_prevFormation = _currentFormation;
    };

    if ((count NRAIC_newContactReport > 0) && (time >= NRAIC_nextContactReportUpdate)) then {
        private _target = NRAIC_newContactReport select 0;
        private _targetDisplayName = "";

        if (count NRAIC_newContactReport > 1) then {
            if (_target isKindOf "Man") then {
                _targetDisplayName = "infantry";
            } else {
                _targetDisplayName = getText (configOf(_target) >> "textPlural");
            };
        } else {
            if (_target isKindOf "Man") then {
                _targetDisplayName = "infantry";
            } else {
                _targetDisplayName = getText (configOf(_target) >> "textSingular");
            };
        };

        private _reportingUnit = _leader;
        {
            if (_x isEqualTo _leader) then { continue };

            private _thisUnitLastSeen = -1;
            private _latestSeenSoFar = -1;

            if (alive _x) then {
                _thisUnitLastSeen = (_x targetKnowledge _target) select 2;
            };
            if (alive _reportingUnit) then {
                _latestSeenSoFar = (_reportingUnit targetKnowledge _target) select 2;
            };

            if (_thisUnitLastSeen > _latestSeenSoFar) then {
                _reportingUnit = _x;
            };
        } forEach _units;

        private _distanceDirectionText = [_reportingUnit, getPos _target, false] call NRAIC_fnc_getDistanceDirectionText;
        private _contactText = "Contact - " + _targetDisplayName + _distanceDirectionText;

        [_reportingUnit, false, _contactText, "SentEnemyContact", 2] call NRAIC_fnc_queueSpeech;
        NRAIC_newContactReport deleteAt 0;

        NRAIC_nextContactReportUpdate = time + CONTACT_REPORT_RATE;
    };

    // Speech queue
    private _nextSpeechData = objNull;
    private _speechQueueType = 0; // 0 = main, 1 = low priority, 2 = only send if previous queues clear
    if (NRAIC_queue isNotEqualTo []) then {
        _nextSpeechData = NRAIC_queue select 0;
        NRAIC_sendIfQueuesClear resize 0;
    } else {
        if (NRAIC_lowPriorityQueue isNotEqualTo []) then {
            _nextSpeechData = NRAIC_lowPriorityQueue select 0;
            _speechQueueType = 1;
            NRAIC_sendIfQueuesClear resize 0;
        } else {
            if (NRAIC_sendIfQueuesClear isNotEqualTo []) then {
                _nextSpeechData = NRAIC_sendIfQueuesClear;
                _speechQueueType = 2;
            };
        };
    };

    if (_nextSpeechData isNotEqualTo objNull) then {
        private _speakTime = _nextSpeechData select 0;
        if (time >= _speakTime) then {
            private _unit = _nextSpeechData select 1;
            if (alive _unit && !_clientRadioStateChanged) then {
                private _playerSpeaking = _unit isEqualTo player;
                private _highlight = (_nextSpeechData select 2) || _playerSpeaking;
                private _message = _nextSpeechData select 3;
                private _directSayFallback = _nextSpeechData select 4;

                private _unitInVehicle = (vehicle _unit) isNotEqualTo _unit;
                private _forceDirectSay = _unitInVehicle || (_message isEqualTo "_DIRECTSAY");

                if (!_playerSpeaking) then {
                    private _prefix = str (groupId _unit) + ":  ";
                    _message = _prefix + _message;
                };

                if ((_playerSpeaking || (player distance _unit < MAX_RANGE)) && !_forceDirectSay) then {
                    if (_highlight) then {
                        _unit globalChat _message;
                    } else {
                        systemChat _message;
                    };
                };
                if (_unitInVehicle) then {
                    private _originalSpeaker = _unit getVariable ["originalSpeaker", "novoice"];
                    _unit setSpeaker _originalSpeaker;
                    _unit directSay _directSayFallback;
                    _unit setVariable ["handleVehicleSpeaker", true];
                } else {
                    if ((!_playerSpeaking) && _forceDirectSay) then {
                        _unit directSay _directSayFallback;
                    };
                };
            };

            switch (_speechQueueType) do {
                case 0: {
                    NRAIC_queue deleteAt 0;
                };
                case 1: {
                    NRAIC_lowPriorityQueue deleteAt 0;
                };
                case 2: {
                    NRAIC_sendIfQueuesClear resize 0;
                };
            };
        };
    };

    NRAIC_clientPreviouslyHadRadio = _clientHasRadio;
}, LOOP_UPDATE_RATE]] call BIS_fnc_loop;

true;
