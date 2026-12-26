local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local convertApiCommentToComment = require(DataHydration.Moments.Util.convertApiCommentToComment)

local function extractCommentsFromPage(p)
	local apiCommentToCommentsByCommentId = {}
	if type(p) ~= "table" or type(p.comments) ~= "table" then
		return apiCommentToCommentsByCommentId
	end

	for _, comment in p.comments do
		local apiCommentToComment = convertApiCommentToComment(comment)
		if apiCommentToComment ~= nil then
			apiCommentToCommentsByCommentId[apiCommentToComment.commentId] = apiCommentToComment
		end
	end

	return apiCommentToCommentsByCommentId
end

return extractCommentsFromPage