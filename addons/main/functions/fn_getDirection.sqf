/*
	Author: DairyProductsz

	Description:
		Calculates direction/bearing text for a position relative to a unit.

	Parameter(s):
		0: OBJECT - Unit to calculate the relative direction from.
        1: POSITION - Position to calculate relative direction to.

	Returns:
		STRING - The resulting direction text

    Examples:
        private _targetPosition = getPos _enemy;
        private _directionText = [_unit, _targetPosition, false] call NRNC_fnc_getDirection;
*/

params ["_unit", "_position"];

private _directionText = "";
private _distance = _unit distance _position;

private _azimuth = _unit getDir _position;
if (_distance > 200) then {
    if (_azimuth <= 22.5 || _azimuth > 337.5) exitWith {
        _directionText = localize "str_q_north";
    };
    if (_azimuth > 22.5 && _azimuth <= 67.5) exitWith {
        _directionText = localize "str_q_north_east";
    };
    if (_azimuth > 67.5 && _azimuth <= 112.5) exitWith {
        _directionText = localize "str_q_east";
    };
    if (_azimuth > 112.5 && _azimuth <= 157.5) exitWith {
        _directionText = localize "str_q_south_east";
    };
    if (_azimuth > 157.5 && _azimuth <= 202.5) exitWith {
        _directionText = localize "str_q_south";
    };
    if (_azimuth > 202.5 && _azimuth <= 247.5) exitWith {
        _directionText = localize "str_q_south_west";
    };
    if (_azimuth > 247.5 && _azimuth <= 292.5) exitWith {
        _directionText = localize "str_q_west";
    };
    _directionText = localize "str_q_north_west";
} else {
    private _formationAzimuth = formationDirection _unit;
    private _azimuthDiff = (_azimuth - _formationAzimuth + 360) % 360;

    if (_azimuthDiff <= 45 || _azimuthDiff > 315) exitWith {
        _directionText = localize "str_a3_arguments_direction_relative1_0_0";
    };
    if (_azimuthDiff > 45 && _azimuthDiff <= 135) exitWith {
        _directionText = localize "str_a3_arguments_direction_relative1_90_0";
    };
    if (_azimuthDiff > 135 && _azimuthDiff <= 225) exitWith {
        _directionText = localize "str_a3_arguments_direction_relative1_270_0";
    };
    _directionText = localize "str_a3_arguments_direction_relative1_180_0";
};

_directionText;
