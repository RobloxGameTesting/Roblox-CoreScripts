local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createShareCountsStore = require(script.createShareCountsStore)

return Signals.createComputed(function()
	return createShareCountsStore()
end)