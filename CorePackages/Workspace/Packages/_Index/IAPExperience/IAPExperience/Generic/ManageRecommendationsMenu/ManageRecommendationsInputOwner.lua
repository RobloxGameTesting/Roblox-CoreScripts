local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local Signals = require(parent.Signals)

local signal, fn = Signals.createSignal(nil)
local signal2, fn2 = Signals.createSignal(false)

local ManageRecommendationsInputOwner = {}

function ManageRecommendationsInputOwner.setTrigger(trigger)
	fn(trigger)
end

function ManageRecommendationsInputOwner.setActive(active: boolean)
	fn2(active)
end

function ManageRecommendationsInputOwner.reset()
	fn(nil)
	fn2(false)
end

function ManageRecommendationsInputOwner.isOpen()
	return signal2(false)
end

function ManageRecommendationsInputOwner.ownsInput(instance): boolean
	if signal2(false) then
		return true
	end
	local ancestor = signal(false)
	if ancestor == nil or instance == nil then
		return false
	end
	return instance == ancestor or instance:IsDescendantOf(ancestor)
end

return ManageRecommendationsInputOwner