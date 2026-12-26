local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)

local ChatCaptureGalleryView = require(script.Parent.ChatCaptureGalleryView)
local useChatCaptureGalleryViewModel = require(script.Parent.useChatCaptureGalleryViewModel)

local function ChatCaptureGalleryContainer(p)
	local chatCaptureGalleryViewModel = useChatCaptureGalleryViewModel(p)
	return React.createElement(ChatCaptureGalleryView, chatCaptureGalleryViewModel)
end

return ChatCaptureGalleryContainer