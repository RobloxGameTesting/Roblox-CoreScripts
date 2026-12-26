local Package = script.Parent.Parent

local Players = game:GetService("Players")

local AnalyticsService = require(Package.Analytics.AnalyticsService)
local Constants = require(Package.Constants)
local getLocalUserId = require(Package.Utils.getLocalUserId)
local setupFireEvent = require(Package.Analytics.setupFireEvent)

local result = setupFireEvent({
	analytics = AnalyticsService,
	infoForAllEvents = {
		isUnder13 = if Players.LocalPlayer then Players.LocalPlayer:GetUnder13() else nil,
		pid = tostring(game.PlaceId),
		source = Constants.AnalyticsSource,
		uid = getLocalUserId(Players),
	},
})

return result