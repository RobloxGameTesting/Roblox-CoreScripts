local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent4.Core
local parent5 = parent4.Parent

local React = require(parent5.React)

local Interactable = require(core.Control.Interactable)
local useControlState = require(core.Control.useControlState)
local useStyle = require(core.Style.useStyle)
local ControlState = require(core.Control.Enum.ControlState)

local setDefault = require(parent4.Utility.setDefault)

local udim = UDim.new(0, 8)

local function TileOverlay(props)
	local onActivated = props.onActivated
	local result = setDefault(props.isVisible, true)
	local result2 = setDefault(props.isActive, true)
	local reservedBottomHeight = props.reservedBottomHeight or 0
	local flag = reservedBottomHeight > 0

	if not result and not result2 then
		return nil
	end

	local controlState, onStateChanged = useControlState()
	local style = useStyle()

	local theme = style.Theme
	local color
	local transparency = 1

	if result and result2 then
		if controlState == ControlState.Pressed then
			color = theme.BackgroundOnPress.Color
			transparency = theme.BackgroundOnPress.Transparency
		elseif controlState == ControlState.Hover then
			color = theme.BackgroundOnHover.Color
			transparency = theme.BackgroundOnHover.Transparency
		end
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = props.zIndex,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = udim }),
		ClippingFrame = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, if flag then -reservedBottomHeight else 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
		}, {
			Interactable = React.createElement(Interactable, {
				Size = UDim2.new(1, 0, 1, if flag then udim.Offset else 0),
				BackgroundColor3 = color,
				BackgroundTransparency = transparency,
				AutoButtonColor = false,
				onStateChanged = onStateChanged,
				[React.Event.Activated] = if result2 then onActivated else nil,
				ZIndex = 3,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = udim }),
			}),
		}),
	})
end

return TileOverlay