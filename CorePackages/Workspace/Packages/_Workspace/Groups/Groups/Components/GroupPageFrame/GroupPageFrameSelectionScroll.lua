local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local useAnimateScrollViewToSelection = require(parent.AppBlox).useAnimateScrollViewToSelection
local React = require(parent.React)
local SduiComponentType = require(parent.SduiCoreSystem).SduiComponentType
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local UiStatus = SduiSharedUtilities.UiStatus
local useComponentConfig = SduiSharedUtilities.useComponentConfig
local useUiStatus = SduiSharedUtilities.useUiStatus

local function SelectionScroll(p)
	useAnimateScrollViewToSelection(p.scrollingFrameRef, 0.4)
	return nil
end

local function GroupPageFrameSelectionScroll(props)
	local uiStatus = useUiStatus(props.configKey)
	local componentConfig = useComponentConfig(props.configKey, props.identifier)
	local isVerticalFeed = uiStatus ~= UiStatus.Loading
		and uiStatus ~= UiStatus.Error
		and componentConfig ~= nil
		and componentConfig.componentType == SduiComponentType.VerticalFeed
	if isVerticalFeed then
		return nil
	end
	return React.createElement(SelectionScroll, { scrollingFrameRef = props.scrollingFrameRef })
end

return GroupPageFrameSelectionScroll