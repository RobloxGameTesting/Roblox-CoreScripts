local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent
local React = require(parent.React)

local JoinCardBannerVideoView = require(script.Parent.JoinCardBannerVideoView)
local useJoinCardBannerVideoViewModel = require(script.Parent.useJoinCardBannerVideoViewModel)

local function JoinCardBannerVideoContainer(p)
	local joinCardBannerVideoViewModel = useJoinCardBannerVideoViewModel(p)
	return React.createElement(JoinCardBannerVideoView, joinCardBannerVideoViewModel)
end

return JoinCardBannerVideoContainer