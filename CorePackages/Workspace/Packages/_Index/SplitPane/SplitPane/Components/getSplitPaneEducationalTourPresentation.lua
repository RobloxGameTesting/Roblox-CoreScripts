local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)

local function expandRect(collapsedExpandButtonRect: Rect, collapsedSpotlightPadding: number): Rect -- 1 equivalent call inferred from this helper
	return Rect.new(
		collapsedExpandButtonRect.Min.X - collapsedSpotlightPadding,
		collapsedExpandButtonRect.Min.Y - collapsedSpotlightPadding,
		collapsedExpandButtonRect.Max.X + collapsedSpotlightPadding,
		collapsedExpandButtonRect.Max.Y + collapsedSpotlightPadding
	)
end

return function(data)
	local isSupportPaneCollapsed = data.stepIndex == 1 and data.isSupportPaneCollapsed
	local isDirectionalInput = isSupportPaneCollapsed and data.isDirectionalInput
	local isAnchorReady = not isSupportPaneCollapsed
		or data.anchors.gamepadCollapsedStepOne ~= nil
		or data.collapsedExpandButtonRect ~= nil and data.anchors.collapsedExpandButton ~= nil

	local anchorRef
	if isDirectionalInput and data.anchors.gamepadCollapsedStepOne ~= nil then
		anchorRef = data.anchors.gamepadCollapsedStepOne
	elseif isSupportPaneCollapsed and data.anchors.collapsedExpandButton ~= nil then
		anchorRef = data.anchors.collapsedExpandButton
	elseif data.stepIndex == 2 and data.isDirectionalInput and data.anchors.gamepadStepTwo ~= nil then
		anchorRef = data.anchors.gamepadStepTwo
	elseif data.stepIndex == 2 and data.anchors.bottomPane ~= nil then
		anchorRef = data.anchors.bottomPane
	elseif data.stepIndex == 3 and data.isDirectionalInput and data.anchors.gamepadFinal ~= nil then
		anchorRef = data.anchors.gamepadFinal
	elseif data.stepIndex == 3 and data.anchors.topRightControl ~= nil then
		anchorRef = data.anchors.topRightControl
	else
		anchorRef = data.anchors.supportPane
	end

	local spotlightRect
	if isSupportPaneCollapsed and not isDirectionalInput and data.collapsedExpandButtonRect ~= nil then
		spotlightRect = expandRect(data.collapsedExpandButtonRect, data.collapsedSpotlightPadding) -- inferred equivalent call
	end

	local x = if not isSupportPaneCollapsed and data.supportPaneRect ~= nil then data.supportPaneRect.Min.X else nil

	return {
		isCollapsedStepOne = isSupportPaneCollapsed,
		isGamepadCollapsedStepOne = isDirectionalInput,
		isAnchorReady = isAnchorReady,
		anchorRef = anchorRef,
		spotlightRect = spotlightRect,
		dimEndX = x,
	}
end