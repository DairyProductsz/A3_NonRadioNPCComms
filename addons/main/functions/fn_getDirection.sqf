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
private _roundedDistance = (round (_distance / 100)) * 100;

private _azimuth = _unit getDir _position;
if (_roundedDistance > 200) then {
    if (_detailedBearing) then {
        if (_azimuth <= 7.5 || _azimuth > 352.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection0";
        };
        if (_azimuth > 7.5 && _azimuth <= 22.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection15";
        };
        if (_azimuth > 22.5 && _azimuth <= 37.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection30";
        };
        if (_azimuth > 37.5 && _azimuth <= 52.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection45";
        };
        if (_azimuth > 52.5 && _azimuth <= 67.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection60";
        };
        if (_azimuth > 67.5 && _azimuth <= 82.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection75";
        };
        if (_azimuth > 82.5 && _azimuth <= 97.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection90";
        };
        if (_azimuth > 97.5 && _azimuth <= 112.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection105";
        };
        if (_azimuth > 112.5 && _azimuth <= 127.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection120";
        };
        if (_azimuth > 127.5 && _azimuth <= 142.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection135";
        };
        if (_azimuth > 142.5 && _azimuth <= 157.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection150";
        };
        if (_azimuth > 157.5 && _azimuth <= 172.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection165";
        };
        if (_azimuth > 172.5 && _azimuth <= 187.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection180";
        };
        if (_azimuth > 187.5 && _azimuth <= 202.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection195";
        };
        if (_azimuth > 202.5 && _azimuth <= 217.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection210";
        };
        if (_azimuth > 217.5 && _azimuth <= 232.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection225";
        };
        if (_azimuth > 232.5 && _azimuth <= 247.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection240";
        };
        if (_azimuth > 247.5 && _azimuth <= 262.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection255";
        };
        if (_azimuth > 262.5 && _azimuth <= 277.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection270";
        };
        if (_azimuth > 277.5 && _azimuth <= 292.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection285";
        };
        if (_azimuth > 292.5 && _azimuth <= 307.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection300";
        };
        if (_azimuth > 307.5 && _azimuth <= 322.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection315";
        };
        if (_azimuth > 322.5 && _azimuth <= 337.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection330";
        };
        _directionText = NRNC_localizedTexts get "cmpDirection345";
    } else {
        if (_azimuth <= 22.5 || _azimuth > 337.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection0";
        };
        if (_azimuth > 22.5 && _azimuth <= 67.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection45";
        };
        if (_azimuth > 67.5 && _azimuth <= 112.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection90";
        };
        if (_azimuth > 112.5 && _azimuth <= 157.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection135";
        };
        if (_azimuth > 157.5 && _azimuth <= 202.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection180";
        };
        if (_azimuth > 202.5 && _azimuth <= 247.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection225";
        };
        if (_azimuth > 247.5 && _azimuth <= 292.5) exitWith {
            _directionText = NRNC_localizedTexts get "cmpDirection270";
        };
        _directionText = NRNC_localizedTexts get "cmpDirection315";
    };
} else {
    private _formationAzimuth = formationDirection _unit;
    private _azimuthDiff = (_azimuth - _formationAzimuth + 360) % 360;

    if (_azimuthDiff <= 45 || _azimuthDiff > 315) exitWith {
        _directionText = NRNC_localizedTexts get "relDirection0";
    };
    if (_azimuthDiff > 45 && _azimuthDiff <= 135) exitWith {
        _directionText = NRNC_localizedTexts get "relDirection90";
    };
    if (_azimuthDiff > 135 && _azimuthDiff <= 225) exitWith {
        _directionText = NRNC_localizedTexts get "relDirection270";
    };
    _directionText = NRNC_localizedTexts get "relDirection180";
};

_directionText;
