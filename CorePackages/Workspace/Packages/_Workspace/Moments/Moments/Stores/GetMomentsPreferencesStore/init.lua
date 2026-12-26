local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createMomentsPreferencesStore = require(script.createMomentsPreferencesStore)

return Signals.createComputed(function(_)
	return createMomentsPreferencesStore()
end)