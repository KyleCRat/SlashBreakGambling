# SlashBreakGambling development

Use the installed Retail client's local Blizzard exports through the
`wow-blizzard-ref` skill. The code export is
`D:/World of Warcraft/_retail_/BlizzardInterfaceCode/Interface/AddOns/` and
the art export is `D:/World of Warcraft/_retail_/BlizzardInterfaceArt/Interface/`.
Ask in plain chat for a refreshed export if the build is missing, stale, or
unknown. Wait for that export before drawing current-build conclusions. Use
remote UI-source comparisons only when the maintainer requests one.

Use StyLua 2.5.2 and Selene 0.31.0 for owned Lua. Use four spaces, Lua 5.1 and
multiline function bodies. Run `stylua --check .`, `selene .`, and `luac -p`
on the loaded Lua files. Preserve released migration files and vendor sources.

Initialize embeds with `git submodule update --init`. Keep the gitlink and
the package external on the same released tag. Run the library's checks and
existing tests from `Libs/LibSimpleDB-2.0` using its own configuration.
