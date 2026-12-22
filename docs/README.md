<h1 align="center">Non-Radio NPC Comms</h1>

## Overview
This is an Arma 3 mod that improves communication with NPC units in your group **when no radio items are equipped.**

<img width="346" height="87" alt="noRadioInMyInventory" src="https://github.com/user-attachments/assets/9d3b232a-354e-461b-97d2-2d700d677983" />
<br></br>

In vanilla Arma 3, if you don't have a radio equipped then none of the voicelines have any subtitles. [Some of the dialogue can be partially cut off](https://report.bistudio.com/issues/A3G-167). [If you're in a vehicle, your voicelines are not audible at all either](https://report.bistudio.com/issues/A3G-168).

This mod partially fixes these issues. If you're close enough to a unit in your group, there will be subtitles for most of their orders and status reports. All subtitles use the localization data from the vanilla game, so you'll be able to use this mod with any language. Finally, if you are in a vehicle and issue an order, your character will now audibly respond using vanilla voicelines.

<img width="404" height="202" alt="nonRadioNPCSubtitles" src="https://github.com/user-attachments/assets/680efcf9-fdef-40b9-bd8a-a508f07fb1ca" />
<br></br>

### Usecases
As explained above, this mod is only useful when playing as a unit without access to a radio. This is uncommon for missions to do, but a great example of a popular mission where this is useful is [Antistasi](https://steamcommunity.com/sharedfiles/filedetails/?id=2867537125), since in the early game you start out controlling NPCs without having a radio unlocked for some time. If you play Antistasi, especially solo, you will probably find this mod a nice quality-of-life feature.

### (Optional) CBA compatibility
The max distance for subtitles is 50m by default. The reason for this is that it is consistent with the max subtitle distance for the vanilla **[directSay](https://community.bistudio.com/wiki/directSay)** function, which this mod makes use of.

If you want to change the distance of subtitles, you will need to install **[CBA](https://steamcommunity.com/workshop/filedetails/?id=450814997)** and adjust it in the **Addon Options** menu. You can adjust it from 0m to 85m (85m is the true max audible distance of voicelines from my testing).

Note however that only some of the subtitles will comply with this setting. In the places of this mod where **directSay** is used, you'll still see subtitles up to 50m no matter what. (e.g. the "**Nathan Campbell**  Contact" subtitle in the image above)

## Contributing
Feel free to make an issue for any bugs you find or feature requests you have. If you'd like to build and/or directly contribute to the mod, see **[CONTRIBUTING.md](https://github.com/DairyProductsz/A3_NonRadioNPCComms?tab=contributing-ov-file)**.

## Limitations/Known Issues
- Not every single voiceline and order is handled by this mod due to scripting limitations, though I will continuously make improvements where I can.
- The subtitles will not always show the full information that they normally do (e.g. Instead of "3 - Heal - SpecificSoldier" it will just be "3 - Heal -").
- Sometimes for KIA and enemy contact reports, the wrong unit may be attributed with saying a subtitle. (However, the contents of the message will still be accurate)
- Contact reports are subtitled pretty infrequently compared to the amount that the contact voicelines actually occur ingame.
- If you're in a vehicle that doesn't have a radio, the voice lines will be very limited. For example, if issuing a move order in a vehicle, the unit will just say "Advance". However, a subtitle will still appear giving the full info needed for the move order.
