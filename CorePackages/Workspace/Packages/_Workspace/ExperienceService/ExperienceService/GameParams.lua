local GameProtocolTypes = require(script.Parent.GameProtocolTypes)

local GameParams = {}

function GameParams.new()
	return { referralPage = "LuaChat" }
end

function GameParams.fromPlaceId(placeId, isTeamTest: boolean?)
	local gameParams = GameParams.new()

	gameParams.placeId = placeId
	gameParams.isTeamTest = isTeamTest

	return gameParams
end

function GameParams.fromUserId(userId, placeId)
	local gameParams = GameParams.new()
	gameParams.userId = userId
	gameParams.placeId = placeId
	return gameParams
end

function GameParams.fromPlaceInstance(placeId, gameInstanceId: string)
	local gameParams = GameParams.new()

	gameParams.placeId = placeId
	gameParams.gameInstanceId = gameInstanceId

	return gameParams
end

function GameParams.fromConversationId(placeId, conversationId: string)
	local gameParams = GameParams.new()

	gameParams.placeId = placeId
	gameParams.conversationId = conversationId

	return gameParams
end

function GameParams.fromParams(gameParams)
	local gameParams2 = GameParams.new()

	for k, gameParam in pairs(gameParams) do
		gameParams2[k] = gameParam
	end

	return gameParams2
end

return GameParams