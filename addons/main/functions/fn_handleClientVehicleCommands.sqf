/*
	Author: DairyProductsz

	Description:
		Check and return whether the player is the effective commander of a vehicle, for vehicle commander voicelines.

	Parameter(s):
		None.

	Returns:
		BOOLEAN - True if player is a vehicle commander. False otherwise.

    Examples:
		private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
*/


private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;
private _vehicle = vehicle player;
private _inVehicle = _vehicle isNotEqualTo player;
private _effectiveCommander = effectiveCommander _vehicle;
private _driver = driver _vehicle;
private _isEffectiveCommander = (_driver isNotEqualTo _effectiveCommander) && (player isEqualTo _effectiveCommander);

private _doLines = _canQueueSubtitles && _isEffectiveCommander;
_doLines;
