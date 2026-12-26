local RunService = game:GetService("RunService")

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local ReactUtils = require(parent2.ReactUtils)
local EventConnection = ReactUtils.EventConnection

local useStyle = require(parent.Core.Style.useStyle)

local forwardRef = React.forwardRef(function(props, ref)
	local style = useStyle()
	local selection = style.Tokens.Color.Selection
	local reducedMotion = style.Settings.ReducedMotion
	local colorSequence = ColorSequence.new({
		ColorSequenceKeypoint.new(0, selection.Start.Color3),
		ColorSequenceKeypoint.new(1, selection.End.Color3),
	})
	local numberSequence = NumberSequence.new({
		NumberSequenceKeypoint.new(0, selection.Start.Transparency),
		NumberSequenceKeypoint.new(1, selection.End.Transparency),
	})
	local rotation, setRotation = React.useBinding(0)
	local color, setColor = React.useBinding(colorSequence)
	local transparency, setTransparency = React.useBinding(numberSequence)

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(-props.offset, -props.offset),
		Size = UDim2.new(1, props.offset * 2, 1, props.offset * 2),
		ref = ref,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = props.cornerRadius }),
		UIStroke = React.createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Transparency = 0,
			Thickness = props.borderWidth,
		}, {
			UIGradient = React.createElement("UIGradient", {
				Rotation = rotation,
				Color = color,
				Transparency = transparency,
			}),
		}),
		HeartbeatConnection = props.isVisible and React.createElement(EventConnection, {
			event = RunService.Heartbeat,
			callback = function(_)
				local degrees = rotation:getValue() + 2
				local colorSequence2 = colorSequence
				local numberSequence2 = numberSequence

				if reducedMotion then
					local alpha = (math.sin(math.rad(degrees)) + 1) / 2

					local value = colorSequence2.Keypoints[1].Value
					local value2 = colorSequence2.Keypoints[#colorSequence2.Keypoints].Value
					colorSequence2 = ColorSequence.new(value:Lerp(value2, alpha))

					local value3 = numberSequence2.Keypoints[1].Value
					local value4 = numberSequence2.Keypoints[#numberSequence2.Keypoints].Value
					numberSequence2 = NumberSequence.new(value3 + (value4 - value3) * alpha)
				end

				setRotation(degrees)
				setColor(colorSequence2)
				setTransparency(numberSequence2)
			end,
		}),
	})
end)

return React.memo(forwardRef)