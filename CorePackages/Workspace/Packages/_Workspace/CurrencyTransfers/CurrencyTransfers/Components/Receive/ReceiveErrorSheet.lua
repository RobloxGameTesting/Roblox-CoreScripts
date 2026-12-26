local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local getTransferRequestByIdRequest = require(CurrencyTransfers.NetworkRequests.getTransferRequestByIdRequest)
local useUserNameFromUserId = require(CurrencyTransfers.Hooks.useUserNameFromUserId)
local TransferLocalizationKeys = require(CurrencyTransfers.Localization.TransferLocalizationKeys)
local transferLocaleFormat = require(CurrencyTransfers.Localization.transferLocaleFormat)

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

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local function getErrorMessageAndButton(failureReason, localization, p: string?) -- 1 equivalent call inferred from this helper
	if not failureReason then
		return localization.GenericError, localization.TryAgain
	end

	local v = localization.OK

	local v2

	if failureReason == FailureReason.TransferDisabledForUser then
		v2 = localization.AccountDisabled
	elseif failureReason == FailureReason.TransferExpired then
		v2 = transferLocaleFormat.substituteUsername(localization.TransferExpired, tostring(p))
	else
		v2 = localization.GenericError
		v = localization.TryAgain
	end

	return v2, v
end

local GetFFlagCurrencyTransferFocusNavigation = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFocusNavigation)
local useTransferSheetFocus = require(CurrencyTransfers.Hooks.useTransferSheetFocus)

local function ReceiveErrorSheet(_)
	local transferStore = useTransferStore()
	local tokens = useTokens()
	local signalState = SignalsReact.useSignalState(transferStore.getErrorTransferModel)
	local signalState2 = SignalsReact.useSignalState(transferStore.getSender)
	local signalState3 = SignalsReact.useSignalState(transferStore.getRobuxTransfer)
	local transferRequestId = SignalsReact.useSignalState(transferStore.getTransferRequestId)
	local triggerOnClose = transferStore.triggerOnClose

	local failureReason = if signalState then signalState.failureReason else nil
	local isTransferExpired = failureReason == FailureReason.TransferExpired

	React.useEffect(function()
		if not isTransferExpired or signalState2 or signalState3 and signalState3.sender or not transferRequestId then
			return
		end

		getTransferRequestByIdRequest({ transferRequestId = transferRequestId }, nil, transferStore.getNetworkImpl())
			:andThen(function(p)
				if p and p.transfer and p.transfer.sender then
					transferStore.setSender(p.transfer.sender)
				end
			end)
			:catch(function() end)
	end, { isTransferExpired, transferRequestId, signalState2, signalState3 })

	local v = signalState2 or signalState3 and signalState3.sender or nil
	local targetId = if v then v.targetId else nil

	local userNameFromUserId = useUserNameFromUserId(if isTransferExpired and targetId and targetId ~= 0 then targetId else nil)

	local v2
	if v and (v.targetName or v.targetDisplayName) then
		v2 = v.targetName or v.targetDisplayName
	elseif isTransferExpired and userNameFromUserId and userNameFromUserId ~= "" then
		v2 = userNameFromUserId
	end

	local localization = useLocalization(TransferLocalizationKeys.Presets.ReceiveErrorSheet)
	local errorMessageAndButton, text = getErrorMessageAndButton(failureReason, localization, v2) -- inferred equivalent call

	local ref, ref2
	if GetFFlagCurrencyTransferFocusNavigation() then
		ref, ref2 = useTransferSheetFocus(triggerOnClose)
	end

	return React.createElement(Sheet.Root, {
		preferCenterSheet = true,
		snapPoints = { useScaledValue(300), 0.5 },
		onClose = triggerOnClose,
		ref = ref,
	}, {
		Content = React.createElement(
			Sheet.Content,
			{ LayoutOrder = 1 },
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
			{ LayoutOrder = 2 },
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

return ReceiveErrorSheet