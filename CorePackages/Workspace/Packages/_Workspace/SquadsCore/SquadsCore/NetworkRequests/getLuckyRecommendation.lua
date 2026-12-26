local HttpService = game:GetService("HttpService")

local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local UrlBuilder = require(parent.UrlBuilder)

local Logger = require(SquadsCore.Logger)
local serializeTable = require(SquadsCore.Utils.serializeTable)
local SquadLuckyRecommendationError = require(SquadsCore.Enums.SquadLuckyRecommendationError)
local Types = require(SquadsCore.Types)

local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local function getLuckyRecommendation(pickRequestId: string, callback, callback2)
	local url = urlBuilder.new({
		base = UrlBase.APIS,
		path = "group-up/v1/get-lucky-recommendation",
		query = { pickRequestId = pickRequestId },
	})()

	local internal = HttpService:RequestInternal({
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
		Method = "GET",
		Url = url,
	})

	local flag = false

	internal:Start(function(_, data)
		if flag then
			return
		end

		if data ~= nil and data.StatusCode == 200 then
			local decoded = HttpService:JSONDecode(data.Body)
			local recommendations = decoded.recommendations
			local recommendation = if recommendations then recommendations[1] else nil

			Logger:debug("Response: {}", serializeTable(data.Body))

			if recommendation == nil then
				if callback2 then
					callback2(SquadLuckyRecommendationError.NoRecommendations)
				end
			elseif callback then
				callback({
					universeId = recommendation.universeId,
					rootPlaceId = recommendation.rootPlaceId,
					universeName = recommendation.universeName,
				})
			end
		else
			local statusCode = if data ~= nil then data.StatusCode else nil
			if callback2 then
				callback2(
					if statusCode == 404 then SquadLuckyRecommendationError.NoRecommendations else SquadLuckyRecommendationError.Failed
				)
			end

			Logger:error(
				"Error getting lucky recommendation: {}",
				if data ~= nil then data.StatusMessage else "request aborted"
			)
		end
	end)

	return function()
		flag = true
		internal:Cancel()
	end
end

return getLuckyRecommendation