local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Signals = require(parent.Signals)

local Constants = require(InExperienceSideSheet.Common.Constants)
local Flags = require(InExperienceSideSheet.Flags)
local getSideSheetVisibility = require(InExperienceSideSheet.Utils.getSideSheetVisibility)

local SideSheetLoadBehavior = Constants.SideSheetLoadBehavior
local FIntSideSheetLoadBehavior = Flags.FIntSideSheetLoadBehavior

local isStartup = FIntSideSheetLoadBehavior == SideSheetLoadBehavior.Startup
local isAfterGameLoaded = FIntSideSheetLoadBehavior == SideSheetLoadBehavior.AfterGameLoaded

local set = {}

local function getGameLoadState() -- 1 equivalent call inferred from this helper
	return {
		isLoaded = function()
			return game:IsLoaded()
		end,
		loaded = game.Loaded,
	}
end

local function scheduleSideSheetCreation(callback, p)
	local v = p or getGameLoadState() -- inferred equivalent call
	if isStartup or isAfterGameLoaded and v.isLoaded() then
		callback()
		return
	end

	local loaded = false
	local effect
	local loadedConnection

	local function createOnce()
		if loaded then
			return
		end
		loaded = true
		set[createOnce] = nil
		if effect then
			effect()
			effect = nil
		end
		if loadedConnection then
			loadedConnection:Disconnect()
			loadedConnection = nil
		end
		callback()
	end

	set[createOnce] = true

	effect = Signals.createEffect(function(p)
		if getSideSheetVisibility(p) then
			task.defer(createOnce)
		end
	end)

	if isAfterGameLoaded then
		loadedConnection = v.loaded:Once(createOnce)
	end
end

return scheduleSideSheetCreation