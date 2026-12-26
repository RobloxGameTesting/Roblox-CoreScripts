local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local default = require(CorePackages.Workspace.Packages.LoggingProtocol).default
local MockableProxyServices = require(CorePackages.Workspace.Packages.MockableProxyServices)

local FFlagFacialAnimationStreamingUseExtractedModules = require(RobloxGui.Modules.Flags.FFlagFacialAnimationStreamingUseExtractedModules)

local players = if FFlagFacialAnimationStreamingUseExtractedModules
	then MockableProxyServices.Players
	else game:GetService("Players")

local rbxAnalyticsService = if FFlagFacialAnimationStreamingUseExtractedModules
	then MockableProxyServices.RbxAnalyticsService
	else game:GetService("RbxAnalyticsService")

local faceAnimatorService = if FFlagFacialAnimationStreamingUseExtractedModules
	then MockableProxyServices.FaceAnimatorService
	else game:GetService("FaceAnimatorService")

local GetFIntFacialAnimationStreamingHeartbeatStatsIntervalSec = require(RobloxGui.Modules.Flags.GetFIntFacialAnimationStreamingHeartbeatStatsIntervalSec)

local rbxAnalyticsServiceExposePlaySessionId = game:GetEngineFeature("RbxAnalyticsServiceExposePlaySessionId")

local AvatarChatHeartbeatStats = require(script.Parent.RobloxTelemetryConfigs.AvatarChatHeartbeatStats)

local FacialAnimationStreamingHeartbeatStats = {}

local running = false

local keys = {
	None = 0,
	AudioOnly = 1,
	VideoOnly = 2,
	AudioVideo = 3,
}
local trackingMode = keys.None
local dict = {}
local startTime

local connections = ({})

local _ = {
	VideoAnimationEnabled = "videoAnimationEnabled",
	AudioAnimationEnabled = "audioAnimationEnabled",
}

local function updateTrackingTimes() -- 2 equivalent calls inferred from this helper
	local now = os.clock()

	if startTime then
		local elapsed = now - startTime
		dict[trackingMode] += elapsed
	end
	startTime = now
end

local function reportHeartbeat()
	local state = {
		pid = tostring(game.PlaceId),
		sessionid = rbxAnalyticsService:GetSessionId(),
		userid = tostring(players.LocalPlayer.UserId),
		universeid = tostring(game.GameId),
	}

	if rbxAnalyticsServiceExposePlaySessionId then
		state.playSessionId = rbxAnalyticsService:GetPlaySessionId()
	end

	state.trackingMode = trackingMode
	updateTrackingTimes() -- inferred equivalent call

	for k, v in dict do
		state[tostring(k)] = v
		dict[k] = 0
	end

	default:logRobloxTelemetryEvent(AvatarChatHeartbeatStats, nil, state)
end

local function startHeartbeat() -- 1 equivalent call inferred from this helper
	local fIntFacialAnimationStreamingHeartbeatStatsIntervalSec = GetFIntFacialAnimationStreamingHeartbeatStatsIntervalSec()
	if fIntFacialAnimationStreamingHeartbeatStatsIntervalSec > 0 and not running then
		running = true
		task.spawn(function()
			while running do
				reportHeartbeat()
				task.wait(fIntFacialAnimationStreamingHeartbeatStatsIntervalSec)
			end
			running = false
		end)
	end
end

local function updateTrackingMode() -- 3 equivalent calls inferred from this helper
	updateTrackingTimes() -- inferred equivalent call

	if faceAnimatorService.VideoAnimationEnabled and faceAnimatorService.AudioAnimationEnabled then
		trackingMode = keys.AudioVideo
	elseif faceAnimatorService.VideoAnimationEnabled then
		trackingMode = keys.VideoOnly
	elseif faceAnimatorService.AudioAnimationEnabled then
		trackingMode = keys.AudioOnly
	else
		trackingMode = keys.None
	end
end

function FacialAnimationStreamingHeartbeatStats.Initialize()
	if GetFIntFacialAnimationStreamingHeartbeatStatsIntervalSec() <= 0 then
		return
	end

	for _, key in keys do
		dict[key] = 0
	end

	connections.videoAnimationEnabled = faceAnimatorService:GetPropertyChangedSignal("VideoAnimationEnabled")
		:Connect(function()
			updateTrackingMode() -- inferred equivalent call
		end)

	connections.audioAnimationEnabled = faceAnimatorService:GetPropertyChangedSignal("AudioAnimationEnabled")
		:Connect(function()
			updateTrackingMode() -- inferred equivalent call
		end)

	updateTrackingMode() -- inferred equivalent call
	startHeartbeat() -- inferred equivalent call
end

function FacialAnimationStreamingHeartbeatStats.Cleanup()
	if GetFIntFacialAnimationStreamingHeartbeatStatsIntervalSec() <= 0 then
		return
	end

	for _, connection in pairs(connections) do
		if connection then
			connection:Disconnect()
		end
	end

	table.clear(connections)

	running = false
end

return FacialAnimationStreamingHeartbeatStats