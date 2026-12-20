/*
	Author: DairyProductsz

	Description:
		Calculates distance and direction text for a position relative to a unit.

	Parameter(s):
		0: OBJECT - Unit to calculate the relative distance and direction from. Needed for getting formation direction.
        1: POSITION - Position to calculate relative distance and direction to.
        2: BOOLEAN - Whether or not to only report direction.

	Returns:
		ARRAY - The resulting distance and direction message.

    Examples:
        // Creating a contact report message.
        private _position = getPos _enemy;
        private _message = ["Contact - infantry - "];
        private _distanceDirectionMessage = [_leader, _position, false] call NRNC_fnc_getDistanceDirectionMessage;
		_message append _distanceDirectionMessage;
        // Final text could now  be "Contact - infantry - 200m - Front";
*/

params ["_unit", "_position", "_directionOnly"];

private _distanceDirectionMessage = [];

private _distance = (round ((_unit distance _position) / 100)) * 100;
private _veryFarReportAsGrid = _distance > 1500;
if (!_directionOnly && _distance > 0 && (!_veryFarReportAsGrid)) then {
    _distanceDirectionMessage pushBack " - ";
    _distanceDirectionMessage pushBack _distance;
    _distanceDirectionMessage pushBack "m";
} else {
    if (_veryFarReportAsGrid) then {
        private _grid = mapGridPosition _position;
        _distanceDirectionMessage pushBack " - Grid: ";
        _distanceDirectionMessage pushBack _grid;
    };
};

if (!_veryFarReportAsGrid) then {
    private _azimuth = _unit getDir _position;

    if (_distance > 200) then {
        if (_azimuth <= 22.5 || _azimuth > 337.5) exitWith {
            _distanceDirectionMessage pushBack " - North";
        };
        if (_azimuth > 22.5 && _azimuth <= 67.5) exitWith {
            _distanceDirectionMessage pushBack " - North-east";
        };
        if (_azimuth > 67.5 && _azimuth <= 112.5) exitWith {
            _distanceDirectionMessage pushBack " - East";
        };
        if (_azimuth > 112.5 && _azimuth <= 157.5) exitWith {
            _distanceDirectionMessage pushBack " - South-east";
        };
        if (_azimuth > 157.5 && _azimuth <= 202.5) exitWith {
            _distanceDirectionMessage pushBack " - South";
        };
        if (_azimuth > 202.5 && _azimuth <= 247.5) exitWith {
            _distanceDirectionMessage pushBack " - South-west";
        };
        if (_azimuth > 247.5 && _azimuth <= 292.5) exitWith {
            _distanceDirectionMessage pushBack " - West";
        };
        _distanceDirectionMessage pushBack " - North-west";
    } else {
        private _formationAzimuth = formationDirection _unit;
        private _azimuthDiff = (_azimuth - _formationAzimuth + 360) % 360;

        if (_azimuthDiff <= 45 || _azimuthDiff > 315) exitWith {
            _distanceDirectionMessage pushBack " - Front";
        };
        if (_azimuthDiff > 45 && _azimuthDiff <= 135) exitWith {
            _distanceDirectionMessage pushBack " - Right";
        };
        if (_azimuthDiff > 135 && _azimuthDiff <= 225) exitWith {
            _distanceDirectionMessage pushBack " - Back";
        };
        _distanceDirectionMessage pushBack " - Left";
    };
};

_distanceDirectionMessage;
