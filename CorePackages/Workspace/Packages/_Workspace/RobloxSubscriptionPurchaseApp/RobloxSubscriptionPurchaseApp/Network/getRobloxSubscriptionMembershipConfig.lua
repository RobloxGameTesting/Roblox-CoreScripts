local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Players = game:GetService("Players")

local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local HttpRequest = require(script.Parent.HttpRequest)
local types = require(RobloxSubscriptionPurchaseApp.types)

local flattenMapValue

local function parseEvaluationValue(data)
	if type(data) ~= "table" then
		return nil
	end

	if data.boolValue ~= nil then
		return data.boolValue
	elseif data.stringValue ~= nil then
		return data.stringValue
	elseif data.doubleValue ~= nil then
		return data.doubleValue
	elseif data.int64Value ~= nil then
		return tonumber(data.int64Value) or data.int64Value
	elseif data.mapValue ~= nil then
		return flattenMapValue(data.mapValue)
	end

	return data
end

function flattenMapValue(mapValue)
	if type(mapValue) ~= "table" then
		return nil
	end
	local entries = mapValue.entries
	if entries == nil then
		return {}
	end
	if type(entries) ~= "table" then
		return nil
	end

	local evaluationValues = {}
	for _, entry in entries do
		if type(entry) ~= "table" then
			return nil
		end

		local evaluationValue = parseEvaluationValue(entry.key)
		if type(evaluationValue) ~= "string" then
			return nil
		end
		local evaluationValue2 = parseEvaluationValue(entry.value)

		if evaluationValue2 == nil then
			return nil
		end
		evaluationValues[evaluationValue] = evaluationValue2
	end
	return evaluationValues
end

local function findMembershipResult(p)
	if type(p) ~= "table" then
		return nil
	end
	local evaluationResponses = p.evaluationResponses
	if type(evaluationResponses) ~= "table" then
		return nil
	end
	for _, evaluationResponse in evaluationResponses do
		if type(evaluationResponse) == "table" then
			local request = evaluationResponse.request

			if
				type(request) == "table"
				and request.fullFeatureName == "subscriptions/PlusSubscription.RobloxSubscriptionMembership"
			then
				return evaluationResponse.result
			end
		end
	end
	return nil
end

local function getRobloxSubscriptionMembershipConfig()
	local localPlayer = Players.LocalPlayer
	if localPlayer == nil then
		return Promise.resolve(nil)
	end

	local httpRequest = HttpRequest.new()

	return httpRequest:post(Url.APIS_URL .. "access-management/v2/feature-evaluation", {
		{
			userId = localPlayer.UserId,
			featureName = "RobloxSubscriptionMembership",
			namespace = "subscriptions/PlusSubscription",
		},
	}):andThen(function(p)
		local membershipResult = findMembershipResult(p)
		if type(membershipResult) ~= "table" then
			return nil
		end

		if membershipResult.errorValue ~= nil then
			return nil
		end
		return flattenMapValue(membershipResult.mapValue)
	end)
		:catch(function()
			return Promise.resolve(nil)
		end)
end

return getRobloxSubscriptionMembershipConfig