local CorePackages = game:GetService("CorePackages")
local Enums = require(CorePackages.Workspace.Packages.CallProtocol).Enums

local FacialAnimationStreamingDecisions = {}

function FacialAnimationStreamingDecisions.isStreamingEligible(object, p): boolean
	local isEnabled = object:IsEnabled(p, Enum.AvatarChatServiceFeature.UserAudioEligible)
		or object:IsEnabled(p, Enum.AvatarChatServiceFeature.UserVideoEligible)
	return if isEnabled and object:IsPlaceEnabled() then true else false
end

function FacialAnimationStreamingDecisions.getTrackerErrorPrompt(trackerError, data)
	if trackerError == Enum.TrackerError.VideoNoPermission then
		return data.VideoNoPermission
	elseif trackerError == Enum.TrackerError.VideoUnsupported then
		return data.VideoUnsupported
	elseif trackerError == Enum.TrackerError.UnsupportedDevice then
		return data.UnsupportedDevice
	end
	return data.NotAvailable
end

function FacialAnimationStreamingDecisions.shouldEnableAudioAnimation(
	flag: boolean,
	flag2: boolean,
	flag3: boolean
): boolean
	if flag3 then
		return flag and flag2
	end
	return flag
end

function FacialAnimationStreamingDecisions.getInitialVideoEnabled(p)
	if p.status ~= Enums.CallStatus.Idle.rawValue() and p.status ~= Enums.CallStatus.Ringing.rawValue() then
		return p.camEnabled
	end
	return false
end

return FacialAnimationStreamingDecisions