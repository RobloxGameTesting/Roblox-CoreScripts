local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local UrlBuilder = require(parent3.UrlBuilder).UrlBuilder
local navigateDown = require(parent3.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent3.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent3.RobloxAppNavigation).NavigationCommands else nil

local useDispatch = require(parent3.RoactUtils).Hooks.RoactRodux.useDispatch
local AppPage = require(parent3.RobloxAppEnums).AppPage

local VerifiedBadges = require(parent3.VerifiedBadges)
local React = require(parent3.React)
local GetTextSize = require(parent3.Style).GetTextSize

local UIBlox = require(parent3.UIBlox)
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local getPartialPageModalMiddleContentWidth = UIBlox.App.Dialog.Modal.getPartialPageModalMiddleContentWidth
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local withStyle = UIBlox.Style.withStyle

local Foundation = require(parent3.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Enums = Foundation.Enums
local getIconRichText = Foundation.Utility.getIconRichText
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useTokens = Foundation.Hooks.useTokens

local MultiTextLocalizer = require(parent2.Locale.MultiTextLocalizer)
local SubscriptionTitle = require(parent2.Subscription.SubscriptionTitle)

local FFlagHideDevSubsPriceIfSubscribed = require(parent2.Parent.SharedFlags).FFlagHideDevSubsPriceIfSubscribed

local FFlagEnableDevSubsFastFollowFixes = require(parent2.Parent.SharedFlags).FFlagEnableDevSubsFastFollowFixes

local function generateTestmodeDisclaimer(text, _, theme, x, tokens)
	local yOffset = GetTextSize(
		text,
		12,
		tokens.Typography.CaptionSmall.Font,
		Vector2.new(x, math.huge),
		{ addTemporaryPadding = false }
	).Y + 2
	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 16),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Size = UDim2.new(1, -48, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		DisclaimerText = React.createElement("TextLabel", {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, yOffset),
			FontFace = normalizeFontFace(tokens.Typography.CaptionSmall.Font),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Text = text,
			TextSize = 12,
			TextColor3 = theme.TextDefault.Color,
		}),
	})
end

local function generatePromptText(props, _, theme, xOffset, callback, layoutOrder, tokens)
	return React.createElement("TextLabel", {
		LayoutOrder = layoutOrder or 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, xOffset, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
		Text = props.description,
		TextSize = 16,
		TextWrapped = true,
		TextColor3 = theme.TextDefault.Color,
		TextTransparency = theme.TextDefault.Transparency,
		RichText = true,
		[React.Change.AbsoluteSize] = function(guiObject)
			local y = GetTextSize(
				guiObject.Text,
				guiObject.TextSize,
				tokens.Typography.BodyLarge.Font,
				Vector2.new(guiObject.AbsoluteSize.X, math.huge),
				{ addTemporaryPadding = false }
			).Y
			callback(y)
		end,
	})
end

local function createSubscribeButtonStacks(props, props2)
	if props.disablePurchase then
		return {
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = function() end,
					isDisabled = true,
					text = props.disablePurchaseText,
					layoutOrder = 0,
				},
			},
		}
	end

	if props.secondaryPaymentMethod == nil or props.secondaryPaymentMethod == "" then
		return {
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = function()
						props.purchaseSubscriptionActivated(props.primaryPaymentMethod)
					end,
					text = props2.subscribe,
					layoutOrder = 0,
				},
			},
		}
	end

	local text
	if props.primaryPaymentMethod == "Stripe" then
		text = props2.subscribeWithCreditDebitCard
	elseif props.primaryPaymentMethod == "CreditBalance" then
		text = props2.subscribeWithRobloxCredit
	end

	return {
		{
			buttonType = ButtonType.PrimarySystem,
			props = {
				onActivated = function()
					props.purchaseSubscriptionActivated(props.primaryPaymentMethod)
				end,
				text = text,
				layoutOrder = 0,
			},
		},
		{
			buttonType = ButtonType.Secondary,
			props = {
				onActivated = function()
					props.purchaseSubscriptionActivated(props.secondaryPaymentMethod)
				end,
				text = props2.payAnotherWay,
				layoutOrder = 1,
			},
		},
	}
end

local function generateDisclosure(props, onActivated)
	local parts = string.split(props.DisclosureTermsURL, " {termsofuse} ")
	local text = props.TermsOfUse
	text = "<u>" .. text .. "</u>"

	return React.createElement(
		View,
		{
			tag = "row wrap auto-y align-y-center align-x-center size-full-0 gap-xsmall padding-x-xsmall padding-bottom-xsmall",
		},
		{
			DisclosurePayment = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.DisclosurePayment,
				tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
			}),
			BeforeText = React.createElement(Text, {
				LayoutOrder = 2,
				Text = parts[1],
				tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
			}),
			TextLink = React.createElement(Text, {
				LayoutOrder = 3,
				RichText = true,
				Text = text,
				tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
				onActivated = onActivated,
			}),
			AfterText = React.createElement(Text, {
				LayoutOrder = 4,
				Text = parts[2],
				tag = "auto-xy text-body content-default text-align-x-left content-muted text-caption-small",
			}),
		}
	)
end

local function renderNewModalDesign(
	props,
	data,
	theme,
	font,
	partialPageModalMiddleContentWidth,
	yOffset,
	onActivated,
	callback,
	tokens
)
	local text
	if props.creatorName then
		text = props.creatorName .. " " .. (props.creatorVerified and VerifiedBadges.emoji.verified or "")
	end

	local text2 = (if props.isRobuxSubscription then getIconRichText(Enums.IconName.Robux) .. " " else "")
		.. props.displayPrice .. props.period
	return React.createElement(PartialPageModal, {
		screenSize = props.screenSize,
		contentPadding = UDim.new(0, 24),
		buttonStackProps = {
			buttons = createSubscribeButtonStacks(props, data),
			buttonHeight = 48,
			forcedFillDirection = Enum.FillDirection.Vertical,
		},
		onCloseClicked = props.cancelPurchaseActivated,
		footerContent = function()
			if props.isTestingMode then
				return generateTestmodeDisclaimer(
					data.footerText,
					font,
					theme,
					partialPageModalMiddleContentWidth,
					tokens
				)
			end
			if FFlagEnableDevSubsFastFollowFixes then
				return nil
			end
			return generateDisclosure(data, onActivated)
		end,
	}, {
		React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, {
			PromptScroll = React.createElement("ScrollingFrame", {
				BackgroundTransparency = 1,
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 0, math.min(yOffset, props.screenSize.Y - 240)),
				BorderSizePixel = 0,
				ZIndex = 2,
				ScrollingEnabled = yOffset > props.screenSize.Y - 240,
				ScrollBarThickness = if yOffset > props.screenSize.Y - 240 then 5 else nil,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = false,
				CanvasSize = UDim2.new(1, 0, 0, yOffset),
			}, {
				Padding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 24),
					PaddingBottom = UDim.new(0, 24),
				}),
				Layout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 24),
				}),
				HeroImage = React.createElement(ImageSetLabel, {
					LayoutOrder = 0,
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 150, 0, 150),
					ScaleType = Enum.ScaleType.Fit,
					Image = props.itemIcon,
				}, {
					UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
				}),
				AttributionSection = React.createElement(
					View,
					{ LayoutOrder = 1, tag = "auto-xy col align-x-start size-full-0" },
					{
						Layout = React.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							Padding = UDim.new(0, 4),
						}),
						SubscriptionName = React.createElement(Text, {
							LayoutOrder = 1,
							Text = props.name,
							tag = "auto-xy content-emphasis text-align-x-left",
							fontStyle = tokens.Typography.HeadingSmall,
						}),
						CreatorName = React.createElement(Text, {
							LayoutOrder = 2,
							Text = text,
							tag = "auto-xy content-default text-align-x-left",
							fontStyle = tokens.Typography.TitleLarge,
						}),
						PriceRow = if not props.disablePurchase or not FFlagHideDevSubsPriceIfSubscribed
							then React.createElement(Text, {
								LayoutOrder = 3,
								Text = text2,
								RichText = true,
								tag = "auto-xy content-emphasis text-align-x-left",
								fontStyle = tokens.Typography.TitleLarge,
							})
							else nil,
					}
				),

				ActionButtonsRow = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "row gap-small auto-y size-full-0 align-x-left" },
					{
						ShareButton = if props.onShare
							then React.createElement(Foundation.Chip, {
								text = data.shareText,
								leading = { iconName = Enums.IconName.ArrowThickToRight },
								size = Enums.ChipSize.Small,
								onActivated = props.onShare,
								LayoutOrder = 1,
							})
							else nil,

						ReportButton = if props.onReport
							then React.createElement(Foundation.Chip, {
								text = data.reportText,
								leading = { iconName = Enums.IconName.Flag },
								size = Enums.ChipSize.Small,
								onActivated = props.onReport,
								LayoutOrder = 2,
							})
							else nil,
					}
				),
				generatePromptText(props, font, theme, partialPageModalMiddleContentWidth, callback, 3, tokens),
			}),
		}),
	})
end

local function SubscriptionPurchasePrompt(props)
	local state, setState = React.useState(0)
	local dispatch = useDispatch()
	local tokens = useTokens()

	local function openTermsOfUse()
		local detail = UrlBuilder.static.about.terms()
		local v = {
			name = AppPage.GenericWebPage,
			detail = detail,
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end

	local function calculatePromptHeight(x)
		if props.shouldUseNewModalDesign then
			setState(338 + x + 24)
		else
			setState(24 + SubscriptionTitle:getTitleHeight(props.screenSize.Y - 240) + 24 + x)
		end
	end

	return React.createElement(MultiTextLocalizer, {
		keys = {
			titleText = { key = "IAPExperience.SubscriptionPurchasePrompt.Label.GetSubscription" },
			subscribe = { key = "Feature.Subscription.Action.Subscribe" },
			subscribeWithCreditDebitCard = { key = "Feature.Subscription.Action.SubscribeWithCreditDebitCard" },
			subscribeWithRobloxCredit = { key = "Feature.Subscription.Action.SubscribeWithRobloxCredit" },
			payAnotherWay = { key = "Feature.Subscription.Action.SubscribePayAnotherWay" },
			footerText = { key = "IAPExperience.SubscriptionPurchasePrompt.Label.TestFlowDisclaimer" },
			DisclosurePayment = { key = "IAPExperience.RobuxUpsell.Text.DisclosurePayment" },
			DisclosureTermsURL = { key = "IAPExperience.RobuxUpsell.Text.DisclosureTermsURL" },
			TermsOfUse = { key = "IAPExperience.RobuxUpsell.Text.TermsOfUse" },
			shareText = { key = "Feature.SocialShare.Action.Share" },
			reportText = { key = "Feature.GameDetails.Action.Report" },
		},
		render = function(p)
			return withStyle(function(p2)
				local theme = p2.Theme
				local font = p2.Font
				local partialPageModalMiddleContentWidth = getPartialPageModalMiddleContentWidth(props.screenSize.X)

				if props.shouldUseNewModalDesign then
					return renderNewModalDesign(
						props,
						p,
						theme,
						font,
						partialPageModalMiddleContentWidth,
						state,
						openTermsOfUse,
						calculatePromptHeight,
						tokens
					)
				end

				return React.createElement(PartialPageModal, {
					title = p.titleText,
					screenSize = props.screenSize,
					contentPadding = UDim.new(0, 24),
					buttonStackProps = {
						buttons = createSubscribeButtonStacks(props, p),
						buttonHeight = 48,
						forcedFillDirection = Enum.FillDirection.Vertical,
					},
					onCloseClicked = props.cancelPurchaseActivated,
					footerContent = function()
						if props.isTestingMode then
							return generateTestmodeDisclaimer(
								p.footerText,
								font,
								theme,
								partialPageModalMiddleContentWidth,
								tokens
							)
						end
						if FFlagEnableDevSubsFastFollowFixes then
							return nil
						end
						return generateDisclosure(p, openTermsOfUse)
					end,
				}, {
					React.createElement("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					}, {
						PromptScroll = React.createElement("ScrollingFrame", {
							BackgroundTransparency = 1,
							LayoutOrder = 3,
							Size = UDim2.new(1, 0, 0, math.min(state, props.screenSize.Y - 240)),
							BorderSizePixel = 0,
							ZIndex = 2,
							ScrollingEnabled = state > props.screenSize.Y - 240,
							ScrollBarThickness = if state > props.screenSize.Y - 240 then 5 else nil,
							ScrollingDirection = Enum.ScrollingDirection.Y,
							Selectable = false,
							CanvasSize = UDim2.new(1, 0, 0, state),
						}, {
							Padding = React.createElement("UIPadding", {
								PaddingTop = UDim.new(0, 24),
								PaddingBottom = UDim.new(0, 24),
							}),
							Layout = React.createElement("UIListLayout", {
								SortOrder = Enum.SortOrder.LayoutOrder,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								Padding = UDim.new(0, 24),
							}),
							SubscriptionTitleSection = React.createElement(SubscriptionTitle, {
								subscriptionProviderName = props.subscriptionProviderName,
								name = props.name,
								displayPrice = props.displayPrice,
								period = props.period,
								disclaimerText = props.disclaimerText,
								layoutOrder = 2,
								contentHeight = props.screenSize.Y - 240,
								itemIcon = props.itemIcon,
							}),
							generatePromptText(
								props,
								font,
								theme,
								partialPageModalMiddleContentWidth,
								calculatePromptHeight,
								2,
								tokens
							),
						}),
					}),
				})
			end)
		end,
	})
end

return SubscriptionPurchasePrompt