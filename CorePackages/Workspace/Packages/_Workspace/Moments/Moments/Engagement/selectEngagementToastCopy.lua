local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)

local function selectDigestCopy(p, callback)
	local counts = p.counts
	if p.category == "commenter" then
		return {
			titleKey = "Feature.Moments.Title.EngagementLikedCommentsDigest",
			textKey = "Feature.Moments.Description.EngagementLikedCommentsDigest",
			args = { likedComments = callback(counts.likedComments or 0) },
		}
	end
	if p.category ~= "creator" then
		return nil
	end

	local comments = counts.comments or 0
	local milestone = counts.milestone or 0
	local flag = milestone > 1
	local args = {
		comments = callback(comments),
		milestone = callback(milestone),
	}

	if (counts.moments or 1) <= 1 then
		local textKey = "Feature.Moments.Description.EngagementMomentDigest"
		if comments == 1 then
			if flag then
				textKey = "Feature.Moments.Description.EngagementOneCommentDigest"
			else
				textKey = "Feature.Moments.Description.EngagementOneCommentFirstReactionDigest"
			end
		elseif not flag then
			textKey = "Feature.Moments.Description.EngagementMomentFirstReactionDigest"
		end
		return {
			titleKey = "Feature.Moments.Title.EngagementMomentDigest",
			textKey = textKey,
			args = args,
		}
	end
	local textKey = "Feature.Moments.Description.EngagementMomentsDigest"

	if comments == 0 or comments == 1 and not flag then
		textKey = "Feature.Moments.Description.EngagementMomentsReactionsDigest"
	elseif comments == 1 then
		textKey = "Feature.Moments.Description.EngagementOneCommentDigest"
	elseif not flag then
		textKey = "Feature.Moments.Description.EngagementMomentsCommentsDigest"
	end
	return {
		titleKey = "Feature.Moments.Title.EngagementMomentsDigest",
		textKey = textKey,
		args = args,
	}
end

local function selectEngagementToastCopy(p, name: string?, callback)
	if p.kind == "comments" then
		if name == nil then
			return nil
		end
		local commenters = p.counts.commenters or 1
		if commenters <= 1 then
			return {
				titleKey = "Feature.Moments.Title.EngagementNewComment",
				textKey = "Feature.Moments.Description.EngagementNewComment",
				args = { name = name },
			}
		end

		if commenters == 2 then
			return {
				titleKey = "Feature.Moments.Title.EngagementNewComments",
				textKey = "Feature.Moments.Description.EngagementNewCommentsOneOther",
				args = { name = name },
			}
		end
		return {
			titleKey = "Feature.Moments.Title.EngagementNewComments",
			textKey = "Feature.Moments.Description.EngagementNewComments",
			args = { name = name, count = callback(commenters - 1) },
		}
	elseif p.kind == "reactionMilestone" then
		local milestone = p.counts.milestone or 1
		if milestone <= 1 then
			return {
				titleKey = "Feature.Moments.Title.EngagementFirstReaction",
				textKey = "Feature.Moments.Description.EngagementFirstReaction",
				args = {},
			}
		end
		return {
			titleKey = "Feature.Moments.Title.EngagementReactionMilestone",
			textKey = "Feature.Moments.Description.EngagementReactionMilestone",
			args = { count = callback(milestone) },
		}
	elseif p.kind == "likes" then
		return {
			titleKey = "Feature.Moments.Title.EngagementFirstLike",
			textKey = "Feature.Moments.Description.EngagementFirstLike",
			args = {},
		}
	elseif p.kind == "rollup" then
		return selectDigestCopy(p, callback)
	end
	return nil
end

return selectEngagementToastCopy