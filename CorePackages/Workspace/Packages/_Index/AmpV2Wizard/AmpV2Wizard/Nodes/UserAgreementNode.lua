local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Icon = Foundation.Icon
local Button = Foundation.Button
local ScrollView = Foundation.ScrollView
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local IconSize = Foundation.Enums.IconSize
local IconName = Foundation.Enums.IconName
local useTokens = Foundation.Hooks.useTokens

local InlineRichText = require(parent.InlineRichText)
local Renderer = InlineRichText.Renderer
local LinkBehavior = InlineRichText.Enums.LinkBehavior

local Types = require(AmpV2Wizard.Types)
local FullPageChrome = require(AmpV2Wizard.FullPageChrome)
local OdpAnalytics = require(AmpV2Wizard.OdpAnalytics)
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow
local prepareRichTextCopy = InlineRichText.prepareRichTextCopy

local function canonicalLegalUrl(url: string): string -- 3 equivalent calls inferred from this helper
	local text = string.gsub(url, "[?#].*$", "")
	return string.lower((string.gsub(text, "^https?://[^/]+", "")))
end

local function renderGlyph(image: string)
	local name = IconName[image]
	if name ~= nil then
		return React.createElement(Icon, {
			name = name,
			size = IconSize.Large,
			tag = "content-emphasis",
		})
	end
	return React.createElement(Image, {
		Image = image,
		Size = UDim2.fromOffset(24, 24),
		ScaleType = Enum.ScaleType.Fit,
		tag = "content-emphasis",
	})
end

local function renderBulletLeading(bullet)
	local icon = bullet.icon
	if icon == nil or icon == "" then
		return nil
	end

	return React.createElement(View, {
		tag = "col align-x-center align-y-center",
		Size = UDim2.fromOffset(40, 40),
		LayoutOrder = 1,
		testId = "amp-v2-wizard-bullet-glyph",
	}, { Glyph = renderGlyph(icon) })
end

local function renderBullet(bullet, layoutOrder: number)
	return React.createElement(View, {
		tag = "row align-y-center gap-medium size-full-0 auto-y padding-y-small",
		LayoutOrder = layoutOrder,
	}, {
		Leading = renderBulletLeading(bullet),
		Copy = React.createElement(
			View,
			{ tag = "col fill gap-xsmall auto-y", LayoutOrder = 2 },
			{
				Title = React.createElement(Text, {
					testId = if FFlagLuaAppAddTestIdsForArrow
						then `amp-v2-wizard-user-agreement-bullet-{layoutOrder}-title`
						else nil,

					Text = bullet.title,
					tag = "size-full-0 auto-y text-title-large text-wrap text-align-x-left content-emphasis",
					LayoutOrder = 1,
				}),
				Description = if bullet.description ~= nil and bullet.description ~= ""
					then React.createElement(Text, {
						testId = if FFlagLuaAppAddTestIdsForArrow
							then `amp-v2-wizard-user-agreement-bullet-{layoutOrder}-description`
							else nil,

						Text = bullet.description,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
						LayoutOrder = 2,
					})
					else nil,
			}
		),
	})
end

local function UserAgreementNode(props)
	local props2 = props.props
	local report = props.report
	local tokens = useTokens()
	local copyVariant = props2.copyVariant
	local termsUrl = props2.termsUrl or "https://www.roblox.com/info/terms"
	local privacyUrl = props2.privacyUrl or "https://www.roblox.com/info/privacy"
	local odpAnalytics = OdpAnalytics.useOdpAnalytics(props.ctx)

	React.useEffect(function()
		odpAnalytics.agreementShown(copyVariant)
	end, {})

	local onActivated = React.useCallback(function()
		odpAnalytics.agreementContinue(copyVariant)
		report("Continue")
	end, { report, copyVariant, odpAnalytics })

	local onBack = React.useCallback(function()
		odpAnalytics.agreementBack(copyVariant)
		report("Back")
	end, { report, copyVariant, odpAnalytics })

	local onActivatedSubscriber = React.useCallback(function(p)
		local canonicalLegalUrl2 = canonicalLegalUrl(p.url) -- inferred equivalent call
		if canonicalLegalUrl2 == canonicalLegalUrl(termsUrl) then -- inferred equivalent call
			odpAnalytics.agreementTerms(copyVariant)
		elseif canonicalLegalUrl2 == canonicalLegalUrl(privacyUrl) then -- inferred equivalent call
			odpAnalytics.agreementPrivacy(copyVariant)
		end
	end, { termsUrl, privacyUrl, copyVariant, odpAnalytics })

	local linkerOptions = React.useMemo(function()
		return {
			evaluateLinkBehavior = function()
				return LinkBehavior.Webview
			end,
			onActivatedSubscriber = onActivatedSubscriber,
		}
	end, { onActivatedSubscriber })

	local bullets = props2.bullets or {}
	local bullets2 = {}
	for k, bullet in bullets do
		bullets2[`Bullet_{k}`] = renderBullet(bullet, k)
	end

	local legalText = props2.legalText
	local flag = legalText ~= nil and legalText ~= ""

	local text = React.useMemo(function()
		return if flag then prepareRichTextCopy(legalText) else nil
	end, { legalText, flag })

	local content = React.createElement(View, { tag = "col size-full" }, {
		Body = React.createElement(ScrollView, {
			LayoutOrder = 1,
			flexItem = { FlexMode = Enum.UIFlexMode.Fill },
			Size = UDim2.fromScale(1, 0),
			scroll = {
				ScrollingDirection = Enum.ScrollingDirection.Y,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.fromScale(0, 1),
			},
		}, {
			Content = React.createElement(
				View,
				{ tag = "col gap-none size-full-0 auto-y" },
				{
					Copy = React.createElement(
						View,
						{ tag = "col gap-xlarge size-full-0 auto-y padding-x-xlarge padding-y-xlarge", LayoutOrder = 1 },
						{
							Intro = React.createElement(
								View,
								{ tag = "col gap-none size-full-0 auto-y", LayoutOrder = 1 },
								{
									Title = React.createElement(Text, {
										testId = FFlagLuaAppAddTestIdsForArrow and "amp-v2-wizard-user-agreement-title"
											or nil,

										Text = props2.title,
										tag = "size-full-0 auto-y text-heading-medium text-wrap text-align-x-left content-emphasis",
										LayoutOrder = 1,
									}),
									Description = if props2.description ~= nil and props2.description ~= ""
										then React.createElement(Text, {
											testId = FFlagLuaAppAddTestIdsForArrow
												and "amp-v2-wizard-user-agreement-description"
												or nil,

											Text = props2.description,
											tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-left content-default",
											LayoutOrder = 2,
										})
										else nil,
								}
							),

							Bullets = if next(bullets2) ~= nil
								then React.createElement(
									View,
									{ tag = "col gap-xxlarge size-full-0 auto-y", LayoutOrder = 2 },
									bullets2
								)
								else nil,
						}
					),
				}
			),
		}),

		Footer = React.createElement(
			View,
			{ tag = "col gap-small size-full-0 auto-y padding-x-xlarge padding-bottom-large", LayoutOrder = 2 },
			{
				Continue = React.createElement(Button, {
					text = props2.continueLabel or "",
					onActivated = onActivated,
					variant = ButtonVariant.Emphasis,
					size = InputSize.Medium,
					width = UDim.new(1, 0),
					LayoutOrder = 1,
				}),
				Legal = if flag
					then React.createElement(Renderer, {
						text = text,
						textStyle = tokens.Color.Content.Default,
						fontStyle = tokens.Typography.CaptionLarge,
						linkerOptions = linkerOptions,
						wrapperProps = {
							tag = "size-full-0 auto-y",
							LayoutOrder = 2,
						},
						nodeProps = {
							LINK = { showUnderline = true },
						},
					})
					else nil,
			}
		),
	})

	return React.createElement(FullPageChrome, {
		title = props2.headerTitle,
		onBack = onBack,
	}, { Content = content })
end

return UserAgreementNode