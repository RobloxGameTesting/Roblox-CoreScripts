local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens

local function LineItemLayout(props)
	local designTokens = useDesignTokens()
	local state, setState = React.useBinding(Vector2.new(0, 0))

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
	}, {
		Start = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = state:map(function(vector2: Vector2)
				return UDim2.new(1, -(vector2.X + designTokens.Size.Size_400), 1, 0)
			end),
		}, props.startSlot),
		End = React.createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 0, 1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			[React.Change.AbsoluteSize] = function(guiObject)
				setState(guiObject.AbsoluteSize)
			end,
		}, props.endSlot),
	})
end

return LineItemLayout