local Moments = script:FindFirstAncestor("Moments")

local PostStatusRowView = require(script.Parent.PostStatusRowView)
local usePendingMomentRecord = require(Moments.Components.PostFeedback.usePendingMomentRecord)
local usePostingProgress = require(Moments.Components.PostFeedback.usePostingProgress)
local usePostFeedbackStrings = require(Moments.Components.PostFeedback.usePostFeedbackStrings)

local function usePostStatusRowViewModel(p)
	local pendingMomentRecord = usePendingMomentRecord(p.momentId)
	local status = if pendingMomentRecord ~= nil then pendingMomentRecord.status or "Posting" else nil
	local postFeedbackStrings = usePostFeedbackStrings()
	local progress = usePostingProgress(if pendingMomentRecord ~= nil then pendingMomentRecord.startedAtClock else nil)

	if status == "Moderated" then
		return {
			variant = "moderated",
			title = postFeedbackStrings.moderatedTitle,
			body = postFeedbackStrings.moderatedBody,
			LayoutOrder = p.LayoutOrder,
		}
	elseif status == "Posting" then
		return {
			variant = "posting",
			title = postFeedbackStrings.postingTitle,
			body = postFeedbackStrings.postingBody,
			progress = progress,
			LayoutOrder = p.LayoutOrder,
		}
	end
	return nil
end

return usePostStatusRowViewModel