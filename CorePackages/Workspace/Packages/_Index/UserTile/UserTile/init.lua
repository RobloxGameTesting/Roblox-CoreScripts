local defineFastFlag = game:DefineFastFlag("UserTileAddDataHydrationWrapper", false)

return {
	["jest.config"] = script["jest.config"],

	UserTileEventHandlers = require(script.Components.UserTileEventHandlers),
	UserTile =
		if defineFastFlag then require(script.UserTileEntry.UserTileContainer) else require(script.Components.UserTile),
	LayoutMode = require(script.Enums.LayoutMode),
}