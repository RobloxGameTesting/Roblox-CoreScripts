local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local Signals = require(parent.Signals)

local useSelectorSignal = require(AvatarExperienceCommon.Hooks.useSelectorSignal)

local function fn(a, b): boolean
	return a == b
end

local function createSelectorSignal(object, callback, p)
	local state = object:getState()
	local signal, v = Signals.createSignal(state)

	object.changed:connect(v)

	return Signals.createComputed(function(p)
		return callback(signal(p))
	end, p or fn)
end

return createSelectorSignal