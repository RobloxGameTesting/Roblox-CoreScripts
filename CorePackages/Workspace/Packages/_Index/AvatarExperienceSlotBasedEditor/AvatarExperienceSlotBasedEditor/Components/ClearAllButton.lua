local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local Constants = require(script.Parent.Parent.Constants)
local Text = Foundation.Text

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMigrateBuilderIcons = AvatarExperienceFlags.FFlagAXMigrateBuilderIcons

local function ClearCategoryButton(props)
	local tokens = useTokens()

	return React.createElement("Frame", {
		Size = props.Size or UDim2.fromOffset(tokens.Size.Size_2500, tokens.Size.Size_2500),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	}, {
		React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, -tokens.Padding.XSmall),
			}),

			Icon = React.createElement(Icon, {
				name = if FFlagAXMigrateBuilderIcons then Constants.Icons.Reset.name else Constants.Icons.Reset,
				variant = if FFlagAXMigrateBuilderIcons then Constants.Icons.Reset.variant else nil,

				size = IconSize.Medium,
				style = {
					Color3 = tokens.Color.Content.Muted.Color3,
					Transparency = 0,
				},
			}),

			Text = if props.text
				then React.createElement(Text, {
					Size = props.textStyles and props.textStyles.Size or UDim2.fromScale(1, 0),
					Text = props.text,
					TextWrapped = true,
					AutomaticSize = Enum.AutomaticSize.Y,
					fontStyle = props.textStyles and props.textStyles.fontStyle or tokens.Typography.CaptionMedium,
					padding = UDim.new(0, tokens.Padding.Small),
				})
				else nil,
		}),
	})
end

return ClearCategoryButton