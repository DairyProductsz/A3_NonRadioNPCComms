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


call NRAIC_fnc_cleanup;

NRAIC_currentGroup = group player;
NRAIC_prevFormation = formation NRAIC_currentGroup;
NRAIC_clientPreviouslyHadRadio = call NRAIC_fnc_clientHasRadio;

private _handlerUnitLeft = NRAIC_currentGroup addEventHandler ["UnitLeft", {
    params ["_group", "_oldUnit"];

    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;
    private _leader = leader _group;

    if (!_clientHasRadio && !alive _oldUnit) then {
        private _oldUnitGroupId = groupId _oldUnit;

        private _reportingUnit = _leader;
        {
            private _unit = _x;

            if (_unit isEqualTo _leader) then { continue };

            private _thisUnitLastSeen = -1;
            private _latestSeenSoFar = -1;

            if (alive _unit) then {
                _thisUnitLastSeen = (_unit targetKnowledge _oldUnit) select 2;
            };
            if (alive _reportingUnit) then {
                _latestSeenSoFar = (_reportingUnit targetKnowledge _oldUnit) select 2;
            };

            if (_thisUnitLastSeen > _latestSeenSoFar) then {
                _reportingUnit = _unit;
            };
        } forEach (units _group);

        private _message = [_oldUnitGroupId, " - KIA"];
        [_reportingUnit, false, _message, "SentUnitKilled", 1] call NRAIC_fnc_queueSpeech;
    };
    
    {
        private _handlerData = _x;
        private _handlerObject = _handlerData select 0;
        if (_handlerObject isEqualTo _oldUnit) then {
            private _handlerType = _handlerData select 1;
            private _handlerIndex = _handlerData select 2;
            _handlerObject removeEventHandler [_handlerType, _handlerIndex];
        };
    } forEach NRAIC_events;
}];
NRAIC_events pushBack [NRAIC_currentGroup, "UnitLeft", _handlerUnitLeft];

private _handlerLeaderChanged = NRAIC_currentGroup addEventHandler ["LeaderChanged", {
    params ["_group", "_newLeader"];

    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;

    if (!_clientHasRadio && (alive _newLeader) && (count (units _group) > 1)) then {
        private _newLeaderGroupId = groupId _newLeader;
        private _message = [_newLeaderGroupId, " - Taking command"];
        [_newLeader, false, _message, "SentIsLeader", 2] call NRAIC_fnc_queueSpeech;
    };
}];
NRAIC_events pushBack [NRAIC_currentGroup, "LeaderChanged", _handlerLeaderChanged];

private _handlerEnemyDetected = NRAIC_currentGroup addEventHandler ["EnemyDetected", {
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
NRAIC_events pushBack [NRAIC_currentGroup, "EnemyDetected", _handlerEnemyDetected];

// Not the same as direct combat mode commands. This usually only changes when NPC leader calls out "contact" or "area clear"
private _handlerCombatModeChanged = NRAIC_currentGroup addEventHandler ["CombatModeChanged", {
    params ["_group", "_newMode"];

    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;

    if (!_clientHasRadio && (count (units _group) > 1)) then {
        private _leader = leader _group;
        private _speech = ["SentClear", "SentContact"] select (_newMode isEqualTo "COMBAT");
        [_leader, false, [], _speech, 0.5] call NRAIC_fnc_queueSpeech;
    };
}];
NRAIC_events pushBack [NRAIC_currentGroup, "CombatModeChanged", _handlerCombatModeChanged];

// Per unit inits
{
    private _unit = _x;

    private _handlerUnitHit = _unit addEventHandler ["Hit", {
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
                            private _messageEnd = [" - Cease fire", " - Hold fire"] select (behaviour _unit isEqualTo "COMBAT");
                            private _message = [_instigatorGroupId, _messageEnd];
                            [_unit, _highlight, _message, "SentCeaseFire", 2] call NRAIC_fnc_queueSpeech;
                        };
                    } else { // If subordinate killed, leader warns hold fire
                        if (alive _leader && _leader isNotEqualTo player && !_clientHasRadio) then {
                            _instigator setVariable ["lastFriendlyFireWarning", time];
                            private _messageEnd = [" - Cease fire", " - Hold fire"] select (behaviour _leader isEqualTo "COMBAT");
                            private _message = [_instigatorGroupId, _messageEnd];
                            [_leader, _highlight, _message, "SentCeaseFire", 2] call NRAIC_fnc_queueSpeech;
                        };
                    };
                };
            };
        };
    }];
    NRAIC_events pushBack [_unit, "Hit", _handlerUnitHit];

    private _handlerUnitFiring = _unit addEventHandler ["Fired", {
        params ["_unit", "_weapon", "_muzzle", "_mode", "_ammo", "_magazine", "_projectile", "_gunner"];
        private _clientHasRadio = call NRAIC_fnc_clientHasRadio;

        if (!_clientHasRadio && (behaviour _unit isEqualTo "COMBAT") && (_weapon isEqualTo "Throw")) then {
            if ("grenade" in (toLower _ammo)) then {
                [_unit, false, ["Frag out"], "SentThrowingGrenade", 0.6] call NRAIC_fnc_queueSpeech;
            } else {
                if ("smoke" in (toLower _ammo)) then {
                    [_unit, false, ["Smoke out"], "SentThrowingSmoke", 0.6] call NRAIC_fnc_queueSpeech;
                };
            };
        };
    }];
    NRAIC_events pushBack [_unit, "Fired", _handlerUnitFiring];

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

    private _handlerGetIn = _unit addEventHandler ["GetInMan", _getInEvent];
    private _handlerGetOut = _unit addEventHandler ["GetOutMan", _getOutEvent];
    NRAIC_events pushBack [_unit, "GetInMan", _handlerGetIn];
    NRAIC_events pushBack [_unit, "GetOutMan", _handlerGetOut];

    private _vehicle = vehicle _unit;
    private _unitInVehicle = _vehicle isNotEqualTo _unit;
    if (_unitInVehicle) then {
        [_unit, "", _vehicle, ""] call _getInEvent;
    };

    [_unit] call NRAIC_fnc_resetCommVariables;
} forEach units NRAIC_currentGroup;

// Main loop

["itemAdd", ["NRAIC_radiolessCommsLoop", {
    if ((group player) isNotEqualTo NRAIC_currentGroup) then {
        call NRAIC_fnc_connectToGroup;
        continue;
    };

    private _units = units NRAIC_currentGroup;
    private _clientHasRadio = call NRAIC_fnc_clientHasRadio;
    private _clientRadioStateChanged = _clientHasRadio isNotEqualTo NRAIC_clientPreviouslyHadRadio;

    {
        private _unit = _x;

        if (_clientRadioStateChanged) then {
            [_unit] call NRAIC_fnc_resetCommVariables;
        };

        private _handleVehicleSpeaker = _unit getVariable ["handleVehicleSpeaker", false];
        if (_handleVehicleSpeaker) then {
            _unit setVariable ["handleVehicleSpeaker", false];
        };

        private _vehicle = vehicle _unit;
        private _unitInVehicle = _vehicle isNotEqualTo _unit;
        if (_unitInVehicle) then {
            private _effectiveCommander = effectiveCommander _vehicle;
            if (_unit isEqualTo _effectiveCommander) then {
                private _vehicleMoveInfo = vehicleMoveInfo _vehicle;
                private _moveInfo = _vehicleMoveInfo select 0;
                private _prevVehicleMoveCommand = _unit getVariable ["prevVehicleMoveCommand", ""];
                
                if (_moveInfo isEqualTo "DirectByComander") then {
                    private _currentVehicleMoveCommand = _vehicleMoveInfo select 1;
                    if (_currentVehicleMoveCommand isNotEqualTo _prevVehicleMoveCommand) then {
                        _unit setVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];

                        if (!_clientHasRadio) then {
                            if (!(_currentVehicleMoveCommand in ["NONE", "ABS"])) then {
                                private _directSayConfig = ["VehicleRight", "VehicleLeft"] select (_currentVehicleMoveCommand isEqualTo "LEFT");
                                [_unit, false, [], _directSayConfig, 0.5] call NRAIC_fnc_queueSpeech;
                            };
                        };
                    };
                } else {
                    private _currentVehicleMoveCommand = _moveInfo;
                    if (_currentVehicleMoveCommand isNotEqualTo _prevVehicleMoveCommand) then {
                        _unit setVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];

                        if (!_clientHasRadio) then {
                            switch (_currentVehicleMoveCommand) do {
                                case "FORMATION": {
                                    [_unit, false, [], "VehicleJoin", 0.5] call NRAIC_fnc_queueSpeech;
                                };
                                case "MOVE": {
                                    [_unit, false, [], "SentFormPosAdvance", 0.5] call NRAIC_fnc_queueSpeech;
                                };
                                case "STOP": {
                                    [_unit, false, [], "VehicleStop", 0.5] call NRAIC_fnc_queueSpeech;
                                };
                            };
                        };
                    };
                };

                private _currentVehicleTargetCommand = getAttackTarget _vehicle;
                private _prevVehicleTargetCommand = _unit getVariable ["prevVehicleTargetCommand", objNull];
                if (_currentVehicleTargetCommand isNotEqualTo _prevVehicleTargetCommand) then {
                    _unit setVariable ["prevVehicleTargetCommand", _currentVehicleTargetCommand];

                    if (!_clientHasRadio) then {
                        private _directSayConfig = ["VehicleWatchTgt", "VehicleNoTarget"] select (_currentVehicleTargetCommand isEqualTo objNull);
                        [_unit, false, [], _directSayConfig, 0.5] call NRAIC_fnc_queueSpeech;
                    };
                };

                private _currentVehicleFuel = fuel _vehicle;
                private _prevVehicleFuel = _unit getVariable ["prevVehicleFuel", 1];
                if (_currentVehicleFuel isNotEqualTo _prevVehicleFuel) then {
                    _unit setVariable ["prevVehicleFuel", _currentVehicleFuel];

                    if (!_clientHasRadio) then {
                        if ((_prevVehicleFuel >= LOW_FUEL_CALLOUT) && (_currentVehicleFuel < LOW_FUEL_CALLOUT)) then {
                            [_unit, false, [], "SentFuelLow", 0.5] call NRAIC_fnc_queueSpeech;
                        } else {
                            if ((_prevVehicleFuel >= NO_FUEL_CALLOUT) && (_currentVehicleFuel < NO_FUEL_CALLOUT)) then {
                                [_unit, false, [], "SentFuelCritical", 0.5] call NRAIC_fnc_queueSpeech;
                            };
                        };
                    };
                };
            };

            if (_handleVehicleSpeaker || _clientRadioStateChanged) then {
                private _speaker = speaker _unit;
                private _speakerChanged = _speaker isNotEqualTo "novoice"; // Incase another script changes speaker
                if (!_clientHasRadio) then {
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
        private _unit = _x;

        private _currentInjured = (damage _unit) >= INJURED_CALLOUT;
        private _prevInjured = _unit getVariable ["prevInjured", ""];
        if (_currentInjured isNotEqualTo _prevInjured) then {
            _unit setVariable ["prevInjured", _currentInjured];
            if (_currentInjured) then {
                [_unit, false, [], "SentHealthCritical", 0.5] call NRAIC_fnc_queueSpeech;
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
                case "HIDE": { // "Take cover" order
                    _hiding pushBack _unit;
                };
                case "MOVE": {
                    _moving pushBack _unit;
                };
                case "HEAL SOLDIER": {
                    private _highlight = _unit isEqualTo player;
                    private _message = [_groupId, " - Heal"];
                    [_leader, _highlight, _message, "SentCmdHealSomeone", 2] call NRAIC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "HEAL SELF": {
                    private _highlight = _unit isEqualTo player;
                    private _message = [_groupId, " - Patch yourself up"];
                    [_leader, _highlight, _message, "SentCmdHealSelf", 2] call NRAIC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "REPAIR VEHICLE": {
                    private _highlight = _unit isEqualTo player;
                    private _message = [_groupId, " - Repair"];
                    [_leader, _highlight, _message, "SentCmdRepair", 2] call NRAIC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "REFUEL": {
                    private _highlight = _unit isEqualTo player;
                    private _message = [_groupId, " - Refuel vehicle"];
                    [_leader, _highlight, _message, "SentCmdRefuel", 2] call NRAIC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "REARM": {
                    private _highlight = _unit isEqualTo player;
                    private _message = [_groupId, " - Rearm"];
                    [_leader, _highlight, _message, "SentCmdRearm", 1] call NRAIC_fnc_queueSpeech;
                    [_unit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
                };
                case "SUPPORT": {
                    private _highlight = _unit isEqualTo player;
                    private _message = [_groupId, " - Get support"];
                    [_leader, _highlight, _message, "SentCmdSupport", 1] call NRAIC_fnc_queueSpeech;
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
                    if (!(_suppressOrder select 0)) then {
                        _suppressOrder = [true, _unit];
                    };
                };
                case "ACTION": {
                    _actions pushBack _unit;
                };
                case "": {
                    if (_prevCommand in NRAIC_replyReadyWhenDone) then {
                        [_unit, false, [], "SentCommandCompleted", 0.5] call NRAIC_fnc_queueSpeech;
                    };
                };
            };
        };

        private _currentAssignedTarget = assignedTarget _unit;
        private _prevAssignedTarget = _unit getVariable ["prevAssignedTarget", objNull];
        if (_currentAssignedTarget isNotEqualTo _prevAssignedTarget) then {
            _unit setVariable ["prevAssignedTarget", _currentAssignedTarget];
            if (_currentAssignedTarget isNotEqualTo objNull) then {
                _assignedTargets pushBack _unit;
            };
        };
    } forEach _units;

    {
        private _combatBehaviour = _x;
        if (_combatBehaviour isNotEqualTo []) then {
            private _combatBehaviourMessage = [_combatBehaviour] call NRAIC_fnc_formatOrderTextPrefix;
            private _directSayConfig = "";
            switch (_forEachIndex) do {
                case 0: {
                    _combatBehaviourMessage pushBack "- Relax";
                    _directSayConfig = "SentBehaviourSafe";
                };
                case 1: {
                    _combatBehaviourMessage pushBack "- Aware";
                    _directSayConfig = "SentBehaviourAware";
                };
                case 2: {
                    _combatBehaviourMessage pushBack "- Combat";
                    _directSayConfig = "SentBehaviourCombat";
                };
                case 3: {
                    _combatBehaviourMessage pushBack "- Stealth";
                    _directSayConfig = "SentBehaviourStealth";
                };
            };

            private _highlight = player in _combatBehaviour;
            [_leader, _highlight, _combatBehaviourMessage, _directSayConfig, 1] call NRAIC_fnc_queueSpeech;
        };
    } forEach _combatBehaviours;

    {
        private _combatModeFire = _x;
        if (_combatModeFire isNotEqualTo []) then {
            private _holdFire = _forEachIndex isEqualTo 0;

            private _combatModeMessage = [_combatModeFire] call NRAIC_fnc_formatOrderTextPrefix;
            private _order = ["- Open fire", "- Hold fire"] select (_holdFire);
            _combatModeMessage pushBack _order;

            private _directSayConfig = ["SentOpenFire", "SentHoldFire"] select (_holdFire);

            private _highlight = player in _combatModeFire;
            [_leader, _highlight,  _combatModeMessage, _directSayConfig, 2] call NRAIC_fnc_queueSpeech;
        };
    } forEach _combatModesFire;

    {
        private _combatModeEngage = _x;
        if (_combatModeEngage isNotEqualTo []) then {
            private _disengage = _forEachIndex isEqualTo 0;

            private _combatModeMessage = [_combatModeEngage] call NRAIC_fnc_formatOrderTextPrefix;
            private _order = ["- Free to engage", "- Disengage"] select (_disengage);
            _combatModeMessage pushBack _order;

            private _directSayConfig = ["SentLooseFormation", "SentKeepFormation"] select (_disengage);

            private _highlight = player in _combatModeEngage;
            [_leader, _highlight, _combatModeMessage, _directSayConfig, 2] call NRAIC_fnc_queueSpeech;
        };
    } forEach _combatModesEngage;

    if (_engaging isNotEqualTo []) then {
        if (_leader isEqualTo player) then { // "Engage" order only comes from player manually
            private _engageOrderMessage = [_engaging] call NRAIC_fnc_formatOrderTextPrefix;
            _engageOrderMessage pushBack " - Engage";

            [_leader, true, _engageOrderMessage, "SentEngageNoTarget", 1] call NRAIC_fnc_queueSpeech;
        };

        private _acknowledgingUnit = _engaging select 0;
        private _assignedTarget = assignedTarget _acknowledgingUnit;

        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentNotifyAttack", 1] call NRAIC_fnc_queueSpeech;
        };

        if (_assignedTarget in NRAIC_newContactReport) then {
            NRAIC_newContactReport resize 0;
        };
    };

    if (_hiding isNotEqualTo []) then {
        private _hidingMessage = [_hiding] call NRAIC_fnc_formatOrderTextPrefix;
        _hidingMessage pushBack "- Take cover";

        private _highlight = player in _hiding;
        [_leader, _highlight, _hidingMessage, "SentCmdHide", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _hiding select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    private _movingCount = count _moving;
    if (_movingCount > 0) then {
        private _expectedDestinationData = expectedDestination (_moving select 0);
        private _planningMode = _expectedDestinationData select 1;

        if (_planningMode isEqualTo "LEADER PLANNED") then {
            private _movingMessage = [];
            private _allMove = _movingCount >= ((count _units) - 1);
            if (_allMove) then {
                _movingMessage pushBack "Group "
            } else {
                _movingMessage append ([_moving] call NRAIC_fnc_formatOrderTextPrefix);
            };

            private _highlight = ((!_allMove) && (player in _moving));
            private _position = _expectedDestinationData select 0;
            private _distanceDirectionMessage = [_leader, _position, false] call NRAIC_fnc_getDistanceDirectionText;

            _movingMessage pushBack "- Move";
            _movingMessage append _distanceDirectionMessage;
            [_leader, _highlight, _movingMessage, "SentFormPosAdvance", 1] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_gettingIn isNotEqualTo []) then {
        private _gettingInMessage = [_gettingIn] call NRAIC_fnc_formatOrderTextPrefix;
        _gettingInMessage pushBack "- Get in";

        private _highlight = player in _gettingIn;
        [_leader, _highlight, _gettingInMessage, "SentCmdGetIn", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _gettingIn select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_gettingOut isNotEqualTo []) then {
        private _gettingOutMessage = [_gettingOut] call NRAIC_fnc_formatOrderTextPrefix;
        _gettingOutMessage pushBack "- Dismount";

        private _highlight = player in _gettingOut;
        [_leader, _highlight, _gettingOutMessage, "SentCmdGetOut", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _gettingOut select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_stopping isNotEqualTo []) then {
        private _stoppingMessage = [_stopping] call NRAIC_fnc_formatOrderTextPrefix;
        _stoppingMessage pushBack "- Stop";

        private _highlight = player in _stopping;
        [_leader, _highlight, _stoppingMessage, "SentCmdStop", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _stopping select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_actions isNotEqualTo []) then {
        private _actionsMessage = [_actions] call NRAIC_fnc_formatOrderTextPrefix;
        _actionsMessage pushBack "- Action";

        private _highlight = player in _actions;
        [_leader, _highlight, _actionsMessage, "SentCmdAction", 1] call NRAIC_fnc_queueSpeech;

        private _acknowledgingUnit = _actions select 0;
        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmOther", 0.5] call NRAIC_fnc_queueSpeech;
        };
    };

    if (_suppressOrder select 0) then {
        private _acknowledgingUnit = _suppressOrder select 1;
        private _highlight = _acknowledgingUnit isEqualTo player;

        [_leader, _highlight, ["Suppressive fire"], "SentCmdSuppress", 1] call NRAIC_fnc_queueSpeech;

        if (alive _acknowledgingUnit) then {
            [_acknowledgingUnit, false, [], "SentConfirmSuppress", 1] call NRAIC_fnc_queueSpeech;
        };
    } else {
        if (_assignedTargets isNotEqualTo []) then {
            private _assignedTargetsMessage = [_assignedTargets] call NRAIC_fnc_formatOrderTextPrefix;
            private _assignedTarget = assignedTarget (_assignedTargets select 0);
            private _targetDisplayName = [configOf _assignedTarget] call BIS_fnc_displayName;

            private _leaderInCombat = behaviour _leader isEqualTo "COMBAT";

            private _middleText = "- Target - ";
            if (_leaderInCombat) then {
                _middleText = "- Engage - ";
            };

            private _distanceDirectionMessage = [_leader, getPos _assignedTarget, true] call NRAIC_fnc_getDistanceDirectionText;
            _assignedTargetsMessage pushBack _middleText;
            _assignedTargetsMessage pushBack _targetDisplayName;
            _assignedTargetsMessage append _distanceDirectionMessage;
            
            private _highlight = player in _assignedTargets;
            [_leader, _highlight, _assignedTargetsMessage, "SentWatchTgt", 3] call NRAIC_fnc_queueSpeech;

            if (_assignedTarget in NRAIC_newContactReport) then {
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

        [_leader, false, [], _directSayConfig, 1] call NRAIC_fnc_queueSpeech;

        NRAIC_prevFormation = _currentFormation;
    };

    private _newContactReportCount = count NRAIC_newContactReport;
    if ((_newContactReportCount > 0) && (time >= NRAIC_nextContactReportUpdate)) then {
        private _target = NRAIC_newContactReport select 0;
        private _targetDisplayName = "infantry";
        private _isInfantryTarget = _target isKindOf "Man";

        if (!_isInfantryTarget) then {
            private _textType = ["textSingular", "textPlural"] select (_newContactReportCount > 1);
            _targetDisplayName = getText (configOf(_target) >> _textType);
        };

        private _reportingUnit = _leader;
        {
            private _unit = _x;

            if (_unit isEqualTo _leader) then { continue };

            private _thisUnitLastSeen = -1;
            private _latestSeenSoFar = -1;

            if (alive _unit) then {
                _thisUnitLastSeen = (_unit targetKnowledge _target) select 2;
            };
            if (alive _reportingUnit) then {
                _latestSeenSoFar = (_reportingUnit targetKnowledge _target) select 2;
            };

            if (_thisUnitLastSeen > _latestSeenSoFar) then {
                _reportingUnit = _unit;
            };
        } forEach _units;

        private _distanceDirectionMessage = [_reportingUnit, getPos _target, false] call NRAIC_fnc_getDistanceDirectionText;
        private _contactMessage = ["Contact - "];
        _contactMessage pushBack _targetDisplayName;
        _contactMessage append _distanceDirectionMessage;

        [_reportingUnit, false, _contactMessage, "SentEnemyContact", 2] call NRAIC_fnc_queueSpeech;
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
                private _forceDirectSay = _unitInVehicle || (_message isEqualTo []);

                private _finalMessage = [];

                if (!_forceDirectSay) then {
                    if (!_playerSpeaking) then {
                        _finalMessage pushBack groupId _unit;
                        _finalMessage pushBack ":  ";
                        _finalMessage append _message;
                    } else {
                        _finalMessage append _message;
                    };
                };

                if ((_playerSpeaking || (player distance _unit < MAX_RANGE)) && !_forceDirectSay) then {
                    _finalMessage = _finalMessage joinString "";
                    if (_highlight) then {
                        _unit globalChat _finalMessage;
                    } else {
                        systemChat _finalMessage;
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
