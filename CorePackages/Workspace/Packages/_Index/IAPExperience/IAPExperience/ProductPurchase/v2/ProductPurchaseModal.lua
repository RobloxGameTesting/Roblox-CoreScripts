local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local GetTextSize = require(parent.Style).GetTextSize

local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local useTextSizeOffset = Foundation.Hooks.useTextSizeOffset

local useDefaultFocusBehavior = require(parent.ReactFocusNavigation).useDefaultFocusBehavior

local ProductDetails = require(Package.Generic.ProductDetails)

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.AppLocales).Localization
local Localization2 = require(parent.Localization)
local LocalizationProvider = Localization2.LocalizationProvider
local useLocalization = Localization2.Hooks.useLocalization

local formatNumber = require(Package.Utility.formatNumber)
local logger = require(Package.Utility.logger)
local getAppContext = require(Package.Utility.getAppContext)

local default = require(parent.LoggingProtocol).default
local PurchaseModalCounter = require(Package.Generic.Events.PurchaseModalCounter)
local PurchaseModalV2ShownCounter = PurchaseModalCounter.PurchaseModalV2ShownCounter

local FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt = require(Package.Flags.FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt)

local function ProductPurchaseModal(props)
	local defaultFocusBehavior, v
	if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then
		defaultFocusBehavior, v = useDefaultFocusBehavior()
	end
	React.useEffect(function()
		logger.debug({
			message = "Purchase Modal V2 Shown",
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
			appContext = getAppContext(),
		})
		default:logRobloxTelemetryCounter(PurchaseModalV2ShownCounter, 1, {
			screenHeight = props.screenSize.Y,
			screenWidth = props.screenSize.X,
			portrait = props.screenSize.X < props.screenSize.Y,
			appContext = getAppContext(),
		})
	end, {})

	local localization = useLocalization({
		BuyItem = "IAPExperience.PurchasePrompt.Title.BuyItem",
		RemainingBalance = "IAPExperience.PurchasePrompt.Text.RemainingBalanceV2",
	})

	local difference = props.balanceAmount - props.product.itemRobuxCost
	local text = utf8.char(57346) .. " " .. formatNumber(LocalizationService.RobloxLocaleId, difference)

	local text2 = utf8.char(57346) .. " "
		.. formatNumber(LocalizationService.RobloxLocaleId, props.product.itemRobuxCost)

	local tokens = useTokens()
	local textSizeOffset = useTextSizeOffset()
	local state, setState = React.useState(0)
	local captionSmall = tokens.Typography.CaptionSmall

	local remainingBalanceText = localization.RemainingBalance:gsub("{robux}", text)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		if state ~= guiObject.AbsoluteSize.X then
			setState(guiObject.AbsoluteSize.X)
		end
	end, { props })

	local yOffset = React.useMemo(function()
		return captionSmall.LineHeight * GetTextSize(
			remainingBalanceText,
			captionSmall.FontSize,
			captionSmall.Font,
			Vector2.new(state, math.huge),
			{ addTemporaryPadding = false }
		).Y
	end, { state, textSizeOffset, remainingBalanceText })

	return React.createElement(InteractiveAlert, {
		defaultChildRef = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then v else nil,
		screenSize = props.screenSize,
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.new(0.5, 0, 0.5, 0),
		bottomMargin = 12,
		title = localization.BuyItem,
		onCloseClicked = function()
			if not props.buttons.isDisabled then
				props.buttons.cancelActivated()
			end
		end,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		middleContent = function()
			return React.createElement(ProductDetails, {
				isPortrait = false,
				layoutOrder = 1,
				itemIcon = props.product.itemIcon,
				itemName = props.product.itemName,
			})
		end,
		buttonStackInfo = {
			forcedFillDirection = Enum.FillDirection.Vertical,
			disableGamepadRefs = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then true else nil,
			buttons = {
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						isDisabled = props.buttons.isDisabled,
						isDelayedInput = props.buttons.buyItemIsDelayedInput,
						enableInputDelayed = props.buttons.buyItemEnableInputDelayed,
						onActivated = props.buttons.buyItemActivated,
						text = text2,
						inputIcon = props.buttons.buyItemControllerIcon,
						buttonRef =
							if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then defaultFocusBehavior else nil,
					},
				},
			},
		},

		footerContent = function()
			if not props.balanceAmountValid then
				return React.None
			end
			return React.createElement(Text, {
				Text = remainingBalanceText,
				Size = UDim2.new(1, 0, 0, yOffset),
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				tag = "content-muted text-caption-small align-x-center text-wrap",
			})
		end,
	})
end

local function ProductPurchaseModalContainer(props)
	return React.createElement(
		LocalizationProvider,
		{
			localization = Localization.new(LocalizationService.RobloxLocaleId),
		},
		{
			ProductPurchaseModal = React.createElement(ProductPurchaseModal, props),
		}
	)
end

return ProductPurchaseModalContainer