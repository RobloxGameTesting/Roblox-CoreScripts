local LocalizationService = game:GetService("LocalizationService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local Localization = require(parent3.RobloxAppLocales).Localization
local LocaleProvider = require(parent2.Locale.LocaleProvider)
local LocalizationProvider = require(parent3.Localization).LocalizationProvider

local Roact = require(parent3.Roact)
local Otter = require(parent3.Otter)

local Animator = Roact.Component:extend(script.Name)

local options = {
	dampingRatio = 1,
	frequency = 1.6,
}

function Animator:init()
	self.state = { shouldRenderChildren = self.props.shouldShow }

	local binding, v = Roact.createBinding(1)

	self.motor = Otter.createSingleMotor(1)
	self.motor:start()

	self.motor:onStep(v)
	self.animationProgress = binding

	self.motor:onComplete(function()
		local props = self.props
		if props.shouldShow then
			if props.onShown ~= nil then
				props.onShown()
			end
		else
			self:setState({ shouldRenderChildren = false })
			if props.onHidden ~= nil then
				props.onHidden()
			end
		end
	end)

	local v2 = if self.props.shouldShow then 0 else 1
	if self.props.skipAnimation then
		self.motor:setGoal(Otter.instant(v2))
	else
		self.motor:setGoal(Otter.spring(v2, options))
	end
end

function Animator:didUpdate(p, _)
	local props = self.props

	if p.shouldShow ~= props.shouldShow then
		if props.shouldShow then
			self:setState({ shouldRenderChildren = props.shouldShow })
		end
		local v = if self.props.shouldShow then 0 else 1
		if self.props.skipAnimation then
			self.motor:setGoal(Otter.instant(v))
		else
			self.motor:setGoal(Otter.spring(v, options))
		end
	end
end

function Animator:willUnmount()
	self.motor:destroy()
end

function Animator:renderWithoutLocale()
	local props = self.props

	if props.shouldAnimate then
		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			Position = self.animationProgress:map(function(value): UDim2
				if props.animateDown then
					return UDim2.new(0, 0, -1 * value, 0)
				end
				return UDim2.new(0, 0, 1 * value, 0)
			end),

			ZIndex = props.ZIndex,
		}, self.state.shouldRenderChildren and props.renderChildren() or nil)
	end
	if props.shouldShow then
		return props.renderChildren()
	end
	return nil
end

function Animator:render()
	return Roact.createElement(LocaleProvider, {
		locale = LocalizationService and LocalizationService.RobloxLocaleId,
	}, {
		Roact.createElement(
			LocalizationProvider,
			{
				localization = Localization.new(LocalizationService.RobloxLocaleId),
			},
			{ self:renderWithoutLocale() }
		),
	})
end

return Animator