local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local useArTranslation = require(GenericAbuseReporting.BeduiV2.Utils.Translate.arTranslation).useArTranslation

local function SegmentedTabs(props)
	local tokens = useTokens()
	local translateIntoString = useArTranslation().translateIntoString
	local onActivated = props.onActivated

	local children = {}
	for layoutOrder, tab in props.tabs do
		local isActiveTab = tab.id == props.activeTabId
		children[tab.id] = React.createElement(View, {
			testId = `--trust-and-safety-generic-abuse-reporting-list-tab-{tab.id}`,
			LayoutOrder = layoutOrder,
			backgroundStyle = if isActiveTab then tokens.Color.Shift.Shift_400 else nil,
			stateLayer = if isActiveTab then { affordance = StateLayerAffordance.None } else nil,
			onActivated = function()
				onActivated(tab.id)
			end,
			tag = "row align-x-center align-y-center fill size-0-full padding-small radius-small",
		}, {
			Label = React.createElement(Text, {
				Text = translateIntoString(tab.label),
				tag = "auto-xy text-body-medium text-truncate-end content-emphasis",
			}),
		})
	end

	return React.createElement(
		View,
		{ tag = "row align-y-center gap-xsmall size-full-1000 padding-xsmall radius-medium bg-surface-300" },
		children
	)
end

return React.memo(SegmentedTabs)