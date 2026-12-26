local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local useUserExperiment = require(parent.RoactAppExperiment).useUserExperiment
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local useUiModeInfo = require(parent.RobloxAppHooks).useUiModeInfo
local UiMode = require(parent.RobloxAppEnums).UiMode
local Responsive = require(parent.Responsive)

local FFlagLuaAppResponsiveEnginePreferredInput = require(parent.SharedFlags).FFlagLuaAppResponsiveEnginePreferredInput

local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local function useIsHoldToPlayEnabledForGames()
	local userExperiment = useUserExperiment(
		{ AppUserLayers.PlatformExcellenceQualityImprovementConsoles },
		function(dict)
			local v = dict[AppUserLayers.PlatformExcellenceQualityImprovementConsoles] or {}
			return v.enableHoldToPlay
		end
	)
	local lastInput = Responsive.useLastInput()

	local uiModeInfo = useUiModeInfo()

	local appPolicy = useAppPolicy(function(p)
		return p.getStickyShortcutBarEnabled()
	end)

	local preferredInput = if FFlagLuaAppResponsiveEnginePreferredInput then Responsive.usePreferredInput() else nil

	local isTenFoot = userExperiment
		and (if FFlagLuaAppResponsiveEnginePreferredInput then preferredInput == Responsive.Input.Directional else lastInput == Responsive.Input.Directional)
		and (uiModeInfo.uiMode == UiMode.TenFoot or appPolicy)

	return isTenFoot
end

return useIsHoldToPlayEnabledForGames