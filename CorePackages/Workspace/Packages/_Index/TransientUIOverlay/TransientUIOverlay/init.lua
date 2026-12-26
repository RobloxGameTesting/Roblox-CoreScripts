local GetTransientUIOverlayStore = require(script.Stores.GetTransientUIOverlayStore)
local Types = require(script.Types)

local function displaySnackbar(p, p2: number)
	GetTransientUIOverlayStore(false).displaySnackbar(p, p2)
end

local function displayDialog(p)
	GetTransientUIOverlayStore(false).displayDialog(p)
end

local function clearSnackbar()
	GetTransientUIOverlayStore(false).clearSnackbar()
end

local function clearDialog()
	GetTransientUIOverlayStore(false).clearDialog()
end

return {
	["jest.config"] = script["jest.config"],
	GetTransientUIOverlayStore = GetTransientUIOverlayStore,
	OverlayScreen = require(script.OverlayScreen),
	displayDialog = displayDialog,
	displaySnackbar = displaySnackbar,
	clearDialog = clearDialog,
	clearSnackbar = clearSnackbar,
}