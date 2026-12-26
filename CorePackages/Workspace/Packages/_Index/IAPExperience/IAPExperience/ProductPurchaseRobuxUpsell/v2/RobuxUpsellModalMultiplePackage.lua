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
local YellowBadge = require(Package.Generic.YellowBadge)
local RobuxUpsellModalTitle = require(script.Parent.RobuxUpsellModalTitle)
local RobuxUpsellModalFooter = require(script.Parent.RobuxUpsellModalFooter)

local formatNumber = require(Package.Utility.formatNumber)
local logger = require(Package.Utility.logger)
local getAppContext = require(Package.Utility.getAppContext)

local default = require(parent.LoggingProtocol).default
local MultiplePackageUpsellCounter = require(Package.Generic.Events.MultiplePackageUpsellCounter)
local MultiplePackageUpsellShownCounter = MultiplePackageUpsellCounter.MultiplePackageUpsellShownCounter
local MultiplePackageUpsellSelectedCounter = MultiplePackageUpsellCounter.MultiplePackageUpsellSelectedCounter
local MultiplePackageUpsellModalClosedCounter = MultiplePackageUpsellCounter.MultiplePackageUpsellModalClosedCounter
local MultiplePackageUpsellModalBuyClickedCounter = MultiplePackageUpsellCounter.MultiplePackageUpsellModalBuyClickedCounter

local GetUpsellSuggestionsTypes = require(Package.Api.PaymentsGateway.GetUpsellSuggestionsTypes)
local BadgeType = require(Package.Enums.BadgeType)
local VirtualItemBadgeType = require(Package.Enums.VirtualItemBadgeType)

local useDefaultFocusBehavior = require(parent.ReactFocusNavigation).useDefaultFocusBehavior

local FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt = require(Package.Flags.FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt)

local function UpsellProductDetails(props)
	local localization = useLocalization({
		Popular = "IAPExperience.RobuxUpsell.Text.PopularItem",
		LastPurchased = "IAPExperience.RobuxUpsell.Text.LastPurchased",
	})

	local text
	if props.badgeType == BadgeType.Popular then
		text = localization.Popular
	elseif props.badgeType == BadgeType.LastPurchased then
		text = localization.LastPurchased
	end

	local icon = props.badgeType == BadgeType.Popular and "icons/menu/fire_fill" or nil

	local text2 = "size-full-1400 radius-medium padding-x-large row"
	local tag
	if props.selected then
		tag = text2 .. " bg-surface-200 stroke-system-contrast stroke-thick"
	else
		tag = text2 .. " bg-surface-300 stroke-emphasis stroke-standard"
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		onActivated = props.onSelected,
		tag = tag,
	}, {
		LeftSide = React.createElement(View, {
			LayoutOrder = 1,
			tag = "row gap-small align-y-center align-x-start",
			Size = UDim2.new(0.5, 0, 1, 0),
		}, {
			RobuxAmount = React.createElement(Text, {
				LayoutOrder = 1,
				Text = utf8.char(57346) .. " "
					.. formatNumber(LocalizationService.RobloxLocaleId, props.product.robuxAmount),
				tag = "auto-xy text-title-large content-emphasis text-align-x-left",
			}),
			RobuxAmountBonus = props.product.robuxAmountBeforeBonus and React.createElement(Text, {
				LayoutOrder = 2,
				RichText = true,
				Text = "<s>" .. utf8.char(57346) .. formatNumber(
					LocalizationService.RobloxLocaleId,
					props.product.robuxAmountBeforeBonus
				) .. "</s>",
				tag = "auto-xy text-title-large content-muted text-align-x-left",
			}),
		}),
		RightSide = React.createElement(View, {
			LayoutOrder = 2,
			tag = "row align-y-center align-x-right gap-large",
			Size = UDim2.new(0.5, 0, 1, 0),
		}, {
			Badge = if text
				then React.createElement(YellowBadge, {
					LayoutOrder = 1,
					Text = text,
					Icon = icon,
				})
				else nil,

			RobuxPrice = React.createElement(Text, {
				LayoutOrder = 2,
				Text = props.product.price or "",
				tag = "auto-xy text-title-large content-emphasis text-align-x-right",
			}),
		}),
	})
end

local function MiddleContent(props)
	return React.createElement(
		View,
		{ tag = "col gap-xxlarge auto-y size-full-0 align-x-center align-y-center" },
		{
			ProductDetails = React.createElement(ProductDetails, {
				layoutOrder = 1,
				isPortrait = props.isPortrait and #props.upsellSuggestions == 1,
				model = props.product.model,
				itemIcon = props.product.itemIcon,
				itemName = props.product.itemName,
				itemRobuxCost = props.product.itemRobuxCost,
				badgeType = props.product.badgeType,
			}),
			UpsellSuggestions = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "col gap-medium auto-y size-full-0 align-x-center align-y-center" },
				{
					UpsellPackage1 = React.createElement(UpsellProductDetails, {
						layoutOrder = 1,
						product = props.upsellSuggestions[1],
						selected = props.selectedUpsellIndex == 1,
						onSelected = function()
							props.onUpsellSuggestionsSelected(1)
						end,
					}),
					UpsellPackage2 = if #props.upsellSuggestions > 1
						then React.createElement(UpsellProductDetails, {
							layoutOrder = 2,
							product = props.upsellSuggestions[2],
							selected = props.selectedUpsellIndex == 2,
							onSelected = function()
								props.onUpsellSuggestionsSelected(2)
							end,
							badgeType = props.upsellSuggestions[2].badgeType,
						})
						else nil,
				}
			),
		}
	)
end

local function ButtonStackInfo(p)
	local localization = useLocalization({
		BuyRobuxButton = "IAPExperience.RobuxUpsell.Action.BuyRobuxAndItem",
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
			message = "Multiple Package Upsell Modal Shown",
			suggestionCount = #props.upsellSuggestions,
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
		})
		default:logRobloxTelemetryCounter(MultiplePackageUpsellShownCounter, 1, {
			suggestionCount = #props.upsellSuggestions,
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
		})
	end, { props.upsellSuggestions })

	local function onUpsellSuggestionsSelected(selectedIndex: number)
		logger.debug({
			message = "Multiple Package Upsell Option Selected",
			suggestionCount = #props.upsellSuggestions,
			previousIndex = props.selectedUpsellIndex,
			selectedIndex = selectedIndex,
		})
		default:logRobloxTelemetryCounter(MultiplePackageUpsellSelectedCounter, 1, {
			suggestionCount = #props.upsellSuggestions,
			previousIndex = props.selectedUpsellIndex,
			selectedIndex = selectedIndex,
		})
		props.onUpsellSuggestionsSelected(selectedIndex)
	end

	local function cancelPurchaseActivated()
		logger.debug({
			message = "Multiple Package Upsell Modal Closed",
			suggestionCount = #props.upsellSuggestions,
		})
		default:logRobloxTelemetryCounter(MultiplePackageUpsellModalClosedCounter, 1, {
			suggestionCount = #props.upsellSuggestions,
		})
		props.buttons.cancelPurchaseActivated()
	end

	local buyItemActivated = props.buttons.buyItemActivated
	local function buyItemActivated2()
		logger.debug({
			message = "Multiple Package Upsell Modal Buy Clicked",
			appContext = getAppContext(),
			suggestionCount = #props.upsellSuggestions,
			selectedIndex = props.selectedUpsellIndex,
		})
		default:logRobloxTelemetryCounter(MultiplePackageUpsellModalBuyClickedCounter, 1, {
			appContext = getAppContext(),
			suggestionCount = #props.upsellSuggestions,
			selectedIndex = props.selectedUpsellIndex,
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
				balanceAmount = props.userBalance,
				cancelPurchaseActivated = cancelPurchaseActivated,
			})
		end,
		middleContent = function()
			return React.createElement(MiddleContent, {
				product = props.product,
				upsellSuggestions = props.upsellSuggestions,
				selectedUpsellIndex = props.selectedUpsellIndex,
				onUpsellSuggestionsSelected = onUpsellSuggestionsSelected,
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