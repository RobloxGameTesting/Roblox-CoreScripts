local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagMomentsTextOverlayColorPickerIcon = require(MomentsCreation.Flags.FFlagMomentsTextOverlayColorPickerIcon)

local Image = Foundation.Image
local IconButton = Foundation.IconButton
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function TextColorButton(props)
	local tokens = useTokens()

	if not FFlagMomentsTextOverlayColorPickerIcon then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "auto-xy radius-circle",
		}, {
			Icon = React.createElement(IconButton, {
				icon = BuilderIcons.Icon.PaintBucket,
				onActivated = props.onToggle,
				size = Foundation.Enums.InputSize.Medium,
				isCircular = true,
			}),

			Highlight = if props.expanded
				then React.createElement(View, {
					ZIndex = 2,
					tag = "size-full radius-circle",
					backgroundStyle = tokens.Color.State.Hover,
				})
				else nil,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,

		Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
		tag = "radius-circle",
		onActivated = props.onToggle,
		cursor = {
			radius = UDim.new(0, tokens.Radius.Circle),
			offset = tokens.Size.Size_150,
			borderWidth = tokens.Stroke.Thicker,
		},
	}, {
		Highlight = if props.expanded
			then React.createElement(View, {
				ZIndex = 1,
				tag = "size-full radius-circle",
				backgroundStyle = tokens.Color.State.Hover,
			})
			else nil,

		Icon = React.createElement(Image, {
			ZIndex = 2,
			Image = "rbxasset://textures/ui/Moments/text-color-picker.png",
			Size = UDim2.fromOffset(tokens.Size.Size_600, tokens.Size.Size_600),
			tag = "position-center-center anchor-center-center",
		}),
	})
end

return TextColorButton