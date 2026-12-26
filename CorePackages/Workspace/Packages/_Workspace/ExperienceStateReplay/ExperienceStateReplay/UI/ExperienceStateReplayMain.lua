local ExperienceStateReplayMain = {}

local dmctPlaybackClientApp = game:GetEngineFeature("DmctPlaybackClientApp")

local FFlagDmctVideoCapturePlaybackClientEnabled = require(script.Parent.Parent.Flags.FFlagDmctVideoCapturePlaybackClientEnabled)
local FFlagAnonymizeExperienceStatePlayback = require(script.Parent.Parent.Flags.FFlagAnonymizeExperienceStatePlayback)
local v = dmctPlaybackClientApp and FFlagDmctVideoCapturePlaybackClientEnabled

if not game:GetEngineFeature("RecordingServicePlaybackApiLua") then
	return ExperienceStateReplayMain
end

if not dmctPlaybackClientApp and game.PlaceId ~= 123012592984338 then
	return ExperienceStateReplayMain
end

local failureReason
if v and FFlagAnonymizeExperienceStatePlayback then
	local PlaybackAnonymizer = require(script.Parent.PlaybackAnonymizer)
	local success, result = pcall(PlaybackAnonymizer.start)
	if not success then
		warn("[VIDEOCAPTURE] failed reason=playback anonymizer failed to start: " .. tostring(result))
		return ExperienceStateReplayMain
	end
	failureReason = PlaybackAnonymizer.failureReason
end

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local parent = script.Parent
local PlaybackState = require(parent.PlaybackState)

ExperienceStateReplayMain.state = PlaybackState.new(false, false, false)

ExperienceStateReplayMain.screenGui = Instance.new("ScreenGui")
ExperienceStateReplayMain.screenGui.Parent = RobloxGui

local CreateControlBar = require(parent.CreateControlBar)
CreateControlBar.createControlBar(ExperienceStateReplayMain)

local CreateLoadingOverlay = require(parent.CreateLoadingOverlay)
CreateLoadingOverlay.createLoadingOverlay(ExperienceStateReplayMain)

local CreateButtonsTime = require(parent.CreateButtonsTime)
CreateButtonsTime.createButtonsTime(ExperienceStateReplayMain)

local CreateScrubber = require(parent.CreateScrubber)
CreateScrubber.createScrubber(ExperienceStateReplayMain)

local CreateHelpText = require(parent.CreateHelpText)
CreateHelpText.createHelpText(ExperienceStateReplayMain)

local ControlButtonsTime = require(parent.ControlButtonsTime)
ControlButtonsTime.setupControl(ExperienceStateReplayMain)

local ControlVisibility = require(parent.ControlVisibility)
ControlVisibility.setupControl(ExperienceStateReplayMain)

local LoadSlices = require(parent.LoadSlices)
if not dmctPlaybackClientApp then
	LoadSlices.experienceCallback(ExperienceStateReplayMain)
end

local ControlScrubber = require(parent.ControlScrubber)
ControlScrubber.setupControl(ExperienceStateReplayMain)

local ListenPlaybackStatusUpdated = require(parent.ListenPlaybackStatusUpdated)
ListenPlaybackStatusUpdated.setupListener(ExperienceStateReplayMain)

local CreateSpectatorCamera = require(parent.CreateSpectatorCamera)
CreateSpectatorCamera.createSpectatorCamera(ExperienceStateReplayMain)

if v then
	local GetFStringPlaybackGuid = require(parent.Parent.Flags.GetFStringPlaybackGuid)
	local VideoCapturePlaybackController = require(parent.VideoCapturePlaybackController)
	VideoCapturePlaybackController.start(ExperienceStateReplayMain, GetFStringPlaybackGuid(), {
		anonymizationFailure = failureReason,
	})
elseif dmctPlaybackClientApp then
	local ReplaySelector = require(parent.ReplaySelector)
	ReplaySelector.create(ExperienceStateReplayMain, function(p)
		LoadSlices.loadGUID(ExperienceStateReplayMain, p)
	end)
end

return ExperienceStateReplayMain