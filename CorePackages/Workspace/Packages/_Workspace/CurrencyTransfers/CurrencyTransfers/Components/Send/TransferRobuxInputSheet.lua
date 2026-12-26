local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local LocalizationService = game:GetService("LocalizationService")
local UserInputService = game:GetService("UserInputService")
local TransferLocalizationKeys = require(CurrencyTransfers.Localization.TransferLocalizationKeys)
local transferLocaleFormat = require(CurrencyTransfers.Localization.transferLocaleFormat)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Sheet = Foundation.Sheet
local Button = Foundation.Button
local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local FillBehavior = Foundation.Enums.FillBehavior
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local RobuxText = require(CurrencyTransfers.Components.Generic.RobuxText)
local TransferRobuxHeader = require(CurrencyTransfers.Components.Generic.TransferRobuxHeader)
local TransferAmountOptionChips = require(CurrencyTransfers.Components.Generic.TransferAmountOptionChips)
local TransferProfileThumbnail = require(CurrencyTransfers.Components.Generic.TransferProfileThumbnail)

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local useTextBoxOnChangeRef = require(CurrencyTransfers.Hooks.useTextBoxOnChangeRef)
local useAutoFocusTextBoxOnMount = require(CurrencyTransfers.Hooks.useAutoFocusTextBoxOnMount)

local proceedToConfirm = require(CurrencyTransfers.Actions.Send.proceedToConfirm)
local setTransferPromptState = require(CurrencyTransfers.Actions.Send.setTransferPromptState)
local PromptState = require(CurrencyTransfers.Enums.PromptState)
local GetFIntCurrencyTransferMinAmount = require(CurrencyTransfers.Flags.GetFIntCurrencyTransferMinAmount)
local GetFIntCurrencyTransferMaxAmount = require(CurrencyTransfers.Flags.GetFIntCurrencyTransferMaxAmount)
local GetFFlagCurrencyTransferFixTextBoxInput = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFixTextBoxInput)

local GetFFlagCurrencyTransferFlowUIImprovementFix = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFlowUIImprovementFix)
local GetFFlagCurrencyTransferFixDesktopInput = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFixDesktopInput)
local GetFFlagCurrencyTransferFocusNavigation = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFocusNavigation)
local useTransferSheetFocus = require(CurrencyTransfers.Hooks.useTransferSheetFocus)

local GetFFlagCurrencyTransferUseBackendTransferLimits = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferUseBackendTransferLimits)
local FFlagShowRemainingTransfersForNonPlus = require(CurrencyTransfers.Flags.FFlagShowRemainingTransfersForNonPlus)

local FFlagCurrencyTransferHideAmountChipsAboveMax = require(CurrencyTransfers.Flags.FFlagCurrencyTransferHideAmountChipsAboveMax)
local TransferBenefitSource = require(CurrencyTransfers.Enums.TransferBenefitSource)
local CurrencyTransferTelemetry = require(CurrencyTransfers.Events.CurrencyTransferTelemetry)
local RobuxTransferFlowEventName = require(CurrencyTransfers.Enums.RobuxTransferFlowEventName)
local logCurrencyTransferCounter = require(CurrencyTransfers.Utils.logCurrencyTransferCounter)
local logRobuxTransferFlowEvent = require(CurrencyTransfers.Utils.logRobuxTransferFlowEvent)
local formatNumber = require(CurrencyTransfers.Utils.formatNumber)

local function TransferRobuxInputSheet(_)
	local localization = useLocalization(TransferLocalizationKeys.Presets.TransferRobuxInputSheet)
	local tokens = useTokens()

	local v = GetFFlagCurrencyTransferFixDesktopInput() and not UserInputService.TouchEnabled

	local transferStore = useTransferStore()

	React.useEffect(function()
		logCurrencyTransferCounter(transferStore, CurrencyTransferTelemetry.CurrencyTransferInputSheetShownCounter)
		if SharedFlags.FFlagEnableRobuxTransferFlowEventIngest then
			logRobuxTransferFlowEvent(transferStore, RobuxTransferFlowEventName.input_shown)
		end
		return nil
	end, { transferStore })

	local signalState = SignalsReact.useSignalState(transferStore.getSelectedAmount) or 0
	local setSelectedAmount = transferStore.setSelectedAmount
	local state, setState = React.useState(false)
	local robuxBalanceAmount = SignalsReact.useSignalState(transferStore.getRobuxBalanceAmount) or 0
	local recipient = transferStore.getRecipient(false)
	local ref = React.useRef(nil)
	local signalState2 = SignalsReact.useSignalState(transferStore.getMinimumTransferAmount)
	local signalState3 = SignalsReact.useSignalState(transferStore.getMaximumTransferAmount)
	local v2 = if GetFFlagCurrencyTransferUseBackendTransferLimits() and signalState2
		then signalState2
		else GetFIntCurrencyTransferMinAmount()
	local v3 = if GetFFlagCurrencyTransferUseBackendTransferLimits() and signalState3
		then signalState3
		else GetFIntCurrencyTransferMaxAmount()

	local signalState4 = if FFlagShowRemainingTransfersForNonPlus
		then SignalsReact.useSignalState(transferStore.getTransferBenefitSource)
		else nil

	local signalState5
	if FFlagShowRemainingTransfersForNonPlus then
		signalState5 = SignalsReact.useSignalState(transferStore.getNumFreeTransfersRemaining)
	end

	local numFreeTransfersRemaining
	if FFlagShowRemainingTransfersForNonPlus and signalState5 ~= nil then
		numFreeTransfersRemaining = formatNumber(LocalizationService.RobloxLocaleId, signalState5)
	end

	local localization2 = useLocalization({
		FreeTransfersRemaining = if FFlagShowRemainingTransfersForNonPlus and numFreeTransfersRemaining ~= nil and signalState5 ~= 1
			then {
				"Features.Transfers.RobuxTransfer.FreeTransfersRemaining",
				numFreeTransfersRemaining = numFreeTransfersRemaining,
			}
			else nil,

		FreeTransfersRemainingSingular = FFlagShowRemainingTransfersForNonPlus
			and signalState5 == 1
			and "Features.Transfers.RobuxTransfer.FreeTransfersRemainingSingular"
			or nil,
	})

	React.useEffect(function()
		if signalState == 0 or signalState >= v2 and signalState <= v3 then
			setState(false)
		end
	end, { signalState, v2, v3 })

	local onActivated = React.useCallback(function()
		if signalState and (signalState < v2 or signalState > v3) then
			setState(true)
			return
		end

		if signalState and signalState > robuxBalanceAmount then
			setTransferPromptState(transferStore, PromptState.TransferInsufficientBalance)
		else
			proceedToConfirm(transferStore, signalState or 0)
		end
	end, { transferStore, signalState, robuxBalanceAmount, v2, v3 })

	local callback = React.useCallback(function(value: number?)
		setSelectedAmount(value or 0)
	end, { setSelectedAmount })

	local callback2 = React.useCallback(function(a: boolean, b: boolean)
		if not a and b then
			if signalState and signalState > 0 and (signalState < v2 or signalState > v3) then
				setState(true)
			else
				onActivated()
			end
		end
	end, { onActivated, signalState, v2, v3 })

	local textBoxOnChangeRef = useTextBoxOnChangeRef(callback, callback2)
	local triggerOnClose = transferStore.triggerOnClose
	local ref2
	if GetFFlagCurrencyTransferFocusNavigation() then
		ref2 = useTransferSheetFocus(triggerOnClose)
	end

	local autoFocusTextBoxOnMount = useAutoFocusTextBoxOnMount(textBoxOnChangeRef, 0.05)
	local ref3 = React.useCallback(function(current)
		if current then
			ref.current = current
			autoFocusTextBoxOnMount(current)
		end
	end, { autoFocusTextBoxOnMount })

	local chips = React.useMemo(function()
		local list = {
			{ amount = 25, text = "25" },
			{ amount = 50, text = "50" },
			{ amount = 100, text = "100" },
			{ amount = 200, text = "200" },
		}

		if
			FFlagCurrencyTransferHideAmountChipsAboveMax
			or FFlagShowRemainingTransfersForNonPlus and signalState4 == TransferBenefitSource.Free
		then
			local result = {}
			for _, item in list do
				if item.amount <= v3 then
					table.insert(result, item)
				end
			end
			return result
		end
		return list
	end, { signalState4, v3 })

	local onChipSelected = React.useCallback(function(selectedAmount: number)
		setSelectedAmount(selectedAmount)

		if GetFFlagCurrencyTransferFlowUIImprovementFix() then
			local current = ref.current
			if current then
				current:ReleaseFocus()
			end
		end
	end, { setSelectedAmount })

	local flag = signalState > 0 and (signalState < v2 or signalState > v3)
	local v4 = state and flag
	local text = React.useMemo(
		function()
			if not v4 or not signalState or signalState <= 0 then
				return nil
			end
			if signalState < v2 then
				local formattedNumber = formatNumber(LocalizationService.RobloxLocaleId, v2)
				return transferLocaleFormat.substituteAmount(
					localization.LowerThanMinAmount or "",
					tostring(formattedNumber)
				)
			end
			if signalState > v3 then
				local formattedNumber = formatNumber(LocalizationService.RobloxLocaleId, v3)
				return transferLocaleFormat.substituteAmount(
					localization.GreaterThanMaxAmount or "",
					tostring(formattedNumber)
				)
			end
			return nil
		end,
		{
			v4,
			signalState,
			v2,
			v3,
			localization.LowerThanMinAmount,
			localization.GreaterThanMaxAmount,
		}
	)
	local isDisabled = React.useMemo(function()
		return not signalState or signalState <= 0
	end, { signalState })

	local scaledValue = useScaledValue(500)

	local snapPoints = React.useMemo(function()
		return { scaledValue, 0.62 }
	end, { scaledValue })

	local text2 = localization.Disclaimer

	if FFlagShowRemainingTransfersForNonPlus and signalState4 == TransferBenefitSource.Free and signalState5 ~= nil then
		if signalState5 == 1 then
			text2 = localization2.FreeTransfersRemainingSingular
		else
			text2 = localization2.FreeTransfersRemaining
		end
	end

	return React.createElement(Sheet.Root, {
		preferCenterSheet = true,
		snapPoints = snapPoints,
		onClose = triggerOnClose,
		ref = ref2,
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			TransferRobuxHeader = React.createElement(TransferRobuxHeader, {
				titleText = localization.SendRobux,
				robuxBalanceAmount = robuxBalanceAmount,
			}),
		}),
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				SheetContentContainer = React.createElement(
					View,
					{
						tag = "col align-x-center items-center gap-large size-full-0 auto-y padding-x-large padding-top-xxlarge",
					},
					{
						RobuxInputWrapper = if not v
							then React.createElement("Frame", {
								Size = UDim2.new(0, 0, 0, 0),
								BackgroundTransparency = 1,
								ClipsDescendants = true,
								LayoutOrder = 0,
							}, {
								RobuxInput = React.createElement("Frame", {
									Size = UDim2.new(0, 80, 0, 40),
									Position = UDim2.new(0, -10000, 0, 0),
									BackgroundTransparency = 1,
								}, {
									TextBox = React.createElement("TextBox", {
										Size = UDim2.new(1, 0, 1, 0),

										Text = if signalState and signalState > 0
											then tostring(signalState)
											else GetFFlagCurrencyTransferFixTextBoxInput() and "" or "0",
										PlaceholderText = "",
										TextInputType = Enum.TextInputType.Number,
										BackgroundTransparency = 1,

										ClearTextOnFocus = not GetFFlagCurrencyTransferFlowUIImprovementFix(),
										ref = ref3,
									}),
								}),
							})
							else nil,

						ThumbnailAndAmountArea = React.createElement("Frame", {
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							BackgroundTransparency = 1,
							LayoutOrder = 1,
						}, {
							Content = React.createElement(
								View,
								{
									tag = "col align-x-center items-center gap-xlarge size-full-0 auto-y padding-top-xlarge",
								},
								{
									RecipientProfile = if recipient and recipient.targetId
										then React.createElement(TransferProfileThumbnail, {
											userId = tostring(recipient.targetId),
											username = if GetFFlagCurrencyTransferFlowUIImprovementFix()
												then nil
												else recipient.targetName,
											displayName = if GetFFlagCurrencyTransferFlowUIImprovementFix()
												then recipient.targetDisplayName
												else nil,
											showUsername = true,

											size = UDim2.fromOffset(60, 60),
											layoutOrder = 1,
											thumbnailSize = Enum.ThumbnailSize.Size48x48,
										})
										else nil,

									AmountContainer = React.createElement(
										View,
										{ tag = "col align-x-center gap-large size-full-1600", LayoutOrder = 2 },
										{
											ThumbnailAmountGap = React.createElement(View, {
												tag = "size-full-0",
												Size = UDim2.new(1, 0, 0, 20),
												LayoutOrder = 1,
											}),
											AmountRow = React.createElement(
												View,
												{ tag = "row align-x-center align-y-center", LayoutOrder = 2 },
												{
													AmountWrapper = React.createElement("Frame", {
														AutomaticSize = Enum.AutomaticSize.XY,
														BackgroundTransparency = 1,
														LayoutOrder = 1,
													}, {
														SelectedAmountDisplay = if not v
															then React.createElement(RobuxText, {
																amount = signalState,
																layoutOrder = 1,
															})
															else nil,

														DesktopInputRow = if v
															then React.createElement("Frame", {
																AutomaticSize = Enum.AutomaticSize.XY,
																BackgroundTransparency = 1,
																LayoutOrder = 1,
															}, {
																Layout = React.createElement("UIListLayout", {
																	FillDirection = Enum.FillDirection.Horizontal,
																	VerticalAlignment = Enum.VerticalAlignment.Center,
																	SortOrder = Enum.SortOrder.LayoutOrder,
																	Padding = UDim.new(0, 4),
																}),
																RobuxIconWrapper = React.createElement("Frame", {
																	Size = UDim2.fromOffset(
																		math.round(tokens.Typography.HeadingLarge.FontSize),
																		math.round(tokens.Typography.DisplaySmall.FontSize)
																	),
																	BackgroundTransparency = 1,
																	LayoutOrder = 1,
																}, {
																	RobuxIcon = React.createElement(Icon, {
																		name = "robux",
																		size = tokens.Typography.HeadingLarge.FontSize,
																		style = tokens.Color.Content.Emphasis,
																		AnchorPoint = Vector2.new(0.5, 0.5),
																		Position = UDim2.new(0.5, 0, 0.5, 4),
																	}),
																}),
																DesktopTextBox = React.createElement("TextBox", {
																	Text = if signalState and signalState > 0
																		then tostring(signalState)
																		else "",
																	PlaceholderText = "0",

																	TextInputType = Enum.TextInputType.Number,
																	BackgroundTransparency = 1,
																	FontFace = normalizeFontFace(tokens.Typography.DisplaySmall.Font),
																	TextSize = tokens.Typography.DisplaySmall.FontSize,
																	TextColor3 = tokens.Color.Content.Emphasis.Color3,
																	PlaceholderColor3 = tokens.Color.Content.Emphasis.Color3,
																	AutomaticSize = Enum.AutomaticSize.X,
																	Size = UDim2.fromOffset(
																		0,
																		math.round(tokens.Typography.DisplaySmall.FontSize)
																	),
																	ClearTextOnFocus = false,
																	LayoutOrder = 2,
																	ref = ref3,
																}),
															})
															else nil,

														AmountTapTarget = if not v
															then React.createElement("TextButton", {
																Size = UDim2.new(1, 0, 1, 0),
																Position = UDim2.new(0, 0, 0, 0),
																Text = "",
																BackgroundTransparency = 1,
																ZIndex = 2,
																[React.Event.Activated] = function()
																	if ref.current then
																		ref.current:CaptureFocus()
																	end
																end,
															})
															else nil,
													}),
												}
											),

											ErrorSlot = React.createElement(View, {
												tag = "col align-x-center align-y-center size-full-0 padding-top-medium",
												Size = UDim2.new(1, 0, 0, 40),
												LayoutOrder = 3,
											}, {
												ValidationErrorText = if text
													then React.createElement(Text, {
														Text = text,
														tag = "auto-xy text-caption-small text-align-x-center content-system-alert",
														LayoutOrder = 1,
													})
													else nil,
											}),
										}
									),
								}
							),

							TapToFocusOverlay = if not v
								then React.createElement("TextButton", {
									Size = UDim2.new(1, 0, 1, 0),
									Position = UDim2.new(0, 0, 0, 0),
									Text = "",
									BackgroundTransparency = 1,
									ZIndex = 2,
									[React.Event.Activated] = function()
										if ref.current then
											ref.current:CaptureFocus()
										end
									end,
								})
								else nil,
						}),

						AmountChips = React.createElement(
							View,
							{ tag = "col align-x-center size-full-1600 auto-y", LayoutOrder = 2, ZIndex = 3 },
							{
								Chips = React.createElement(TransferAmountOptionChips, {
									chips = chips,
									onChipSelected = onChipSelected,
									selectedAmount = signalState,
									layoutOrder = 1,
								}),
							}
						),
					}
				),
			}
		),
		Actions = React.createElement(
			Sheet.Actions,
			{ LayoutOrder = 3 },
			{
				React.createElement(
					View,
					{ tag = "col align-x-center align-y-center gap-medium size-full-1000" },
					{
						React.createElement(
							View,
							{ tag = "row gap-small size-full-0 auto-y", LayoutOrder = 1 },
							{
								React.createElement(Button, {
									text = localization.Next,
									onActivated = onActivated,
									variant = ButtonVariant.Emphasis,
									fillBehavior = FillBehavior.Fill,
									isDisabled = isDisabled,
								}),
							}
						),
						Disclaimer = React.createElement(Text, {
							Text = text2,
							tag = "wrap size-full-0 auto-y text-caption-small text-wrap text-align-x-center",
							LayoutOrder = 2,
						}),
					}
				),
			}
		),
	})
end

return TransferRobuxInputSheet