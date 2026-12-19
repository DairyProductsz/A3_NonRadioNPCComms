/*
	Author: DairyProductsz

	Description:
		Check and return whether or not the player has a radio equipped in their inventory.

	Parameter(s):
		None.

	Returns:
		BOOLEAN - True if radio is equipped, false otherwise.

    Examples:
		private _clientHasRadio = call NRAIC_fnc_clientHasRadio;
*/

#define RADIO_SLOT 611

private _clientHasRadio = (player getSlotItemName RADIO_SLOT) isNotEqualTo "";
_clientHasRadio;
