local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local TransferLocalizationKeys = require(CurrencyTransfers.Localization.TransferLocalizationKeys)

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Sheet = Foundation.Sheet
local Button = Foundation.Button
local View = Foundation.View
local Text = Foundation.Text
local FillBehavior = Foundation.Enums.FillBehavior
local useScaledValue = Foundation.Hooks.useScaledValue
local Enums = Foundation.Enums
local getIconRichText = Foundation.Utility.getIconRichText

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local processTransfer = require(CurrencyTransfers.Actions.Send.processTransfer)
local acceptTransfer = require(CurrencyTransfers.Actions.Receive.acceptTransfer)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local TransferDirection = require(CurrencyTransfers.Enums.TransferDirection)

local AmpUpsell = require(parent.AmpUpsell)
local AccessResponseEnum = AmpUpsell.AmpEnums.AccessResponseEnum
local InExpAmpWizardController = AmpUpsell.InExpAmpWizardController
local OpenAmpWizardContainer = AmpUpsell.OpenAmpWizardContainer

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local TransferOrigination = require(CurrencyTransfers.Enums.TransferOrigination)

local GetFFlagCurrencyTransferUseAmpWizardContainerForInApp = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferUseAmpWizardContainerForInApp)

local AmpWizardTransferConstants = require(CurrencyTransfers.Constants.AmpWizardTransferConstants)
local getCounterUserId = require(CurrencyTransfers.Utils.getCounterUserId)
local CurrencyTransferTelemetry = require(CurrencyTransfers.Events.CurrencyTransferTelemetry)
local RobuxTransferFlowEventName = require(CurrencyTransfers.Enums.RobuxTransferFlowEventName)
local logCurrencyTransferCounter = require(CurrencyTransfers.Utils.logCurrencyTransferCounter)
local logRobuxTransferFlowEvent = require(CurrencyTransfers.Utils.logRobuxTransferFlowEvent)

local GetFFlagCurrencyTransferFocusNavigation = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFocusNavigation)
local useTransferSheetFocus = require(CurrencyTransfers.Hooks.useTransferSheetFocus)

local function TransferFAEBlockSheet(props)
	local localization = useLocalization(TransferLocalizationKeys.Presets.TransferFAEBlockSheet)

	local transferStore = useTransferStore()
	local dispatch = useDispatch()
	local direction = props.direction
	local triggerOnClose = transferStore.triggerOnClose
	local selectedAmount = transferStore.getSelectedAmount(false)
	local transferOrigination
	if GetFFlagCurrencyTransferUseAmpWizardContainerForInApp() then
		transferOrigination = transferStore.getTransferOrigination(false)
	end

	local isInExperience = transferOrigination == TransferOrigination.InExperience
	local scaledValue = useScaledValue(420)

	React.useEffect(function()
		logCurrencyTransferCounter(transferStore, CurrencyTransferTelemetry.CurrencyTransferFAEBlockSheetShownCounter, {
			recourseSurface = "fae",
		})
		if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
			logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.fae_block_shown)
		end
		return nil
	end, { transferStore })

	local fae
	if direction == TransferDirection.Send then
		fae = localization.RequireSenderFAE
	else
		fae = localization.RequireReceiverFAE
	end
	local requireFAE = localization.RequireFAE

	local ref, ref2
	if GetFFlagCurrencyTransferFocusNavigation() then
		ref, ref2 = useTransferSheetFocus(triggerOnClose)
	end

	return React.createElement(Sheet.Root, {
		preferCenterSheet = true,
		snapPoints = { scaledValue, 0.5 },
		onClose = triggerOnClose,
		ref = ref,
	}, {
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 1 },
			{
				SheetContentContainer = React.createElement(
					View,
					{ tag = "col gap-small auto-y size-full-0 align-x-center padding-top-xlarge padding-x-large" },
					{
						IconsContainer = React.createElement(View, {
							tag = "auto-xy position-relative padding-bottom-large",
							Size = UDim2.fromOffset(300, 140),
							LayoutOrder = 1,
						}, {
							ShieldIconContainer = React.createElement(View, {
								tag = "radius-medium stroke-default bg-surface-100 align-x-center align-y-center position-absolute",
								Size = UDim2.fromOffset(100, 100),
								Position = UDim2.new(0.5, -40, 0.5, 10),
								AnchorPoint = Vector2.new(0.5, 0.5),
								Rotation = -15,
								ZIndex = 2,
							}, {
								ShieldIcon = React.createElement(Text, {
									Text = getIconRichText(Enums.IconName.ShieldCheck),
									tag = "content-emphasis text-align-x-center text-display-medium",
									RichText = true,
									Size = UDim2.fromOffset(72, 72),
									Position = UDim2.new(0.5, 0, 0.5, 0),
									AnchorPoint = Vector2.new(0.5, 0.5),
								}),
							}),
							RobuxIconContainer = React.createElement(View, {
								tag = "radius-medium stroke-default bg-surface-100 align-x-center align-y-center position-absolute",
								Size = UDim2.fromOffset(100, 100),
								Position = UDim2.new(0.5, 55, 0.5, -10),
								AnchorPoint = Vector2.new(0.5, 0.5),
								Rotation = 15,
								ZIndex = 1,
							}, {
								RobuxIcon = React.createElement(Text, {
									Text = getIconRichText("robux"),
									tag = "content-emphasis text-align-x-center text-display-medium",
									RichText = true,
									Size = UDim2.fromOffset(72, 72),
									Position = UDim2.new(0.5, 0, 0.5, 0),
									AnchorPoint = Vector2.new(0.5, 0.5),
								}),
							}),
						}),
						TitleText = React.createElement(Text, {
							Text = fae,
							tag = "text-heading-medium content-emphasis text-align-x-left text-wrap padding-top-xlarge",
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							LayoutOrder = 2,
						}),
						BodyText = React.createElement(Text, {
							Text = requireFAE,
							tag = "text-body-medium content-default text-align-x-left text-wrap",
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							LayoutOrder = 3,
						}),
					}
				),
			}
		),
		Actions = React.createElement(
			Sheet.Actions,
			{ LayoutOrder = 2 },
			{
				React.createElement(
					View,
					{
						tag = "col auto-y align-y-center align-x-center size-full-0 gap-small padding-x-medium padding-bottom-large",
					},
					{
						React.createElement(
							View,
							{ tag = "row auto-y size-full-0 gap-small" },
							{
								React.createElement(Button, {
									ref = ref2,
									text = localization.Continue,
									onActivated = function()
										logCurrencyTransferCounter(
											transferStore,
											CurrencyTransferTelemetry.CurrencyTransferFAEBlockContinueClickedCounter,
											{ recourseSurface = "fae" }
										)
										if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
											logRobuxTransferFlowEvent(
												transferStore,
												RobuxTransferFlowEventName.fae_continue_clicked
											)
										end

										if props.ampFeatureCheck then
											local promptState = transferStore.getPromptState(false)
											transferStore.setPreviousPromptState(promptState)
											transferStore.setPromptState(PromptState.Hidden)

											local counterUserId = getCounterUserId(transferStore, direction)
											local list
											if counterUserId then
												list = {
													{
														name = "targetUser",
														value = tostring(counterUserId),
														type = "UserId",
													},
												}
											end

											local function fn(p, _)
												local previousPromptState = transferStore.getPreviousPromptState(false)
												if previousPromptState then
													transferStore.setPromptState(previousPromptState)
												end

												if p == AccessResponseEnum.Granted then
													if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
														logRobuxTransferFlowEvent(
															transferStore,
															RobuxTransferFlowEventName.age_verification_completed
														)
													end
													if direction == TransferDirection.Receive then
														acceptTransfer(transferStore)
													elseif direction == TransferDirection.Send then
														processTransfer(transferStore, selectedAmount or 0)
													end
												else
													triggerOnClose()
												end
											end

											if
												isInExperience
												or not GetFFlagCurrencyTransferUseAmpWizardContainerForInApp()
											then
												InExpAmpWizardController.OpenAmpWizardContainerInExp(
													props.ampFeatureCheck,
													fn,
													nil,
													AmpWizardTransferConstants.ENTRY_POINT_EVENT_CTX,
													list,
													AmpWizardTransferConstants.NAMESPACE_NAME
												)
											else
												dispatch(
													OpenAmpWizardContainer(
														props.ampFeatureCheck,
														fn,
														nil,
														AmpWizardTransferConstants.ENTRY_POINT_EVENT_CTX,
														list,
														AmpWizardTransferConstants.NAMESPACE_NAME
													)
												)
											end
										else
											print("No ampFeatureCheck available")
											triggerOnClose()
										end
									end,
									variant = ButtonVariant.Emphasis,
									fillBehavior = FillBehavior.Fill,
								}),
							}
						),
					}
				),
			}
		),
	})
end

return TransferFAEBlockSheet