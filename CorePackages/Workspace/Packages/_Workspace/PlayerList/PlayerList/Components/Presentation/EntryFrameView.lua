local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Cryo = require(parent2.Cryo)
local Foundation = require(parent2.Foundation)
local View = Foundation.View

local function EntryFrameView(props)
	return React.createElement(View, {
		Size = props.size,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		AutoLocalize = false,
		Selectable = not props.isTeamFrame,
		Active = not props.isTeamFrame,

		onActivated = props.onActivated,
		onStateChanged = props.onStateChanged,

		ref = props.forwardRef,
	}, {
		BackgroundFrame = React.createElement("Frame", {
			ZIndex = 0,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = props.backgroundStyle.Transparency,
			BackgroundColor3 = props.backgroundStyle.Color,
			BorderSizePixel = 0,
		}),

		DoubleOverLay = React.createElement("Frame", {
			ZIndex = 1,
			Visible = props.doubleOverlay,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = props.overlayStyle and props.overlayStyle.Transparency,
			BackgroundColor3 = props.overlayStyle and props.overlayStyle.Color,
			BorderSizePixel = 0,
		}),

		OverlayFrame = React.createElement("Frame", {
			ZIndex = 2,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = props.overlayStyle and props.overlayStyle.Transparency,
			BackgroundColor3 = props.overlayStyle and props.overlayStyle.Color,
			BorderSizePixel = 0,
		}, props.children),
	})
end

local forwardRef = React.forwardRef(function(p, forwardRef)
	return React.createElement(
		EntryFrameView,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)

return React.memo(forwardRef)