local Package = script.Parent.Parent.Parent.Parent.Parent

local Roact = require(Package.Roact)
local t = require(Package.t)
local Otter = require(Package.Otter)

local options = {
	dampingRatio = 1,
	frequency = 3.5,
}

local IntroScroll = Roact.PureComponent:extend("IntroScroll")

IntroScroll.validateProps = t.strictInterface({
	childWidgetIndex = t.number,
	scrollingFrameRef = t.table,
	updateCanvasPosition = t.callback,
})

function IntroScroll:init()
	self.motor = Otter.createSingleMotor(0)
	self.motor:onStep(function(x)
		self.props.updateCanvasPosition(Vector2.new(x, 0))
	end)
end

function IntroScroll:didUpdate(p, _)
	if self.props.childWidgetIndex and self.props.childWidgetIndex ~= p.childWidgetIndex then
		local current = self.props.scrollingFrameRef.current
		local dx = math.clamp(
			current.AbsoluteCanvasSize.X - current.AbsoluteSize.X,
			0,
			current.AbsoluteSize.X * 0.25
		)

		self.motor:setGoal(Otter.instant(dx))
		self.motor:step(0)

		self.motor:setGoal(self:getGoal())
	end
end

function IntroScroll:getGoal(_)
	return Otter.spring(0, options)
end

function IntroScroll:render()
	return nil
end

function IntroScroll:willUnmount()
	if self.motor then
		self.motor:destroy()
		self.motor = nil
	end
end

return IntroScroll