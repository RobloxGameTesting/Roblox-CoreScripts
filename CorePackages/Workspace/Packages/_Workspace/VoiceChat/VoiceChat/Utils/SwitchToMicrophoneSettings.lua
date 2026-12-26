local VoiceChat = script:FindFirstAncestor("VoiceChat")

local dependencies = require(VoiceChat.dependencies)

local Promise = dependencies.Promise
local default = dependencies.LinkingProtocol.LinkingProtocol.default
local settingsRoute = dependencies.LinkingProtocol.Enums.SettingsRoute

return function()
	return Promise.new(function(resolve, reject)
		default:switchToSettingsApp(settingsRoute.Microphone)
			:andThen(function()
				resolve()
			end)
			:catch(function()
				reject()
			end)
	end)
end