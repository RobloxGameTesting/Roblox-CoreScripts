local Immutable = require(script.Parent.Parent.Immutable)

local ClientMemoryUpdateSearchFilter = require(script.Parent.Parent.Actions.ClientMemoryUpdateSearchFilter)
local ServerMemoryUpdateSearchFilter = require(script.Parent.Parent.Actions.ServerMemoryUpdateSearchFilter)

return function(p, p2)
	local v = p or {
		clientSearchTerm = "",
		serverSearchTerm = "",
	}

	if p2.type == ClientMemoryUpdateSearchFilter.name then
		return (Immutable.Set(v, "clientSearchTerm", p2.searchTerm))
	end
	if p2.type == ServerMemoryUpdateSearchFilter.name then
		return (Immutable.Set(v, "serverSearchTerm", p2.searchTerm))
	end

	return v
end