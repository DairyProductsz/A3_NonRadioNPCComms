/*
	Author: DairyProductsz

	Description:
		Check and return whether subtitles should be queued for the client (1. they do not have a radio and 2. the max subtitle range is not 0).

	Parameter(s):
		None.

	Returns:
		BOOLEAN - True if subtitles should be queued, false otherwise.

    Examples:
		private _canQueueSubtitles = call NRAIC_fnc_canQueueSubtitles;
*/

#define RADIO_SLOT 611

private _clientHasRadio = (player getSlotItemName RADIO_SLOT) isEqualTo "";
private _canQueueSubtitles = (NRAIC_maxSubtitleRange > 0) && _clientHasRadio;
_canQueueSubtitles;
