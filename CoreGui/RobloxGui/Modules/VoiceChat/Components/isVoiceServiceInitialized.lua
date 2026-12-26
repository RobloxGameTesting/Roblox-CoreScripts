local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local CorePackages = game:GetService("CorePackages")
local Promise = require(CorePackages.Packages.Promise)

local default = require(RobloxGui.Modules.VoiceChat.VoiceChatServiceManager).default

return function()
	return default:asyncInit()
end