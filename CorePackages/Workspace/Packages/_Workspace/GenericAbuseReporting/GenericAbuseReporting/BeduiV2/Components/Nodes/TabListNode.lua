local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local SegmentedTabs = require(GenericAbuseReporting.BeduiV2.Components.SegmentedTabs)
local ListNodeV2 = require(GenericAbuseReporting.BeduiV2.Components.Nodes.ListNodeV2)
local translate = require(GenericAbuseReporting.BeduiV2.Utils.Translate.translate)

local v = {}

local function tabHasItem(p, initialValue: string?): boolean
	if not p or not initialValue or type(p.items) ~= "table" then
		return false
	end
	for _, item in p.items do
		if type(item) == "table" and item.id == initialValue then
			return true
		end
	end
	return false
end

local function getInitialTabId(tabs, initialValue: string?)
	if initialValue then
		for _, tab in tabs do
			if tabHasItem(tab, initialValue) then
				return tab.id
			end
		end
	end
	return if tabs[1] then tabs[1].id else nil
end

local function TabListNode(props)
	local tabs = props.tabs
	local state, onActivated = React.useState(function()
		return getInitialTabId(tabs, props.initialValue)
	end)
	local v2 = Dash.find(tabs, function(tab)
		return tab.id == state
	end) or tabs[1]

	return React.createElement(
		ListNodeV2,
		Dash.join(props, {
			selectionResetKey = if v2 then v2.id else nil,
			tabs = Dash.None,
			initialValue = if tabHasItem(v2, props.initialValue) then props.initialValue else Dash.None,
			items = if v2 then v2.items else v,
			footerItems = if v2 then v2.footerItems else nil,
			errorText = "",
			retryButtonText = "",
			listControls = if v2 and #tabs >= 2
				then React.createElement(SegmentedTabs, {
					tabs = tabs,
					activeTabId = v2.id,
					onActivated = onActivated,
				})
				else nil,
		})
	)
end

return TabListNode