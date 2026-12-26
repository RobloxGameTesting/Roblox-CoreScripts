local TextChatService = game:GetService("TextChatService")

local Package = script.Parent.Parent
local React = require(Package.React)
local useEventConnection = require(Package.ReactUtils).useEventConnection

local FFlagChatTranslationReadsUserGameSettings = require(Package.SharedFlags).FFlagChatTranslationReadsUserGameSettings

local v = if FFlagChatTranslationReadsUserGameSettings then UserSettings().GameSettings else TextChatService

local function readAvailable() -- 1 equivalent call inferred from this helper
	return v.ChatTranslationEnabled and v.ChatTranslationToggleEnabled
end

local function useTranslationToggleAvailable()
	local state, setState = React.useState(readAvailable)

	useEventConnection(v.Changed, function(kind: string)
		if kind == "ChatTranslationEnabled" or kind == "ChatTranslationToggleEnabled" then
			setState(readAvailable()) -- inferred equivalent call
		end
	end)

	return state
end

return useTranslationToggleAvailable