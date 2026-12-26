local HttpService = game:GetService("HttpService")

local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local Logger = require(ServerTriggeredModals.Logger)
local logResponseStatus = require(ServerTriggeredModals.logResponseStatus)
local logResponseLatency = require(ServerTriggeredModals.logResponseLatency)

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "modals-api/v1/impression",
})

return function(callback, modalId: string, modalType: string)
	if not callback then
		Logger:error("Missing networking implementation")
		return
	end

	local success, result = pcall(function()
		local result = urlBuilder()
		local postBody = HttpService:JSONEncode({ modalId = modalId, modalType = modalType })
		return callback(result, "POST", { postBody = postBody })
	end)
	if not success then
		Logger:error(`Report impression request failed to start: {result}`)
		return
	end

	result:andThen(function(p)
		local responseCode = p and p.responseCode or nil
		logResponseLatency("modals-api/v1/impression", p.responseTimeMs, responseCode)
		if responseCode ~= nil and responseCode ~= 200 then
			Logger:error(`Unexpected responseCode when reporting impression: {responseCode}`)
		end
	end)
		:catch(function(err)
			logResponseStatus("modals-api/v1/impression", err.StatusCode)
			Logger:error(`Report Impression request error: {err}`)
		end)
end