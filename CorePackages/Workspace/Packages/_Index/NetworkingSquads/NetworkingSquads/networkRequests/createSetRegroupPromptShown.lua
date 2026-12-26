local SQUAD_URL = require(script.Parent.Parent.SQUAD_URL)
local networkingSquadTypes = require(script.Parent.Parent.networkingSquadTypes)

return function(p)
	local roduxNetworking = p.roduxNetworking

	local post = roduxNetworking.POST("SetRegroupPromptShown", function(callback, p)
		return callback(SQUAD_URL):path("group-up"):path("v1"):path("set-regroup-prompt-shown"):body({
			groupUpId = p.groupUpId,
		})
	end)

	return post
end