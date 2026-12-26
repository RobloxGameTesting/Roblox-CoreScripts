local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local ViewRecycler = require(parent.ViewRecycler)
local CommentRowTypes = require(script.Parent.Parent.Rows.CommentRowTypes)
local createCommentsRecommendationSession = require(Moments.Components.Comments.createCommentsRecommendationSession)

local function getImpressionComments(data)
	local impressionComments = {}
	local visibleRange = data.visibleRange
	for i = math.max(visibleRange.firstIndex, 1), math.min(visibleRange.lastIndex, #data.items) do
		local item = data.items[i]
		if item.type == "comment" and data.resolveComment(item.commentId) ~= nil then
			table.insert(impressionComments, { commentId = item.commentId, position = i })
		end
	end
	return impressionComments
end

return getImpressionComments