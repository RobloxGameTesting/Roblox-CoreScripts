local BuildExperience = script:FindFirstAncestor("BuildExperience")

local parent = BuildExperience.Parent

local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local ChatSheetView = require(script.Parent.ChatSheetView)
local useChatSheetViewModel = require(script.Parent.useChatSheetViewModel)

local function ChatSheet(p)
	local chatSheetViewModel = useChatSheetViewModel(p)
	return React.createElement(ChatSheetView, chatSheetViewModel)
end

return ChatSheet