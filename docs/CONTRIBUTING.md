<h1 align="center">Contributing</h1>

<h2 align="center">Building</h2>

### HEMTT
This mod was designed to be built with **[HEMTT](https://hemtt.dev/)**.

A quick crash course if you're unfamiliar:

1. **[Installing HEMTT](https://hemtt.dev/installation/index.html)** (This depends on your platform)

2. Once you have HEMTT installed, make a local copy of ``A3_NonRadioNPCComms``. Then, go to that directory and call the command below in your terminal.
```
cd C:/pathto/A3_NonRadioNPCComms
hemtt dev
```

3. Add ``.hemttout/dev`` as a local mod to Arma 3. You should be ready to test!

### Alternative Build Methods
I don't really use any advanced features, so if you know what you are doing you can also probably build this mod with other tools like [pboProject](https://community.bistudio.com/wiki/pboProject) or even the standard [Addon Builder](https://community.bistudio.com/wiki/Addon_Builder).

If there is any demand for more details on these alternative build methods, I'll add them here.

<h2 align="center">Testing</h2>

### Missions overview

There are two missions provided to quickly test the mod. In both missions, you do not have access to radios.

- "RadioSilence.Stratis" is a short special forces vs. special forces mission. Since everyone has suppressors, it's a good mission to test how the subtitles compare with what the NPCs are audibly saying.
- "RadioSilenceVehicle.Stratis" is a sandbox mission for testing the vehicle subtitle and voicelines poriton of the mod. You're an FIA leader with two subordinates, and you start out on a quadbike. You can try issuing orders from it and see/hear the resulting subtitles and voicelines. There is also a technical as well, and if you mount the gun while getting your subordinates to be driver/passenger then you can further test voicelines/subtitles for issuing move commands as a vehicle commander (which in vanilla, without a radio, would not play!).

### Running the missions
You can make use of HEMTT's launching system, which will automatically build the mod and launch the mission with it loaded.

If you want to launch via HEMTT, note the ``.hemtt/launch.toml`` file, which defines what mission the game will load. The mission should either be "RadioSilence.Stratis" or "RadioSilenceVehicle.Stratis".

Call the command below in your terminal to launch the mission.
```
cd C:/pathto/A3_NonRadioNPCComms
hemtt launch
```

Alternatively, you can just copy the missions directly out of ``.hemtt/missions`` and move them to wherever your Arma 3 missions are, if you'd prefer to build manually before testing.

<h2 align="center">Coding Guidelines</h2>

Make sure to follow the guidelines below if you submit any pull requests:

- Use the tag "NRNC" for public variables and functions.
- Use tabs for indendation.
- Note the frequent use of arrays and ``pushBack``/``append`` instead of string concatenation if you are modifying code related to subtitles. Due to the nature of the mod, lots of strings can be built in short amounts of time, so it is important that this practice is followed to keep the mod light on performance.
- If you make a new function, use the standard header format below. (It's similar to [this example](https://community.bistudio.com/wiki/Arma_3:_Writing_a_Function) on the BIS wiki):

```
/*
Author: Username

Description:
  What the function does.

Parameter(s):
  0: DATATYPE - description.
  1: DATATYPE - description.
  etc...
  Put "None." if there are no parameters.

Returns:
  DATATYPE - description.

Examples:
  example
*/
```

<h2 align="center">Large Language Model (AI) Policy</h2>
Please be courteous and follow the guidelines below if you submit a contribution using the assistance of an LLM:
<br></br>

- Do not submit commits with an LLM/AI co-author, or add an "assisted by:" trailer in your commit. By contributing to this repository, you are required to take full ownership for what you submit.
- Contributions from autonomous agents will not be accepted.
- Do not enable any AI review tools (e.g. copilot) on your pull request.
- Disclose any tools you've used in the pull request description.
- Make sure to review your final work carefully. Ensure it follows all the other contributing guidelines.

<h2 align="center">Derivative Works</h2>

Derivative versions of this mod are allowed, *but* specifically under the terms of **Arma Public License Share Alike license**.

The entire license is provided for your convenience in **[LICENSE.md](https://github.com/DairyProductsz/A3_NonRadioNPCComms/blob/development/docs/LICENSE.md)**. **Make sure to read it carefully!**

If you are making a derivative work and have any concerns with the license of this mod, feel free to create an issue or reach out to me.
