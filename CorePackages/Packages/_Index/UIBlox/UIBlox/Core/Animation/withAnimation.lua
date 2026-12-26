local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Otter = require(parent4.Otter)
local t = require(parent4.t)

local AnimatedComponent = Roact.PureComponent:extend("AnimatedComponent")

AnimatedComponent.validateProps = t.strictInterface({
	values = t.table,

	render = t.callback,

	options = t.optional(t.table),
})

function AnimatedComponent:update(items)
	local state = {}
	for k, item in pairs(items) do
		if type(k) == "function" then
			k(item)
		else
			state[k] = item
		end
	end
	for k, _ in pairs(self.state) do
		if not items[k] then
			state[k] = Roact.None
		end
	end
	if next(state) ~= nil then
		self:setState(state)
	end
end

function AnimatedComponent:init()
	self:update(self.props.values)
	self.motor = Otter.createGroupMotor(self.props.values)
	self.motor:onStep(function(items)
		self:update(items)
	end)
end

function AnimatedComponent:didUpdate(p)
	local values = self.props.values
	local options = self.props.options

	local flag = values ~= p.values
	local flag2 = options ~= p.options

	if flag or flag2 then
		local goal = {}
		for k, value in pairs(values) do
			goal[k] = Otter.spring(value, options)
		end
		self.motor:setGoal(goal)
	end
end

function AnimatedComponent:render()
	local state = self.state
	return self.props.render(state)
end

function AnimatedComponent:willUnmount()
	if self.motor then
		self.motor:destroy()
		self.motor = nil
	end
end

return function(values, render, options)
	return Roact.createElement(AnimatedComponent, {
		values = values,
		options = options,
		render = render,
	})
end