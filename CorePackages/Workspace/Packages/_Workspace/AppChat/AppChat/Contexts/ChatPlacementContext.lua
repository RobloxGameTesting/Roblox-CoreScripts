local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)

local enum = {
	Unknown = "Unknown",
	ConnectTab = "ConnectTab",
	ChatTab = "ChatTab",
	InExperienceDefault = "InExperienceDefault",
	InExperienceFriendsTab = "InExperienceFriendsTab",
}

local context = React.createContext({ chatPlacement = enum.Unknown })

local provider = context.Provider
local consumer = context.Consumer

return {
	Provider = provider,
	Consumer = consumer,
	Context = context,
	Enum = enum,
	useChatPlacementContext = function()
		return React.useContext(context)
	end,
	withChatPlacementContext = function(callback)
		return React.createElement(consumer, {
			render = function(p)
				return callback(p)
			end,
		})
	end,
	isPlacementInExperience = function(p): boolean
		if p == enum.InExperienceFriendsTab then
			return true
		end
		return p == enum.InExperienceDefault
	end,
}