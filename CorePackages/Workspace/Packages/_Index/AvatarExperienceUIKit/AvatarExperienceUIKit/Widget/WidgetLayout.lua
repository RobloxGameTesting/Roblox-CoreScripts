local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens

local function WidgetLayout(props)
	local designTokens = useDesignTokens()
	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		BorderSizePixel = 0,
	}, {
		UIPadding = if props.padding
			then React.createElement("UIPadding", {
				PaddingLeft = props.padding.left,
				PaddingRight = props.padding.right,
				PaddingTop = props.padding.top,
				PaddingBottom = props.padding.bottom,
			})
			else nil,

		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, designTokens.Size.Size_300),
		}),
		TopContent = if props.headerSlot
			then React.createElement("Frame", {
				LayoutOrder = 1,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, props.headerSlot)
			else nil,

		ItemGroup = if props.contentSlot
			then React.createElement("Frame", {
				LayoutOrder = 2,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, props.contentSlot)
			else nil,
	})
end

return WidgetLayout