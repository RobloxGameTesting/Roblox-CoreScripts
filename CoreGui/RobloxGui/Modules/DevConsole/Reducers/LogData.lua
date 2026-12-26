local CorePackages = game:GetService("CorePackages")
local Rodux = require(CorePackages.Packages.Rodux)
local Immutable = require(script.Parent.Parent.Immutable)

return function(p, p2)
	return Rodux.createReducer({
		clientSearchTerm = "",
		clientTypeFilters = {},
		serverSearchTerm = "",

		serverTypeFilters = {},
	}, {
		ClientLogAppendMessage = function(p, p3)
			return Immutable.JoinDictionaries(p, { clientData = Immutable.Append(p.clientData, p3.newMessage) })
		end,
		ServerLogAppendMessage = function(player, p)
			return Immutable.JoinDictionaries(player, {
				serverData = Immutable.Append(player.serverData, p.newMessage),
			})
		end,
		ClientLogAppendFilteredMessage = function(p, p3)
			local v = {
				clientData = Immutable.Append(p.clientData, p3.newMessage),
				clientDataFiltered = Immutable.Append(p.clientDataFiltered, p3.newMessage),
			}
			return Immutable.JoinDictionaries(p, v)
		end,
		ServerLogAppendFilteredMessage = function(player, p)
			local v = {
				serverData = Immutable.Append(player.serverData, p.newMessage),
				serverDataFiltered = Immutable.Append(player.serverDataFiltered, p.newMessage),
			}
			return Immutable.JoinDictionaries(player, v)
		end,
		ClientLogSetData = function(p, p3)
			local v = {
				clientData = p3.newData,
				clientDataFiltered = p3.newDataFiltered,
			}
			return Immutable.JoinDictionaries(p, v)
		end,
		ServerLogSetData = function(player, p)
			local v = {
				serverData = p.newData,
				serverDataFiltered = p.newDataFiltered,
			}
			return Immutable.JoinDictionaries(player, v)
		end,
		ClientLogUpdateSearchFilter = function(p, p3)
			local v = {
				clientSearchTerm = p3.searchTerm,
				clientTypeFilters = Immutable.JoinDictionaries(p.clientTypeFilters, p3.filterTypes),
			}
			return Immutable.JoinDictionaries(p, v)
		end,
		ServerLogUpdateSearchFilter = function(player, p)
			local v = {
				serverSearchTerm = p.searchTerm,
				serverTypeFilters = Immutable.JoinDictionaries(player.serverTypeFilters, p.filterTypes),
			}
			return Immutable.JoinDictionaries(player, v)
		end,
	})(p, p2)
end