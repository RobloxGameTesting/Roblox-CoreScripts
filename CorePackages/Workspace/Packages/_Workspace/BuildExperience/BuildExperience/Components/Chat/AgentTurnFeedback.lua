local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = Localization.Hooks.useLocalization

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local ChatPermissionsContext = require(BuildExperience.Chat.ChatPermissionsContext)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FeedbackAction = require(BuildExperience.Components.MessageUtilities.FeedbackAction)
local UserFeedback = require(BuildExperience.Components.MessageUtilities.UserFeedback)
local feedbackIcons = require(BuildExperience.Components.MessageUtilities.feedbackIcons)
local sendAgentTurnFeedback = require(BuildExperience.Components.MessageUtilities.sendAgentTurnFeedback)
local AgentRollbackSnackbar = require(BuildExperience.Components.VersionHistory.AgentRollbackSnackbar)
local RestoreVersionDialog = require(BuildExperience.Components.VersionHistory.RestoreVersionDialog)
local GetAgentRollbackRequestStore = require(BuildExperience.Stores.GetAgentRollbackRequestStore)
local GetPlaytestLoadingStore = require(parent.BuildExperiencePlaytestLaunch.GetPlaytestLoadingStore)

local IconName = Foundation.Enums.IconName
local FFlagEnableTeamTestLua = SharedFlags.FFlagEnableTeamTestLua

local signal = Signals.createSignal(false)

local function useAgentMessageCopy(text: string?)
	local state, setState = React.useState(false)
	local ref = React.useRef(nil)

	local callback = React.useCallback(function()
		if text ~= nil and text ~= "" then
			default:setClipboardText({
				context = "Build-AgentMessage",
				text = text,
			})
		end
		setState(true)
		if ref.current ~= nil then
			task.cancel(ref.current)
		end
		ref.current = task.delay(2, function()
			ref.current = nil
			setState(false)
		end)
	end, { text })

	React.useEffect(function()
		return function()
			if ref.current ~= nil then
				task.cancel(ref.current)
			end
		end
	end, {})

	return if state then IconName.CheckLarge else IconName.TwoStackedSquares, callback
end

local function AgentTurnFeedback(props)
	local isRatingDisabled = false
	if FFlagBuildCheckGamePermissions then
		local chatPermissions = React.useContext(ChatPermissionsContext)
		isRatingDisabled = chatPermissions ~= nil and not chatPermissions.canEditOnBuild
	end
	local turnFeedbackIds = props.turnFeedbackIds
	local placeId = if turnFeedbackIds ~= nil then turnFeedbackIds.placeId else nil
	local rollbackTargetVersionNumber
	if turnFeedbackIds ~= nil then
		rollbackTargetVersionNumber = feedbackIcons.getRollbackTargetVersionNumber(turnFeedbackIds)
	end

	local localizationRoact = React.useContext(Localization.LocalizationRoactContext)
	local localization = useLocalization({
		revertConfirmationTitle = LocalizationStrings.CHAT_REVERT_CONFIRMATION_TITLE,
		revertConfirmationDescription = LocalizationStrings.CHAT_REVERT_CONFIRMATION_DESCRIPTION,
		revertFailure = LocalizationStrings.CHAT_REVERT_FAILURE,
	})

	local revertFailure = localization.revertFailure
	local title = localization.revertConfirmationTitle
	local description = localization.revertConfirmationDescription
	if rollbackTargetVersionNumber ~= nil then
		local version = localizationRoact:Format(
			if rollbackTargetVersionNumber < 10 then LocalizationStrings.VERSION_HISTORY_VERSION_PADDED else LocalizationStrings.VERSION_HISTORY_VERSION_COMPACT,
			{ VERSION_NUMBER = rollbackTargetVersionNumber }
		)
		if FFlagEnableTeamTestLua then
			description = localizationRoact:Format(LocalizationStrings.CHAT_REVERT_TO_VERSION, {
				VERSION = version,
			})
		else
			title = version
		end
	end
	local state, setState = React.useState(false)
	local isLoading, setIsLoading = React.useState(false)

	local selectedAction, setSelectedAction = React.useState(nil)
	local title2, setTitle = React.useState("")

	local copyIconName, callback = useAgentMessageCopy(props.messageText)
	local callback2 = React.useCallback(function(p): boolean
		local playtestLoadingStore = GetPlaytestLoadingStore(p)
		if placeId == nil then
			return false
		end
		return playtestLoadingStore.getAgentStatusForPlaceId(placeId)(p) == "Loading"
	end, { placeId })
	local isRevertDisabled = SignalsReact.useSignalState(callback2)
	local fn = if placeId ~= nil then GetAgentRollbackRequestStore(false).getIsPendingForPlaceId(placeId) else signal

	local signalState = SignalsReact.useSignalState(fn)
	local onClose = React.useCallback(function()
		setTitle("")
	end, {})
	local onActivated = React.useCallback(
		function(p)
			if turnFeedbackIds == nil then
				return
			end

			if p.action == FeedbackAction.REVERT then
				setState(true)
				return
			end
			if p.action == FeedbackAction.COPY then
				callback()
				sendAgentTurnFeedback(p.action, turnFeedbackIds)
				return
			end

			setSelectedAction(p.action)
			sendAgentTurnFeedback(p.action, turnFeedbackIds)
		end,
		{
			turnFeedbackIds,
			callback,
		}
	)

	if turnFeedbackIds == nil or turnFeedbackIds.sequenceId == nil then
		return nil
	end

	return React.createElement(React.Fragment, nil, {
		Feedback = React.createElement(UserFeedback, {
			layoutOrder = props.LayoutOrder,
			icons = feedbackIcons.getFeedbackIcons({
				includeCopy = props.messageText ~= nil and props.messageText ~= "",
				copyIconName = copyIconName,
				copyTestId = `{props.testId}-copy`,
				includeRevert = feedbackIcons.canRevert(turnFeedbackIds),
				isRevertDisabled = isRevertDisabled or signalState or isRatingDisabled,
				isRatingDisabled = isRatingDisabled,
			}),
			onActivated = onActivated,
			selectedAction = selectedAction,
			testId = props.testId,
		}),
		RevertSnackbar = if title2 ~= ""
			then React.createElement(AgentRollbackSnackbar, {
				title = title2,
				onClose = onClose,
			})
			else nil,

		RevertDialog = if state and rollbackTargetVersionNumber ~= nil
			then React.createElement(RestoreVersionDialog, {
				isOpen = true,
				isLoading = isLoading,
				title = title,
				description = description,
				onRestore = function()
					if callback2(false) then
						return
					end
					if fn(false) then
						return
					end
					setSelectedAction(FeedbackAction.REVERT)
					sendAgentTurnFeedback(FeedbackAction.REVERT, turnFeedbackIds)
					setIsLoading(true)

					setTitle("")

					feedbackIcons.requestAgentRollback(turnFeedbackIds)
						:andThen(function()
							setIsLoading(false)
							setState(false)
						end)
						:catch(function()
							setIsLoading(false)
							setTitle(revertFailure)
						end)
				end,
				onCancel = function()
					setState(false)
				end,
			})
			else nil,
	})
end

return AgentTurnFeedback