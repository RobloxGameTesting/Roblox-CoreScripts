local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)

local PostStatusBadgeView = require(script.Parent.PostStatusBadgeView)
local usePendingMomentRecord = require(Moments.Components.PostFeedback.usePendingMomentRecord)
local usePostFeedbackStrings = require(Moments.Components.PostFeedback.usePostFeedbackStrings)

local function usePostStatusBadgeViewModel(p)
	local pendingMomentRecord = usePendingMomentRecord(p.momentId)
	local status = if pendingMomentRecord ~= nil then pendingMomentRecord.status or "Posting" else nil
	local postFeedbackStrings = usePostFeedbackStrings()

	if status == "Moderated" then
		return {
			label = postFeedbackStrings.moderatedBadge,
			icon = BuilderIcons.Icon.TriangleExclamation,
			ZIndex = p.ZIndex,
		}
	elseif status == "Posting" then
		return { label = postFeedbackStrings.postingBadge, ZIndex = p.ZIndex }
	end
	return nil
end

return usePostStatusBadgeViewModel