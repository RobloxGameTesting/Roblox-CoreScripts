local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local FFlagInlineSurveyEnhancements = require(parent.SharedFlags).FFlagInlineSurveyEnhancements

local Button = Foundation.Button
local FillBehavior = Foundation.Enums.FillBehavior
local useTokens = Foundation.Hooks.useTokens

local makeDevSurveyRequestImpl = require(OnPlatformSurveys.Dev.makeDevSurveyRequestImpl)
local InlineEventType = require(OnPlatformSurveys.Enums.InlineEventType)
local InlineSurveyPreset = require(OnPlatformSurveys.Enums.InlineSurveyPreset)
local InviteBanner = require(OnPlatformSurveys.Components.InviteBanner)
local InlineSurveyLocalizationKeys = require(OnPlatformSurveys.Constants.InlineSurveyLocalizationKeys)
local Phase = require(OnPlatformSurveys.Enums.Phase)
local InlineSurveyPresets = require(OnPlatformSurveys.Constants.InlineSurveyPresets)
local surveyPhaseSlots = require(OnPlatformSurveys.Components.surveyPhaseSlots)
local Surface = require(OnPlatformSurveys.Enums.Surface)
local SurfaceWrapper = require(OnPlatformSurveys.Components.SurfaceWrapper)
local SurveyCard = require(OnPlatformSurveys.Components.SurveyCard)
local SurveyModal = require(OnPlatformSurveys.Components.SurveyModal)
local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)
local useInlineSurveyFlow = require(OnPlatformSurveys.Hooks.useInlineSurveyFlow)

local function noop() end

local function InlineSurvey(props)
	local roactService = useRoactService(RoactNetworking)
	local isDevDoNotPushToProd = props.eventType == InlineEventType.DevDoNotPushToProd
	local networkImpl = React.useMemo(function()
		return if isDevDoNotPushToProd then makeDevSurveyRequestImpl.makeRequestImpl() else roactService
	end, { isDevDoNotPushToProd, roactService })

	local tokens = useTokens()
	local localization = useLocalization({
		surveyTitle = InlineSurveyLocalizationKeys.surveyTitle,
		completedTitle = InlineSurveyLocalizationKeys.completedTitle,
		inviteBody = InlineSurveyLocalizationKeys.inviteBody,
		inviteAccept = InlineSurveyLocalizationKeys.inviteAccept,
		next = InlineSurveyLocalizationKeys.next,
		send = InlineSurveyLocalizationKeys.send,
		done = InlineSurveyLocalizationKeys.done,
		errorText = InlineSurveyLocalizationKeys.errorText,
		retry = InlineSurveyLocalizationKeys.retry,
	})

	local presentationConfig
	if FFlagInlineSurveyEnhancements then
		presentationConfig = InlineSurveyPresets.getPresentationConfig(props.preset)
	end

	local inlineSurveyFlow = useInlineSurveyFlow({
		networkImpl = networkImpl,
		eventType = props.eventType,
		hasInvite = presentationConfig ~= nil and presentationConfig.hasInvite,
		onClose = props.onClose,
		onComplete = props.onComplete,
		onEligible = props.onEligible,
	})

	local phase = inlineSurveyFlow.state.phase

	local ref = React.useRef(false)

	local dismiss = inlineSurveyFlow.dismiss
	local errorType = inlineSurveyFlow.state.errorType
	React.useEffect(function()
		if phase == Phase.Error and errorType == "fetch" then
			dismiss()
		end
	end, { phase, errorType, dismiss })

	if phase == Phase.Closed then
		if ref.current then
			if FFlagInlineSurveyEnhancements then
				return React.createElement(SurfaceWrapper, {
					surface = Surface.Modal,
					isOpen = false,
					onClose = noop,
					children = nil,
				})
			end
			return React.createElement(SurveyModal, {
				isOpen = false,
				onClose = noop,
				children = nil,
			})
		end
		return nil
	end

	if phase == Phase.Loading or phase == Phase.Error and inlineSurveyFlow.state.errorType == "fetch" then
		return nil
	end

	local slots = surveyPhaseSlots.getSlots(inlineSurveyFlow.state, localization, tokens, {
		onAnswerChanged = inlineSurveyFlow.setAnswer,
		onSubmit = inlineSurveyFlow.submit,
		onRetry = inlineSurveyFlow.retry,
		onDismiss = inlineSurveyFlow.dismiss,
		onAccept = inlineSurveyFlow.acceptInvite,
	})

	local footer = slots.primaryAction and React.createElement(Button, {
		text = slots.primaryAction.text,
		variant = slots.primaryAction.variant,
		fillBehavior = FillBehavior.Fill,
		isLoading = slots.primaryAction.isLoading,
		isDisabled = slots.primaryAction.isDisabled,
		onActivated = slots.primaryAction.onActivated,
	}) or nil

	if FFlagInlineSurveyEnhancements and presentationConfig then
		local isInvite = phase == Phase.Invite

		local surface
		if presentationConfig.hasInvite and isInvite then
			surface = presentationConfig.inviteSurface or presentationConfig.surveySurface
		else
			surface = presentationConfig.surveySurface
		end

		local onClose = if isInvite then inlineSurveyFlow.declineInvite else inlineSurveyFlow.dismiss

		if surface == Surface.InContent and isInvite then
			return React.createElement(SurfaceWrapper, {
				surface = Surface.InContent,
				onClose = onClose,
				children = React.createElement(InviteBanner, {
					onAccept = inlineSurveyFlow.acceptInvite,
				}),
			})
		end

		if surface == Surface.Modal then
			ref.current = true
			return React.createElement(SurfaceWrapper, {
				surface = Surface.Modal,
				isOpen = true,
				onClose = onClose,
				title = slots.headerTitle,
				footer = footer,
				children = slots.body,
			})
		end

		return React.createElement(SurfaceWrapper, {
			surface = Surface.InContent,
			onClose = onClose,
			children = React.createElement(SurveyCard, {
				slots = slots,
				onDismiss = inlineSurveyFlow.dismiss,
			}),
		})
	end

	ref.current = true
	return React.createElement(SurveyModal, {
		isOpen = true,
		onClose = inlineSurveyFlow.dismiss,
		title = slots.headerTitle,
		footer = footer,
		children = slots.body,
	})
end

return React.memo(InlineSurvey)