local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local NetworkingSquads = require(SquadsCore.Http.NetworkingSquads)
local SquadPromptType = require(SquadsCore.Enums.SquadPromptType)

local Logger = require(parent.Loggers).Logger
local Promise = require(parent.Promise)

local logger = Logger.new(Logger, "SquadsCore")

return function(squadId: string, callback)
	return function(object)
		return object:dispatch(NetworkingSquads.ReinviteToSquad.API({ squadId = squadId })):catch(function(err)
			logger:warning(
				"Error reinviting parent channel participants to squad: {}",
				if err.StatusCode then err.StatusCode else -1
			)

			callback(object, {
				hideCancelButton = true,
				promptType = SquadPromptType.Error,
			})
			return Promise.reject(err)
		end)
	end
end