<h1 align="center">Contributing</h1>

<h2 align="center">Building</h2>

### HEMTT
This mod was designed to be built with [HEMTT](https://hemtt.dev/).

A quick crash course if you're unfamiliar:

1. [Instructions for installing HEMTT](https://hemtt.dev/installation/index.html)

2. Once you have HEMTT installed, make a local copy of ``A3_NonRadioNPCComms``. Then in your terminal, set your directory to the ``A3_NonRadioNPCComms`` directory and run ``hemtt dev``.

3. Add ``.hemttout/dev`` as a local mod to Arma 3. You should be ready to test!

<h2 align="center">Testing</h2>

### Test missions

There are two missions provided to quickly test the mod. In both missions, you do not have access to radios.

- "RadioSilence.Stratis" is a short special forces vs. special forces mission. Since everyone has suppressors, it's a good mission to test how the subtitles compare with what the NPCs are audibly saying.
- "RadioSilenceVehicle.Stratis" is a sandbox mission for testing the vehicle subtitle and voicelines poriton of the mod. You're an FIA leader with two subordinates, and you start out on a quadbike. You can try issuing orders from it and see/hear the resulting subtitles and voicelines. There is also a technical as well, and if you mount the gun while getting your subordinates to be driver/passenger then you can further test voicelines/subtitles for issuing move commands as a vehicle commander (which in vanilla, without a radio, would not play!).

### Running the test missions
You can make use of HEMTT's launching system, which will automatically build the mod and launch the mission with it loaded.

If you want to launch via HEMTT, note the ``.hemtt/launch.toml`` file, which defines what mission the game will load. The mission should either be "RadioSilence.Stratis" or "RadioSilenceVehicle.Stratis".
In your terminal, set your directory to wherever your ``A3_NonRadioNPCComms`` directory is and call ``hemtt launch`` in your terminal. Hemtt will automatically build the mod and then launch the mission.

Alternatively, you can also just copy the missions directly out of ``.hemtt/missions`` and move them to wherever your Arma 3 missions are located, but you'll need to make sure to build before testing.

<h2 align="center">Coding Guidelines</h2>

Make sure to follow the guidelines below if you submit any pull requests:

- Pull requests should only be based on the **development** branch.
- Use the tag "NRNC" for public variables and functions.
- Use tabs for indendation.
- Note the frequent use of arrays and ``pushBack``/``append``, as well as the use of ``joinString`` when creating the final subtitle. [Generally, this method is more performant than using the ``+`` operator directly on strings](https://community.bistudio.com/wiki/Code_Optimisation#+_vs_format_vs_joinString). Keep this in mind if you are modifying any strings and find yourself doing lots of concatenation.
- If you make a new function, use the standard header format below. It's similar to [this example](https://community.bistudio.com/wiki/Arma_3:_Writing_a_Function) on the BIS wiki.

```
/*
Author: Your name or username.

Description:
  What the function does.

Parameter(s):
  0: DATATYPE - description of parameter 0.
  1: DATATYPE - description of parameter 1.
  etc...
  Put "None." if there are no parameters.

Returns:
  DATATYPE - description for what's returned.

Examples:
  An example of how to call the function.
*/
```

<h2 align="center">Large Language Model (AI) Policy</h2>
Please be courteous and follow the guidelines below if you submit a contribution using the assistance of an LLM:
<br></br>

- Do not submit commits with an LLM/AI co-author, or add an "assisted by:" trailer in your commit. By contributing to this repository, you are required to take full ownership for what you submit.
- Disclose any tools you've used in the pull request description.
- Do not enable any AI review tools (e.g. copilot) on your pull request.
- Make sure to review your final work carefully. Ensure it follows all the other contributing guidelines.

 Contributions from autonomous agents will not be accepted at this time (i.e. you must be a human author to contribute).

<h2 align="center">License</h2>

This work is licensed under the terms of [Arma Public License Share Alike (APL-SA)](https://www.bohemia.net/en/licenses/arma-public-license-share-alike) license. Copyright and licensing details are provided in [LICENSE.md](https://github.com/DairyProductsz/A3_NonRadioNPCComms/blob/development/docs/LICENSE.md). If you have any concerns with the license of this mod, feel free to create an issue or reach out to me.
