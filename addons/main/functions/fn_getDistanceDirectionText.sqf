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
        if (_azimuth <= 22.5 || _azimuth > 337.5) then {
            _directionText = " - North";
        } else {
            if (_azimuth > 22.5 && _azimuth <= 67.5) then {
                    _directionText = " - North-east";
            } else {
                if (_azimuth > 67.5 && _azimuth <= 112.5) then {
                    _directionText = " - East";
                } else {
                    if (_azimuth > 112.5 && _azimuth <= 157.5) then {
                        _directionText = " - South-east";
                    } else {
                        if (_azimuth > 157.5 && _azimuth <= 202.5) then {
                            _directionText = " - South";
                        } else {
                            if (_azimuth > 202.5 && _azimuth <= 247.5) then {
                                _directionText = " - South-west";
                            } else {
                                if (_azimuth > 247.5 && _azimuth <= 292.5) then {
                                    _directionText = " - West";
                                } else {
                                    _directionText = " - North-west";
                                };
                            };
                        };
                    };
                };
            };
        };
    } else {
        private _formationAzimuth = formationDirection _unit;
        private _azimuthDiff = (_azimuth - _formationAzimuth + 360) % 360;
        if (_azimuthDiff <= 45 || _azimuthDiff > 315) then {
            _directionText = " - Front";
        } else {
            if (_azimuthDiff > 45 && _azimuthDiff <= 135) then {
                    _directionText = " - Right";
            } else {
                if (_azimuthDiff > 135 && _azimuthDiff <= 225) then {
                    _directionText = " - Back";
                } else {
                    _directionText = " - Left";
                };
            };
        };
    };
};

private _distanceDirectionText = _distanceText + _directionText;
_distanceDirectionText;
