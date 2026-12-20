# Non-Radio NPC Comms
## Overview
This is an Arma 3 mod that improves communication with NPC units in your group **when no radio items are equipped.**

In vanilla Arma 3, there are no subtitles for voicelines without a radio equipped. The voicelines themselves are also buggy as well without a radio; some of the dialogue can be partially cut off, and voicelines from units in vehicles are not audible at all.

This mod adds partial subtitles for group units when you don't have a radio equipped. The subtitles only play within a certain distance (50m by default, which is consistent with the max subtitle distance for the **[directSay](https://community.bistudio.com/wiki/directSay)** function). Furthermore, units in vehicles that are issuing or responding to orders will now respond with a corresponding voiceline.

## Usecases
My primary motivation for creating this was from playing Antistasi, which is a resistance scenario where you initially start without a radio while also having the ability to manage NPCs at the same time.

I'm not aware of any other scenario that does this, but with the creation of this mod it may be more viable for mission creators to make more non-radio scenarios (e.g. doing it for specific eras where it would be accurate, like WWII).

## Limitations
Not every single voiceline can be covered due to scripting limitations. The subtitles will not always show the full information that they normally do either (e.g. Instead of "Group - Move - Grid: 123456" it will just be "Group - Move"). There are also further limitations with the vehicle voicelines (e.g. if issuing a move order in a vehicle, the unit will just say "Advance").
