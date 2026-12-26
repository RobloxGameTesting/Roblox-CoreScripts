local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local useLocalization = Localization.Hooks.useLocalization
local useState = React.useState
local useSignalState = SignalsReact.useSignalState

local GetCreationFlowStore = require(MomentsCreation.Stores.GetCreationFlowStore)
local useCreationController = require(MomentsCreation.CreationController.useCreationController)
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local GeneratedTextFeedbackView = require(script.Parent.GeneratedTextFeedbackView)

local EventNames = MomentsCommon.Analytics.EventNames
local SessionManager = MomentsCommon.Analytics.SessionManager
local FunnelEventNames = MomentsCommon.Analytics.FunnelEventNames

local v = { disclosure = "Feature.Moments.Description.GenerateTextFeedbackDisclosure" }

local function fireFeedbackEvent(p) -- 3 equivalent calls inferred from this helper
	local sessionId = SessionManager.getSessionId(FunnelEventNames.FunnelTypes.CreationFlow)
	fireAnalyticsEvent(p, makeCreationEventFields.makeCreationBaseFields(sessionId))
end

local function useGeneratedTextFeedbackViewModel(p)
	local creationFlowStore = GetCreationFlowStore(false)
	local creationController = useCreationController()

	local success, result = pcall(useLocalization, v)
	local result2 = if success then result else {}

	local signalState = useSignalState(creationFlowStore.getGeneratedDescription)
	local selectedAction, setSelectedAction = useState(nil)
	local showReasonDialog, setShowReasonDialog = useState(false)

	local function onThumbsUp()
		if selectedAction == "thumbs_up" then
			return
		end
		setSelectedAction("thumbs_up")
		fireFeedbackEvent(EventNames.EditingFlowGenerateTextFeedbackThumbsUp) -- inferred equivalent call
		creationController.submitGeneratedTextFeedback("thumbs_up")
	end

	local function onThumbsDown()
		setShowReasonDialog(true)
	end

	local function onNotHelpful()
		setSelectedAction("thumbs_down")
		setShowReasonDialog(false)
		fireFeedbackEvent(EventNames.EditingFlowGenerateTextFeedbackThumbsDownNotHelpful) -- inferred equivalent call
		creationController.submitGeneratedTextFeedback("not_helpful")
	end

	local function onPolicyViolation()
		setSelectedAction("thumbs_down")
		setShowReasonDialog(false)
		fireFeedbackEvent(EventNames.EditingFlowGenerateTextFeedbackThumbsDownPolicy) -- inferred equivalent call
		creationController.submitGeneratedTextFeedback("policy_violation")
	end

	local function onDismissDialog()
		setShowReasonDialog(false)
	end

	return {
		visible = signalState ~= nil,
		layoutOrder = p.layoutOrder,

		disclosureText = result2.disclosure or "",
		selectedAction = selectedAction,
		showReasonDialog = showReasonDialog,
		onThumbsUp = onThumbsUp,
		onThumbsDown = onThumbsDown,
		onNotHelpful = onNotHelpful,
		onPolicyViolation = onPolicyViolation,
		onDismissDialog = onDismissDialog,
	}
end

return useGeneratedTextFeedbackViewModel