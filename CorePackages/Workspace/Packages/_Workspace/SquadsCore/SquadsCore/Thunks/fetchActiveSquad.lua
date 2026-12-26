local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local NetworkingSquads = require(SquadsCore.Http.NetworkingSquads)

local Logger = require(parent.Loggers).Logger
local Promise = require(parent.Promise)

local logger = Logger.new(Logger, "SquadsCore")

return function()
	return function(object)
		return object:dispatch(NetworkingSquads.GetSquadActive.API({})):catch(function(err)
			logger:warning("Error fetching active squad: {}", if err.StatusCode then err.StatusCode else -1)
			return Promise.reject(err)
		end)
	end
end