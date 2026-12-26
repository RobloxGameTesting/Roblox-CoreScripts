local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local BugReporterService
if game:GetEngineFeature("BugReporterProtocol") then
	BugReporterService = game:GetService("BugReporterService")
end

local GuiService = game:GetService("GuiService")
local LogReporterService = game:GetService("LogReporterService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SafetyService = game:GetService("SafetyService")
local UserInputService = game:GetService("UserInputService")
local VoiceChatService = game:GetService("VoiceChatService")

local LoggingProtocol = require(parent.LoggingProtocol)
local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol
local HttpRequest = require(parent.HttpRequest)
local makeBugReporterLogger = require(script.Parent.analytics.makeBugReporterLogger)

local function getPlaceId()
	return game.PlaceId
end

local networking = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.RequestInternal,
	maxRetryCount = if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("BugReportingHttpRetryCount", 4) else nil,
})

return {
	bugReporterService = BugReporterService,
	guiService = GuiService,
	loggingProtocol = LoggingProtocol.default,
	logReporterService = LogReporterService,
	runService = RunService,
	safetyService = SafetyService,
	userInputService = UserInputService,
	voiceChatService = VoiceChatService,
	systemInfoProtocol = SystemInfoProtocol.default,
	localPlayer = Players.LocalPlayer,
	getPlaceId = getPlaceId,
	networking = networking,
	makeLogger = makeBugReporterLogger,
}