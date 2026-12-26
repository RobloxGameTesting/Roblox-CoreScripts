local VoiceChat = script:FindFirstAncestor("VoiceChat")
local PostRecordUserSeenModal = require(VoiceChat.AgeVerificationOverlay.PostRecordUserSeenModal)
local parent = VoiceChat.Parent
local Promise = require(parent.Promise)
local PerformFetch = require(parent.Http).PerformFetch

local ApiPostRecordUserSeenModal = {}

ApiPostRecordUserSeenModal.KeyMapper = "luaapp.recorduserseenmodalupsell"

function ApiPostRecordUserSeenModal.Fetch(p)
	return PerformFetch.Single("luaapp.recorduserseenmodalupsell", function(_)
		return PostRecordUserSeenModal(p):andThen(function(p)
			local responseBody = p.responseBody
			return if responseBody ~= nil and p.responseCode == 200 then Promise.resolve() else Promise.reject()
		end)
	end)
end

function ApiPostRecordUserSeenModal.GetFetchingStatus(p)
	return PerformFetch.GetStatus(p, "luaapp.recorduserseenmodalupsell")
end

return ApiPostRecordUserSeenModal