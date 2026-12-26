local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)
local TransferLocalizationKeys = require(CurrencyTransfers.Localization.TransferLocalizationKeys)
local transferLocaleFormat = require(CurrencyTransfers.Localization.transferLocaleFormat)
local SignalsReact = require(parent.SignalsReact)
local LocalizationService = game:GetService("LocalizationService")

local Foundation = require(parent.Foundation)
local Snackbar_DEPRECATED = Foundation.Snackbar_DEPRECATED
local Enums = Foundation.Enums

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local handleReceiveComplete = require(CurrencyTransfers.Actions.Receive.handleReceiveComplete)

local useTransferStore = require(CurrencyTransfers.Hooks.useTransferStore)

local formatNumber = require(CurrencyTransfers.Utils.formatNumber)

local function ReceiveRobuxSuccessToast(_)
	local localization = useLocalization(TransferLocalizationKeys.Presets.ReceiveRobuxSuccessToast)

	local transferStore = useTransferStore()
	local signalState = SignalsReact.useSignalState(transferStore.getRobuxTransfer)
	local signalState2 = SignalsReact.useSignalState(transferStore.getIsAlreadyAccepted)

	local receivingAmount = if signalState then signalState.receivingAmount or signalState.transferAmount else 0
	local formattedNumber = formatNumber(LocalizationService.RobloxLocaleId, receivingAmount)
	local title = React.useMemo(
		function()
			if signalState2 then
				return localization.AlreadyAcceptedNotification
			end
			return transferLocaleFormat.substituteAmount(localization.SuccessNotification, tostring(formattedNumber))
		end,
		{ signalState2, formattedNumber, localization.SuccessNotification, localization.AlreadyAcceptedNotification }
	)

	local ref = React.useRef(nil)
	React.useEffect(function()
		if ref.current then
			task.cancel(ref.current)
		end

		ref.current = task.delay(5, function()
			handleReceiveComplete(transferStore)
		end)

		return function()
			if ref.current then
				task.cancel(ref.current)
				ref.current = nil
			end
		end
	end, {})

	return React.createElement(Snackbar_DEPRECATED, {
		title = title,
		icon = if not signalState2
			then {
				name = Enums.IconName.CircleCheck,
				variant = Enums.IconVariant.Filled,
			}
			else nil,

		Position = UDim2.new(0.5, 0, 0, 50),
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 100,
		onClose = function()
			handleReceiveComplete(transferStore)
		end,
	})
end

return ReceiveRobuxSuccessToast