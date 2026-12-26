local VoiceChat = script:FindFirstAncestor("VoiceChat")
local GetVoiceChatOptInStatus = require(VoiceChat.OptInStatus.GetVoiceChatOptInStatus)
local SetVoiceChatOptInStatus = require(VoiceChat.OptInStatus.SetVoiceChatOptInStatus)
local parent = VoiceChat.Parent
local Promise = require(parent.Promise)
local PerformFetch = require(parent.Http).PerformFetch

local Logging = require(parent.AppCommonLib).Logging

local ApiFetchVoiceChatOptInStatus = {}

ApiFetchVoiceChatOptInStatus.KeyMapper = "luaapp.voicechatoptinstatus"

function ApiFetchVoiceChatOptInStatus.Fetch(p)
	return PerformFetch.Single("luaapp.voicechatoptinstatus", function(object)
		return GetVoiceChatOptInStatus(p):andThen(function(p)
			local responseBody = p.responseBody
			if responseBody ~= nil and responseBody.isUserOptIn ~= nil then
				object:dispatch(SetVoiceChatOptInStatus(responseBody.isUserOptIn))
				return Promise.resolve(p)
			end
			Logging.warn("Response from GetVoiceChatOptInStatus is malformed!")
			return Promise.reject({ HttpError = Enum.HttpError.OK })
		end)
	end)
end

function ApiFetchVoiceChatOptInStatus.GetFetchingStatus(p)
	return PerformFetch.GetStatus(p, "luaapp.voicechatoptinstatus")
end

return ApiFetchVoiceChatOptInStatus