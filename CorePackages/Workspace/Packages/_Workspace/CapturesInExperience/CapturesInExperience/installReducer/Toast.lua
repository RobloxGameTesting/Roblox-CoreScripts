local Package = script.Parent.Parent
local parent = Package.Parent

local Dash = require(parent.Dash)
local Rodux = require(parent.Rodux)

local CapturesToastType = require(Package.Enums.CapturesToastType)
local ToastDismissed = require(Package.Actions.ToastDismissed)
local ToastTriggered = require(Package.Actions.ToastTriggered)
local ToastVanished = require(Package.Actions.ToastVanished)
local Types = require(Package.Types)

local v = {
	IsDismissed = false,
	ToastType = CapturesToastType.None,
	ToastConfig = nil,
}

return Rodux.createReducer(v, {
	[ToastVanished.name] = function(p, _)
		if p.ToastType == CapturesToastType.None then
			return p
		end

		return {
			IsDismissed = false,
			ToastType = CapturesToastType.None,
		}
	end,

	[ToastDismissed.name] = function(p, _)
		if p.IsDismissed then
			return p
		end

		if p.ToastType == CapturesToastType.None then
			return p
		end

		return Dash.join(p, { IsDismissed = true })
	end,

	[ToastTriggered.name] = function(data, p)
		local shallowEqual = Dash.shallowEqual(data.ToastConfig, p.toastConfig)
		if data.ToastType == p.toastType and not data.IsDismissed and shallowEqual then
			return data
		end

		return {
			IsDismissed = false,
			ToastType = p.toastType,
			ToastConfig = p.toastConfig,
		}
	end,
})