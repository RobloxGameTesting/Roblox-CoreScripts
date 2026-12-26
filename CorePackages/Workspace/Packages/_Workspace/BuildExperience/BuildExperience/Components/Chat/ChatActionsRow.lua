local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperiencePromptQueue = require(BuildExperience.Flags.FFlagBuildExperiencePromptQueue)

local FFlagBuildExperienceGateSendDuringResponse = require(BuildExperience.Flags.FFlagBuildExperienceGateSendDuringResponse)
local FFlagBuildExperienceFTUXChipSendGuidance = require(BuildExperience.Flags.FFlagBuildExperienceFTUXChipSendGuidance)

local FFlagBuildExperienceComposerFtuxDictationLayout = require(BuildExperience.Flags.FFlagBuildExperienceComposerFtuxDictationLayout)
local StopAssistantResponseDialog = require(script.Parent.StopAssistantResponseDialog)

local IconButton = Foundation.IconButton
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize

local function constantSource(): number
	return 0
end

local function ChatActionsRow(props)
	local callback = React.useCallback(function(callback)
		if props.getIsComposerEmpty ~= nil then
			return props.getIsComposerEmpty(callback)
		end
		if typeof(callback) == "function" then
			callback(constantSource)
		end
		return props.isComposerEmpty == true
	end, { props.getIsComposerEmpty, props.isComposerEmpty })
	local signalState = SignalsReact.useSignalState(callback)
	local queuesWhileResponding = FFlagBuildExperiencePromptQueue and props.queuesWhileResponding == true

	local v = queuesWhileResponding
		and props.isAssistantResponding == true
		and props.isSendDisabled ~= true
		and not (FFlagBuildExperienceFTUXChipSendGuidance and props.isFtuxSendGated == true)
		and (not signalState or props.hasAttachments == true)
	local flag = props.canStopAssistantResponse ~= false and props.canSendWhileResponding ~= true and not v

	local v2 = (
		props.isAssistantResponding
		or FFlagBuildExperienceModelPicker and props.canStopAssistantResponse == true
	)
		and flag

	local v3 = props.isAssistantResponding ~= true or props.canSendWhileResponding == true or queuesWhileResponding

	local isDisabled = not v2
		and (
			FFlagBuildExperienceGateSendDuringResponse and not v3
			or signalState and props.hasAttachments ~= true
			or props.isSendDisabled == true
			or FFlagBuildExperienceFTUXChipSendGuidance and props.isFtuxSendGated == true
		)

	local state, setState = React.useState(false)
	local onCancel = React.useCallback(function()
		setState(false)
	end, {})
	local onConfirm = React.useCallback(function()
		setState(false)
		props.onStop()
	end, { props.onStop })

	React.useEffect(function()
		if not v2 then
			setState(false)
		end
	end, { v2 })

	local element = React.createElement(IconButton, {
		LayoutOrder = props.LayoutOrder,
		icon = if v2 then IconName.StopSmall else IconName.ArrowWideShortUp,
		size = InputSize.Small,
		variant = if v2 then ButtonVariant.Standard
			elseif FFlagBuildExperienceFTUXChipSendGuidance and props.isFtuxSendGated == true
			then ButtonVariant.Standard
			elseif not signalState or props.hasAttachments == true then ButtonVariant.Emphasis
			else ButtonVariant.Standard,
		isCircular = true,
		isDisabled = isDisabled or v2 and props.isStopDisabled == true,
		onActivated = function()
			if v2 then
				setState(true)
			else
				props.onSend()
			end
		end,
	})
	if FFlagBuildExperienceFTUXChipSendGuidance and props.isFtuxSendGated == true and not v2 then
		element = React.createElement(View, {
			LayoutOrder = if FFlagBuildExperienceComposerFtuxDictationLayout then props.LayoutOrder else nil,
			onActivated = props.onSend,
			selection = { Selectable = true },
			tag = "auto-xy radius-circle",
			testId = "ChatActionsRow.FtuxSend",
		}, { Button = element })
	end

	return React.createElement(React.Fragment, nil, {
		Action = element,
		StopDialog = if state and v2
			then React.createElement(StopAssistantResponseDialog, {
				onCancel = onCancel,
				onConfirm = onConfirm,
			})
			else nil,
	})
end

return ChatActionsRow