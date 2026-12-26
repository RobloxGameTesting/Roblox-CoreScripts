local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local PostStatusBadgeView = require(script.Parent.PostStatusBadgeView)
local usePostStatusBadgeViewModel = require(script.Parent.usePostStatusBadgeViewModel)

local function PostStatusBadgeContainer(p)
	local postStatusBadgeViewModel = usePostStatusBadgeViewModel(p)
	if postStatusBadgeViewModel == nil then
		return nil
	end
	return React.createElement(PostStatusBadgeView, postStatusBadgeViewModel)
end

return PostStatusBadgeContainer