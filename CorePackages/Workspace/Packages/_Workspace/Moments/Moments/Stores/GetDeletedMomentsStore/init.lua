local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createDeletedMomentsStore = require(script.createDeletedMomentsStore)

return Signals.createComputed(function()
	return createDeletedMomentsStore()
end)