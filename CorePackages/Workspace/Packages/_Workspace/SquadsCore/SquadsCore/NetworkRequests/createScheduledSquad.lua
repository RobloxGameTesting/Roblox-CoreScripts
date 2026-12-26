local HttpService = game:GetService("HttpService")

local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local UrlBuilder = require(parent.UrlBuilder)
local t = require(parent.t)

local Logger = require(SquadsCore.Logger)
local ScheduledSquadModel = require(SquadsCore.Models.ScheduledSquadModel)
local serializeTable = require(SquadsCore.Utils.serializeTable)
local Types = require(SquadsCore.Types)

local urlBuilder = UrlBuilder.UrlBuilder
local UrlBase = UrlBuilder.UrlBase

local strictInterface = t.strictInterface({
	parentChannelId = t.string,
	title = t.string,
	startTime = t.string,
})

local url = urlBuilder.new({
	base = UrlBase.APIS,
	path = "group-up/v1/create-scheduled-group-up",
})()

local function createScheduledSquad(data, callback, callback2)
	assert(strictInterface(data))

	local internal = HttpService:RequestInternal({
		Body = HttpService:JSONEncode({
			parentChannelId = data.parentChannelId,
			title = data.title,
			startTime = data.startTime,
		}),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
		Method = "POST",
		Url = url,
	})

	return internal:Start(function(_, data)
		if data.StatusCode == 200 then
			local body = data.Body

			if callback then
				callback(ScheduledSquadModel.format(HttpService:JSONDecode(body)))
			end

			Logger:debug("Response: {}", serializeTable(body))
		else
			if callback2 then
				callback2(data.StatusCode)
			end

			Logger:error("Error creating scheduled squad: {}", data.StatusMessage)
		end

		return data
	end)
end

return createScheduledSquad