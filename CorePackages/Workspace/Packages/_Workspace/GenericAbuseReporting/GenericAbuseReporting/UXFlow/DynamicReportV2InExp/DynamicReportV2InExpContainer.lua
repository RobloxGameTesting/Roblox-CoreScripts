local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local GuiService = game:GetService("GuiService")

local React = require(parent.React)

local RobloxAppEnums = require(parent.RobloxAppEnums)
local RobloxAppHooks = require(parent.RobloxAppHooks)

local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation

local InlineEventType = require(parent.OnPlatformSurveys.InlineEventType)
local InlineSurvey = require(parent.OnPlatformSurveys.InlineSurvey)
local InlineSurveyPreset = require(parent.OnPlatformSurveys.InlineSurveyPreset)

local AbuseReportErrorBoundary = require(GenericAbuseReporting.BeduiV2.Components.AbuseReportErrorBoundary)
local getIsInExpSceneSelectionAvailable = require(GenericAbuseReporting.BeduiV2.Components.Nodes.getIsInExpSceneSelectionAvailable)
local getUsers = require(GenericAbuseReporting.BeduiV2.Loaders.getUsers)
local LoaderContext = require(GenericAbuseReporting.BeduiV2.Loaders.LoaderContext)
local recentlyLeftSignals = require(GenericAbuseReporting.BeduiV2.Utils.Signals.recentlyLeftSignals)
local sendBoundaryErrorTelemetry = require(GenericAbuseReporting.BeduiV2.Analytics.sendBoundaryErrorTelemetry)
local useInExpCustomSubmit = require(GenericAbuseReporting.BeduiV2.Hooks.useInExpCustomSubmit)
local useInExpCustomSubmit2 = useInExpCustomSubmit.useInExpCustomSubmit
local useInExpClientActionHandlers = useInExpCustomSubmit.useInExpClientActionHandlers

local AbuseSheetFlowTypes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.AbuseSheetFlowTypes)
local fetchConfigWithAttributes = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.fetchConfigWithAttributes)
local DynamicReportV2InExpError = require(script.Parent.DynamicReportV2InExpError)
local DynamicReportV2InExpLoading = require(script.Parent.DynamicReportV2InExpLoading)
local AbuseReportContentInExp = require(script.Parent.AbuseReportContentInExp)
local useDynamicInExpConfig = require(script.Parent.useDynamicInExpConfig).useDynamicInExpConfig
local useInExpConfigLoadingSkeleton = require(script.Parent.useInExpConfigLoadingSkeleton).useInExpConfigLoadingSkeleton
local useAbuseSheetFlow = require(GenericAbuseReporting.BeduiV2.Hooks.AbuseSheetFlow.useAbuseSheetFlow)
local useIsVoiceChatReportable = require(script.Parent.useIsVoiceChatReportable)
local useIsVoiceChatReportable2 = useIsVoiceChatReportable.useIsVoiceChatReportable
local appendReportAnythingTags = require(GenericAbuseReporting.BeduiV2.Utils.appendReportAnythingTags)

local FFlagAbuseReportInExpShowConfigLoadingSkeleton = require(GenericAbuseReporting.Flags.FFlagAbuseReportInExpShowConfigLoadingSkeleton)
local FFlagInlineSurveyOnInExpReport = require(GenericAbuseReporting.Flags.FFlagInlineSurveyOnInExpReport)
local FFlagAbuseReportInExpPlayerListV3 = require(parent.SharedFlags).FFlagAbuseReportInExpPlayerListV3
local FFlagAbuseReportSubmissionTargetV4 = require(parent.SharedFlags).FFlagAbuseReportSubmissionTargetV4
local FFlagAbuseReportVoiceMute = require(parent.SharedFlags).FFlagAbuseReportVoiceMute
local FFlagAbuseReportListTabsV6 = require(GenericAbuseReporting.Flags.FFlagAbuseReportListTabsV6)

local function DynamicReportV2InExpContainer(props)
	local preselectedPlayer = props.preselectedPlayer

	local gameId = React.useMemo(function()
		return tostring(game.GameId)
	end, {})

	local isVoiceChatReportable = useIsVoiceChatReportable2(props.voiceChatServiceManager)
	local isInAppBugReportAvailable = props.isInAppBugReportAvailable == true

	local isInExpSceneSelectionAvailable = React.useMemo(function()
		return props.isReportTabVisible and getIsInExpSceneSelectionAvailable()
	end, { props.isReportTabVisible })

	local state = React.useMemo(
		function()
			local state = {
				experienceTargetId = gameId,
				isVoiceChatReportable = isVoiceChatReportable,
				isSceneSelectionAvailable = isInExpSceneSelectionAvailable,
			}
			if FFlagAbuseReportListTabsV6 and isInAppBugReportAvailable then
				state.isInAppBugReportAvailable = true
			end
			if preselectedPlayer then
				state.preselectedAbuserId = tostring(preselectedPlayer.UserId)
				state.preselectedAbuserDisplayName = preselectedPlayer.DisplayName
				state.preselectedAbuserUsername = preselectedPlayer.Name
			end
			return state
		end,
		{
			gameId,
			preselectedPlayer,
			isVoiceChatReportable,
			isInExpSceneSelectionAvailable,
			isInAppBugReportAvailable,
		}
	)

	local dynamicInExpConfig = useDynamicInExpConfig(props.isReportTabVisible, state)
	local config = dynamicInExpConfig.config
	local hasError = dynamicInExpConfig.hasError
	local setHasError = dynamicInExpConfig.setHasError
	local abuseVector = dynamicInExpConfig.abuseVector

	local pendingInlineAlert, setPendingInlineAlert = React.useState(nil)

	local deviceOrientation = useDeviceOrientation()
	local isSmall = GuiService.ViewportDisplaySize == Enum.DisplaySize.Small
	local isLandscape = deviceOrientation == "Landscape" or not isSmall
	local v = props.isReportTabVisible and config == nil and not hasError
	local inExpConfigLoadingSkeleton = false
	if FFlagAbuseReportInExpShowConfigLoadingSkeleton then
		inExpConfigLoadingSkeleton = useInExpConfigLoadingSkeleton(props.isReportTabVisible, v)
	end

	local loaders = React.useMemo(function()
		local v = {
			users = {
				type = "listItem",
				fetch = getUsers,
			},
		}
		if props.inExpChatMessagesLoader then
			v.inExpChatMessages = props.inExpChatMessagesLoader
		end
		if props.inExpVoiceUsersLoader then
			v.voiceUsers = props.inExpVoiceUsersLoader
		end
		return v
	end, { props.inExpChatMessagesLoader, props.inExpVoiceUsersLoader })

	local ref = React.useRef(DateTime.now().UnixTimestampMillis)
	React.useEffect(function()
		if props.isReportTabVisible then
			ref.current = DateTime.now().UnixTimestampMillis
		end
	end, { props.isReportTabVisible })

	if FFlagAbuseReportInExpPlayerListV3 then
		React.useEffect(function()
			recentlyLeftSignals.init()
		end, {})
	end

	local ref2 = if FFlagAbuseReportListTabsV6 then React.useRef(false) else nil
	local openInAppBugReport = if FFlagAbuseReportListTabsV6 then props.openInAppBugReport else nil

	local openInAppBugReport2 = if FFlagAbuseReportListTabsV6
		then React.useMemo(function()
			if not openInAppBugReport then
				return nil
			end
			return function()
				if ref2 then
					ref2.current = true
				end
				openInAppBugReport()
			end
		end, { openInAppBugReport })
		else nil

	React.useEffect(function()
		if not props.isReportTabVisible then
			setPendingInlineAlert(nil)
			if FFlagAbuseReportListTabsV6 and ref2 then
				ref2.current = false
			end
		end
	end, { props.isReportTabVisible, setPendingInlineAlert })

	local v2 = {
		voiceChatServiceManager = props.voiceChatServiceManager,
		inExpChatMessagesLoader = props.inExpChatMessagesLoader,
		menuOpenTimeRef = ref,
		reportAnythingSnapshotRef = props.reportAnythingSnapshotRef,
		openInAppBugReport = openInAppBugReport2,
	}
	local inExpCustomSubmit
	local inExpClientActionHandlers
	if FFlagAbuseReportSubmissionTargetV4 then
		inExpClientActionHandlers = useInExpClientActionHandlers(v2)
	else
		inExpCustomSubmit = useInExpCustomSubmit2(v2)
	end

	local state2

	local callback
	local onClose
	if FFlagInlineSurveyOnInExpReport then
		local setState
		state2, setState = React.useState(false)

		local onReportFinish = props.onReportFinish
		callback = React.useCallback(function(p)
			local current = FFlagAbuseReportListTabsV6 and ref2 ~= nil and ref2.current
			if FFlagAbuseReportListTabsV6 and ref2 then
				ref2.current = false
			end
			if p.didSubmit and not current and setState then
				setState(true)
			end
			if onReportFinish then
				onReportFinish(p)
			end
		end, { onReportFinish, setState })

		onClose = React.useCallback(function()
			if setState then
				setState(false)
			end
		end, { setState })
	end

	local onResolveError = React.useCallback(function()
		setHasError(true)
	end, { setHasError })

	local onError = React.useCallback(function(err)
		warn("AbuseReportErrorBoundary (in-exp) caught:", err)
		sendBoundaryErrorTelemetry(err, {
			abuse_vector = abuseVector,
			target_id = gameId,
		})
		setHasError(true)
	end, { abuseVector, gameId, setHasError })

	local inlineAlertController = React.useMemo(function()
		return {
			pendingInlineAlert = pendingInlineAlert,
			setInlineAlert = setPendingInlineAlert,
		}
	end, { pendingInlineAlert, setPendingInlineAlert })

	if inExpConfigLoadingSkeleton then
		return React.createElement(DynamicReportV2InExpLoading, {
			shouldUseOverlaidControls = isLandscape,
		})
	end

	if props.isReportTabVisible and hasError then
		return React.createElement(DynamicReportV2InExpError, nil)
	end

	local survey
	if FFlagInlineSurveyOnInExpReport and state2 then
		survey = React.createElement(InlineSurvey, {
			eventType = InlineEventType.InExperienceReportButtonClicked,
			preset = InlineSurveyPreset.ModalInviteToModalSurvey,
			onClose = onClose,
		})
	end

	local content
	if props.isReportTabVisible and config and not hasError then
		content = React.createElement(AbuseReportErrorBoundary, { onError = onError }, {
			AbuseReportContentInExp = React.createElement(AbuseReportContentInExp, {
				rawConfig = config,
				abuseVector = abuseVector,
				targetId = gameId,
				onClose = props.onClose,
				onCustomSubmit = if not FFlagAbuseReportSubmissionTargetV4 then inExpCustomSubmit else nil,
				clientActionHandlers = if FFlagAbuseReportSubmissionTargetV4 then inExpClientActionHandlers else nil,
				onFinish = if FFlagInlineSurveyOnInExpReport then callback else props.onReportFinish,
				onResolveError = onResolveError,
				shouldUseOverlaidControls = isLandscape,
				loaders = loaders,
				attemptTrigger = preselectedPlayer and "onOpen" or "onFirstAction",
				inlineAlertController = inlineAlertController,
				voiceChatServiceManager = if FFlagAbuseReportInExpPlayerListV3 or FFlagAbuseReportVoiceMute
					then props.voiceChatServiceManager
					else nil,
			}),
		})
	end

	if FFlagInlineSurveyOnInExpReport then
		if content == nil and survey == nil then
			return nil
		end

		return React.createElement(React.Fragment, nil, {
			Content = content,
			Survey = survey,
		})
	end

	return content
end

return React.memo(DynamicReportV2InExpContainer)