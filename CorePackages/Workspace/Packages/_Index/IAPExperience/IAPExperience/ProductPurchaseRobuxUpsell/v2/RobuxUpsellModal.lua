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
local RobuxUpsellModalUpsellDetailsWithBonus = require(script.Parent.RobuxUpsellModalUpsellDetailsWithBonus)

local formatNumber = require(Package.Utility.formatNumber)
local logger = require(Package.Utility.logger)
local getAppContext = require(Package.Utility.getAppContext)

local default = require(parent.LoggingProtocol).default
local SinglePackageUpsellCounter = require(Package.Generic.Events.SinglePackageUpsellCounter)
local SinglePackageUpsellShownCounter = SinglePackageUpsellCounter.SinglePackageUpsellShownCounter
local SinglePackageUpsellModalClosedCounter = SinglePackageUpsellCounter.SinglePackageUpsellModalClosedCounter
local SinglePackageUpsellModalBuyClickedCounter = SinglePackageUpsellCounter.SinglePackageUpsellModalBuyClickedCounter

local VirtualItemBadgeType = require(Package.Enums.VirtualItemBadgeType)

local useDefaultFocusBehavior = require(parent.ReactFocusNavigation).useDefaultFocusBehavior

local FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt = require(Package.Flags.FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt)

local function MiddleContent(props)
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
				badgeType = props.product.badgeType,
			}),
			UpsellPackageDetails = if props.upsell.robuxPurchaseAmountBeforeBonus
				then React.createElement(RobuxUpsellModalUpsellDetailsWithBonus, {
					layoutOrder = 2,
					priceString = props.upsell.robuxPurchaseCost or "",
					robuxAmount = props.upsell.robuxPurchaseAmountBeforeBonus,
					bonusAmount = props.upsell.robuxPurchaseAmount - props.upsell.robuxPurchaseAmountBeforeBonus,
				})
				else React.createElement(
					View,
					{
						LayoutOrder = 2,
						tag = "row flex-between size-full-1400 align-y-center bg-surface-300 radius-medium padding-large stroke-system-contrast stroke-thick",
					},
					{
						RobuxAmountContainer = React.createElement(
							View,
							{ tag = "auto-xy row gap-small" },
							{
								RobuxAmount = React.createElement(Text, {
									LayoutOrder = 1,
									Text = utf8.char(57346) .. " "
										.. formatNumber(
											LocalizationService.RobloxLocaleId,
											props.upsell.robuxPurchaseAmount
										),
									tag = "auto-xy text-title-large content-emphasis text-align-x-left",
								}),
							}
						),
						RobuxPrice = React.createElement(Text, {
							LayoutOrder = 2,
							Text = props.upsell.robuxPurchaseCost or "",
							tag = "auto-xy text-title-large content-emphasis text-align-x-right",
						}),
					}
				),
		}
	)
end

local function ButtonStackInfo(p)
	local localization = useLocalization({
		BuyRobuxButton = p.buttons.opensBuyRobuxPage and "IAPExperience.RobuxUpsell.Action.BuyRobux"
			or "IAPExperience.RobuxUpsell.Action.BuyRobuxAndItem",
		ButtonCancel = "IAPExperience.RobuxUpsell.Action.Cancel",
		LoadingText = "IAPExperience.RobuxUpsell.Text.Loading",
	})

	local vertical = Enum.FillDirection.Vertical
	local buttons

	if p.isQuest then
		buttons = {
			{
				props = {
					onActivated = p.buttons.cancelPurchaseActivated,
					text = localization.ButtonCancel,
					inputIcon = p.buttons.cancelControllerIcon,
				},
			},
		}
	else
		buttons = {
			{
				buttonType = ButtonType.PrimaryContextual,
				props = {
					isDisabled = p.buttons.buyItemDisabled,
					isDelayedInput = p.buttons.buyItemisDelayedInput,
					enableInputDelayed = p.buttons.buyItemEnableInputDelayed,
					onActivated = p.buttons.buyItemActivated,
					text = localization.BuyRobuxButton,
					inputIcon = p.buttons.buyItemControllerIcon,
					buttonRef = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then p.buttons.buttonRef else nil,
				},
			},
		}
	end

	local v = {
		forcedFillDirection = vertical,
		disableGamepadRefs = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then true else nil,
		buttons = buttons,
	}
	return v
end

local function RobuxUpsellModal(props)
	local buttonRef, v
	if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then
		buttonRef, v = useDefaultFocusBehavior()
	end

	React.useEffect(function()
		logger.debug({
			message = "Single Package Upsell Modal Shown",
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
			appContext = getAppContext(),
			buyRobuxVariant = if props.buttons.opensBuyRobuxPage == nil then 0
				elseif props.buttons.opensBuyRobuxPage then 1
				else 2,
		})
		default:logRobloxTelemetryCounter(SinglePackageUpsellShownCounter, 1, {
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
			appContext = getAppContext(),
			buyRobuxVariant = if props.buttons.opensBuyRobuxPage == nil then 0
				elseif props.buttons.opensBuyRobuxPage then 1
				else 2,
		})
	end, {})

	local function cancelPurchaseActivated()
		logger.debug({ message = "Single Package Upsell Modal Closed" })
		default:logRobloxTelemetryCounter(SinglePackageUpsellModalClosedCounter, 1, { appContext = getAppContext() })
		props.buttons.cancelPurchaseActivated()
	end

	local buyItemActivated = props.buttons.buyItemActivated
	local function buyItemActivated2()
		logger.debug({ message = "Single Package Upsell Modal Buy Clicked" })
		default:logRobloxTelemetryCounter(SinglePackageUpsellModalBuyClickedCounter, 1, {
			appContext = getAppContext(),
		})
		buyItemActivated()
	end
	props.buttons.buyItemActivated = buyItemActivated2
	if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then
		props.buttons.buttonRef = buttonRef
	end

	return React.createElement(InteractiveAlert, {
		defaultChildRef = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then v else nil,
		screenSize = props.screenSize,
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.new(0.5, 0, 0.5, 0),
		title = "",
		titleContent = function()
			return React.createElement(RobuxUpsellModalTitle, {
				balanceAmount = props.upsell.balanceAmount,
				cancelPurchaseActivated = cancelPurchaseActivated,
			})
		end,
		middleContent = function()
			return React.createElement(MiddleContent, {
				product = props.product,
				upsell = props.upsell,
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

local function RobuxUpsellModalContainer(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			RobuxUpsellModal = React.createElement(RobuxUpsellModal, props),
		}
	)
end

return RobuxUpsellModalContainer