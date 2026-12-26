local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation
local useTokens = Foundation.Hooks.useTokens

local InlineRichText = require(parent.InlineRichText)
local Renderer = InlineRichText.Renderer
local LinkBehavior = InlineRichText.Enums.LinkBehavior
local prepareRichTextCopy = InlineRichText.prepareRichTextCopy

local Types = require(AmpV2Wizard.Types)
local OdpAnalytics = require(AmpV2Wizard.OdpAnalytics)
local OdpAnalyticsConstants = require(AmpV2Wizard.OdpAnalyticsConstants)
local VpcEntryAnalytics = require(AmpV2Wizard.VpcEntryAnalytics)
local FFlagLuaAppOdpPrologueAnalytics = require(parent.SharedFlags).FFlagLuaAppOdpPrologueAnalytics

local function TextScreenNode(props)
	local props2 = props.props
	local report = props.report
	local node = props.ctx.analytics.node

	local flag = node == OdpAnalyticsConstants.NEED_TO_REVERIFY_NODE
	local v = FFlagLuaAppOdpPrologueAnalytics and node == OdpAnalyticsConstants.PROLOGUE_NODE
	local flag2 = node == OdpAnalyticsConstants.PROLOGUE_NODE
	local odpEventContext = props.ctx.odpEventContext
	local analyticsSessionId = props.ctx.analyticsSessionId
	local launchProps = props.ctx.launchProps
	local odpAnalytics = OdpAnalytics.useOdpAnalytics(props.ctx)
	local vpcEntryAnalytics = VpcEntryAnalytics.useVpcEntryAnalytics(props.ctx)
	local buttons = props2.buttons or {}
	local prologueType = VpcEntryAnalytics.getPrologueType(
		#buttons,
		if #buttons > 0 then buttons[1].outcome else nil
	)

	local ref = React.useRef(nil)
	React.useEffect(
		function()
			if ref.current == node then
				return
			end
			ref.current = node
			if flag then
				odpAnalytics.reverifyShown()
			elseif v and odpEventContext ~= nil then
				odpAnalytics.prologueShown(odpEventContext, analyticsSessionId, launchProps)
			end
			if flag2 then
				vpcEntryAnalytics.prologueShown(prologueType)
			end
		end,
		{
			node,
			flag,
			v,
			odpEventContext,
			analyticsSessionId,
			launchProps,
			odpAnalytics,
			flag2,
			vpcEntryAnalytics,
			prologueType,
		}
	)

	local actions = React.useMemo(function()
		local result = {}

		local buttons = props2.buttons or {}
		for k, button in buttons do
			table.insert(result, {
				text = button.label,
				variant = if k == 1 then ButtonVariant.Emphasis else ButtonVariant.Standard,
				onActivated = function()
					if flag then
						odpAnalytics.reverifyButtonClick(button.outcome)
					elseif v and odpEventContext ~= nil then
						odpAnalytics.prologueButtonClick(
							odpEventContext,
							analyticsSessionId,
							launchProps,
							button.outcome
						)
					end
					if flag2 then
						vpcEntryAnalytics.prologueButtonClick(button.outcome, prologueType)
					end
					report(button.outcome)
				end,
			})
		end
		return result
	end, {
		props2,
		report,
		flag,
		v,
		odpEventContext,
		analyticsSessionId,
		launchProps,
		odpAnalytics,
		flag2,
		vpcEntryAnalytics,
		prologueType,
	})

	local onClose = React.useCallback(
		function()
			if flag then
				odpAnalytics.reverifyClose()
			elseif v and odpEventContext ~= nil then
				odpAnalytics.prologueButtonClick(odpEventContext, analyticsSessionId, launchProps, "Cancel")
			end
			if flag2 then
				vpcEntryAnalytics.prologueButtonClick("Cancel", prologueType)
			end
			report("Cancel")
		end,
		{
			report,
			flag,
			v,
			odpEventContext,
			analyticsSessionId,
			launchProps,
			odpAnalytics,
			flag2,
			vpcEntryAnalytics,
			prologueType,
		}
	)

	local flag3 = props2.imageUrl ~= nil and props2.imageUrl ~= ""

	local tokens = useTokens()

	local linkerOptions = React.useMemo(function()
		return {
			evaluateLinkBehavior = function()
				return LinkBehavior.Webview
			end,
		}
	end, {})

	local footerText = props2.footerText
	local flag4 = footerText ~= nil and footerText ~= ""

	local text = React.useMemo(function()
		return if flag4 then prepareRichTextCopy(footerText) else nil
	end, { footerText, flag4 })

	return React.createElement(Dialog.Root, {
		size = DialogSize.Small,
		onClose = onClose,
	}, {
		Illustration = if flag3 then React.createElement(Dialog.HeroMedia, {
			media = props2.imageUrl,
		}) else nil,

		Title = React.createElement(Dialog.Title, { text = props2.title }),
		Content = React.createElement(Dialog.Content, { LayoutOrder = 2 }, {
			Description = React.createElement(Dialog.Text, { Text = props2.description }),
		}),

		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			orientation = Orientation.Vertical,
			actions = actions,
		}),

		Footer = if flag4
			then React.createElement(Renderer, {
				text = text,
				textStyle = tokens.Color.Content.Default,
				fontStyle = tokens.Typography.BodySmall,
				linkerOptions = linkerOptions,
				wrapperProps = {
					tag = "size-full-0 auto-y",
					LayoutOrder = 4,
				},
				nodeProps = {
					LINK = { showUnderline = true },
				},
			})
			else nil,
	})
end

return TextScreenNode