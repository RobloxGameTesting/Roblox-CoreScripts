local TeleportService = game:GetService("TeleportService")
local InExperienceDetailsPrompt = script:FindFirstAncestor("InExperienceDetailsPrompt")
local parent = InExperienceDetailsPrompt.Parent
local React = require(parent.React)
local InExperienceDetailsPromptContainer = require(InExperienceDetailsPrompt.Features.InExperienceDetailsPromptContainer)

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local fireInExperienceDetailsPromptOpenedEvent = DiscoveryAnalytics.Events.fireInExperienceDetailsPromptOpenedEvent
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppIedpOverlayAndNavigationFix = require(parent.SharedFlags).FFlagLuaAppIedpOverlayAndNavigationFix

local function InExperienceDetailsPromptApp()
	local universeId, setUniverseId = React.useState(nil)
	local state, setState = React.useState(false)

	React.useEffect(function()
		local openExperienceDetailsPromptConnection = TeleportService.OpenExperienceDetailsPrompt:Connect(function(targetUniverseId)
			setUniverseId(tostring(targetUniverseId))
			setState(true)
			fireInExperienceDetailsPromptOpenedEvent({
				targetUniverseId = tostring(targetUniverseId),
			})
		end)
		return function()
			if openExperienceDetailsPromptConnection then
				openExperienceDetailsPromptConnection:Disconnect()
			end
		end
	end, {})

	if not state or not universeId then
		return nil
	end

	local function closePrompt() -- 2 equivalent calls inferred from this helper
		setUniverseId(nil)
		setState(false)
	end

	local props = {
		universeId = universeId,
		onJoin = function(placeId: number?)
			if placeId then
				TeleportService:PromptExperienceDetailsCompleted(Enum.PromptExperienceDetailsResult.TeleportAttempted)
				TeleportService:Teleport(placeId)
				closePrompt() -- inferred equivalent call
			else
				DiscoveryEventErrorLogger.reportError(
					"InExperienceDetailsPromptAppOnJoinMissingRootPlaceId",
					"Missing valid root place id for universe id",
					{ universeId = universeId }
				)
			end
		end,
		onClose = function()
			TeleportService:PromptExperienceDetailsCompleted(Enum.PromptExperienceDetailsResult.PromptClosed)
			closePrompt() -- inferred equivalent call
		end,
	}

	if FFlagLuaAppIedpOverlayAndNavigationFix then
		return (React.createElement(InExperienceDetailsPromptContainer, props))
	end
	return (React.createElement("ScreenGui", { ScreenInsets = Enum.ScreenInsets.None }, {
		InExperienceDetailsPrompt = React.createElement(InExperienceDetailsPromptContainer, props),
	}))
end

return InExperienceDetailsPromptApp