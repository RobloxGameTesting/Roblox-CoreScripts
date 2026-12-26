local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")

local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local Constants = require(CorePackages.Workspace.Packages.VoiceChat).Constants
local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default
local analytics = require(RobloxGui.Modules.SelfView.Analytics).new()

return function(p, p2, p3: string?)
	local localPlayer = Players.LocalPlayer
	if localPlayer then
		if p == tostring(localPlayer.UserId) then
			if p2 == Constants.VOICE_STATE.ERROR then
				default:RejoinPreviousChannel()
			elseif p2 == Constants.VOICE_STATE.CONNECTING then
				default:ShowVoiceChatLoadingMessage()
			else
				analytics:setLastCtx("bubbleChatToggle")
				default:ToggleMic(p3)
			end
		else
			default:ToggleMutePlayer(tonumber(p), p3)
		end
	end
end