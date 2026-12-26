local Immutable = require(script.Parent.Parent.Immutable)

local ClientScriptsUpdateSearchFilter = require(script.Parent.Parent.Actions.ClientScriptsUpdateSearchFilter)
local ServerScriptsUpdateSearchFilter = require(script.Parent.Parent.Actions.ServerScriptsUpdateSearchFilter)

return function(p, data)
	local v = p or {
		clientSearchTerm = "",
		clientTypeFilters = {},
		serverSearchTerm = "",
		serverTypeFilters = {},
	}

	if data.type == ClientScriptsUpdateSearchFilter.name then
		local v2 = {
			clientSearchTerm = data.searchTerm,
			clientTypeFilters = Immutable.JoinDictionaries(v.clientTypeFilters, data.filterTypes),
		}
		return (Immutable.JoinDictionaries(v, v2))
	end
	if data.type == ServerScriptsUpdateSearchFilter.name then
		local v2 = {
			serverSearchTerm = data.searchTerm,
			serverTypeFilters = Immutable.JoinDictionaries(v.serverTypeFilters, data.filterTypes),
		}
		return (Immutable.JoinDictionaries(v, v2))
	end

	return v
end