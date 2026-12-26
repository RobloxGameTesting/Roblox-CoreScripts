local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local Responsive = require(parent.Responsive)

local function SlotItemCardFooter(props)
	local tokens = useTokens()
	local orientation = Responsive.useOrientation()
	local isPortrait = orientation == Responsive.BreakpointConfig.Enum.Portrait

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
	}, {
		ItemCardFooterLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, tokens.Gap.XSmall),
		}),
		ItemCardFooterInfo = if props.title
			then React.createElement("Frame", {
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 1,
			}, {
				ItemCardFooterInfoLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, tokens.Gap.XXSmall),
				}),
				ItemCardFooterInfoTitle = if props.title
					then React.createElement(Text, {
						textStyle = tokens.Color.Content.Emphasis,
						fontStyle =
							if isPortrait then tokens.Typography.CaptionSmall else tokens.Typography.CaptionMedium,
						LayoutOrder = 1,
						Text = props.title,
						TextXAlignment = if props.TextXAlignment then props.TextXAlignment else Enum.TextXAlignment.Left,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						TextTruncate = Enum.TextTruncate.SplitWord,
					})
					else nil,
			})
			else nil,
	})
end

return SlotItemCardFooter