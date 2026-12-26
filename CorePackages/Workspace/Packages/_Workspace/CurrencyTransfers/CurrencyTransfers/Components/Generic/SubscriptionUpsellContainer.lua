local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local TransferLocalizationKeys = require(CurrencyTransfers.Localization.TransferLocalizationKeys)

local FFlagCurrencyTransferNoFreeTransfersRemainingUpsell = require(CurrencyTransfers.Flags.FFlagCurrencyTransferNoFreeTransfersRemainingUpsell)

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local initiateTransfer = require(CurrencyTransfers.Actions.Send.initiateTransfer)
local processTransfer = require(CurrencyTransfers.Actions.Send.processTransfer)
local acceptTransfer = require(CurrencyTransfers.Actions.Receive.acceptTransfer)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local TransferDirection = require(CurrencyTransfers.Enums.TransferDirection)
local TransferOrigination = require(CurrencyTransfers.Enums.TransferOrigination)
local TransferRetryOrigin = require(CurrencyTransfers.Enums.TransferRetryOrigin)

local AmpWizardTransferConstants = require(CurrencyTransfers.Constants.AmpWizardTransferConstants)
local getCounterUserId = require(CurrencyTransfers.Utils.getCounterUserId)
local CurrencyTransferTelemetry = require(CurrencyTransfers.Events.CurrencyTransferTelemetry)
local RobuxTransferFlowEventName = require(CurrencyTransfers.Enums.RobuxTransferFlowEventName)
local logCurrencyTransferCounter = require(CurrencyTransfers.Utils.logCurrencyTransferCounter)
local logRobuxTransferFlowEvent = require(CurrencyTransfers.Utils.logRobuxTransferFlowEvent)

local AmpUpsell = require(parent.AmpUpsell)
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum
local InExpAmpWizardController = AmpUpsell.InExpAmpWizardController

local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local SurfaceName = RobloxSubscriptionPurchaseApp.SurfaceName
local SurfaceContext = RobloxSubscriptionPurchaseApp.SurfaceContext

local function SubscriptionUpsellContainer(props)
	local transferStore = useTransferStore()
	local localization = useLocalization(TransferLocalizationKeys.Presets.SubscriptionUpsellContainer)
	local direction = props.direction
	local triggerOnClose = transferStore.triggerOnClose
	local selectedAmount = transferStore.getSelectedAmount(false)
	local transferRetryOrigin = transferStore.getTransferRetryOrigin(false)
	local transferOrigination = transferStore.getTransferOrigination(false)

	local surfaceContext
	if transferOrigination == TransferOrigination.InExperience then
		surfaceContext = SurfaceContext.InGame
	else
		surfaceContext = SurfaceContext.InApp
	end

	local freeTransfersExhausted = transferStore.getFreeTransfersExhausted(false)
	local title = localization.UpsellSubscriptionTitle or ""
	if FFlagCurrencyTransferNoFreeTransfersRemainingUpsell and freeTransfersExhausted then
		title = localization.FreeTransfersExhaustedTitle
	end

	local transferClientSessionId = transferStore.getTransferClientSessionId(false)
	local analyticsContext
	if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest and transferClientSessionId ~= "" then
		analyticsContext = {
			clientSessionId = {
				clientSessionIdType = RobloxSubscriptionPurchaseApp.PurchaseClientSessionIdType.CurrencyTransferSessionId,
				clientSessionId = transferClientSessionId,
			},
		}
	end

	local v = {
		purchaseUIOptions = { title = title },
		surfaceName = SurfaceName.RobuxTransferUpsell,
		surfaceContext = surfaceContext,
		analyticsContext = analyticsContext,
	}

	React.useEffect(function()
		if not props.ampFeatureCheck then
			triggerOnClose()
			return
		end

		logCurrencyTransferCounter(
			transferStore,
			CurrencyTransferTelemetry.CurrencyTransferSubscriptionUpsellWizardOpenedCounter,
			{ recourseSurface = "subscription" }
		)
		if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
			logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.subscription_upsell_wizard_opened)
		end

		local promptState = transferStore.getPromptState(false)
		transferStore.setPreviousPromptState(promptState)
		transferStore.setPromptState(PromptState.Hidden)

		local counterUserId = getCounterUserId(transferStore, direction)
		local list
		if counterUserId then
			list = {
				{ name = "targetUser", value = tostring(counterUserId), type = "UserId" },
			}
		end

		InExpAmpWizardController.OpenAmpWizardContainerInExp(
			props.ampFeatureCheck,
			function(p, _)
				if p == AccessResponseEnum.Granted then
					logCurrencyTransferCounter(
						transferStore,
						CurrencyTransferTelemetry.CurrencyTransferSubscriptionUpsellWizardResultGrantedCounter,
						{ recourseSurface = "subscription" }
					)
					if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
						logRobuxTransferFlowEvent(
							transferStore,
							RobuxTransferFlowEventName.subscription_upsell_wizard_result_granted
						)
					end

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
					logCurrencyTransferCounter(
						transferStore,
						CurrencyTransferTelemetry.CurrencyTransferSubscriptionUpsellWizardResultDeniedCounter,
						{ recourseSurface = "subscription" }
					)
					if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
						logRobuxTransferFlowEvent(
							transferStore,
							RobuxTransferFlowEventName.subscription_upsell_wizard_result_denied
						)
					end
					triggerOnClose()
				end
			end,
			v,
			AmpWizardTransferConstants.ENTRY_POINT_EVENT_CTX,
			list,
			AmpWizardTransferConstants.NAMESPACE_NAME
		)
	end, {})

	return React.createElement(React.Fragment, {})
end

return SubscriptionUpsellContainer