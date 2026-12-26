local Immutable = require(script.Parent.Parent.Immutable)

local ClientNetworkUpdateSearchFilter = require(script.Parent.Parent.Actions.ClientNetworkUpdateSearchFilter)
local ServerNetworkUpdateSearchFilter = require(script.Parent.Parent.Actions.ServerNetworkUpdateSearchFilter)

return function(p, p2)
	local v = p or {
		clientSearchTerm = "",
		serverSearchTerm = "",
	}

	if p2.type == ClientNetworkUpdateSearchFilter.name then
		return (Immutable.Set(v, "clientSearchTerm", p2.searchTerm))
	end
	if p2.type == ServerNetworkUpdateSearchFilter.name then
		return (Immutable.Set(v, "serverSearchTerm", p2.searchTerm))
	end

	return v
end