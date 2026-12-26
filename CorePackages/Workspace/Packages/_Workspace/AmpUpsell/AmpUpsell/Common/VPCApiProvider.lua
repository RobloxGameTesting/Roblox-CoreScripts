local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local HttpService = game:GetService("HttpService")
local VPCRequestTypeEnum = require(AmpUpsell.Common.Enums).VPCRequestTypeEnum

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "child-requests-api/v1/send-request-to-new-parent",
})

local urlBuilder2 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "child-requests-api/v1/send-request-to-all-parents",
})

local urlBuilder3 = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "user-settings-api/v1/account-insights/parent-emails",
})

local function sendRequestToNewParent(callback, email: string, list, requestDetails, kind: string?)
	local result = urlBuilder()
	local postBody = HttpService:JSONEncode({
		email = email,
		requestType = list == nil and VPCRequestTypeEnum.LinkToChild or list[1],
		requestDetails = requestDetails,
		analyticsSessionId = if kind ~= "" then kind else nil,
	})

	return callback(result, "POST", {
		postBody = postBody,
		headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}):andThen(function(p)
		return {
			sessionId = p.responseBody.sessionId,
			lockedUntil = p.responseBody.lockedUntil,
		}
	end)
		:catch(function(err)
			local _, result = pcall(function()
				return HttpService:JSONDecode(err.Body)
			end)
			error({
				code = result.code,
				message = result.message,
			})
		end)
end

local function sendRequestToAllParents(callback, requestTypes, requestDetails, kind: string?)
	local result = urlBuilder2()
	local postBody = HttpService:JSONEncode({
		requestType = requestTypes[1],

		requestDetails = requestDetails,
		analyticsSessionId = if kind ~= "" then kind else nil,
	})
	return callback(result, "POST", {
		postBody = postBody,
		headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}):andThen(function(p)
		return {
			sessionId = p.responseBody.sessionId,
			lockedUntil = p.responseBody.lockedUntil,
		}
	end)
		:catch(function(err)
			local _, result = pcall(function()
				return HttpService:JSONDecode(err.Body)
			end)
			error({
				code = result.code,
				message = result.message,
			})
		end)
end

local function getLinkedParentEmails(callback)
	local result = urlBuilder3()
	return callback(result, "GET", {
		headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}):andThen(function(p)
		return { parentEmails = p.responseBody.parentEmails }
	end)
		:catch(function(_)
			error({})
		end)
end

return {
	sendRequestToNewParent = sendRequestToNewParent,
	sendRequestToAllParents = sendRequestToAllParents,
	getLinkedParentEmails = getLinkedParentEmails,
}