local HttpService = game:GetService("HttpService")

local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local Promise = require(parent.Promise)
local Logger = require(ServerTriggeredModals.Logger)
local logResponseStatus = require(ServerTriggeredModals.logResponseStatus)
local logResponseLatency = require(ServerTriggeredModals.logResponseLatency)

local FFlagServerTriggeredModalsAccepts2xxImpressionResponses = require(ServerTriggeredModals.Flags.FFlagServerTriggeredModalsAccepts2xxImpressionResponses)

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "modals-api/v1/prompts/impression",
})

return function(promptType: string, promptId: string?)
	local url = urlBuilder()
	local body = HttpService:JSONEncode({ promptType = promptType, promptId = promptId })

	local internal = HttpService:RequestInternal({
		Url = url,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = body,
	})

	return Promise.new(function(resolve, reject)
		internal:Start(function(flag, p)
			local statusCode = p and p.StatusCode

			local v
			if FFlagServerTriggeredModalsAccepts2xxImpressionResponses then
				v = flag and statusCode ~= nil and statusCode >= 200 and statusCode < 300
			else
				v = flag and statusCode == 200
			end

			if not v then
				logResponseStatus("modals-api/v1/prompts/impression", statusCode)
				Logger:error(`Report Prompt Impression request error with status code: {statusCode}`)
				reject()
				return
			end

			local roundTripTime = p and p.Stats and p.Stats.RoundTripTime
			local scaledRoundTripTime = roundTripTime and roundTripTime * 1000
			if scaledRoundTripTime then
				logResponseLatency("modals-api/v1/prompts/impression", scaledRoundTripTime, statusCode)
			end
			resolve()
		end)
	end)
end