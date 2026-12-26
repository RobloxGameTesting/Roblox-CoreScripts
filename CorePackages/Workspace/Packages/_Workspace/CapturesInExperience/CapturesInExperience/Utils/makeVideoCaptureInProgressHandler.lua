local Package = script.Parent.Parent
local parent = Package.Parent

local default = require(parent.VoiceChatCore).CoreVoiceManager.default
local default2 = require(parent.VoiceChat).GlobalVoiceManager.default

local EventNames = require(Package.Analytics.EventNames)
local VideoCaptureStarted = require(Package.Actions.VideoCaptureStarted)
local VideoCaptureStopped = require(Package.Actions.VideoCaptureStopped)
local Types = require(Package.Types)

local CaptureTriggerType = require(Package.Enums.CaptureTriggerType)
local Constants = require(Package.Constants)

local GetFFlagEnableVoiceChatMuteForVideoCaptures = require(parent.SharedFlags).GetFFlagEnableVoiceChatMuteForVideoCaptures

local GetFFlagEnableCrossExperienceVoiceCaptureMute = require(parent.SharedFlags).GetFFlagEnableCrossExperienceVoiceCaptureMute

local function maybeMuteVoiceChat(flag: boolean)
	if game:GetEngineFeature("ReenableMomentsVoice") then
		return
	end
	if GetFFlagEnableCrossExperienceVoiceCaptureMute() then
		if flag then
			default2:MuteAll("Capture")
		else
			default2:UnmuteAll("Capture")
		end
	end
	if default:UserVoiceEnabled() and default:IsInitialized() then
		if not GetFFlagEnableCrossExperienceVoiceCaptureMute() then
			default:MuteAll(flag, "Capture")
		end
		if GetFFlagEnableVoiceChatMuteForVideoCaptures then
			if flag then
				default:RequestHidePublicVoiceUI()
			else
				default:RequestShowPublicVoiceUI()
			end
		end
	end
end

local function makeVideoCaptureInProgressHandler(object, _, callback)
	local function videoCaptureInProgressHandler(flag: boolean, triggerType)
		local state = object:getState()
		local status = state[Constants.RoduxKey].IsVideoCaptureActive.status

		if flag and not status then
			object:dispatch(VideoCaptureStarted(triggerType))

			if triggerType == CaptureTriggerType.UserCapture or triggerType == CaptureTriggerType.DeveloperCapture then
				maybeMuteVoiceChat(true)
			end

			if triggerType == CaptureTriggerType.DeveloperCapture then
				callback(EventNames.CapturesVideoCaptureDevApiStarted)
			end

			callback(EventNames.CapturesVideoCaptureStarted, { triggerType = triggerType })
		elseif not flag and status then
			object:dispatch(VideoCaptureStopped(triggerType))

			if triggerType == CaptureTriggerType.UserCapture or triggerType == CaptureTriggerType.DeveloperCapture then
				maybeMuteVoiceChat(false)
			end

			if triggerType == CaptureTriggerType.DeveloperCapture then
				callback(EventNames.CapturesVideoCaptureDevApiEnded)
			end

			callback(EventNames.CapturesVideoCaptureStopped, { triggerType = triggerType })
		end
	end

	return videoCaptureInProgressHandler
end

return makeVideoCaptureInProgressHandler