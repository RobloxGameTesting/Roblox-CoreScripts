local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local InlineRichText = require(parent.InlineRichText)
local Renderer = InlineRichText.Renderer
local LinkBehavior = InlineRichText.Enums.LinkBehavior
local useLocalization = require(parent.Localization).Hooks.useLocalization
local getPeriodTypeDisplayLabel = require(RobloxSubscriptionPurchaseApp.Utils.getPeriodTypeDisplayLabel)
local isSupportedTrialPeriodType = require(RobloxSubscriptionPurchaseApp.Utils.isSupportedTrialPeriodType)
local FFlagSupportFreeTrial = require(RobloxSubscriptionPurchaseApp.Flags.FFlagSupportFreeTrial)
local FFlagRobloxPlusDynamicFreeTrialLength = require(RobloxSubscriptionPurchaseApp.Flags.FFlagRobloxPlusDynamicFreeTrialLength)
local FFlagEnablePlusReferralLegalDisclosure = require(RobloxSubscriptionPurchaseApp.Flags.FFlagEnablePlusReferralLegalDisclosure)
local FFlagLegalDisclosureKeepPunctuationWithLink = require(RobloxSubscriptionPurchaseApp.Flags.FFlagLegalDisclosureKeepPunctuationWithLink)

local FFlagSubscriptionSheetCampaignLocalizations = require(parent.SharedFlags).FFlagSubscriptionSheetCampaignLocalizations

local termsUrl = game:DefineFastString(
	"RobloxSubscriptionTermsOfUseLink",
	"https://en.help.roblox.com/hc/articles/46804865425300"
)

local referralTermsUrl = game:DefineFastString(
	"PlusReferralProgramTermsURL2",
	"https://en.help.roblox.com/hc/en-us/articles/52737229124628"
)

local function decodeLuauUnicodeEscapes(text: string): string -- 1 equivalent call inferred from this helper
	return (text:gsub("\\u{(%x+)}", function(p: string): string
		local number = tonumber(p, 16)
		if number == nil or number < 0 or number > 1114111 then
			return ""
		end
		return utf8.char(number)
	end))
end

local function decodeInlineRichTextEntities(luauUnicodeEscapes: string): (string, number)
	local text = luauUnicodeEscapes:gsub("&amp;lt;", "<")
		:gsub("&amp;gt;", ">")
		:gsub("&amp;quot;", '"')
		:gsub("&amp;apos;", "'")
		:gsub("&amp;amp;", "&")
	return text:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", '"'):gsub("&apos;", "'"):gsub("&amp;", "&")
end

local function replaceQuotesOutsideTags(inlineRichTextEntities: string): string
	local list = {}
	local flag = false
	local flag2 = true
	for i = 1, #inlineRichTextEntities do
		local char = inlineRichTextEntities:sub(i, i)
		if char == "<" then
			flag = true
			table.insert(list, char)
		elseif char == ">" then
			flag = false
			table.insert(list, char)
		elseif char == '"' and not flag then
			table.insert(list, if flag2 then utf8.char(8220) else utf8.char(8221))
			flag2 = not flag2
		else
			table.insert(list, char)
		end
	end
	return table.concat(list)
end

local function attachPunctuationToLink(inlineRichTextEntities: string): string -- 1 equivalent call inferred from this helper
	return (inlineRichTextEntities:gsub("</a>([%.,;:!%?%)]+)", "%1</a>"))
end

local function prepareTermsAgreementRichText(text: string) -- 1 equivalent call inferred from this helper
	local inlineRichTextEntities = decodeInlineRichTextEntities(decodeLuauUnicodeEscapes(text)) -- inferred equivalent call
	if FFlagLegalDisclosureKeepPunctuationWithLink then
		inlineRichTextEntities = attachPunctuationToLink(inlineRichTextEntities) -- inferred equivalent call
	end
	if FFlagSupportFreeTrial then
		return replaceQuotesOutsideTags(inlineRichTextEntities)
	end
	return inlineRichTextEntities
end

local function fillDisclosureTemplate(textTemplate: string, ctaText: string): string
	local dict = {
		linkStart = '<a href="' .. termsUrl .. '">',
		linkEnd = "</a>",
		ctaText = ctaText,
	}

	return (textTemplate:gsub("{(%w+)}", function(key: string)
		return dict[key] or "{" .. key .. "}"
	end))
end

local function LegalDisclosure(props)
	local tokens = Foundation.Hooks.useTokens()

	local trialDuration = props.trialDuration or 1

	local supportedTrialPeriodType = FFlagSupportFreeTrial
		and FFlagRobloxPlusDynamicFreeTrialLength
		and props.isFreeTrial == true
		and props.trialDuration ~= nil
		and isSupportedTrialPeriodType(props.trialPeriodType)

	local v = { subscribe = "Feature.RobloxSubscription.Action.Subscribe" }
	if supportedTrialPeriodType then
		v.trialPeriodLabel = getPeriodTypeDisplayLabel(props.trialPeriodType or "", trialDuration > 1)
		v.billingPeriodLabel = getPeriodTypeDisplayLabel(props.billingPeriodType or "", false)
	end
	local localization = useLocalization(v)

	local termsAgreement = {
		"Feature.RobloxSubscription.Disclosure.BlackbirdTermsAgreement",
		termsUrl = termsUrl,
		ctaText = if props.ctaText and props.ctaText ~= "" then props.ctaText else localization.subscribe,
	}

	local freeTrialTermsAgreement
	if FFlagSupportFreeTrial then
		freeTrialTermsAgreement = {
			"Feature.RobloxSubscription.Label.FreeTrialDisclosureV2",
			linkStart = '<a href="' .. termsUrl .. '">',
			linkEnd = "</a>",
		}
	end

	local freeTrialTermsAgreementV3
	if supportedTrialPeriodType then
		freeTrialTermsAgreementV3 = {
			"Feature.RobloxSubscription.Label.FreeTrialDisclosureV3",
			linkStart = '<a href="' .. termsUrl .. '">',
			linkEnd = "</a>",
			trialDuration = trialDuration,
			trialPeriodLabel = localization.trialPeriodLabel,
			billingPeriodLabel = localization.billingPeriodLabel,
		}
	end

	local shortFreeTrialTermsAgreement = {
		"Feature.RobloxSubscription.Label.FreeTrialDisclosureShort",
		linkStart = '<a href="' .. termsUrl .. '">',
		linkEnd = "</a>",
	}
	local referralTermsAgreement

	if FFlagEnablePlusReferralLegalDisclosure then
		referralTermsAgreement = {
			"Feature.RobloxSubscription.Description.ReferralRecipientLegalDisclosurePurchase",
			referralTermsUrl = referralTermsUrl,
			termsUrl = termsUrl,
			ctaText = if props.ctaText and props.ctaText ~= "" then props.ctaText else localization.subscribe,
		}
	else
		referralTermsAgreement = nil
	end

	local v2 = {
		termsAgreement = termsAgreement,
		freeTrialTermsAgreement = freeTrialTermsAgreement,
		freeTrialTermsAgreementV3 = freeTrialTermsAgreementV3,
		shortFreeTrialTermsAgreement = shortFreeTrialTermsAgreement,
		referralTermsAgreement = referralTermsAgreement,
	}

	local localization2 = useLocalization(v2)

	local linkerOptions = React.useMemo(function()
		return {
			evaluateLinkBehavior = function(_: string, _)
				return LinkBehavior.Webview
			end,
		}
	end, {})

	local text
	if FFlagSubscriptionSheetCampaignLocalizations and props.textTemplate then
		text = fillDisclosureTemplate(
			props.textTemplate,
			if props.ctaText and props.ctaText ~= "" then props.ctaText else localization.subscribe
		)
	elseif FFlagEnablePlusReferralLegalDisclosure and props.isReferral then
		text = localization2.referralTermsAgreement
	elseif props.shortenFreeTrialTerms then
		text = localization2.shortFreeTrialTermsAgreement
	elseif supportedTrialPeriodType then
		text = localization2.freeTrialTermsAgreementV3
	elseif FFlagSupportFreeTrial and props.isFreeTrial then
		text = localization2.freeTrialTermsAgreement
	else
		text = localization2.termsAgreement
	end

	return React.createElement(Renderer, {
		text = prepareTermsAgreementRichText(text), -- inferred equivalent call
		textStyle = tokens.Color.Content.Default,
		fontStyle = tokens.Typography.BodySmall,
		linkerOptions = linkerOptions,
		wrapperProps = {
			tag = "size-full-0 auto-y",
			LayoutOrder = props.layoutOrder,
		},
		nodeProps = {
			LINK = { showUnderline = true },
		},
	})
end

return LegalDisclosure