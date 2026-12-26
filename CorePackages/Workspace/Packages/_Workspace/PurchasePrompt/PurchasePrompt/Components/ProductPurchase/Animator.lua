local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact
local Otter = PurchasePromptDeps.Otter
local t = PurchasePromptDeps.t

local Animator = Roact.Component:extend(script.Name)

local options = {
	dampingRatio = 1,
	frequency = 1.6,
}

Animator.validateProps = t.interface({
	shouldShow = t.boolean,

	skipAnimation = t.optional(t.boolean),

	onShown = t.optional(t.callback),
	onHidden = t.optional(t.callback),
})

function Animator:init()
	local binding, setProgress = Roact.createBinding(1)

	self.motor = Otter.createSingleMotor(1)
	self.motor:start()

	self.motor:onStep(setProgress)
	self.animationProgress = binding
	self.setProgress = setProgress

	function self.onComplete()
		if self.props.shouldShow then
			if self.props.onShown then
				self.props.onShown()
			end
		elseif self.props.onHidden then
			self.props.onHidden()
		end
	end
	self.motor:onComplete(self.onComplete)

	local v = if self.props.shouldShow then 0 else 1
	if self.props.skipAnimation then
		self.motor:stop()
		setProgress(v)
		task.defer(function()
			self.onComplete()
		end)
	else
		self.motor:setGoal(Otter.spring(v, options))
	end
end

function Animator:didUpdate(p, _)
	if p.shouldShow ~= self.props.shouldShow or p.skipAnimation ~= self.props.skipAnimation then
		local progress = if self.props.shouldShow then 0 else 1
		if self.props.skipAnimation then
			self.motor:stop()
			self.setProgress(progress)
			task.defer(function()
				self.onComplete()
			end)
		else
			self.motor:setGoal(Otter.spring(progress, options))
		end
	end
end

function Animator:render()
	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Position = self.animationProgress:map(function(value)
			return UDim2.new(0, 0, -1 * value, 0)
		end),
	}, self.props[Roact.Children])
end

return Animator