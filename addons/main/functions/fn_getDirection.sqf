/*
	Author: DairyProductsz

	Description:
		Calculates direction/bearing text for a position relative to a unit.

	Parameter(s):
		0: OBJECT - Unit to calculate the relative direction from.
        1: POSITION - Position to calculate relative direction to.
        2: BOOLEAN - If target is distant, whether or not to give detailed bearings.

	Returns:
		STRING - The resulting direction text

    Examples:
        private _targetPosition = getPos _enemy;
        private _directionText = [_unit, _targetPosition, true] call NRNC_fnc_getDirection;
*/

params ["_unit", "_position", "_detailedBearing"];

private _directionText = "";
private _distance = _unit distance _position;
private _roundedDistance = (round ((_unit distance _position) / 100)) * 100;

private _azimuth = _unit getDir _position;
if (_roundedDistance > 200) then {
    if (_detailedBearing) then {
        if (_azimuth <= 7.5 || _azimuth > 352.5) exitWith {
            _directionText = localize "str_q_north";
        };
        if (_azimuth > 7.5 && _azimuth <= 22.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_15_0";
        };
        if (_azimuth > 22.5 && _azimuth <= 37.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_30_0";
        };
        if (_azimuth > 37.5 && _azimuth <= 52.5) exitWith {
            _directionText = localize "str_q_north_east";
        };
        if (_azimuth > 52.5 && _azimuth <= 67.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_60_0";
        };
        if (_azimuth > 67.5 && _azimuth <= 82.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_75_0";
        };
        if (_azimuth > 82.5 && _azimuth <= 97.5) exitWith {
            _directionText = localize "str_q_east";
        };
        if (_azimuth > 97.5 && _azimuth <= 112.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_105_0";
        };
        if (_azimuth > 112.5 && _azimuth <= 127.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_120_0";
        };
        if (_azimuth > 127.5 && _azimuth <= 142.5) exitWith {
            _directionText = localize "str_q_south_east";
        };
        if (_azimuth > 142.5 && _azimuth <= 157.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_150_0";
        };
        if (_azimuth > 157.5 && _azimuth <= 172.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_165_0";
        };
        if (_azimuth > 172.5 && _azimuth <= 187.5) exitWith {
            _directionText = localize "str_q_south";
        };
        if (_azimuth > 187.5 && _azimuth <= 202.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_195_0";
        };
        if (_azimuth > 202.5 && _azimuth <= 217.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_210_0";
        };
        if (_azimuth > 217.5 && _azimuth <= 232.5) exitWith {
            _directionText = localize "str_q_south_west";
        };
        if (_azimuth > 232.5 && _azimuth <= 247.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_240_0";
        };
        if (_azimuth > 247.5 && _azimuth <= 262.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_255_0";
        };
        if (_azimuth > 262.5 && _azimuth <= 277.5) exitWith {
            _directionText = localize "str_q_west";
        };
        if (_azimuth > 277.5 && _azimuth <= 292.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_285_0";
        };
        if (_azimuth > 292.5 && _azimuth <= 307.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_300_0";
        };
        if (_azimuth > 307.5 && _azimuth <= 322.5) exitWith {
            _directionText = localize "str_q_north_west";
        };
        if (_azimuth > 322.5 && _azimuth <= 337.5) exitWith {
            _directionText = localize "str_a3_arguments_direction_compass2_330_0";
        };
        _directionText = localize "str_a3_arguments_direction_compass2_345_0";
    } else {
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
    };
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
