local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local HttpRequest = require(parent.HttpRequest)
local Url = require(parent.Http).Url

local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local config = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.RequestInternal,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("GetRewardMetadataHttpRetryCount", 4) else nil,
})

local Promise = require(parent.Promise)
return function()
	if game.GameId == nil or game.GameId == 0 then
		return Promise.reject("GameId is nil or 0")
	end
	local queryString = Url:makeQueryString({ UniverseId = game.GameId })
	local text = string.format("%sreferral-reward-metadata/v1/get-reward-metadata?%s", Url.APIS_URL, queryString)
	return config(text, "GET")
end