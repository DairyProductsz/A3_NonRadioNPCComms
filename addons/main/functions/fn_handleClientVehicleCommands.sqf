/*
	Author: DairyProductsz

	Description:
		Check and return whether the player should say vehicle commander voicelines for input.

	Parameter(s):
		None.

	Returns:
		BOOLEAN - True if player is a vehicle commander. False otherwise.

    Examples:
		private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
*/


private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;
private _vehicle = objectParent player;
private _inVehicle = !(isNull _vehicle);
private _effectiveCommander = effectiveCommander _vehicle;
private _driver = driver _vehicle;
private _doLines = _canQueueSubtitles && (player isEqualTo _effectiveCommander) && (_driver isNotEqualTo objNull) && (_driver isNotEqualTo _effectiveCommander);
_doLines;
