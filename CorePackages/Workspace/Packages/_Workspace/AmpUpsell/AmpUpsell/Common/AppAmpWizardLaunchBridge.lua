local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal
local Types = require(script.Parent.Types)

local signal = Signal.new()

local function requestOpen(params)
	local v = { params = params, handled = false }

	signal:fire(v)
	return v.handled
end

local function subscribe(callback)
	return signal:connect(function(state)
		if state.handled then
			return
		end
		state.handled = true
		callback(state.params)
	end)
end

return {
	requestOpen = requestOpen,
	subscribe = subscribe,
}