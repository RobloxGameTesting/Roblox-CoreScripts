local RunService = game:GetService("RunService")
local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Roact = require(parent4.Roact)
local t = require(parent3.Parent.t)

local Label = require(parent3.Core.ImageSet.ImageSetComponent).Label

local SpinningImage = Roact.PureComponent:extend("SpinningImage")

SpinningImage.validateProps = t.strictInterface({
	image = t.table,
	size = t.optional(t.UDim2),
	anchorPoint = t.optional(t.Vector2),
	position = t.optional(t.union(t.UDim2, t.table)),
	rotationRate = t.optional(t.number),
})

SpinningImage.defaultProps = { rotationRate = 360 }

function SpinningImage:init()
	self.angle, self.updateAngle = Roact.createBinding(0)
end

function SpinningImage:didMount()
	self.heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		local v = self.angle:getValue() + self.props.rotationRate * dt
		if v > 360 then
			v -= 360
		elseif v < 0 then
			v += 360
		end
		self.updateAngle(v)
	end)
end

function SpinningImage:willUnmount()
	self.heartbeatConnection:Disconnect()
end

function SpinningImage.getDerivedStateFromProps(props, _)
	local imageRectSize = props.image.ImageRectSize
	return {
		size = props.size or UDim2.fromOffset(imageRectSize.X, imageRectSize.Y),
	}
end

function SpinningImage:render()
	return Roact.createElement("Frame", {
		Size = self.state.size,
		AnchorPoint = self.props.anchorPoint,
		Position = self.props.position,
		BackgroundTransparency = 1,
	}, {
		inner = Roact.createElement(Label, {
			Size = self.state.size,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Image = self.props.image,
			Rotation = self.angle,
			BackgroundTransparency = 1,
		}),
	})
end

return SpinningImage