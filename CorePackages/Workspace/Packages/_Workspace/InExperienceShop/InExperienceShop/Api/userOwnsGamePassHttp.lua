local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url
local Errors = require(script.Parent.Errors)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)

local text = Url.APIS_URL .. "game-passes/v1/game-passes:batchGetOwnership"

local function userOwnsGamePassHttp(gamePassId: number)
	return Promise.new(function(resolve, reject)
		task.spawn(function()
			local localPlayer = Players.LocalPlayer
			if localPlayer == nil then
				reject((Errors.engineError("userOwnsGamePassHttp: no LocalPlayer")))
				return
			end

			local userId = localPlayer.UserId
			local value = {
				ownershipIdentifiers = {
					{
						userId = userId,
						gamePassId = gamePassId,
					},
				},
			}

			ShopDebugLogger.logLazy(function()
				return "userOwnsGamePassHttp: POST gamePassId=" .. gamePassId .. " userId=" .. userId
			end)
			local result = ShopDebugLogger.startTimer()

			local success, result2 = pcall(function()
				return HttpRbxApiService:PostAsyncFullUrl(text, HttpService:JSONEncode(value))
			end)
			if not success then
				ShopDebugLogger.logElapsed("userOwnsGamePassHttp: HTTP error", result)
				ShopDebugLogger.logLazy(function()
					return "userOwnsGamePassHttp: HTTP error detail=" .. tostring(result2)
				end)
				reject((Errors.networkError("userOwnsGamePassHttp: HTTP request failed", result2)))
				return
			end

			ShopDebugLogger.logElapsed("userOwnsGamePassHttp: HTTP response received", result)

			local success2, result3 = pcall(function()
				return HttpService:JSONDecode(result2)
			end)
			if not success2 then
				ShopDebugLogger.logLazy(function()
					return "userOwnsGamePassHttp: JSON parse error=" .. tostring(result3)
				end)
				reject(
					(Errors.parseError("userOwnsGamePassHttp: response body is not valid JSON", result3))
				)
				return
			end

			if typeof(result3) ~= "table" or typeof(result3.ownershipIdentifiers) ~= "table" then
				ShopDebugLogger.log("userOwnsGamePassHttp: schema error, missing ownershipIdentifiers")
				reject(
					(Errors.schemaError(
						"userOwnsGamePassHttp: malformed response, expected { ownershipIdentifiers = ... }",
						result3
					))
				)
				return
			end

			for _, ownershipIdentifier in result3.ownershipIdentifiers do
				if
					typeof(ownershipIdentifier) == "table"
					and ownershipIdentifier.userId == userId
					and ownershipIdentifier.gamePassId == gamePassId
				then
					ShopDebugLogger.logLazy(function()
						return "userOwnsGamePassHttp: owns=true gamePassId=" .. gamePassId
					end)
					resolve(true)
					return
				end
			end

			ShopDebugLogger.logLazy(function()
				return "userOwnsGamePassHttp: owns=false gamePassId=" .. gamePassId
			end)
			resolve(false)
		end)
	end)
end

return userOwnsGamePassHttp