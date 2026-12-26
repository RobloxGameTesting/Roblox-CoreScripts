local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createMomentsStore = require(script.createMomentsStore)

return Signals.createComputed(function(_)
	return createMomentsStore()
end)