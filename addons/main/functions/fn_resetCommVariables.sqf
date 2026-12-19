/*
	Author: DairyProductsz

	Description:
		Update communication related "prev" variables with their current states.
        Helpful for preventing subtitles from playing from an incorrectly detected change, like when initially joining group.

	Parameter(s):
		0: OBJECT - Unit to update variables for.

	Returns:
		TRUE - Successful execution.

    Examples:
		[_unit] call NRAIC_fnc_resetCommVariables;
*/
#define INJURED_CALLOUT 0.5

params ["_unit"];

private _vehicle = vehicle _unit;
private _unitInVehicle = _vehicle isNotEqualTo _unit;
if (_unitInVehicle) then {
    private _effectiveCommander = effectiveCommander _vehicle;
    if (_unit isEqualTo _effectiveCommander) then {
        private _vehicleMoveInfo = vehicleMoveInfo _vehicle;
        private _moveInfo = _vehicleMoveInfo select 0;
        
        if (_moveInfo isEqualTo "DirectByComander") then {
            private _currentVehicleMoveCommand = _vehicleMoveInfo select 1;
            _unit setVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];
        } else {
            private _currentVehicleMoveCommand = _moveInfo;
            _unit setVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];
        };

        private _currentVehicleTargetCommand = getAttackTarget _vehicle;
        _unit setVariable ["prevVehicleTargetCommand", _currentVehicleTargetCommand];

        private _currentVehicleFuel = fuel _vehicle;
        _unit setVariable ["prevVehicleFuel", _currentVehicleFuel];
    };
} else {
    _unit setVariable ["prevVehicleMoveCommand", "FORMATION"];
};

private _currentBehaviour = combatBehaviour _unit;
_unit setVariable ["prevBehaviour", _currentBehaviour];

private _currentCombatMode = unitCombatMode _unit;
_unit setVariable ["prevCombatMode", _currentCombatMode];

private _currentCommand = currentCommand _unit;
_unit setVariable ["prevCommand", _currentCommand];

private _currentAssignedTarget = assignedTarget _unit;
_unit setVariable ["prevAssignedTarget", _currentAssignedTarget];

private _currentInjured = (damage _unit) >= INJURED_CALLOUT;
_unit setVariable ["prevInjured", _currentInjured];

_unit setVariable ["handleVehicleSpeaker", false];

true;
