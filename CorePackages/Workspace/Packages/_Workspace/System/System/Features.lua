local StarterGui = game:GetService("StarterGui")

local Lifecycle = require(script.Parent.Lifecycle)

local FeatureName = require(script.Parent.FeatureName)

local class = {}
class.__index = class

function class.new(options)
	local self = (setmetatable({}, class))

	local v
	local coreGuiType

	if options then
		coreGuiType = options.coreGuiType

		local enabled = options.defaultEnabled or false
		if coreGuiType then
			enabled = StarterGui:GetCoreGuiEnabled(coreGuiType)
		end

		v = {
			defaultVisible = options.defaultVisible or false,
			defaultEnabled = enabled,
		}
	end

	local lifecycle = Lifecycle.new(v)
	self.lifecycle = lifecycle

	if coreGuiType then
		self._coreGuiConnection = StarterGui.CoreGuiChangedSignal:Connect(function(coreGuiType2, enabled)
			if coreGuiType2 == coreGuiType or coreGuiType2 == Enum.CoreGuiType.All then
				lifecycle.setEnabled(enabled)
			end
		end)
	end

	return self
end

function class:dispose()
	if self._coreGuiConnection then
		self._coreGuiConnection:Disconnect()
		self._coreGuiConnection = nil
	end
	self.lifecycle:dispose()
end

local lifecycles = {}

local Features = {}
Features.FeatureName = FeatureName

function Features.registerLifecycle(key, options)
	assert(not lifecycles[key], `Feature "{key}" already has a registered lifecycle`)

	local lifecycle = class.new(options)
	lifecycles[key] = lifecycle
	return lifecycle
end

function Features.getFeature(key)
	return lifecycles[key]
end

function Features.getVisibility(key)
	local lifecycle = lifecycles[key]
	if lifecycle then
		return lifecycle.lifecycle.getVisible(false)
	end
	return false
end

function Features.setVisibility(key, visible: boolean)
	local lifecycle = lifecycles[key]
	if lifecycle then
		lifecycle.lifecycle.setVisible(visible)
	end
end

function Features.toggleVisibility(key)
	local lifecycle = lifecycles[key]
	if lifecycle then
		lifecycle.lifecycle.setVisible(not lifecycle.lifecycle.getVisible(false))
	end
end

function Features.setEnabled(enabled, enabled2: boolean)
	local lifecycle = lifecycles[enabled]
	if lifecycle then
		lifecycle.lifecycle.setEnabled(enabled2)
	end
end

function Features.onVisibilityChanged(self, callback)
	local lifecycle = lifecycles[self]
	if lifecycle then
		return lifecycle.lifecycle:onVisibilityChanged(callback)
	end
	return function() end
end

function Features.onEnabledChanged(self, callback)
	local lifecycle = lifecycles[self]
	if lifecycle then
		return lifecycle.lifecycle:onEnabledChanged(callback)
	end
	return function() end
end

return Features