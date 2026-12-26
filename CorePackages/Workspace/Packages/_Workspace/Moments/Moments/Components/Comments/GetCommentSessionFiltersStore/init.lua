local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local Signals = require(parent.Signals)
local createCommentSessionFiltersStore = require(script.createCommentSessionFiltersStore)

return Signals.createComputed(function(_)
	return createCommentSessionFiltersStore()
end)