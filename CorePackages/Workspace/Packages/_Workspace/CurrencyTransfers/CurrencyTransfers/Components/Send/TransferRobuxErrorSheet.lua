local ContentProvider = game:GetService("ContentProvider")

local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local getBalanceRequest = require(CurrencyTransfers.NetworkRequests.getBalanceRequest)
local useUserNameFromUserId = require(CurrencyTransfers.Hooks.useUserNameFromUserId)
local TransferLocalizationKeys = require(CurrencyTransfers.Localization.TransferLocalizationKeys)
local transferLocaleFormat = require(CurrencyTransfers.Localization.transferLocaleFormat)

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local AppPage = require(parent.RobloxAppEnums).AppPage
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local TransferOrigination = require(CurrencyTransfers.Enums.TransferOrigination)
local WebViewServiceWrapper = require(CurrencyTransfers.Utils.WebViewServiceWrapper)

local Foundation = require(parent.Foundation)
local Sheet = Foundation.Sheet
local View = Foundation.View
local Text = Foundation.Text
local Button = Foundation.Button
local Icon = Foundation.Icon
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens
local Enums = Foundation.Enums

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local FailureReason = require(CurrencyTransfers.Enums.FailureReason)

local GetFIntCurrencyTransferMinAmount = require(CurrencyTransfers.Flags.GetFIntCurrencyTransferMinAmount)
local GetFIntCurrencyTransferMaxAmount = require(CurrencyTransfers.Flags.GetFIntCurrencyTransferMaxAmount)

local GetFFlagCurrencyTransferUseBackendTransferLimits = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferUseBackendTransferLimits)

local GetFFlagCurrencyTransferReceiveLimitExceededError = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferReceiveLimitExceededError)
local GetFFlagEnableLimitHit2SVUpsell = require(CurrencyTransfers.Flags.GetFFlagEnableLimitHit2SVUpsell)

local TransferRobuxHeader = require(CurrencyTransfers.Components.Generic.TransferRobuxHeader)
local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local function getErrorMessageAndButton(failureReason, localization, value: string?, p, p2, flag)
	if not failureReason then
		return localization.GenericError, localization.TryAgain
	end

	local v = localization.OK

	local v2

	if GetFFlagEnableLimitHit2SVUpsell() then
		if failureReason == FailureReason.TransferDailyLimitExceeded then
			if flag then
				v2 = localization.DailyLimitTwoStepVerificationUpsell
				v = localization.TurnOnTwoStepVerification
			else
				v2 = localization.DailyLimitExceeded
			end
		elseif failureReason == FailureReason.TransferMonthlyLimitExceeded then
			if flag then
				v2 = localization.MonthlyLimitTwoStepVerificationUpsell
				v = localization.TurnOnTwoStepVerification
			else
				v2 = localization.MonthlyLimitExceeded
			end
		elseif failureReason == FailureReason.TransferDisabledForUser then
			v2 = localization.AccountDisabled
		elseif
			GetFFlagCurrencyTransferReceiveLimitExceededError()
			and failureReason == FailureReason.ReceiveLimitExceeded
		then
			v2 = localization.ReceiveLimitExceeded
		elseif failureReason == FailureReason.ReceiverNotAllowed then
			v2 = transferLocaleFormat.substituteUsername(localization.ReceiverNotAllowed, value or "")
		elseif failureReason == FailureReason.TransferAmountBelowMinimum then
			v2 = transferLocaleFormat.substituteMinAmount(
				localization.TransferAmountBelowMinimum,
				tostring(p)
			)
			v = localization.TryAgain
		elseif failureReason == FailureReason.TransferAmountExceedsMaximum then
			v2 = transferLocaleFormat.substituteMaxAmount(
				localization.TransferAmountExceedsMaximum,
				tostring(p2)
			)
			v = localization.TryAgain
		elseif failureReason == FailureReason.TransferAmountExceedsNonSecuredMaximum then
			v2 = transferLocaleFormat.substituteMaxAmount(
				localization.TransferAmountExceedsMaximum,
				tostring(p2)
			)
			v = localization.TryAgain
		else
			v2 = localization.GenericError
			v = localization.TryAgain
		end
	elseif failureReason == FailureReason.TransferDailyLimitExceeded then
		v2 = localization.DailyLimitExceeded
	elseif failureReason == FailureReason.TransferMonthlyLimitExceeded then
		v2 = localization.MonthlyLimitExceeded
	elseif failureReason == FailureReason.TransferDisabledForUser then
		v2 = localization.AccountDisabled
	elseif
		GetFFlagCurrencyTransferReceiveLimitExceededError()
		and failureReason == FailureReason.ReceiveLimitExceeded
	then
		v2 = localization.ReceiveLimitExceeded
	elseif failureReason == FailureReason.ReceiverNotAllowed then
		v2 = transferLocaleFormat.substituteUsername(localization.ReceiverNotAllowed, value or "")
	elseif failureReason == FailureReason.TransferAmountBelowMinimum then
		v2 = transferLocaleFormat.substituteMinAmount(
			localization.TransferAmountBelowMinimum,
			tostring(p)
		)
		v = localization.TryAgain
	elseif failureReason == FailureReason.TransferAmountExceedsMaximum then
		v2 = transferLocaleFormat.substituteMaxAmount(
			localization.TransferAmountExceedsMaximum,
			tostring(p2)
		)
		v = localization.TryAgain
	elseif failureReason == FailureReason.TransferAmountExceedsNonSecuredMaximum then
		v2 = transferLocaleFormat.substituteMaxAmount(
			localization.TransferAmountExceedsMaximum,
			tostring(p2)
		)
		v = localization.TryAgain
	else
		v2 = localization.GenericError
		v = localization.TryAgain
	end

	return v2, v
end

local GetFFlagCurrencyTransferFocusNavigation = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFocusNavigation)
local useTransferSheetFocus = require(CurrencyTransfers.Hooks.useTransferSheetFocus)

local function TransferRobuxErrorSheet(_)
	local transferStore = useTransferStore()
	local tokens = useTokens()
	local robuxBalanceAmount = SignalsReact.useSignalState(transferStore.getRobuxBalanceAmount) or 0
	local balanceReceived = transferStore.getBalanceReceivedFromApi(false)
	local errorTransferModel = transferStore.getErrorTransferModel(false)
	local recipient = transferStore.getRecipient(false)
	local recipientUserId = transferStore.getRecipientUserId(false)
	local triggerOnClose = transferStore.triggerOnClose
	local ref, ref2
	if GetFFlagCurrencyTransferFocusNavigation() then
		ref, ref2 = useTransferSheetFocus(triggerOnClose)
	end

	if GetFFlagEnableLimitHit2SVUpsell() then
		local dispatch = useDispatch()

		local failureReason = if errorTransferModel then errorTransferModel.failureReason else nil
		local v = failureReason == FailureReason.ReceiverNotAllowed
			and not recipient
			and recipientUserId
			and recipientUserId ~= 0

		local userNameFromUserId = useUserNameFromUserId(
			if v and recipientUserId and recipientUserId ~= 0 then recipientUserId else nil
		)

		local isEligibleForElevatedLimitUpsell
		if errorTransferModel then
			isEligibleForElevatedLimitUpsell = errorTransferModel.isEligibleForElevatedLimitUpsell
		else
			isEligibleForElevatedLimitUpsell = false
		end

		local v2 = (
			failureReason == FailureReason.TransferDailyLimitExceeded
			or failureReason == FailureReason.TransferMonthlyLimitExceeded
		)
			and isEligibleForElevatedLimitUpsell

		local name = if v2 then Enums.IconName.CircleArrowUp else Enums.IconName.TriangleExclamation

		local function handleButtonActivated()
			triggerOnClose()
			if v2 then
				local transferOrigination = transferStore.getTransferOrigination(false)
				if transferOrigination == TransferOrigination.InExperience then
					local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")
					text = string.gsub(text, "http:", "https:")
					local url = text .. "my/account#!/robux"
					WebViewServiceWrapper.new({
						url = url,
						title = "Robux",
					}):open()
				else
					dispatch(navigateDown({
						name = AppPage.SettingsSubPage,
						detail = UrlBuilder.static.settings.robux(),
						extraProps = { titleKey = "Feature.AccountSettings.Heading.Tab.Robux" },
					}))
				end
			end
		end

		React.useEffect(function()
			if balanceReceived then
				return
			end
			getBalanceRequest(nil, transferStore.getNetworkImpl())
				:andThen(function(robuxBalanceAmount)
					transferStore.setRobuxBalanceAmount(robuxBalanceAmount)
					transferStore.setBalanceReceivedFromApi(true)
				end)
				:catch(function() end)
		end, { balanceReceived })

		local localization = useLocalization(TransferLocalizationKeys.Presets.TransferRobuxErrorSheet)

		local signalState = SignalsReact.useSignalState(transferStore.getMinimumTransferAmount)
		local signalState2 = SignalsReact.useSignalState(transferStore.getMaximumTransferAmount)
		local v3
		if GetFFlagCurrencyTransferUseBackendTransferLimits() and signalState then
			v3 = signalState
		else
			v3 = GetFIntCurrencyTransferMinAmount()
		end
		local v4
		if GetFFlagCurrencyTransferUseBackendTransferLimits() and signalState2 then
			v4 = signalState2
		else
			v4 = GetFIntCurrencyTransferMaxAmount()
		end

		local v5
		if recipient and (recipient.targetName or recipient.targetDisplayName) then
			v5 = recipient.targetName or recipient.targetDisplayName
		elseif v and userNameFromUserId and userNameFromUserId ~= "" then
			v5 = userNameFromUserId
		end

		local errorMessageAndButton, text = getErrorMessageAndButton(
			failureReason,
			localization,
			v5 or "",
			v3,
			v4,
			isEligibleForElevatedLimitUpsell
		)

		return React.createElement(Sheet.Root, {
			preferCenterSheet = true,
			snapPoints = { useScaledValue(300), 0.5 },
			onClose = triggerOnClose,
			ref = ref,
		}, {
			Header = React.createElement(Sheet.Header, {}, {
				TransferRobuxHeader = React.createElement(TransferRobuxHeader, {
					titleText = localization.SendRobux or "",
					robuxBalanceAmount = robuxBalanceAmount,
				}),
			}),
			Content = React.createElement(
				Sheet.Content,
				{ LayoutOrder = 2 },
				{
					SheetContentContainer = React.createElement(
						View,
						{ tag = "col gap-xlarge auto-y size-full-0 align-x-center align-y-center padding-top-xlarge" },
						{
							ErrorIconContainer = React.createElement(
								View,
								{
									tag = "size-1200-1200 radius-circle align-x-center align-y-center bg-inverse-emphasis",
									LayoutOrder = 1,
								},
								{
									ErrorIcon = React.createElement(Icon, {
										name = name,
										size = tokens.Size.Size_1200,
										tag = "content-inverse-emphasis",
									}),
								}
							),
							ErrorMessage = React.createElement(Text, {
								Text = errorMessageAndButton,
								tag = "text-body-large content-emphasis text-align-x-center auto-y text-wrap",
								Size = UDim2.new(1, 0, 0, 0),
								LayoutOrder = 2,
							}),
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
						{ tag = "col auto-y align-y-center align-x-center size-full-0 gap-small" },
						{
							React.createElement(
								View,
								{ tag = "row auto-y size-full-0 gap-small" },
								{
									React.createElement(Button, {
										ref = ref2,
										text = text,
										onActivated = handleButtonActivated,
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
	local failureReason = if errorTransferModel then errorTransferModel.failureReason else nil
	local v = failureReason == FailureReason.ReceiverNotAllowed
		and not recipient
		and recipientUserId
		and recipientUserId ~= 0

	local userNameFromUserId = useUserNameFromUserId(
		if v and recipientUserId and recipientUserId ~= 0 then recipientUserId else nil
	)

	React.useEffect(function()
		if balanceReceived then
			return
		end
		getBalanceRequest(nil, transferStore.getNetworkImpl())
			:andThen(function(robuxBalanceAmount)
				transferStore.setRobuxBalanceAmount(robuxBalanceAmount)
				transferStore.setBalanceReceivedFromApi(true)
			end)
			:catch(function() end)
	end, { balanceReceived })

	local localization = useLocalization(TransferLocalizationKeys.Presets.TransferRobuxErrorSheet)

	local signalState = SignalsReact.useSignalState(transferStore.getMinimumTransferAmount)
	local signalState2 = SignalsReact.useSignalState(transferStore.getMaximumTransferAmount)
	local v2
	if GetFFlagCurrencyTransferUseBackendTransferLimits() and signalState then
		v2 = signalState
	else
		v2 = GetFIntCurrencyTransferMinAmount()
	end
	local v3
	if GetFFlagCurrencyTransferUseBackendTransferLimits() and signalState2 then
		v3 = signalState2
	else
		v3 = GetFIntCurrencyTransferMaxAmount()
	end

	local v4
	if recipient and (recipient.targetName or recipient.targetDisplayName) then
		v4 = recipient.targetName or recipient.targetDisplayName
	elseif v and userNameFromUserId and userNameFromUserId ~= "" then
		v4 = userNameFromUserId
	end

	local errorMessageAndButton, text = getErrorMessageAndButton(
		failureReason,
		localization,
		v4 or "",
		v2,
		v3,
		false
	)

	return React.createElement(Sheet.Root, {
		preferCenterSheet = true,
		snapPoints = { useScaledValue(300), 0.5 },
		onClose = triggerOnClose,
		ref = ref,
	}, {
		Header = React.createElement(Sheet.Header, {}, {
			TransferRobuxHeader = React.createElement(TransferRobuxHeader, {
				titleText = localization.SendRobux or "",
				robuxBalanceAmount = robuxBalanceAmount,
			}),
		}),
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 2 },
			{
				SheetContentContainer = React.createElement(
					View,
					{ tag = "col gap-xlarge auto-y size-full-0 align-x-center align-y-center padding-top-xlarge" },
					{
						ErrorIconContainer = React.createElement(
							View,
							{
								tag = "size-1200-1200 radius-circle align-x-center align-y-center bg-inverse-emphasis",
								LayoutOrder = 1,
							},
							{
								ErrorIcon = React.createElement(Icon, {
									name = Enums.IconName.TriangleExclamation,
									size = tokens.Size.Size_1200,
									tag = "content-inverse-emphasis",
								}),
							}
						),
						ErrorMessage = React.createElement(Text, {
							Text = errorMessageAndButton,
							tag = "text-body-large content-emphasis text-align-x-center auto-y text-wrap",
							Size = UDim2.new(1, 0, 0, 0),
							LayoutOrder = 2,
						}),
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
					{ tag = "col auto-y align-y-center align-x-center size-full-0 gap-small" },
					{
						React.createElement(
							View,
							{ tag = "row auto-y size-full-0 gap-small" },
							{
								React.createElement(Button, {
									ref = ref2,
									text = text,
									onActivated = triggerOnClose,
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

return TransferRobuxErrorSheet