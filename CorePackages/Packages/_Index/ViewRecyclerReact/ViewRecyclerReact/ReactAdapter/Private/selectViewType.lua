local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local CompositionPlacement = require(ViewRecyclerReact.ReactAdapter.Private.CompositionPlacement)
local RecyclableViewRegistry = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableViewRegistry)
local Signals = require(ViewRecyclerReact.Parent.Signals)

local function selectViewType(callback, callback2)
	if type(callback) == "function" then
		return Signals.createComputed(function(p)
			return callback2(callback(p))
		end)
	end

	local result = callback2(callback)
	return function(_)
		return result
	end
end

return selectViewType