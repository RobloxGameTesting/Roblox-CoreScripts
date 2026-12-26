local parent = script:FindFirstAncestor("ExpChat").Parent
local Rodux = require(parent.Rodux)
local SharedFlags = require(parent.SharedFlags)

local FFlagExpChatDictation = SharedFlags.FFlagExpChatDictation

return Rodux.makeActionCreator(
	script.Name,
	function(text: string, channelNameOverride: string, metadata: string?, flag: boolean?, postProcessMessage)
		return {
			text = text,
			channelNameOverride = channelNameOverride,
			metadata = metadata,
			isError = if FFlagExpChatDictation then flag else nil,
			postProcessMessage = postProcessMessage,
		}
	end
)