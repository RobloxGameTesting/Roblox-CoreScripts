local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens
local useScreenSize = require(parent.EconomyCommonCoreScriptHooks).useScreenSize
local constants = require(BulkPurchaseApp.constants)

local function FullPagePromptTwoPanelLayout(props)
	local state, setState = React.useBinding(Vector2.new(0, 0))
	local screenSize = useScreenSize()
	local designTokens = useDesignTokens()
	local size_300 = designTokens.Size.Size_300
	local flag = screenSize.X < constants.MOBILE_BREAKPOINT and screenSize.X < screenSize.Y

	return React.createElement("Frame", {
		Size = props.size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
	}, {
		StartSlot = React.createElement("Frame", {
			Size = state:map(function(vector2: Vector2): UDim2
				if flag then
					return UDim2.new(1, 0, 1, -(vector2.Y + designTokens.Size.Size_600))
				end
				return UDim2.new(0.5, -size_300, 1, 0)
			end),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, props.startSlot),
		EndSlot = React.createElement("Frame", {
			Size = if flag then UDim2.new(1, 0, 0, 0) else UDim2.new(0.5, -size_300, 0, 0),
			Position = if flag then UDim2.new(0, 0, 1, 0) else UDim2.new(0.5, size_300, 0, 0),
			AnchorPoint = if flag then Vector2.new(0, 1) else Vector2.new(0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.Y,
			[React.Change.AbsoluteSize] = function(guiObject)
				setState(guiObject.AbsoluteSize)
			end,
		}, props.endSlot),
	})
end

return FullPagePromptTwoPanelLayout