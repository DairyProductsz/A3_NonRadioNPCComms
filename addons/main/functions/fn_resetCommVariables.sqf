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
		[_unit] call NRNC_fnc_resetCommVariables;
*/

params ["_unit"];

private _vehicle = vehicle _unit;
private _unitInVehicle = _vehicle isNotEqualTo _unit;
if (_unitInVehicle) then {
    private _effectiveCommander = effectiveCommander _vehicle;
    private _driver = driver _vehicle;
    private _isEffectiveCommander = (_driver isNotEqualTo _effectiveCommander) && (_unit isEqualTo _effectiveCommander);
    if _isEffectiveCommander then {
        private _vehicleMoveInfo = vehicleMoveInfo _vehicle;
        private _moveInfo = _vehicleMoveInfo select 0;
        
        private _currentVehicleMoveCommand = _moveInfo;
        _unit setVariable ["prevVehicleMoveCommand", _currentVehicleMoveCommand];

        private _currentVehicleTargetCommand = getAttackTarget _vehicle;
        _unit setVariable ["prevVehicleTargetCommand", _currentVehicleTargetCommand];

        private _currentVehicleFuel = fuel _vehicle;
        _unit setVariable ["prevVehicleFuel", _currentVehicleFuel];

        private _currentVehicleManualFire = isManualFire _vehicle;
        _unit setVariable ["prevVehicleManualFire", _currentVehicleManualFire];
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

private _currentInjured = (damage _unit) >= NRNC_injuredCallout;
_unit setVariable ["prevInjured", _currentInjured];

_unit setVariable ["handleVehicleSpeaker", false];

true;
