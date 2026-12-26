local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)
local RoactRodux = require(parent.RoactRodux)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local LinkButton = UIBlox.App.Button.LinkButton
local ContextualMenu = UIBlox.App.Menu.ContextualMenu
local MenuDirection = UIBlox.App.Menu.MenuDirection
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local AppLinking = require(parent.RoactServiceTags).AppLinking
local RoactServices = require(parent.RoactServices).RoactServices
local RoactAppPolicy = require(parent.UniversalAppPolicy).RoactAppPolicy
local Cryo = require(parent.Cryo)
local Style = require(parent.Style)
local GetTextSize = Style.GetTextSize
local useDesignTokens = Style.useDesignTokens
local RobloxAppEnums = require(parent.RobloxAppEnums)
local UiMode = RobloxAppEnums.UiMode
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useUiModeInfo = RobloxAppHooks.useUiModeInfo
local FFlagFoundationStylingOnSignUp = require(parent.SharedFlags).FFlagFoundationStylingOnSignUp
local DisclaimerLinksVariant = require(AuthCommon.Enums.DisclaimerLinksVariant)

local FitChildren = require(AuthCommon.Components.FitChildren)
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage

local TransitionAnimation = require(AuthCommon.Enums.TransitionAnimation)

local withLocalization = require(parent.Localization).withLocalization
local withStyle = UIBlox.Style.withStyle

local OpenExternalBrowser = require(AuthCommon.Thunks.OpenExternalBrowser)
local UrlBuilder = require(parent.UrlBuilder)
local urlBuilder = UrlBuilder.UrlBuilder
local AuthAnalytics = require(parent.AuthAnalytics)
local authFormInteraction = AuthAnalytics.Events.authFormInteraction
local EventStreamConstants = AuthAnalytics.EventStreamConstants

local DisclaimerLinkButtons = require(script.Parent.DisclaimerLinkButtons)

local RegisterAuditContent = require(AuthCommon.Components.RegisterAuditContent)
local RegisterAdditionalAuditContent = require(AuthCommon.Components.RegisterAdditionalAuditContent)

local SharedFlags = require(parent.SharedFlags)
local GetFFlagEnableAuditForSinglePageSignUp = SharedFlags.GetFFlagEnableAuditForSinglePageSignUp

local byVariant = {
	[DisclaimerLinksVariant.Default] = "TextDefault",
	[DisclaimerLinksVariant.Link] = nil,
}
local stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None }

local function createFoundationLink(
	text: string,
	onActivated,
	layoutOrder: number,
	underlineLinks: boolean?,
	underlinedLinkTextTag: string?,
	testId: string?
)
	if underlineLinks then
		return Roact.createElement(Foundation.View, {
			tag = "auto-xy padding-small",
			onActivated = onActivated,
			stateLayer = stateLayer,
			LayoutOrder = layoutOrder,
			testId = testId,
		}, {
			Label = Roact.createElement(Foundation.Text, {
				Text = `<u>{text}</u>`,
				RichText = true,
				tag = `auto-xy content-emphasis {underlinedLinkTextTag or "text-caption-small"}`,
			}),
		})
	end
	return Roact.createElement(Foundation.Button, {
		text = text,
		variant = Foundation.Enums.ButtonVariant.Utility,
		size = Foundation.Enums.ButtonSize.Small,
		onActivated = onActivated,
		LayoutOrder = layoutOrder,
		testId = testId,
	})
end

local DisclaimerLinks = Roact.PureComponent:extend("DisclaimerLinks")

function DisclaimerLinks:init()
	function self.openDisclaimerLink(detail: string)
		local props = self.props
		if props.useExternalBrowserForDisclaimerLinks then
			OpenExternalBrowser(props.linking, detail)
		else
			props.navigateDown({
				name = AppPage.GenericWebPage,
				detail = detail,
				extraProps = {
					title = "",
					transitionAnimation = TransitionAnimation.SlideInFromRight,
				},
			})
		end
	end

	function self.openTermsLink()
		local terms = urlBuilder.static.about.terms()
		local props = self.props
		if props.ctx then
			authFormInteraction(props.ctx, EventStreamConstants.Field.TermsOfService, props.state)
		end
		self.openDisclaimerLink(terms)
	end

	function self.openPrivacyLink()
		local privacy = urlBuilder.static.about.privacy()
		local props = self.props
		if props.ctx then
			authFormInteraction(props.ctx, EventStreamConstants.Field.PrivacyPolicy, props.state)
		end
		self.openDisclaimerLink(privacy)
	end
end

function DisclaimerLinks:render()
	local props = self.props
	local isDualLayout = props.isDualLayout

	local loginView = props.tokens.LuaApps.LoginView
	local boxPadding = if loginView then loginView.boxPadding else 4

	return withLocalization({
		termsOfUseText = "CommonUI.Features.Label.Terms",
		termsOfUseTextLong = "CommonUI.Features.Label.TermsOfUse",
		privacyPolicyText = "CommonUI.Features.Label.Privacy",
		privacyPolicyTextLong = "CommonUI.Features.Label.PrivacyPolicy",
	})(function(data)
		return withStyle(function(props2)
			local uiModeInfo = props.uiModeInfo
			local isTenFoot = uiModeInfo.uiMode == UiMode.TenFoot
			local layoutOrder = props.LayoutOrder

			local v = if FFlagFoundationStylingOnSignUp then byVariant[props.variant] else nil

			local baseSize = props2.Font.BaseSize
			local translationKey = isDualLayout and "CommonUI.Features.Label.TermsOfUse"
				or "CommonUI.Features.Label.Terms"
			local translationKey2 = isDualLayout and "CommonUI.Features.Label.PrivacyPolicy"
				or "CommonUI.Features.Label.Privacy"
			local v2 = if isDualLayout then data.termsOfUseTextLong else data.termsOfUseText

			local v3 = if isDualLayout then data.privacyPolicyTextLong else "<b>" .. data.privacyPolicyText .. "</b>"

			local offset = GetTextSize(
				" ",
				baseSize,
				props2.Tokens.Typography.TitleLarge.Font,
				Vector2.new(10000, 10000)
			).X / 2

			local x = GetTextSize("-", baseSize, props2.Tokens.Typography.TitleLarge.Font, Vector2.new(10000, 10000)).X
			local y = GetTextSize(
				data.privacyPolicyText,
				baseSize,
				props2.Tokens.Typography.TitleLarge.Font,
				Vector2.new(10000, 10000)
			).Y
			local yOffset = y + boxPadding

			if isDualLayout then
				yOffset = 2 * (y + 2 * boxPadding)
			end

			local v4 = isDualLayout and "Frame" or FitChildren.FitFrame

			local function renderRightSideGadget()
				return {
					Image = Roact.createElement(ImageSetLabel, {
						Size = UDim2.new(0, loginView.disclaimerIconSize, 0, loginView.disclaimerIconSize),
						Position = UDim2.fromOffset(0, 0),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						ScaleType = Enum.ScaleType.Fit,
						Image = loginView.linkIcon,
						ImageColor3 = props2.Theme.UIEmphasis.Color,
						ImageTransparency = 0,
					}),
				}
			end

			local function fn()
				if not props.enableAuditContentCapture or not GetFFlagEnableAuditForSinglePageSignUp() then
					return {}
				end
				return {
					TermsAuditContent = RegisterAuditContent and v2 and Roact.createElement(RegisterAuditContent, {
						translationKey = translationKey,
						translatedSourceString = v2,
					}),
					PrivacyAuditContent = RegisterAuditContent and v3 and Roact.createElement(RegisterAuditContent, {
						translationKey = translationKey2,
						translatedSourceString =
							if isDualLayout then data.privacyPolicyTextLong else data.privacyPolicyText,
					}),
					TermsLinkAuditContent = RegisterAdditionalAuditContent
						and Roact.createElement(RegisterAdditionalAuditContent, {
							contentKey = "termsLink",
							value = urlBuilder.static.about.terms(),
						}),
					PrivacyLinkAuditContent = RegisterAdditionalAuditContent
						and Roact.createElement(RegisterAdditionalAuditContent, {
							contentKey = "privacyLink",
							value = urlBuilder.static.about.privacy(),
						}),
				}
			end

			local function fn2()
				return {
					UIListLayout = Roact.createElement("UIListLayout", {
						Padding = UDim.new(0, offset),
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection =
							if isDualLayout then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
						HorizontalAlignment =
							if isDualLayout then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					ContextualMenu = if isDualLayout
						then Roact.createElement(ContextualMenu, {
							buttonProps = {
								{
									text = v2,
									fontStyle = props2.Font.Header1,
									onActivated = self.openTermsLink,
									rightSideGadgetSize = Vector2.new(
										loginView.disclaimerIconSize + loginView.disclaimerPadding,
										loginView.disclaimerIconSize
									),
									renderRightSideGadget = renderRightSideGadget,
								},
								{
									text = v3,
									fontStyle = props2.Font.Header1,
									onActivated = self.openPrivacyLink,
									rightSideGadgetSize = Vector2.new(
										loginView.disclaimerIconSize + loginView.disclaimerPadding,
										loginView.disclaimerIconSize
									),
									renderRightSideGadget = renderRightSideGadget,
								},
							},
							open = true,
							stayOnActivated = true,
							isElementBackgroundVisible = false,
							isElementDividerVisible = false,
							closeBackgroundVisible = false,
							topElementRounded = false,
							bottomElementRounded = false,

							horizontalAlignment = Enum.HorizontalAlignment.Center,
							menuDirection = MenuDirection.Down,
							contextMenuWidthOverride = UDim.new(1, 0),
							elementHeight = loginView.disclaimerElementHeight,
							openPositionX = UDim.new(0, 0),
							openPositionY = UDim.new(0, 0),
							screenSize = Vector2.new(0, 0),
						})
						else nil,

					TermsOfUse = if not isDualLayout
						then Roact.createElement(LinkButton, {
							text = v2,
							size = if isDualLayout then UDim2.new(1, 0, 0.5, 0) else UDim2.new(0, 0, 1, 0),
							fontStyle = "Header2",
							layoutOrder = 1,
							underlineAlwaysEnabled = true,
							onActivated = self.openTermsLink,
							colorStyleDefault = v,
							colorStyleHover = v,
						})
						else nil,

					Hyphen = if not isDualLayout
						then Roact.createElement("TextLabel", {
							BackgroundTransparency = 1,
							Text = " ",
							Size = UDim2.new(0, x, 1, 0),
							FontFace = normalizeFontFace(props2.Tokens.Typography.TitleLarge.Font),
							TextColor3 = props2.Theme.TextEmphasis.Color,
							TextTransparency = props2.Theme.TextEmphasis.Transparency,
							TextSize = baseSize,
							LayoutOrder = 2,
						})
						else nil,

					PrivacyPolicy = if not isDualLayout
						then Roact.createElement(LinkButton, {
							text = v3,
							size = if isDualLayout then UDim2.new(1, 0, 0.5, 0) else UDim2.new(0, 0, 1, 0),
							fontStyle = "Header2",
							layoutOrder = 3,
							underlineAlwaysEnabled = true,
							onActivated = self.openPrivacyLink,
							colorStyleDefault = v,
							colorStyleHover = v,
						})
						else nil,
				}
			end

			if props.variant == DisclaimerLinksVariant.Foundation and not isDualLayout and not isTenFoot then
				return Roact.createElement(
					"Frame",
					{
						Size = UDim2.new(0, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,
						LayoutOrder = layoutOrder,
					},
					Cryo.Dictionary.join({
						UIListLayout = Roact.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						TermsOfUse = createFoundationLink(
							data.termsOfUseText,
							self.openTermsLink,
							1,
							props.underlineLinks,
							props.underlinedLinkTextTag,
							FFlagLuaAppAddTestIdsForArrow and "--auth-disclaimer-link-terms" or nil
						),
						PrivacyPolicy = createFoundationLink(
							data.privacyPolicyText,
							self.openPrivacyLink,
							2,
							props.underlineLinks,
							props.underlinedLinkTextTag,
							FFlagLuaAppAddTestIdsForArrow and "--auth-disclaimer-link-privacy" or nil
						),
					}, fn())
				)
			end

			if isTenFoot then
				if GetFFlagEnableAuditForSinglePageSignUp() then
					return Roact.createFragment(Cryo.Dictionary.join({
						DisclaimerLinkButtons = Roact.createElement(DisclaimerLinkButtons, {
							textTos = v2,
							activatedTos = self.openTermsLink,
							textPrivacy = v3,
							activatedPrivacy = self.openPrivacyLink,
							fillDirection = props.fillDirection,
							layoutOrder = layoutOrder,
							tokens = loginView,
						}),
					}, fn()))
				end
				return Roact.createElement(DisclaimerLinkButtons, {
					textTos = v2,
					activatedTos = self.openTermsLink,
					textPrivacy = v3,
					activatedPrivacy = self.openPrivacyLink,
					fillDirection = props.fillDirection,
					layoutOrder = layoutOrder,
					tokens = loginView,
				})
			end
			local props3 = {
				fitAxis = if not isDualLayout then FitChildren.FitAxis.Width else nil,
				Size = UDim2.new(1, 0, 0, yOffset),
				BackgroundTransparency = 1,
				LayoutOrder = layoutOrder,
			}

			if GetFFlagEnableAuditForSinglePageSignUp() then
				return Roact.createElement(
					v4,
					props3,
					Cryo.Dictionary.join(fn2(), fn())
				)
			end
			return Roact.createElement(v4, props3, fn2())
		end)
	end)
end

DisclaimerLinks = RoactRodux.connect(function(_, _)
	return {}
end, function(callback)
	return {
		navigateDown = function(p)
			if FFlagSignalsNavP3Dispatch then
				return navigationCommands.down(navigationCommands.fromLegacyPage(p))
			end
			return callback(navigateDown(p))
		end,
	}
end)(DisclaimerLinks)

DisclaimerLinks = RoactAppPolicy.connect(function(p)
	return {
		useExternalBrowserForDisclaimerLinks = p.shouldUseExternalBrowserForDisclaimerLinks(),
	}
end)(DisclaimerLinks)

DisclaimerLinks = RoactServices.connect({ linking = AppLinking })(DisclaimerLinks)

local DisclaimerLinks2 = DisclaimerLinks

local function DisclaimerLinks3(p)
	local tokens = useDesignTokens()
	local uiModeInfo = useUiModeInfo()

	return Roact.createElement(
		DisclaimerLinks2,
		Cryo.Dictionary.join({
			tokens = tokens,
			uiModeInfo = uiModeInfo,
		}, p)
	)
end

return DisclaimerLinks3