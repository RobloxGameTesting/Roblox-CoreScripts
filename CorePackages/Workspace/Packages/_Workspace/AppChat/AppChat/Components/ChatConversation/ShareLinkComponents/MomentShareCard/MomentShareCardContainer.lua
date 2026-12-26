local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local MomentShareCardView = require(script.Parent.MomentShareCardView)
local useMomentShareCardViewModel = require(script.Parent.useMomentShareCardViewModel)

local function MomentShareCardContainer(p)
	local momentShareCardViewModel = useMomentShareCardViewModel(p)
	return React.createElement(MomentShareCardView, momentShareCardViewModel)
end

return MomentShareCardContainer