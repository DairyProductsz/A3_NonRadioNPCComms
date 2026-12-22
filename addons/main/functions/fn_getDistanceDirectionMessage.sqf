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

    if (_distance isEqualTo 900) exitWith {
        _distanceDirectionMessage pushBack (localize "STR_WORD_DIST800");
    };
    if (_distance isEqualTo 1100) exitWith {
        _distanceDirectionMessage pushBack (localize "STR_WORD_DIST1000");
    };
    if (_distance isEqualTo 1200) exitWith {
        _distanceDirectionMessage pushBack (localize "STR_WORD_DIST1000");
    };
    if (_distance isEqualTo 1300) exitWith {
        _distanceDirectionMessage pushBack (localize "STR_WORD_DIST1500");
    };
    if (_distance isEqualTo 1400) exitWith {
        _distanceDirectionMessage pushBack (localize "STR_WORD_DIST1500");
    };

    private _localizeId = "STR_WORD_DIST" + str _distance;
    _distanceDirectionMessage pushBack (localize _localizeId);
} else {
    if (_veryFarReportAsGrid) then {
        private _grid = mapGridPosition _position;
        _distanceDirectionMessage pushBack " - ";
        _distanceDirectionMessage pushBack (localize "str_a3_rscdisplayarcademap_grid"); // "Grid:", localized
        _distanceDirectionMessage pushBack " ";
        _distanceDirectionMessage pushBack _grid;
    };
};

if (!_veryFarReportAsGrid) then {
    _distanceDirectionMessage pushBack " - ";  // localize all dirs below

    private _azimuth = _unit getDir _position;

    if (_distance > 200) then {
        if (_azimuth <= 22.5 || _azimuth > 337.5) exitWith {
            _distanceDirectionMessage pushBack (localize "str_q_north");
        };
        if (_azimuth > 22.5 && _azimuth <= 67.5) exitWith {
            _distanceDirectionMessage pushBack (localize "str_q_north_east");
        };
        if (_azimuth > 67.5 && _azimuth <= 112.5) exitWith {
            _distanceDirectionMessage pushBack (localize "str_q_east");
        };
        if (_azimuth > 112.5 && _azimuth <= 157.5) exitWith {
            _distanceDirectionMessage pushBack (localize "str_q_south_east");
        };
        if (_azimuth > 157.5 && _azimuth <= 202.5) exitWith {
            _distanceDirectionMessage pushBack (localize "str_q_south");
        };
        if (_azimuth > 202.5 && _azimuth <= 247.5) exitWith {
            _distanceDirectionMessage pushBack (localize "str_q_south_west");
        };
        if (_azimuth > 247.5 && _azimuth <= 292.5) exitWith {
            _distanceDirectionMessage pushBack (localize "str_q_west");
        };
        _distanceDirectionMessage pushBack (localize "str_q_north_west");
    } else {
        private _formationAzimuth = formationDirection _unit;
        private _azimuthDiff = (_azimuth - _formationAzimuth + 360) % 360;

        if (_azimuthDiff <= 45 || _azimuthDiff > 315) exitWith {
            _distanceDirectionMessage pushBack (localize "str_a3_arguments_direction_relative1_0_0");
        };
        if (_azimuthDiff > 45 && _azimuthDiff <= 135) exitWith {
            _distanceDirectionMessage pushBack (localize "str_a3_arguments_direction_relative1_90_0");
        };
        if (_azimuthDiff > 135 && _azimuthDiff <= 225) exitWith {
            _distanceDirectionMessage pushBack (localize "str_a3_arguments_direction_relative1_270_0");
        };
        _distanceDirectionMessage pushBack (localize "str_a3_arguments_direction_relative1_180_0");
    };
};

_distanceDirectionMessage;
