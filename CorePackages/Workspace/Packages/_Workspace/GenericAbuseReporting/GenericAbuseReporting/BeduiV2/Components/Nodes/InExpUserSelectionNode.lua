local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local ListNodeV2 = require(GenericAbuseReporting.BeduiV2.Components.Nodes.ListNodeV2)
local RecentlyLeftBadge = require(GenericAbuseReporting.BeduiV2.Components.Shared.RecentlyLeftBadge)
local recentlyLeftSignals = require(GenericAbuseReporting.BeduiV2.Utils.Signals.recentlyLeftSignals)
local VoiceSpeakingIcon = require(GenericAbuseReporting.BeduiV2.Components.Shared.VoiceSpeakingIcon)
local voiceSpeakingSignals = require(GenericAbuseReporting.BeduiV2.Utils.Signals.voiceSpeakingSignals)

local function InExpUserSelectionNode(props)
	local trailingAccessories = props.trailingAccessories
	local joined = Dash.join(props, { trailingAccessories = Dash.None })

	local voiceSpeakingStore = voiceSpeakingSignals.useVoiceSpeakingStore()

	local signalState = SignalsReact.useSignalState(recentlyLeftSignals.getRecentlyLeftIds())

	local renderTrailingAccessory = React.useCallback(function(p)
		if not trailingAccessories or #trailingAccessories == 0 then
			return nil
		end
		local children = {}

		for layoutOrder, trailingAccessory in trailingAccessories do
			if trailingAccessory.type == "voiceSpeakingIndicator" then
				table.insert(
					children,
					React.createElement(VoiceSpeakingIcon, {
						isSpeakingSignal = voiceSpeakingStore.getIsSpeaking(p.id),
						layoutOrder = layoutOrder,
					})
				)
			elseif trailingAccessory.type == "recentlyLeftIndicator" and signalState[p.id] then
				table.insert(
					children,
					React.createElement(RecentlyLeftBadge, {
						text = trailingAccessory.text,
						layoutOrder = layoutOrder,
					})
				)
			end
		end

		if next(children) == nil then
			return nil
		end
		return React.createElement(
			View,
			{ tag = "row align-y-center gap-small auto-xy" },
			children
		)
	end, { trailingAccessories, voiceSpeakingStore, signalState })

	return React.createElement(
		ListNodeV2,
		Dash.join(joined, { renderTrailingAccessory = renderTrailingAccessory })
	)
end

return React.memo(InExpUserSelectionNode)