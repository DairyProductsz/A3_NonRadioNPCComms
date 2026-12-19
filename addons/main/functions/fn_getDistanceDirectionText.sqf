/*
	Author: DairyProductsz

	Description:
		Calculates distance and direction text for a position relative to a unit.

	Parameter(s):
		0: OBJECT - Unit to calculate the relative distance and direction from. Needed for getting formation direction.
        1: POSITION - Position to calculate relative distance and direction to.
        2: BOOLEAN - Whether or not to only report direction.

	Returns:
		STRING - The resulting distance and direction text.

    Examples:
        // Creating a contact report message.
        private _position = getPos _enemy;
        private _text = "Contact - infantry - ";
		_text = _text + [_leader, _position, false] call NRAIC_fnc_getDistanceDirectionText;
        // _text could now  be "Contact - infantry - 200m - Front";
*/

params ["_unit", "_position", "_directionOnly"];

private _distanceText = "";
private _directionText = "";

private _distance = (round ((_unit distance _position) / 100)) * 100;
private _veryFarReportAsGrid = _distance > 1500;
if (!_directionOnly && _distance > 0 && (!_veryFarReportAsGrid)) then {
    _distanceText = " - " + (str _distance) + "m";
} else {
    if (_veryFarReportAsGrid) then {
        private _grid = mapGridPosition _position;
        _distanceText = " - Grid: " + _grid;
    };
};

if (!_veryFarReportAsGrid) then {
    private _azimuth = _unit getDir _position;

    if (_distance > 200) then {
        if (_azimuth <= 22.5 || _azimuth > 337.5) exitWith {
            _directionText = " - North";
        };
        if (_azimuth > 22.5 && _azimuth <= 67.5) exitWith {
            _directionText = " - North-east";
        };
        if (_azimuth > 67.5 && _azimuth <= 112.5) exitWith {
            _directionText = " - East";
        };
        if (_azimuth > 112.5 && _azimuth <= 157.5) exitWith {
            _directionText = " - South-east";
        };
        if (_azimuth > 157.5 && _azimuth <= 202.5) exitWith {
            _directionText = " - South";
        };
        if (_azimuth > 202.5 && _azimuth <= 247.5) exitWith {
            _directionText = " - South-west";
        };
        if (_azimuth > 247.5 && _azimuth <= 292.5) exitWith {
            _directionText = " - West";
        };
        _directionText = " - North-west";
    } else {
        private _formationAzimuth = formationDirection _unit;
        private _azimuthDiff = (_azimuth - _formationAzimuth + 360) % 360;

        if (_azimuthDiff <= 45 || _azimuthDiff > 315) exitWith {
            _directionText = " - Front";
        };
        if (_azimuthDiff > 45 && _azimuthDiff <= 135) exitWith {
            _directionText = " - Right";
        };
        if (_azimuthDiff > 135 && _azimuthDiff <= 225) exitWith {
            _directionText = " - Back";
        };
        _directionText = " - Left";
    };
};

private _distanceDirectionText = _distanceText + _directionText;
_distanceDirectionText;
