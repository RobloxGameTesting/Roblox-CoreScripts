local User = {}
local UserConnector = require(script.Parent.Parent.connectors.UserConnector)
local findUserById = UserConnector.findUserById
local findMe = UserConnector.findMe
User.default = {
	findUserById = function(_, userId: string)
		return findUserById(userId)
	end,
	findMe = function(_)
		return findMe()
	end,
}

return User