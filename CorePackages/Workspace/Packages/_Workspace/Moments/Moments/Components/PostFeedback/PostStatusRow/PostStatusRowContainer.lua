local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local PostStatusRowView = require(script.Parent.PostStatusRowView)
local usePostStatusRowViewModel = require(script.Parent.usePostStatusRowViewModel)

local function PostStatusRowContainer(p)
	local postStatusRowViewModel = usePostStatusRowViewModel(p)
	if postStatusRowViewModel == nil then
		return nil
	end
	return React.createElement(PostStatusRowView, postStatusRowViewModel)
end

return PostStatusRowContainer