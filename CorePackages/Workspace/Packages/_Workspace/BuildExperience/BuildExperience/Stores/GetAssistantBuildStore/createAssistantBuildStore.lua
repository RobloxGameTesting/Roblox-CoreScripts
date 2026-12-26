local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FFlagBuildExperienceInGameShell = require(parent.SharedFlags).FFlagBuildExperienceInGameShell
local Display = if FFlagBuildExperienceInGameShell then nil else require(parent.Display)
local Signals = require(parent.Signals)

local FFlagBuildExperienceInExperienceEntryTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceInExperienceEntryTelemetry)
local getInExperienceEventIds = require(BuildExperience.Telemetry.getInExperienceEventIds)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function createAssistantBuildStore()
	local getIsDisabled = if FFlagBuildExperienceInGameShell
		then Signals.createSignal(false)
		else Signals.createComputed(function(p): boolean
			local displayStore = Display.GetDisplayStore(p)
			local displaySize = displayStore.getDisplaySize(p)
			local viewportSize = displayStore.getViewportSize(p)

			return displaySize == Enum.DisplaySize.Small and viewportSize.X > viewportSize.Y
		end)

	local signal, setIsDisabledTooltipOpen = Signals.createSignal(false)
	local signal2, setIsOverlayVisible = Signals.createSignal(true)

	local function activate()
		if getIsDisabled(false) then
			setIsDisabledTooltipOpen(not signal(false))
		else
			setIsDisabledTooltipOpen(false)
			setIsOverlayVisible(not signal2(false))
			if FFlagBuildExperienceInExperienceEntryTelemetry then
				sendBuildExperienceEvent("BUILD_OVERLAY_TOGGLE_CLICK", getInExperienceEventIds(), {
					state = signal2(false) and "open" or "close",
				})
			end
		end
	end

	return {
		getIsDisabled = getIsDisabled,
		getIsDisabledTooltipOpen = signal,
		getIsOverlayVisible = signal2,
		activate = activate,
		setIsDisabledTooltipOpen = setIsDisabledTooltipOpen,
		setIsOverlayVisible = setIsOverlayVisible,
	}
end

return createAssistantBuildStore