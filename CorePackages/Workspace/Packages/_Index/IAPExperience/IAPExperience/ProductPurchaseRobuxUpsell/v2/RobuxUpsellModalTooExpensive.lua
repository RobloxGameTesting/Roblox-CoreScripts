local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.AppLocales).Localization
local Localization2 = require(parent.Localization)
local LocalizationProvider = Localization2.LocalizationProvider
local useLocalization = Localization2.Hooks.useLocalization

local ProductDetails = require(Package.Generic.ProductDetails)
local RobuxUpsellModalTitle = require(script.Parent.RobuxUpsellModalTitle)
local RobuxUpsellModalFooter = require(script.Parent.RobuxUpsellModalFooter)

local formatNumber = require(Package.Utility.formatNumber)
local logger = require(Package.Utility.logger)
local getAppContext = require(Package.Utility.getAppContext)

local default = require(parent.LoggingProtocol).default
local TooExpensiveUpsellCounter = require(Package.Generic.Events.TooExpensiveUpsellCounter)
local TooExpensiveUpsellShownCounter = TooExpensiveUpsellCounter.TooExpensiveUpsellShownCounter

local function MiddleContent(props)
	local localization = useLocalization({ DontHaveEnough = "IAPExperience.InsufficientRobux.Text.BuyRobux" })

	local difference = props.product.itemRobuxCost - props.balanceAmount
	local text = utf8.char(57346) .. " " .. formatNumber(LocalizationService.RobloxLocaleId, difference)
	local dontHaveEnoughText = localization.DontHaveEnough:gsub("{robux}", text)

	return React.createElement(
		View,
		{ tag = "col gap-xxlarge auto-y size-full-0 align-x-center align-y-center" },
		{
			ProductDetails = React.createElement(ProductDetails, {
				layoutOrder = 1,
				isPortrait = props.isPortrait,
				model = props.product.model,
				itemIcon = props.product.itemIcon,
				itemName = props.product.itemName,
				itemRobuxCost = props.product.itemRobuxCost,
			}),
			BuyRobuxDetails = React.createElement(Text, {
				LayoutOrder = 2,
				Text = dontHaveEnoughText,
				padding = { bottom = UDim.new(0, -12) },
				tag = "auto-xy text-label-medium content-emphasis text-align-x-center size-full-0",
			}),
		}
	)
end

local function ButtonStackInfo(p)
	local localization = useLocalization({
		RobuxStoreButton = "IAPExperience.InsufficientRobux.Action.RobuxStore",
		ButtonCancel = "IAPExperience.InsufficientRobux.Action.Cancel",
	})
	return {
		forcedFillDirection = Enum.FillDirection.Vertical,
		buttons = if p.isQuest
			then {
				{
					props = {
						onActivated = p.buttons.cancelPurchaseActivated,
						text = localization.ButtonCancel,
						inputIcon = p.buttons.cancelControllerIcon,
					},
				},
			}
			else {
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						onActivated = p.buttons.buyItemActivated,
						text = localization.RobuxStoreButton,
						inputIcon = p.buttons.buyItemControllerIcon,
					},
				},
			},
	}
end

local function RobuxUpsellModalTooExpensive(props)
	React.useEffect(function()
		logger.debug({
			message = "Too Expensive Upsell Modal Shown",
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
			appContext = getAppContext(),
		})
		default:logRobloxTelemetryCounter(TooExpensiveUpsellShownCounter, 1, {
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
			appContext = getAppContext(),
		})
	end, {})
	return React.createElement(InteractiveAlert, {
		screenSize = props.screenSize,
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.new(0.5, 0, 0.5, 0),
		title = "",
		titleContent = function()
			return React.createElement(RobuxUpsellModalTitle, {
				balanceAmount = props.balanceAmount,
				cancelPurchaseActivated = props.buttons.cancelPurchaseActivated,
			})
		end,
		middleContent = function()
			return React.createElement(MiddleContent, {
				product = props.product,
				balanceAmount = props.balanceAmount,
				isQuest = props.isQuest,
				isPortrait = props.screenSize.X < props.screenSize.Y,
			})
		end,
		buttonStackInfo = ButtonStackInfo({
			buttons = props.buttons,
			isQuest = props.isQuest,
		}),
		footerContent = function()
			return React.createElement(RobuxUpsellModalFooter)
		end,
	})
end

local function RobuxUpsellModalTooExpensiveContainer(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			RobuxUpsellModalTooExpensive = React.createElement(RobuxUpsellModalTooExpensive, props),
		}
	)
end

return RobuxUpsellModalTooExpensiveContainer