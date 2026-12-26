local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createUsersStore = require(script.createUsersStore)

return Signals.createComputed(function(_)
	return createUsersStore()
end)