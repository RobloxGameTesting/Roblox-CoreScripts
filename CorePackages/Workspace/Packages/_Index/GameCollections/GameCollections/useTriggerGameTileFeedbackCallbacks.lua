local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent
local React = require(parent.React)

local useTriggerFeedback = require(parent.InteractionFeedback).useTriggerFeedback
local InteractionFeedback = require(parent.InteractionFeedback)
local DiscoveryEventErrorLogger = require(parent.DiscoveryUtils).DiscoveryEventErrorLogger

local FFlagLuaAppSduiGameTileInteractionFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileInteractionFeedback

local function useTriggerGameTileFeedbackCallbacks(callback)
	local fn = if FFlagLuaAppSduiGameTileInteractionFeedback then callback else useTriggerFeedback()
	local ref = React.useRef(nil)
	local callback2 = React.useCallback(function(p)
		local guiState = p.GuiState

		if FFlagLuaAppSduiGameTileInteractionFeedback and not fn then
			DiscoveryEventErrorLogger.reportError(
				"GameTileMissingTriggerFeedback",
				"useTriggerGameTileFeedbackCallbacks called without triggerFeedbackFn; interaction feedback is disabled"
			)
			return
		end
		if ref.current == Enum.GuiState.Press then
			fn("Default", "Release")
		end
		if guiState == Enum.GuiState.Hover then
			fn("Default", "Hover")
		end
		if guiState == Enum.GuiState.Press then
			fn("Default", "Press")
		end
		ref.current = guiState
	end, { fn, ref })

	local callback3 = React.useCallback(function()
		if FFlagLuaAppSduiGameTileInteractionFeedback and not fn then
			DiscoveryEventErrorLogger.reportError(
				"GameTileMissingTriggerFeedback",
				"useTriggerGameTileFeedbackCallbacks called without triggerFeedbackFn; interaction feedback is disabled"
			)
			return
		end
		if ref.current == Enum.GuiState.Press then
			fn("Default", "Release")
		end
		ref.current = Enum.GuiState.Idle
	end, { fn, ref })
	return callback2, callback3
end

return useTriggerGameTileFeedbackCallbacks