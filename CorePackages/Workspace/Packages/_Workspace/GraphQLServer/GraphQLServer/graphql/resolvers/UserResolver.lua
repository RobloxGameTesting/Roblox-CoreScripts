local UserResolver = {}
local UserConnector = require(script.Parent.Parent.connectors.UserConnector)
local findUserById = UserConnector.findUserById
local findMe = UserConnector.findMe
UserResolver.default = {
	User = {
		__resolveType = function(): string
			return "Player"
		end,
	},
	Query = {
		me = function(_, _, p)
			return findMe(p.fetchImpl)
		end,
		user = function(_, userId, p)
			local id = userId.id
			return findUserById(id, p.fetchImpl)
		end,
	},
}

return UserResolver