local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local React = require(parent.React)
local useImpressionsTagger = require(parent.Impressions).useImpressionsTagger
local FFlagAppPageShellScrollToTopFocus = require(parent.SharedFlags).FFlagAppPageShellScrollToTopFocus

local function SduiFeedItem(props)
	local ref = React.useRef(nil)
	local callback
	if FFlagAppPageShellScrollToTopFocus then
		callback = React.useCallback(function(current)
			ref.current = current
			if type(props.defaultFocusRef) == "function" then
				props.defaultFocusRef(current)
			elseif type(props.defaultFocusRef) == "table" then
				props.defaultFocusRef.current = current
			end
		end, { props.defaultFocusRef })
	end

	useImpressionsTagger(ref, props.impressionsTag, props.index)

	return React.createElement("Frame", {
		ref = if FFlagAppPageShellScrollToTopFocus then callback else ref,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		SelectionGroup = true,
		SelectionBehaviorLeft = props.selectionBehaviorLeft,
		SelectionBehaviorRight = props.selectionBehaviorRight,
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex,
	}, props.children)
end

return React.memo(SduiFeedItem)