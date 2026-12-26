local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local TransferLocalizationKeys = require(CurrencyTransfers.Localization.TransferLocalizationKeys)

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local processTransfer = require(CurrencyTransfers.Actions.Send.processTransfer)
local acceptTransfer = require(CurrencyTransfers.Actions.Receive.acceptTransfer)
local initiateTransfer = require(CurrencyTransfers.Actions.Send.initiateTransfer)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local TransferDirection = require(CurrencyTransfers.Enums.TransferDirection)
local TransferOrigination = require(CurrencyTransfers.Enums.TransferOrigination)
local TransferRetryOrigin = require(CurrencyTransfers.Enums.TransferRetryOrigin)

local AmpUpsell = require(parent.AmpUpsell)
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum
local ActionTypeEnum = AmpUpsell.AmpEnums.ActionTypeEnum
local ActionStatusEnum = AmpUpsell.AmpEnums.ActionStatusEnum
local InExpAmpWizardController = AmpUpsell.InExpAmpWizardController
local OpenAmpWizardContainer = AmpUpsell.OpenAmpWizardContainer

local FFlagEnableCurrencyTransferWizardVPCPrologue = require(CurrencyTransfers.Flags.FFlagEnableCurrencyTransferWizardVPCPrologue)

local FFlagCurrencyTransferVPCUseAmpWizardContainerForInApp = require(CurrencyTransfers.Flags.FFlagCurrencyTransferVPCUseAmpWizardContainerForInApp)
local FFlagCurrencyTransferVpcUfoDirect = require(CurrencyTransfers.Flags.FFlagCurrencyTransferVpcUfoDirect)

local AmpWizardTransferConstants = require(CurrencyTransfers.Constants.AmpWizardTransferConstants)
local getCounterUserId = require(CurrencyTransfers.Utils.getCounterUserId)
local CurrencyTransferTelemetry = require(CurrencyTransfers.Events.CurrencyTransferTelemetry)
local RobuxTransferFlowEventName = require(CurrencyTransfers.Enums.RobuxTransferFlowEventName)
local logCurrencyTransferCounter = require(CurrencyTransfers.Utils.logCurrencyTransferCounter)
local logRobuxTransferFlowEvent = require(CurrencyTransfers.Utils.logRobuxTransferFlowEvent)
local getTransferRequestInternalId = require(CurrencyTransfers.Utils.getTransferRequestInternalId)

local function isVpcRequestSubmitted(dict): boolean -- 3 equivalent calls inferred from this helper
	if type(dict) ~= "table" then
		return false
	end
	return dict[ActionTypeEnum.ParentConsent] == ActionStatusEnum.Success
		or dict[ActionTypeEnum.ParentLink] == ActionStatusEnum.Success
end

local function WizardPrologueOpener(p)
	local openAmpWizard = p.openAmpWizard

	local ref = React.useRef(false)
	React.useEffect(function()
		if not ref.current then
			ref.current = true
			openAmpWizard()
		end
		return nil
	end, { openAmpWizard })

	return nil
end

local function VPCBlockContainer(props)
	local localization = useLocalization(TransferLocalizationKeys.Presets.VPCBlockContainer)

	local transferStore = useTransferStore()
	local dispatch = if FFlagCurrencyTransferVPCUseAmpWizardContainerForInApp then useDispatch() else nil
	local direction = props.direction
	local triggerOnClose = transferStore.triggerOnClose
	local selectedAmount = transferStore.getSelectedAmount(false)
	local transferRetryOrigin = transferStore.getTransferRetryOrigin(false)
	local transferRequestId = transferStore.getTransferRequestId(false)

	local isInExperience = FFlagCurrencyTransferVPCUseAmpWizardContainerForInApp
		and transferStore.getTransferOrigination(false) == TransferOrigination.InExperience
	if FFlagCurrencyTransferVpcUfoDirect and not FFlagCurrencyTransferVPCUseAmpWizardContainerForInApp then
		isInExperience = transferStore.getTransferOrigination(false) == TransferOrigination.InExperience
	end

	local v = if direction == TransferDirection.Send
		then localization.AskParentBodySend
		else localization.AskParentBodyReceive

	local fFlagEnableReusableVPCPrologue = FFlagEnableCurrencyTransferWizardVPCPrologue
		and AmpUpsell.GetFFlagEnableAmpVPCPrologue()
		and AmpUpsell.GetFFlagEnableReusableVPCPrologue()

	React.useEffect(function()
		logCurrencyTransferCounter(
			transferStore,
			CurrencyTransferTelemetry.CurrencyTransferVPCBlockDialogShownCounter,
			{ recourseSurface = "vpc" }
		)
		if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
			logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.vpc_block_shown)
		end
		return nil
	end, { transferStore })

	local function logAskClicked() -- 1 equivalent call inferred from this helper
		logCurrencyTransferCounter(transferStore, CurrencyTransferTelemetry.CurrencyTransferVPCBlockAskClickedCounter, {
			recourseSurface = "vpc",
		})
		if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
			logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.vpc_ask_clicked)
		end
	end

	local function logCancelClicked() -- 1 equivalent call inferred from this helper
		logCurrencyTransferCounter(
			transferStore,
			CurrencyTransferTelemetry.CurrencyTransferVPCBlockCancelClickedCounter,
			{ recourseSurface = "vpc" }
		)
		if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
			logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.vpc_cancel_clicked)
		end
	end

	local function onCancelClicked()
		logCancelClicked() -- inferred equivalent call
		triggerOnClose()
	end

	local vpcLauncher
	if FFlagCurrencyTransferVpcUfoDirect then
		vpcLauncher = AmpUpsell.useVpcLauncher()
	end

	local function openAmpWizard()
		if not fFlagEnableReusableVPCPrologue then
			logAskClicked() -- inferred equivalent call
		end
		if not props.ampFeatureCheck then
			triggerOnClose()
			return
		end

		local promptState = transferStore.getPromptState(false)
		transferStore.setPreviousPromptState(promptState)
		transferStore.setPromptState(PromptState.Hidden)

		local v2 = {
			transferType = "Robux",
			transferId = getTransferRequestInternalId(transferRequestId),
			robuxTransferAmount = tostring(selectedAmount or 0),
		}

		local counterUserId = getCounterUserId(transferStore, direction)
		local extraParameters
		if counterUserId then
			extraParameters = {
				{ name = "targetUser", value = tostring(counterUserId), type = "UserId" },
			}
		end

		if FFlagCurrencyTransferVpcUfoDirect then
			local function handleVpcSubmitted() -- 2 equivalent calls inferred from this helper
				if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
					logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.vpc_submitted)
				end

				if SharedFlags.FFlagSduiOpenIncomingTransferUpsellAction and direction == TransferDirection.Receive then
					transferStore.triggerOnPromptOptimisticHide()
				end
			end

			local function onLegacyComplete(p: string, p2)
				if isVpcRequestSubmitted(p2) then -- inferred equivalent call
					handleVpcSubmitted() -- inferred equivalent call
				end

				if p == AccessResponseEnum.Granted then
					local previousPromptState = transferStore.getPreviousPromptState(false)
					if previousPromptState then
						transferStore.setPromptState(previousPromptState)
					end

					if transferRetryOrigin == TransferRetryOrigin.AcceptTransfer then
						acceptTransfer(transferStore)
					elseif transferRetryOrigin == TransferRetryOrigin.InitiateTransfer then
						initiateTransfer(transferStore)
					elseif transferRetryOrigin == TransferRetryOrigin.ProcessTransfer then
						processTransfer(transferStore, selectedAmount or 0)
					elseif direction == TransferDirection.Receive then
						acceptTransfer(transferStore)
					else
						processTransfer(transferStore, selectedAmount or 0)
					end
				else
					triggerOnClose()
				end
			end

			local vpcRequestTypeEnum = AmpUpsell.AmpEnums.VPCRequestTypeEnum
			vpcLauncher({
				request = {
					requestType = if direction == TransferDirection.Receive
						then vpcRequestTypeEnum.ReceiveTransfer
						else vpcRequestTypeEnum.SendTransfer,
					requestDetails = v2,
				},
				surface = AmpWizardTransferConstants.ENTRY_POINT_EVENT_CTX,
				inExperience = isInExperience,
				legacyUseStandalone = not FFlagCurrencyTransferVPCUseAmpWizardContainerForInApp or isInExperience,
				legacy = {
					featureName = props.ampFeatureCheck,
					nameSpace = AmpWizardTransferConstants.NAMESPACE_NAME,
					recourseData = v2,
					entryPointEventCtx = AmpWizardTransferConstants.ENTRY_POINT_EVENT_CTX,
					extraParameters = extraParameters,
					completionCallback = onLegacyComplete,
					usePrologue = if fFlagEnableReusableVPCPrologue then true else nil,
					prologueOptions = if fFlagEnableReusableVPCPrologue
						then {
							config = {
								titleText = localization.AskParentTitle,
								bodyText = v,
								confirmText = localization.Ask,
								hideCancel = true,
								actionOrientation = "Vertical",
								hasBackdrop = true,
								closeOnClickOutside = true,
								onCloseCancels = true,
							},
							onConfirm = logAskClicked,
							onCancel = logCancelClicked,
						}
						else nil,
				},

				onComplete = function(p)
					if p.reason == "Completed" and (p.outcome == "Done" or p.outcome == "Success") then
						handleVpcSubmitted() -- inferred equivalent call
					end

					triggerOnClose()
				end,
			})
			return
		end

		if FFlagCurrencyTransferVPCUseAmpWizardContainerForInApp and not isInExperience then
			dispatch(OpenAmpWizardContainer(
				props.ampFeatureCheck,
				function(p, p2)
					local vpcRequestSubmitted = isVpcRequestSubmitted(p2) -- inferred equivalent call
					if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest and vpcRequestSubmitted then
						logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.vpc_submitted)
					end

					if
						SharedFlags.FFlagSduiOpenIncomingTransferUpsellAction
						and vpcRequestSubmitted
						and direction == TransferDirection.Receive
					then
						transferStore.triggerOnPromptOptimisticHide()
					end

					if p == AccessResponseEnum.Granted then
						local previousPromptState = transferStore.getPreviousPromptState(false)
						if previousPromptState then
							transferStore.setPromptState(previousPromptState)
						end

						if transferRetryOrigin == TransferRetryOrigin.AcceptTransfer then
							acceptTransfer(transferStore)
						elseif transferRetryOrigin == TransferRetryOrigin.InitiateTransfer then
							initiateTransfer(transferStore)
						elseif transferRetryOrigin == TransferRetryOrigin.ProcessTransfer then
							processTransfer(transferStore, selectedAmount or 0)
						elseif direction == TransferDirection.Receive then
							acceptTransfer(transferStore)
						else
							processTransfer(transferStore, selectedAmount or 0)
						end
					else
						triggerOnClose()
					end
				end,
				v2,
				AmpWizardTransferConstants.ENTRY_POINT_EVENT_CTX,
				extraParameters,
				AmpWizardTransferConstants.NAMESPACE_NAME,
				nil,
				nil,
				nil,
				if fFlagEnableReusableVPCPrologue then true else nil,
				if fFlagEnableReusableVPCPrologue then {
					config = {
						titleText = localization.AskParentTitle,
						bodyText = v,
						confirmText = localization.Ask,
						hideCancel = true,
						actionOrientation = "Vertical",
						hasBackdrop = true,
						closeOnClickOutside = true,
						onCloseCancels = true,
					},
					onConfirm = logAskClicked,
					onCancel = logCancelClicked,
				} else nil
			))

			return
		end

		InExpAmpWizardController.OpenAmpWizardContainerInExp(
			props.ampFeatureCheck,
			function(p, p2)
				local vpcRequestSubmitted = isVpcRequestSubmitted(p2) -- inferred equivalent call
				if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest and vpcRequestSubmitted then
					logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.vpc_submitted)
				end

				if
					SharedFlags.FFlagSduiOpenIncomingTransferUpsellAction
					and vpcRequestSubmitted
					and direction == TransferDirection.Receive
				then
					transferStore.triggerOnPromptOptimisticHide()
				end

				if p == AccessResponseEnum.Granted then
					local previousPromptState = transferStore.getPreviousPromptState(false)
					if previousPromptState then
						transferStore.setPromptState(previousPromptState)
					end

					if transferRetryOrigin == TransferRetryOrigin.AcceptTransfer then
						acceptTransfer(transferStore)
					elseif transferRetryOrigin == TransferRetryOrigin.InitiateTransfer then
						initiateTransfer(transferStore)
					elseif transferRetryOrigin == TransferRetryOrigin.ProcessTransfer then
						processTransfer(transferStore, selectedAmount or 0)
					elseif direction == TransferDirection.Receive then
						acceptTransfer(transferStore)
					else
						processTransfer(transferStore, selectedAmount or 0)
					end
				else
					triggerOnClose()
				end
			end,
			v2,
			AmpWizardTransferConstants.ENTRY_POINT_EVENT_CTX,
			extraParameters,
			AmpWizardTransferConstants.NAMESPACE_NAME,
			nil,
			nil,
			nil,
			if fFlagEnableReusableVPCPrologue then true else nil,
			if fFlagEnableReusableVPCPrologue then {
				config = {
					titleText = localization.AskParentTitle,
					bodyText = v,
					confirmText = localization.Ask,
					hideCancel = true,
					actionOrientation = "Vertical",
					hasBackdrop = true,
					closeOnClickOutside = true,
					onCloseCancels = true,
				},
				onConfirm = logAskClicked,
				onCancel = logCancelClicked,
			} else nil
		)
	end

	if fFlagEnableReusableVPCPrologue then
		return React.createElement(WizardPrologueOpener, { openAmpWizard = openAmpWizard })
	end

	return React.createElement(Dialog.Root, {
		size = DialogSize.Small,
		hasBackdrop = true,
		closeOnClickOutside = true,
		onClose = onCancelClicked,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = localization.AskParentTitle }),
		DialogContent = React.createElement(Dialog.Content, nil, {
			DialogText = React.createElement(Dialog.Text, { Text = v }),
		}),
		DialogActions = React.createElement(Dialog.Actions, {
			orientation = Orientation.Vertical,
			actions = {
				{
					text = localization.Ask,
					variant = ButtonVariant.Emphasis,
					onActivated = openAmpWizard,
				},
			},
		}),
	})
end

return VPCBlockContainer