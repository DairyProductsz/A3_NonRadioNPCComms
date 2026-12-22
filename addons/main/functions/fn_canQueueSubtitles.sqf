/*
	Author: DairyProductsz

	Description:
		Check and return whether subtitles should be queued for the client (1. they do not have a radio and 2. the max subtitle range is not 0).

	Parameter(s):
		None.

	Returns:
		BOOLEAN - True if subtitles should be queued, false otherwise.

    Examples:
		private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;
*/

#define RADIO_SLOT 611

private _clientHasRadio = (player getSlotItemName RADIO_SLOT) isNotEqualTo "";
if (!_clientHasRadio) then {
	private _vehicle = vehicle player;
	private _inVehicle = _vehicle isNotEqualTo player;
	if (_inVehicle) then {
		private _vehicleConfig = configOf _vehicle;
		private _enableRadio = getNumber(_vehicleConfig >> "enableRadio");
		_clientHasRadio = _enableRadio isEqualTo 1;
	};
};

private _canQueueSubtitles = (NRNC_maxSubtitleRange > 0) && (!_clientHasRadio) && shownSubtitles;
_canQueueSubtitles;
