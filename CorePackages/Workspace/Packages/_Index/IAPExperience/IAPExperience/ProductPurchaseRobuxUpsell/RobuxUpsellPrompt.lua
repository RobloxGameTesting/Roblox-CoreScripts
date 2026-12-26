local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)

local RoactFitComponents = require(parent3.RoactFitComponents)
local FitFrameVertical = RoactFitComponents.FitFrameVertical

local Colors = require(parent3.Style).Colors

local UIBlox = require(parent3.UIBlox)
local Foundation = require(parent3.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local withStyle = UIBlox.Core.Style.withStyle

local FFlagLowCogsBannerInfoIcon = require(parent2.Flags.FFlagLowCogsBannerInfoIcon)
local InfoIconWithTooltip = require(parent2.Generic.InfoIconWithTooltip)

local MultiTextLocalizer = require(parent2.Locale.MultiTextLocalizer)
local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent3.AppLocales).Localization
local LocalizationProvider = require(parent3.Localization).LocalizationProvider
local withLocalization = require(parent3.Localization).withLocalization

local IXPServiceWrapper = require(parent3.IXPServiceWrapper).IXPServiceWrapper
local SharedFlags = require(parent3.SharedFlags)

local default = require(parent3.LoggingProtocol).default
local LegacyUpsellCounter = require(parent2.Generic.Events.LegacyUpsellCounter)
local logger = require(parent2.Utility.logger)

local FFlagMobilePopularItemBadgingExperimentEnabled = require(parent2.Flags.FFlagMobilePopularItemBadgingExperimentEnabled)
local GetFStringMobilePopularItemBadgingLayer = require(parent2.Flags.GetFStringMobilePopularItemBadgingLayer)

local ProductDetails = require(parent.ProductDetails)
local ProductDetailsNew = require(parent.ProductDetailsNew)

local Constants = require(parent2.Generic.Constants)
local getEnableCondenseRobuxUpsell = require(parent2.Flags.getEnableCondenseRobuxUpsell)

local FFlagIntroduceMetricsLegacyUpsell = require(parent2.Flags.FFlagIntroduceMetricsLegacyUpsell)

local RobuxUpsellPrompt = Roact.Component:extend(script.Name)

RobuxUpsellPrompt.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0.5),
	position = UDim2.new(0.5, 0, 0.5, 0),
	isLoading = false,
	isDisabled = false,
	isDelayedInput = false,
	isQuest = false,
	enableInputDelayed = false,
	inputDelaySec = 3,
	isVng = false,
}

function RobuxUpsellPrompt:init()
	self.contentRef = Roact.createRef()
	self.state = {
		contentSize = Vector2.new(0, 0),
		footerSize = Vector2.new(0, 0),
		isCondensed = false,
	}

	function self.validateCondensedCondition(guiObject)
		if not getEnableCondenseRobuxUpsell() then
			return
		end

		local y = guiObject.AbsoluteSize.Y
			+ Constants.MODAL_HEIGHT_WITHOUT_CONTENT
			+ Constants.MODAL_NORMAL_SECTION_PADDING * 2
			+ Constants.MODAL_NORMAL_BUTTON_HEIGHT * 2

		if self.state.isCondensed then
			self:setState({
				isCondensed = self.props.screenSize.Y < y + (Constants.MODAL_NORMAL_CONTENT_PADDING - Constants.MODAL_CONDENSED_CONTENT_PADDING) * 6 + (Constants.MODAL_NORMAL_BUTTON_MARGIN - Constants.MODAL_CONDENSED_BUTTON_MARGIN) + (Constants.NORMAL_ICON_SIZE - Constants.CONDENSED_ICON_SIZE),
			})
		else
			self:setState({
				isCondensed = self.props.screenSize.Y < y + Constants.MODAL_NORMAL_BUTTON_MARGIN,
			})
		end
	end

	function self.changeContentSize(guiObject)
		self.validateCondensedCondition(guiObject)
		if self.state.contentSize ~= guiObject.AbsoluteSize then
			self:setState({ contentSize = guiObject.AbsoluteSize })
		end
	end
end

function RobuxUpsellPrompt:didMount()
	if FFlagIntroduceMetricsLegacyUpsell then
		logger.debug({ message = "Legacy Upsell Modal Shown" })
		default:logRobloxTelemetryCounter(LegacyUpsellCounter.LegacyUpsellShownCounter, 1, {})
	end
end

function RobuxUpsellPrompt:render()
	local key = self.props.isVng and "IAPExperience.RobuxUpsell.Text.VNGDisclosureTermsURL"
		or "IAPExperience.RobuxUpsell.Text.DisclosureTermsURL"

	if SharedFlags.FFlagLowCogsBannerExperiment then
		return Roact.createElement(
			LocalizationProvider,
			{
				localization = Localization.new(LocalizationService.RobloxLocaleId),
			},
			{ Alert = self:renderNewAlert() }
		)
	end

	if FFlagMobilePopularItemBadgingExperimentEnabled then
		return Roact.createElement(
			LocalizationProvider,
			{
				localization = Localization.new(LocalizationService.RobloxLocaleId),
			},
			{
				Alert = self:renderAlertNewProductDetails(),
			}
		)
	end

	return Roact.createElement(MultiTextLocalizer, {
		keys = {
			InsufficientRobuxTitle = { key = "IAPExperience.RobuxUpsell.Title.InsufficientRobux" },
			AdditionalRobux = { key = "IAPExperience.RobuxUpsell.Text.AdditionalRobux" },
			WouldYouBuy = { key = "IAPExperience.RobuxUpsell.Text.WouldYouBuy" },
			DisclosurePayment = { key = "IAPExperience.RobuxUpsell.Text.DisclosurePayment" },
			DisclosureTermsURL = { key = key },
			TermsOfUse = { key = "IAPExperience.RobuxUpsell.Text.TermsOfUse" },
			BuyRobuxButton = { key = "IAPExperience.RobuxUpsell.Action.BuyRobuxAndItem" },
			ButtonCancel = { key = "IAPExperience.RobuxUpsell.Action.Cancel" },
			LoadingText = { key = "IAPExperience.RobuxUpsell.Text.Loading" },
			PurchaseNotAvialableForQuest = { key = "IAPExperience.RobuxUpsell.Text.PurchaseNotAvailableOnHeadSet" },
		},

		render = function(data)
			return self:renderAlert(data)
		end,
	})
end

function RobuxUpsellPrompt:renderAlert(data)
	local props = self.props
	local state = self.state

	return withStyle(function(props2)
		local theme = props2.Theme
		local font = props2.Font
		local textSize = font.BaseSize * font.Body.RelativeSize
		if getEnableCondenseRobuxUpsell() then
			textSize = state.isCondensed and textSize * 0.9 or textSize
		end

		local difference = props.itemRobuxCost - props.balanceAmount
		local text = data.AdditionalRobux:gsub("{robux}", utf8.char(57346) .. tostring(difference))

		local color = Color3.new(
			math.round(theme.TextEmphasis.Color.R * 255),
			math.round(theme.TextEmphasis.Color.G * 255),
			math.round(theme.TextEmphasis.Color.B * 255)
		)
		local text2 = string.format(
			'<font color="rgb(%s)">%s%s</font>',
			tostring(color),
			utf8.char(57346),
			tostring(props.robuxPurchaseAmount)
		)
		local wouldYouBuyText = data.WouldYouBuy:gsub("{robux}", text2)

		local parts = string.split(data.DisclosureTermsURL, "{termsofuse}")

		local text3 = data.TermsOfUse
		if props.termsOfUseActivated then
			text3 = "<u>" .. text3 .. "</u>"
		end

		local createElement = Roact.createElement
		local screenSize = props.screenSize
		local position = props.position
		local anchorPoint = props.anchorPoint
		local insufficientRobuxTitle = data.InsufficientRobuxTitle

		local vertical = Enum.FillDirection.Vertical
		local margin
		if getEnableCondenseRobuxUpsell() then
			margin = state.isCondensed and Constants.MODAL_CONDENSED_BUTTON_MARGIN
				or Constants.MODAL_NORMAL_BUTTON_MARGIN
		else
			margin = Constants.MODAL_NORMAL_BUTTON_MARGIN
		end
		local buttons

		if self.props.isQuest then
			buttons = {
				{
					props = {
						isDisabled = props.isDisabled,
						onActivated = props.cancelPurchaseActivated,
						text = data.ButtonCancel,
						inputIcon = props.cancelControllerIcon,
					},
				},
			}
		else
			buttons = {
				{
					props = {
						isDisabled = props.isDisabled,
						onActivated = props.cancelPurchaseActivated,
						text = data.ButtonCancel,
						inputIcon = props.cancelControllerIcon,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						isLoading = props.isLoading,
						isDisabled = props.isDisabled,
						isDelayedInput = props.isDelayedInput,
						enableInputDelayed = props.enableInputDelayed,
						delayInputSeconds = props.inputDelaySec,
						onActivated = props.buyItemActivated,
						text = if props.enableInputDelayed then data.LoadingText else data.BuyRobuxButton,
						inputIcon = props.buyItemControllerIcon,
					},
				},
			}
		end

		local buttonStackInfo = {
			forcedFillDirection = vertical,
			marginBetween = margin,
			buttons = buttons,
		}
		local props3 = {
			screenSize = screenSize,
			position = position,
			anchorPoint = anchorPoint,
			title = insufficientRobuxTitle,
			middleContent = function()
				return Roact.createElement(FitFrameVertical, {
					BackgroundTransparency = 1,
					width = UDim.new(1, 0),
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					contentPadding = if getEnableCondenseRobuxUpsell()
						then UDim.new(
							0,
							state.isCondensed and Constants.MODAL_CONDENSED_CONTENT_PADDING
								or Constants.MODAL_NORMAL_CONTENT_PADDING
						)
						else UDim.new(0, Constants.MODAL_NORMAL_CONTENT_PADDING),
					[Roact.Ref] = self.contentRef,
					[Roact.Change.AbsoluteSize] = self.changeContentSize,
				}, {
					ProductDetails = Roact.createElement(ProductDetails, {
						layoutOrder = 1,
						model = props.model,
						itemIcon = props.itemIcon,
						itemName = props.itemName,
						itemRobuxCost = props.itemRobuxCost,
						itemIconWidth = getEnableCondenseRobuxUpsell()
							and state.isCondensed
							and Constants.CONDENSED_ICON_SIZE
							or nil,

						itemIconHeight = getEnableCondenseRobuxUpsell()
							and state.isCondensed
							and Constants.CONDENSED_ICON_SIZE
							or nil,
					}),

					Underline = Roact.createElement("Frame", {
						LayoutOrder = 2,
						BorderSizePixel = 0,
						BackgroundColor3 = theme.Divider.Color,
						BackgroundTransparency = theme.Divider.Transparency,
						Size = UDim2.new(1, 0, 0, 1),
					}),
					AdditionalBuyText = Roact.createElement("TextLabel", {
						LayoutOrder = 3,
						BackgroundTransparency = 1,
						Size = UDim2.new(0, self.state.contentSize.X, 0, 0),
						RichText = true,

						AutomaticSize = Enum.AutomaticSize.Y,
						TextWrapped = true,
						FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
						Text = if self.props.isQuest then text else text .. " " .. wouldYouBuyText,
						TextSize = textSize,
						TextColor3 = theme.TextDefault.Color,
						TextTransparency = theme.TextDefault.Transparency,
					}),
					Underline2 = Roact.createElement("Frame", {
						LayoutOrder = 4,
						BorderSizePixel = 0,
						BackgroundColor3 = theme.Divider.Color,
						BackgroundTransparency = theme.Divider.Transparency,
						Size = UDim2.new(1, 0, 0, 1),
					}),
					DisclosureFrame = Roact.createElement(FitFrameVertical, {
						LayoutOrder = 5,
						BackgroundTransparency = 1,
						width = UDim.new(1, 0),
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						contentPadding = UDim.new(0, 1),
					}, {
						DisclosurePayment = Roact.createElement("TextLabel", {
							LayoutOrder = 1,
							BackgroundTransparency = 1,
							AutomaticSize = Enum.AutomaticSize.XY,
							FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
							Text = if self.props.isQuest
								then data.PurchaseNotAvailableOnHeadSet
								else data.DisclosurePayment,
							TextSize = textSize,
							TextColor3 = theme.TextDefault.Color,
							TextTransparency = theme.TextDefault.Transparency,
							TextWrapped = true,
						}),
						DisclosureTermsFrame = if self.props.isQuest
							then nil
							else Roact.createElement(FitFrameVertical, {
								LayoutOrder = 2,
								BackgroundTransparency = 1,
								width = UDim.new(1, 0),
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								contentPadding = UDim.new(0, 1),
							}, {
								BeforeDisclosureText = Roact.createElement("TextLabel", {
									LayoutOrder = 0,
									BackgroundTransparency = 1,
									AutomaticSize = Enum.AutomaticSize.XY,
									FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
									Text = parts[1],
									TextSize = textSize,
									TextColor3 = theme.TextDefault.Color,
									TextTransparency = theme.TextDefault.Transparency,
								}),
								TermsOfUse = Roact.createElement("TextButton", {
									LayoutOrder = 1,
									BackgroundTransparency = 1,

									RichText = true,
									AutomaticSize = Enum.AutomaticSize.XY,
									FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
									Text = text3,
									TextSize = textSize,
									TextColor3 = theme.TextDefault.Color,
									TextTransparency = theme.TextDefault.Transparency,
									Selectable = props.termsOfUseActivated ~= nil,

									[Roact.Event.Activated] = props.termsOfUseActivated,
								}),
								AfterDisclosureText = Roact.createElement("TextLabel", {
									LayoutOrder = 2,
									BackgroundTransparency = 1,
									AutomaticSize = Enum.AutomaticSize.XY,
									FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
									Text = parts[2],
									TextSize = textSize,
									TextColor3 = theme.TextDefault.Color,
									TextTransparency = theme.TextDefault.Transparency,
								}),
							}),
					}),
				})
			end,
			buttonStackInfo = buttonStackInfo,
		}

		return createElement(InteractiveAlert, props3)
	end)
end

function RobuxUpsellPrompt:renderAlertNewProductDetails(_)
	local props = self.props
	local state = self.state
	return withLocalization({
		InsufficientRobuxTitle = "IAPExperience.RobuxUpsell.Title.InsufficientRobux",
		AdditionalRobux = "IAPExperience.RobuxUpsell.Text.AdditionalRobux",
		WouldYouBuy = "IAPExperience.RobuxUpsell.Text.WouldYouBuy",
		DisclosurePayment = "IAPExperience.RobuxUpsell.Text.DisclosurePayment",
		DisclosureTermsURL = self.props.isVng and "IAPExperience.RobuxUpsell.Text.VNGDisclosureTermsURL"
			or "IAPExperience.RobuxUpsell.Text.DisclosureTermsURL",
		TermsOfUse = "IAPExperience.RobuxUpsell.Text.TermsOfUse",
		BuyRobuxButton = "IAPExperience.RobuxUpsell.Action.BuyRobuxAndItem",
		ButtonCancel = "IAPExperience.RobuxUpsell.Action.Cancel",
		LoadingText = "IAPExperience.RobuxUpsell.Text.Loading",
		PurchaseNotAvialableForQuest = "IAPExperience.RobuxUpsell.Text.PurchaseNotAvailableOnHeadSet",
		NeedMoreRobux = "IAPExperience.RobuxUpsell.Text.NeedMoreRobux",
		BadgeText = "IAPExperience.RobuxUpsell.Text.PopularItem",
	})(function(data)
		return withStyle(function(props2)
			-- never runs, left out: table.clone(..), .isPopularItem = .., .catalogSize = .., .salesRank = .., .badgeText = .., .universeId = .. and 3 more
			local theme = props2.Theme
			local font = props2.Font

			local textSize = font.BaseSize * font.Body.RelativeSize
			if getEnableCondenseRobuxUpsell() then
				textSize = state.isCondensed and textSize * 0.9 or textSize
			end

			local difference = props.itemRobuxCost - props.balanceAmount

			local text = data.AdditionalRobux:gsub("{robux}", utf8.char(57346) .. tostring(difference))

			local color = Color3.new(
				math.round(theme.TextEmphasis.Color.R * 255),
				math.round(theme.TextEmphasis.Color.G * 255),
				math.round(theme.TextEmphasis.Color.B * 255)
			)
			local text2 = string.format(
				'<font color="rgb(%s)">%s%s</font>',
				tostring(color),
				utf8.char(57346),
				tostring(props.robuxPurchaseAmount)
			)
			local wouldYouBuyText = data.WouldYouBuy:gsub("{robux}", text2)

			local parts = string.split(data.DisclosureTermsURL, "{termsofuse}")

			local text3 = data.TermsOfUse
			if props.termsOfUseActivated then
				text3 = "<u>" .. text3 .. "</u>"
			end

			local _gameId = if game.GameId then tostring(game.GameId) else nil
			local _itemProductId = if props.itemProductId then tostring(props.itemProductId) else nil

			local props3 = {
				layoutOrder = 1,
				model = props.model,
				itemIcon = props.itemIcon,
				itemName = props.itemName,
				itemRobuxCost = props.itemRobuxCost,
				itemIconWidth = getEnableCondenseRobuxUpsell() and state.isCondensed and Constants.CONDENSED_ICON_SIZE
					or nil,

				itemIconHeight = getEnableCondenseRobuxUpsell() and state.isCondensed and Constants.CONDENSED_ICON_SIZE
					or nil,
			}

			local productDetails = Roact.createElement(ProductDetails, props3)

			local createElement = Roact.createElement
			local screenSize = props.screenSize
			local position = props.position
			local anchorPoint = props.anchorPoint
			local needMoreRobux = data.NeedMoreRobux

			local vertical = Enum.FillDirection.Vertical
			local margin
			if getEnableCondenseRobuxUpsell() then
				margin = state.isCondensed and Constants.MODAL_CONDENSED_BUTTON_MARGIN
					or Constants.MODAL_NORMAL_BUTTON_MARGIN
			else
				margin = Constants.MODAL_NORMAL_BUTTON_MARGIN
			end
			local buttons

			if self.props.isQuest then
				buttons = {
					{
						props = {
							isDisabled = props.isDisabled,
							onActivated = props.cancelPurchaseActivated,
							text = data.ButtonCancel,
							inputIcon = props.cancelControllerIcon,
						},
					},
				}
			else
				buttons = {
					{
						props = {
							isDisabled = props.isDisabled,
							onActivated = props.cancelPurchaseActivated,
							text = data.ButtonCancel,
							inputIcon = props.cancelControllerIcon,
						},
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							isLoading = props.isLoading,
							isDisabled = props.isDisabled,
							isDelayedInput = props.isDelayedInput,
							enableInputDelayed = props.enableInputDelayed,
							delayInputSeconds = props.inputDelaySec,
							onActivated = props.buyItemActivated,
							text = if props.enableInputDelayed then data.LoadingText else data.BuyRobuxButton,
							inputIcon = props.buyItemControllerIcon,
						},
					},
				}
			end

			local buttonStackInfo = {
				forcedFillDirection = vertical,
				marginBetween = margin,
				buttons = buttons,
			}
			local props4 = {
				screenSize = screenSize,
				position = position,
				anchorPoint = anchorPoint,
				title = needMoreRobux,
				middleContent = function()
					return Roact.createElement(FitFrameVertical, {
						BackgroundTransparency = 1,
						width = UDim.new(1, 0),
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						contentPadding = if getEnableCondenseRobuxUpsell()
							then UDim.new(
								0,
								state.isCondensed and Constants.MODAL_CONDENSED_CONTENT_PADDING
									or Constants.MODAL_NORMAL_CONTENT_PADDING
							)
							else UDim.new(0, Constants.MODAL_NORMAL_CONTENT_PADDING),
						[Roact.Ref] = self.contentRef,
						[Roact.Change.AbsoluteSize] = self.changeContentSize,
					}, {
						ProductDetails = productDetails,
						SimulateMargin = Roact.createElement("Frame", {
							BackgroundTransparency = 1,
							LayoutOrder = 2,
							Size = UDim2.new(0, 12, 0, 12),
						}),
						Underline = Roact.createElement("Frame", {
							LayoutOrder = 2,
							BorderSizePixel = 0,
							BackgroundColor3 = theme.Divider.Color,
							BackgroundTransparency = theme.Divider.Transparency,
							Size = UDim2.new(1, 0, 0, 1),
						}),
						AdditionalBuyText = Roact.createElement("TextLabel", {
							LayoutOrder = 3,
							BackgroundTransparency = 1,
							Size = UDim2.new(0, self.state.contentSize.X, 0, 0),
							RichText = true,

							AutomaticSize = Enum.AutomaticSize.Y,
							TextWrapped = true,
							FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
							Text = if self.props.isQuest then text else text .. " " .. wouldYouBuyText,
							TextSize = textSize,
							TextColor3 = theme.TextDefault.Color,
							TextTransparency = theme.TextDefault.Transparency,
						}),
						Underline2 = Roact.createElement("Frame", {
							LayoutOrder = 4,
							BorderSizePixel = 0,
							BackgroundColor3 = theme.Divider.Color,
							BackgroundTransparency = theme.Divider.Transparency,
							Size = UDim2.new(1, 0, 0, 1),
						}),
						DisclosureFrame = Roact.createElement(FitFrameVertical, {
							LayoutOrder = 5,
							BackgroundTransparency = 1,
							width = UDim.new(1, 0),
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							contentPadding = UDim.new(0, 1),
						}, {
							DisclosurePayment = Roact.createElement("TextLabel", {
								LayoutOrder = 1,
								BackgroundTransparency = 1,
								AutomaticSize = Enum.AutomaticSize.XY,
								FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
								Text = if self.props.isQuest
									then data.PurchaseNotAvailableOnHeadSet
									else data.DisclosurePayment,
								TextSize = textSize,
								TextColor3 = theme.TextDefault.Color,
								TextTransparency = theme.TextDefault.Transparency,
								TextWrapped = true,
							}),
							DisclosureTermsFrame = if self.props.isQuest
								then nil
								else Roact.createElement(FitFrameVertical, {
									LayoutOrder = 2,
									BackgroundTransparency = 1,
									width = UDim.new(1, 0),
									FillDirection = Enum.FillDirection.Horizontal,
									HorizontalAlignment = Enum.HorizontalAlignment.Center,
									VerticalAlignment = Enum.VerticalAlignment.Center,
									contentPadding = UDim.new(0, 1),
								}, {
									BeforeDisclosureText = Roact.createElement("TextLabel", {
										LayoutOrder = 0,
										BackgroundTransparency = 1,
										AutomaticSize = Enum.AutomaticSize.XY,
										FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
										Text = parts[1],
										TextSize = textSize,
										TextColor3 = theme.TextDefault.Color,
										TextTransparency = theme.TextDefault.Transparency,
									}),
									TermsOfUse = Roact.createElement("TextButton", {
										LayoutOrder = 1,
										BackgroundTransparency = 1,

										RichText = true,
										AutomaticSize = Enum.AutomaticSize.XY,
										FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
										Text = text3,
										TextSize = textSize,
										TextColor3 = theme.TextDefault.Color,
										TextTransparency = theme.TextDefault.Transparency,
										Selectable = props.termsOfUseActivated ~= nil,

										[Roact.Event.Activated] = props.termsOfUseActivated,
									}),
									AfterDisclosureText = Roact.createElement("TextLabel", {
										LayoutOrder = 2,
										BackgroundTransparency = 1,
										AutomaticSize = Enum.AutomaticSize.XY,
										FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
										Text = parts[2],
										TextSize = textSize,
										TextColor3 = theme.TextDefault.Color,
										TextTransparency = theme.TextDefault.Transparency,
									}),
								}),
						}),
					})
				end,
				buttonStackInfo = buttonStackInfo,
			}

			return createElement(InteractiveAlert, props4)
		end)
	end)
end

function RobuxUpsellPrompt:renderNewAlert()
	local props = self.props
	local state = self.state

	return withLocalization({
		InsufficientRobuxTitle = "IAPExperience.RobuxUpsell.Title.InsufficientRobux",
		AdditionalRobux = "IAPExperience.RobuxUpsell.Text.AdditionalRobux",
		WouldYouBuy = "IAPExperience.RobuxUpsell.Text.WouldYouBuy",
		DisclosurePayment = "IAPExperience.RobuxUpsell.Text.DisclosurePayment",
		DisclosureTermsURL = self.props.isVng and "IAPExperience.RobuxUpsell.Text.VNGDisclosureTermsURL"
			or "IAPExperience.RobuxUpsell.Text.DisclosureTermsURL",
		TermsOfUse = "IAPExperience.RobuxUpsell.Text.TermsOfUse",
		BuyRobuxButton = "IAPExperience.RobuxUpsell.Action.BuyRobuxAndItem",
		ButtonCancel = "IAPExperience.RobuxUpsell.Action.Cancel",
		LoadingText = "IAPExperience.RobuxUpsell.Text.Loading",
		PurchaseNotAvialableForQuest = "IAPExperience.RobuxUpsell.Text.PurchaseNotAvailableOnHeadSet",
		NeedMoreRobux = "IAPExperience.RobuxUpsell.Text.NeedMoreRobux",
		BonusBannerV1 = "IAPExperience.RobuxUpsell.Text.BonusBannerV1",
		BonusBannerInfo = "IAPExperience.RobuxUpsell.Text.BonusBannerInfo",
	})(function(data)
		return withStyle(function(props2)
			local theme = props2.Theme
			local font = props2.Font
			local textSize = font.BaseSize * font.Body.RelativeSize
			if getEnableCondenseRobuxUpsell() then
				textSize = state.isCondensed and textSize * 0.9 or textSize
			end

			local textSize2 = font.BaseSize * font.Footer.RelativeSize
			local difference = props.itemRobuxCost - props.balanceAmount

			local text = data.AdditionalRobux:gsub("{robux}", utf8.char(57346) .. tostring(difference))

			local color = Color3.new(
				math.round(theme.TextEmphasis.Color.R * 255),
				math.round(theme.TextEmphasis.Color.G * 255),
				math.round(theme.TextEmphasis.Color.B * 255)
			)
			local text2 = string.format(
				'<font color="rgb(%s)">%s%s</font>',
				tostring(color),
				utf8.char(57346),
				tostring(props.robuxPurchaseAmount)
			)
			local text3 = data.WouldYouBuy:gsub("{robux}", text2)

			local parts = string.split(data.DisclosureTermsURL, "{termsofuse}")

			local text4 = data.TermsOfUse
			if props.termsOfUseActivated then
				text4 = "<u>" .. text4 .. "</u>"
			end

			local text5 = ""
			if props.robuxPurchaseAmountBeforeBonus ~= nil then
				local robuxPurchaseAmountBeforeBonus = tostring(props.robuxPurchaseAmountBeforeBonus)
				local robuxPurchaseAmount = tostring(props.robuxPurchaseAmount)
				local text6 = utf8.char(57346) .. "<s>" .. robuxPurchaseAmountBeforeBonus .. "</s>"
					.. utf8.char(57346) .. robuxPurchaseAmount
				text3 = data.WouldYouBuy:gsub("{robux}", text6)

				local difference2 = props.robuxPurchaseAmount - props.robuxPurchaseAmountBeforeBonus
				local text7 = utf8.char(57346) .. tostring(difference2)
				text5 = data.BonusBannerV1:gsub("{robux}", text7)
			end

			local createElement = Roact.createElement
			local screenSize = props.screenSize
			local position = props.position
			local anchorPoint = props.anchorPoint
			local needMoreRobux = data.NeedMoreRobux

			local vertical = Enum.FillDirection.Vertical
			local margin
			if getEnableCondenseRobuxUpsell() then
				margin = state.isCondensed and Constants.MODAL_CONDENSED_BUTTON_MARGIN
					or Constants.MODAL_NORMAL_BUTTON_MARGIN
			else
				margin = Constants.MODAL_NORMAL_BUTTON_MARGIN
			end
			local buttons

			if self.props.isQuest then
				buttons = {
					{
						props = {
							isDisabled = props.isDisabled,
							onActivated = props.cancelPurchaseActivated,
							text = data.ButtonCancel,
							inputIcon = props.cancelControllerIcon,
						},
					},
				}
			else
				buttons = {
					{
						props = {
							isDisabled = props.isDisabled,
							onActivated = props.cancelPurchaseActivated,
							text = data.ButtonCancel,
							inputIcon = props.cancelControllerIcon,
						},
					},
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							isLoading = props.isLoading,
							isDisabled = props.isDisabled,
							isDelayedInput = props.isDelayedInput,
							enableInputDelayed = props.enableInputDelayed,
							delayInputSeconds = props.inputDelaySec,
							onActivated = props.buyItemActivated,
							text = if props.enableInputDelayed then data.LoadingText else data.BuyRobuxButton,
							inputIcon = props.buyItemControllerIcon,
						},
					},
				}
			end

			local buttonStackInfo = {
				forcedFillDirection = vertical,
				marginBetween = margin,
				buttons = buttons,
			}
			local props3 = {
				screenSize = screenSize,
				position = position,
				anchorPoint = anchorPoint,
				title = needMoreRobux,
				middleContent = function()
					return Roact.createElement(FitFrameVertical, {
						BackgroundTransparency = 1,
						BackgroundColor3 = Color3.fromRGB(0, 255, 0),
						width = UDim.new(1, 0),
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						contentPadding = if getEnableCondenseRobuxUpsell()
							then UDim.new(
								0,
								state.isCondensed and Constants.MODAL_CONDENSED_CONTENT_PADDING
									or Constants.MODAL_NORMAL_CONTENT_PADDING
							)
							else UDim.new(0, Constants.MODAL_NORMAL_CONTENT_PADDING),
						[Roact.Ref] = self.contentRef,
						[Roact.Change.AbsoluteSize] = self.changeContentSize,
					}, {
						ProductDetails = Roact.createElement(ProductDetails, {
							layoutOrder = 1,
							model = props.model,
							itemIcon = props.itemIcon,
							itemName = props.itemName,
							itemRobuxCost = props.itemRobuxCost,
							itemIconWidth = getEnableCondenseRobuxUpsell()
								and state.isCondensed
								and Constants.CONDENSED_ICON_SIZE
								or nil,

							itemIconHeight = getEnableCondenseRobuxUpsell()
								and state.isCondensed
								and Constants.CONDENSED_ICON_SIZE
								or nil,
						}),

						Underline = Roact.createElement("Frame", {
							LayoutOrder = 2,
							BorderSizePixel = 0,
							BackgroundColor3 = theme.Divider.Color,
							BackgroundTransparency = theme.Divider.Transparency,
							Size = UDim2.new(1, 0, 0, 1),
						}),
						AdditionalBuyText = Roact.createElement("TextLabel", {
							LayoutOrder = 3,
							BackgroundTransparency = 1,
							Size = UDim2.new(0, self.state.contentSize.X, 0, 0),
							RichText = true,

							AutomaticSize = Enum.AutomaticSize.Y,
							TextWrapped = true,
							FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
							Text = if self.props.isQuest then text else text .. " " .. text3,
							TextSize = textSize,
							TextColor3 = theme.TextDefault.Color,
							TextTransparency = theme.TextDefault.Transparency,
						}),
						Underline2 = Roact.createElement("Frame", {
							LayoutOrder = 4,
							BorderSizePixel = 0,
							BackgroundColor3 = theme.Divider.Color,
							BackgroundTransparency = theme.Divider.Transparency,
							Size = UDim2.new(1, 0, 0, 1),
						}),
						DisclosureFrame = Roact.createElement(FitFrameVertical, {
							LayoutOrder = 5,
							BackgroundTransparency = 1,
							width = UDim.new(1, 0),
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							contentPadding = UDim.new(0, 1),
						}, {
							DisclosurePayment = Roact.createElement("TextLabel", {
								LayoutOrder = 1,
								BackgroundTransparency = 1,
								AutomaticSize = Enum.AutomaticSize.XY,
								FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
								Text = if self.props.isQuest
									then data.PurchaseNotAvailableOnHeadSet
									else data.DisclosurePayment,
								TextSize = textSize2,
								TextColor3 = theme.TextDefault.Color,
								TextTransparency = theme.TextDefault.Transparency,
								TextWrapped = true,
							}),
							DisclosureTermsFrame = if self.props.isQuest
								then nil
								else Roact.createElement(FitFrameVertical, {
									LayoutOrder = 2,
									BackgroundTransparency = 1,
									width = UDim.new(1, 0),
									FillDirection = Enum.FillDirection.Horizontal,
									HorizontalAlignment = Enum.HorizontalAlignment.Center,
									VerticalAlignment = Enum.VerticalAlignment.Center,
									contentPadding = UDim.new(0, 1),
								}, {
									BeforeDisclosureText = Roact.createElement("TextLabel", {
										LayoutOrder = 0,
										BackgroundTransparency = 1,
										AutomaticSize = Enum.AutomaticSize.XY,
										FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
										Text = parts[1],
										TextSize = textSize2,
										TextColor3 = theme.TextDefault.Color,
										TextTransparency = theme.TextDefault.Transparency,
									}),
									TermsOfUse = Roact.createElement("TextButton", {
										LayoutOrder = 1,
										BackgroundTransparency = 1,

										RichText = true,
										AutomaticSize = Enum.AutomaticSize.XY,
										FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
										Text = text4,
										TextSize = textSize2,
										TextColor3 = theme.TextDefault.Color,
										TextTransparency = theme.TextDefault.Transparency,
										Selectable = props.termsOfUseActivated ~= nil,

										[Roact.Event.Activated] = props.termsOfUseActivated,
									}),
									AfterDisclosureText = Roact.createElement("TextLabel", {
										LayoutOrder = 2,
										BackgroundTransparency = 1,
										AutomaticSize = Enum.AutomaticSize.XY,
										FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
										Text = parts[2],
										TextSize = textSize2,
										TextColor3 = theme.TextDefault.Color,
										TextTransparency = theme.TextDefault.Transparency,
									}),
								}),
						}),
					})
				end,
				buttonStackInfo = buttonStackInfo,
				footerContent = function()
					return self:renderFooterExperiment(props2, text5, data.BonusBannerInfo)
				end,
			}

			return createElement(InteractiveAlert, props3)
		end)
	end)
end

function RobuxUpsellPrompt:renderFooterExperiment(props, text, text2)
	local font = props.Font
	local flint = Colors.Flint

	if text == "" then
		return nil
	end

	return Roact.createElement(FitFrameVertical, {
		BackgroundTransparency = 1,
		width = UDim.new(1, 0),
		margin = { top = 0, bottom = -24, left = -24, right = -24 },
		[Roact.Ref] = self.footerRef,
		[Roact.Change.AbsoluteSize] = self.changeFooterSize,
	}, {
		Banner = Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Image = "rbxasset://textures/ui/BottomRoundedRect8px.png",
			ImageColor3 = Color3.fromRGB(239, 215, 140),
			Size = UDim2.new(1, 0, 0, 40),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 0, 24, 16),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			BannerContent = Roact.createElement(FitFrameVertical, {
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				width = UDim.new(1, 0),
				margin = { top = 12, bottom = 0, left = 0, right = 0 },
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}, {
				BonusBefore = Roact.createElement("TextLabel", {
					LayoutOrder = 1,
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.XY,
					RichText = true,
					FontFace = normalizeFontFace(props.Tokens.Typography.CaptionSmall.Font),
					Text = text,
					TextSize = font.BaseSize * font.Footer.RelativeSize,
					TextColor3 = flint,
					TextWrapped = true,
				}),
				InfoIcon = if FFlagLowCogsBannerInfoIcon
					then InfoIconWithTooltip({
						text = text2,
						layoutOrder = 2,
						color = flint,
						eventActivated = self.bonusBannerInfoIconStateChange,
					})
					else nil,
			}),
		}),
	})
end

return RobuxUpsellPrompt