/*
	Author: DairyProductsz

	Description:
		Check and return whether speech system should handle vehicle commander voicelines.

	Parameter(s):
		None.

	Returns:
		BOOLEAN - True if player vehicle commander voicelines need to be handled. False otherwise.

    Examples:
		private _processCommandSpeech = call NRNC_fnc_handleClientVehicleCommands;
*/


private _canQueueSubtitles = call NRNC_fnc_canQueueSubtitles;
if !(_canQueueSubtitles) exitWith {
	false;
};

private _vehicle = objectParent player;
private _inVehicle = !(isNull _vehicle);
if !(_inVehicle) exitWith {
	false;
};

private _effectiveCommander = effectiveCommander _vehicle;
private _driver = driver _vehicle;
private _doCommanderLines = (player isEqualTo _effectiveCommander) && (_driver isNotEqualTo objNull) && (_driver isNotEqualTo _effectiveCommander);
_doCommanderLines;
