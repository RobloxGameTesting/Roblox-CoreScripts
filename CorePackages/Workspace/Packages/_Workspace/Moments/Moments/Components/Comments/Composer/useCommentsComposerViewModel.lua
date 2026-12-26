local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useEventCallback = require(parent.ReactUtils).useEventCallback

local FIntMomentsCommentMaxLength = require(Moments.Flags.FIntMomentsCommentMaxLength)
local GetCommentCollectionStore = require(Moments.Components.Comments.GetCommentCollectionStore)
local getCommentsListCoordinator = require(Moments.Components.Comments.List.getCommentsListCoordinator)
local CommentsComposerView = require(script.Parent.CommentsComposerView)
local normalizeCommentText = require(script.Parent.normalizeCommentText)
local truncateToMaxLength = require(script.Parent.truncateToMaxLength)

local useLocalization = Localization.Hooks.useLocalization

local options = {
	textFilterRejected = "Feature.Moments.Label.CommentRejectedByFilter",
	rateLimited = "Feature.Moments.Label.CommentRateLimited",
	submissionFailed = "Feature.Moments.Label.CommentPostFailed",
	outcomeUnknown = "Feature.Moments.Label.CommentPostOutcomeUnknown",
	commentsDisabled = "Feature.Moments.Label.CommentsTurnedOff",
	writeNotAllowed = "Feature.Moments.Label.CommentNotAllowed",
	momentUnavailable = "Feature.Moments.Label.MomentNoLongerAvailable",
	signInRequired = "Feature.Moments.Label.CommentSignInRequired",
	commentsOff = "Feature.Moments.Label.CommentingUnavailable",
}

local byErrorCode = {
	TextFilterRejected = "textFilterRejected",
	RateLimited = "rateLimited",
	CommentsDisabledByCreator = "commentsDisabled",
	ViewerNotEligibleToWrite = "writeNotAllowed",
	ViewerNotEligibleToRead = "momentUnavailable",
	MomentUnavailable = "momentUnavailable",
	AuthenticationRequired = "signInRequired",
	CommentsEndpointDisabled = "commentsOff",
	CommentsEndpointNotImplemented = "commentsOff",
	SubmissionOutcomeUnknown = "outcomeUnknown",
}

local function getSubmissionErrorMessageName(errorCode: string) -- 1 equivalent call inferred from this helper
	return byErrorCode[errorCode] or "submissionFailed"
end

local function isBlank(state: string): boolean -- 1 equivalent call inferred from this helper
	return normalizeCommentText(state) == ""
end

local function useCommentsComposerViewModel(p)
	local state, setState = React.useState("")

	local text, setText = React.useBinding("")
	local callback = React.useCallback(function(p: string)
		setState(p)
		setText(p)
	end, { setText })
	local localization = useLocalization(options)
	local state2, setState2 = React.useState(nil)
	local commentCollectionStore = GetCommentCollectionStore(false)
	local state3 = React.useMemo(function()
		return commentCollectionStore.getState(p.feedItemId)
	end, { commentCollectionStore, p.feedItemId })
	local signalState = SignalsReact.useSignalState(state3)
	local commentsListCoordinator = getCommentsListCoordinator(false)
	local submissionError = signalState.submissionError
	local signalState2 = SignalsReact.useSignalState(commentsListCoordinator.getPostCooldownUntilMs)
	local flag = signalState2 > DateTime.now().UnixTimestampMillis

	React.useEffect(
		function()
			if submissionError == nil then
				return
			end
			callback(submissionError.text)
			setState2(getSubmissionErrorMessageName(submissionError.errorCode)) -- inferred equivalent call
			commentCollectionStore.clearSubmissionError(p.feedItemId)
		end,
		{
			commentCollectionStore,
			p.feedItemId,
			callback,
			if submissionError ~= nil then submissionError.errorCode else nil,
			if submissionError ~= nil then submissionError.text else nil,
		}
	)

	local isInputDisabled = signalState.pendingSubmission ~= nil
	local isSubmitEnabled = not isInputDisabled and not isBlank(state) -- inferred equivalent call
	if flag then
		isSubmitEnabled = false
	end
	local onTextChanged = React.useCallback(function(p: string)
		callback(
			if FIntMomentsCommentMaxLength > 0 then truncateToMaxLength(p, FIntMomentsCommentMaxLength) else p
		)
		setState2(nil)
	end, { callback })

	local onSubmit = useEventCallback(function()
		if not isSubmitEnabled then
			return
		end

		local submitComment = commentsListCoordinator.submitComment(
			p.feedItemId,
			p.sessionId,
			normalizeCommentText(state)
		)
		if submitComment then
			callback("")
			setState2(nil)
		end
	end)

	local v = flag and state2 == nil and "rateLimited" or state2

	return {
		text = text,
		isInputDisabled = isInputDisabled,
		isSubmitEnabled = isSubmitEnabled,
		errorMessage = if v ~= nil then localization[v] else nil,
		onTextChanged = onTextChanged,
		onSubmit = onSubmit,
	}
end

return useCommentsComposerViewModel