local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local VRService = game:GetService("VRService")

local FFlagBuildExperienceInGameShell = require(CorePackages.Workspace.Packages.SharedFlags).FFlagBuildExperienceInGameShell

local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)
local Signals = if FFlagBuildExperienceInGameShell then require(CorePackages.Packages.Signals) else nil

local BuildExperience = require(CorePackages.Workspace.Packages.BuildExperience)
local BuildModeLaunch = require(CorePackages.Workspace.Packages.BuildExperiencePlaytestLaunch.BuildModeLaunch)

local Display = if FFlagBuildExperienceInGameShell then require(CorePackages.Workspace.Packages.Display) else nil

local Service = require(Chrome.Service)

local ButtonVariant = Foundation.Enums.ButtonVariant

local function canShowAssistantBuild(p): boolean -- 2 equivalent calls inferred from this helper
	if not BuildModeLaunch:hasBuildMode() or VRService.VREnabled then
		return false
	end
	if not FFlagBuildExperienceInGameShell then
		return true
	end
	local displaySize = Display.GetDisplayStore(p).getDisplaySize(p)
	return displaySize == nil or displaySize == Enum.DisplaySize.Small
end

local result = Service:register({
	id = "assistant_build",
	label = "CommonUI.Features.NavBar.Build",
	initialAvailability = if canShowAssistantBuild(false) -- inferred equivalent call
		then Service.AvailabilitySignal.Available
		else Service.AvailabilitySignal.Unavailable,
	activated = function(_)
		local assistantBuildStore = BuildExperience.GetAssistantBuildStore()
		if FFlagBuildExperienceInGameShell then
			assistantBuildStore.activate()
		elseif assistantBuildStore.getIsDisabled() then
			assistantBuildStore.setIsDisabledTooltipOpen(not assistantBuildStore.getIsDisabledTooltipOpen())
		else
			assistantBuildStore.setIsDisabledTooltipOpen(false)
			BuildExperience.GetPlayButtonStore().setIsActive(true)
		end
	end,
	components = {
		Icon = function(_)
			return React.createElement(BuildExperience.AssistantBuild, {
				variant = ButtonVariant.Utility,
			})
		end,
	},
})

if FFlagBuildExperienceInGameShell then
	result._disposeDisplaySizeEffect = Signals.createEffect(function(p)
		if canShowAssistantBuild(p) then -- inferred equivalent call
			result.availability:available()
		else
			result.availability:unavailable()
		end
	end)
end

return result