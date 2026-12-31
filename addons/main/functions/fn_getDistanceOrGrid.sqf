/*
	Author: DairyProductsz

	Description:
		Calculates either distance or grid text for a position relative to a unit.

	Parameter(s):
		0: OBJECT - Unit to calculate the relative distance from.
        1: POSITION - Position to calculate relative distance to.

	Returns:
		ARRAY - 0: STRING - The resulting distance message. Returns flag "ZERO" if distance < 100m
                1: BOOLEAN - Whether or not this is a grid number.

    Examples:
        private _targetPosition = getPos _enemy;
        private _distanceText = [_unit, _targetPosition, false] call NRNC_fnc_getDistanceOrGrid;
*/

params ["_unit", "_position"];

private _reportAsDist1000 = [900, 1100, 1200];
private _reportAsDist1500 = [1300, 1400, 1600, 1700];
private _reportAsDist2000 = [1800, 1900, 2100, 2200];
private _reportAsDist2500 = [2300, 2400];

private _distance = _unit distance _position;
private _roundedDistance = (round ((_unit distance _position) / 100)) * 100;

private _isVeryClose = _distance < 50;
if ((_roundedDistance isEqualTo 0) && _isVeryClose) exitWith {
    ["ZERO", false];
};

private _distanceText = "";
private _reportAsGrid = _roundedDistance > 2500;
if (_reportAsGrid) then {
    _distanceText = mapGridPosition _position;
} else {
    if (_distance <= 75) exitWith {
        _distanceText = NRNC_localizedTexts get "distance75";
    };
    if (_roundedDistance in _reportAsDist1000) exitWith {
        _distanceText = NRNC_localizedTexts get "distance1000";
    };
    if (_roundedDistance in _reportAsDist1500) exitWith {
        _distanceText = NRNC_localizedTexts get "distance1500";
    };
    if (_roundedDistance in _reportAsDist2000) exitWith {
        _distanceText = NRNC_localizedTexts get "distance2000";
    };
    if (_roundedDistance in _reportAsDist2500) exitWith {
        _distanceText = NRNC_localizedTexts get "distance2500";
    };

    private _localizedTextKey = "distance" + (str _roundedDistance);
    _distanceText = NRNC_localizedTexts get _localizedTextKey;
};

[_distanceText, _reportAsGrid];
