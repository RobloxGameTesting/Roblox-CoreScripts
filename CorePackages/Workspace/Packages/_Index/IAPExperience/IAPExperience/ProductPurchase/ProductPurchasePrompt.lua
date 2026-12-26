local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local t = require(parent3.t)

local RoactFitComponents = require(parent3.RoactFitComponents)
local FitFrameVertical = RoactFitComponents.FitFrameVertical
local FitTextLabel = RoactFitComponents.FitTextLabel

local UIBlox = require(parent3.UIBlox)
local Foundation = require(parent3.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local withStyle = UIBlox.Core.Style.withStyle
local useDefaultFocusBehavior = require(parent3.ReactFocusNavigation).useDefaultFocusBehavior
local Cryo = require(parent3.Cryo)

local ModelViewport = require(script.Parent.Parent.Generic.ModelViewport)
local MultiTextLocalizer = require(parent2.Locale.MultiTextLocalizer)

local shouldShowNewUpsellModalExperiment = require(parent2.Utility.Experiments.shouldShowNewUpsellModalExperiment)
local DesktopUpsellExperiment = require(parent2.Utility.Experiments.DesktopUpsellExperiment)

local ProductPurchaseModal = require(script.Parent.v2.ProductPurchaseModal)

local iconscommonrobux = Images["icons/common/robux"]
local result = utf8.char(57346)

local default = require(parent3.LoggingProtocol).default
local PurchaseModalCounter = require(parent2.Generic.Events.PurchaseModalCounter)
local PurchaseModalV1ShownCounter = PurchaseModalCounter.PurchaseModalV1ShownCounter

local logger = require(parent2.Utility.logger)
local getAppContext = require(parent2.Utility.getAppContext)

local FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt = require(parent2.Flags.FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt)

local v = Roact.Component:extend(script.Name)

v.validateProps = t.strictInterface({
	anchorPoint = t.optional(t.Vector2),
	position = t.optional(t.UDim2),
	screenSize = t.Vector2,

	isLoading = t.optional(t.boolean),
	isDisabled = t.optional(t.boolean),
	isDelayedInput = t.optional(t.boolean),
	enableInputDelayed = t.optional(t.boolean),

	itemIcon = t.union(t.string, t.table),
	model = t.optional(t.table),
	itemName = t.string,
	itemRobuxCost = t.number,
	currentBalance = t.number,
	currentBalanceValid = t.optional(t.boolean),
	isGamePass = t.optional(t.boolean),

	testPurchase = t.optional(t.boolean),

	buyItemControllerIcon = t.optional(t.table),
	cancelControllerIcon = t.optional(t.table),

	buyItemActivated = t.callback,
	cancelPurchaseActivated = t.callback,

	isLuobu = t.optional(t.boolean),

	defaultFocusRef = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then t.callback else nil,
	containerRef = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then t.callback else nil,
})

v.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0.5),
	position = UDim2.new(0.5, 0, 0.5, 0),
	isLoading = false,
	isDisabled = false,
	testPurchase = false,
	isDelayedInput = false,
	enableInputDelayed = false,
	isLuobu = false,
	isGamePass = false,
	currentBalanceValid = true,
}

function v:init()
	self.contentRef = Roact.createRef()
	self.footerRef = Roact.createRef()
	self.state = {
		contentSize = Vector2.new(0, 0),
		footerSize = Vector2.new(0, 0),
	}

	function self.changeContentSize(guiObject)
		if self.state.contentSize ~= guiObject.AbsoluteSize then
			self:setState({ contentSize = guiObject.AbsoluteSize })
		end
	end

	function self.changeFooterSize(guiObject)
		if self.state.footerSize ~= guiObject.AbsoluteSize then
			self:setState({ footerSize = guiObject.AbsoluteSize })
		end
	end
end

function v:render()
	local key = self.props.isLuobu and "IAPExperience.PurchasePrompt.Text.BuyItemQuestionIncludingWarning"
		or "IAPExperience.PurchasePrompt.Text.BuyItemQuestion"

	local isGamePass = self.props.isGamePass

	if shouldShowNewUpsellModalExperiment() or DesktopUpsellExperiment.shouldShowNewModal() then
		return Roact.createElement(ProductPurchaseModal, {
			product = {
				itemIcon = self.props.itemIcon,
				itemName = self.props.itemName,
				itemRobuxCost = self.props.itemRobuxCost,
			},
			balanceAmount = self.props.currentBalance,
			balanceAmountValid = self.props.currentBalanceValid,
			buttons = {
				buyItemActivated = self.props.buyItemActivated,
				buyItemControllerIcon = self.props.buyItemControllerIcon,
				buyItemIsDelayedInput = self.props.isDelayedInput,
				buyItemEnableInputDelayed = self.props.enableInputDelayed,
				cancelActivated = self.props.cancelPurchaseActivated,
				isDisabled = self.props.isDisabled,
			},
			screenSize = self.props.screenSize,
		})
	end

	return Roact.createElement(MultiTextLocalizer, {
		keys = {
			BuyItemTitle = {
				key = isGamePass and "IAPExperience.PurchasePrompt.Title.BuyGamepass"
					or "IAPExperience.PurchasePrompt.Title.BuyItem",
			},

			BuyItemQuestion = {
				key = key,
				params = { name = self.props.itemName },
			},
			RemainingBalance = { key = "IAPExperience.PurchasePrompt.Text.RemainingBalance" },
			TestPurchaseText = { key = "IAPExperience.PurchasePrompt.Text.TestPurchase" },
			ButtonCancel = { key = "IAPExperience.PurchasePrompt.Action.Cancel" },
			LoadingText = { key = "IAPExperience.PurchasePrompt.Text.Loading" },
		},

		render = function(data)
			return self:renderAlert(data)
		end,
	})
end

function v:renderAlert(data)
	local props = self.props
	logger.debug({
		message = "Purchase Modal V1 Shown",
		screenHeight = props.screenSize.Y,
		screenWidth = props.screenSize.X,
		portrait = props.screenSize.X < props.screenSize.Y,
		appContext = getAppContext(),
	})
	default:logRobloxTelemetryCounter(PurchaseModalV1ShownCounter, 1, {
		screenHeight = props.screenSize.Y,
		screenWidth = props.screenSize.X,
		portrait = props.screenSize.X < props.screenSize.Y,
		appContext = getAppContext(),
	})

	return withStyle(function(props)
		local theme = props.Theme
		local font = props.Font
		local color = theme.IconEmphasis.Color

		local rounded = math.round(color.R * 255)
		local rounded2 = math.round(color.G * 255)
		local rounded3 = math.round(color.B * 255)
		local text = string.format("rgb(%d,%d,%d)", rounded, rounded2, rounded3)
		local xOffset = self.state.contentSize.X * 0.85

		local text2 = string.format(
			'%s <font color="%s">%s</font>%d',
			data.RemainingBalance,
			text,
			result,
			self.props.currentBalance - self.props.itemRobuxCost
		)

		local itemIcon = if self.props.model
			then Roact.createElement(ModelViewport, {
				model = self.props.model,
				LayoutOrder = 1,
				Size = UDim2.fromOffset(85, 85),
				Position = UDim2.fromOffset(5, 5),
			})
			else Roact.createElement(ImageSetLabel, {
				LayoutOrder = 1,
				BackgroundTransparency = 1,

				Position = UDim2.new(0, 5, 0, 5),
				Size = UDim2.new(0, 85, 0, 85),
				ScaleType = Enum.ScaleType.Stretch,
				Image = self.props.itemIcon,
				ImageTransparency = 0,
			})

		return Roact.createElement(InteractiveAlert, {
			defaultChildRef =
				if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then self.props.containerRef else nil,

			screenSize = self.props.screenSize,
			position = self.props.position,
			anchorPoint = self.props.anchorPoint,
			title = data.BuyItemTitle,
			middleContent = function()
				return Roact.createElement(FitFrameVertical, {
					BackgroundTransparency = 1,
					width = UDim.new(1, 0),
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					contentPadding = UDim.new(0, 24),

					[Roact.Ref] = self.contentRef,
					[Roact.Change.AbsoluteSize] = self.changeContentSize,
				}, {
					ItemIcon = itemIcon,
					ItemName = Roact.createElement(FitTextLabel, {
						LayoutOrder = 2,
						BackgroundTransparency = 1,
						TextWrapped = true,

						width = FitTextLabel.Width.FitToText,
						maximumWidth = self.state.contentSize.X,

						Font = font.Footer.Font,
						Text = data.BuyItemQuestion,
						TextSize = font.BaseSize * font.Body.RelativeSize,
						TextColor3 = theme.TextDefault.Color,
					}),
				})
			end,
			buttonStackInfo = {
				disableGamepadRefs = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then true else nil,
				buttons = {
					{
						props = {
							isDisabled = self.props.isDisabled or self.props.isLoading,
							onActivated = self.props.cancelPurchaseActivated,
							text = data.ButtonCancel,
							inputIcon = self.props.cancelControllerIcon,
						},
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							isLoading = self.props.isLoading,
							isDisabled = self.props.isDisabled,
							isDelayedInput = self.props.isDelayedInput,
							enableInputDelayed = self.props.enableInputDelayed,
							delayInputSeconds = 3,
							onActivated = self.props.buyItemActivated,
							icon = iconscommonrobux,
							text = tostring(self.props.itemRobuxCost),
							inputIcon = self.props.buyItemControllerIcon,
							buttonRef = if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt
								then self.props.defaultFocusRef
								else nil,
						},
					},
				},
			},

			footerContent = function()
				if not self.props.currentBalanceValid then
					return Roact.None
				elseif not self.props.testPurchase then
					return Roact.createElement(FitFrameVertical, {
						BackgroundTransparency = 1,
						width = UDim.new(1, 0),
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						contentPadding = UDim.new(0, 2),

						[Roact.Ref] = self.footerRef,
						[Roact.Change.AbsoluteSize] = self.changeFooterSize,
					}, {
						RemainingBalanceText = Roact.createElement("TextLabel", {
							LayoutOrder = 1,
							BackgroundTransparency = 1,
							RichText = true,
							Position = UDim2.fromScale(0, 0.5),
							Size = UDim2.fromOffset(xOffset, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							TextWrapped = true,
							FontFace = normalizeFontFace(props.Tokens.Typography.CaptionSmall.Font),
							Text = text2,
							TextSize = font.BaseSize * font.Footer.RelativeSize,
							TextColor3 = theme.TextDefault.Color,
						}),
					})
				end
				return Roact.createElement(FitFrameVertical, {
					BackgroundTransparency = 1,
					width = UDim.new(1, 0),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					contentPadding = UDim.new(0, 2),

					[Roact.Ref] = self.footerRef,
					[Roact.Change.AbsoluteSize] = self.changeFooterSize,
				}, {
					TestPurchaseTest = Roact.createElement(FitTextLabel, {
						LayoutOrder = 1,
						BackgroundTransparency = 1,

						width = FitTextLabel.Width.FitToText,

						Font = font.Footer.Font,
						Text = data.TestPurchaseText,
						TextSize = font.BaseSize * font.Footer.RelativeSize,
						TextColor3 = theme.TextDefault.Color,
					}),
				})
			end,
		})
	end)
end

if FFlagAddDefaultFocusNavSelectorsOnBuyPurchasePrompt then
	local v2 = v

	v = function(p)
		local defaultFocusRef, containerRef = useDefaultFocusBehavior()

		return Roact.createElement(
			v2,
			Cryo.Dictionary.join(p, {
				defaultFocusRef = defaultFocusRef,
				containerRef = containerRef,
			})
		)
	end
end

return v