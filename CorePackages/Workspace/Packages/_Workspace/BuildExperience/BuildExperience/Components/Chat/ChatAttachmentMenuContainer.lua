local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local ChatAttachmentMenuView = require(script.Parent.ChatAttachmentMenuView)
local useChatAttachmentMenuViewModel = require(script.Parent.useChatAttachmentMenuViewModel)

local function ChatAttachmentMenuContainer(p)
	local chatAttachmentMenuViewModel = useChatAttachmentMenuViewModel(p)
	return React.createElement(ChatAttachmentMenuView, chatAttachmentMenuViewModel)
end

return ChatAttachmentMenuContainer