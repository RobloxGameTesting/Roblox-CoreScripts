local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local AppLinking = require(parent.RoactServiceTags).AppLinking
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagEnablePioneerLandingPageLayout = SharedFlags.FFlagEnablePioneerLandingPageLayout
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local AuthAnalytics = require(parent.AuthAnalytics)
local authFormInteraction = AuthAnalytics.Events.authFormInteraction
local EventStreamConstants = AuthAnalytics.EventStreamConstants
local OpenExternalBrowser = require(AuthCommon.Thunks.OpenExternalBrowser)
local TransitionAnimation = require(AuthCommon.Enums.TransitionAnimation)

local function useOpenDisclaimerLinks(data)
	local dispatch = useDispatch()
	local roactService = useRoactService(AppLinking)
	local appPolicy = useAppPolicy(function(p)
		return p.shouldUseExternalBrowserForDisclaimerLinks()
	end)
	local disableExternalLinks
	if FFlagEnablePioneerLandingPageLayout then
		disableExternalLinks = if data then data.disableExternalLinks == true else false
	end

	local function openLink(detail: string, p)
		if appPolicy and not disableExternalLinks then
			OpenExternalBrowser(roactService, detail)
			return
		end

		local v = {
			name = AppPage.GenericWebPage,
			detail = detail,
			extraProps = {
				title = if p and p.title ~= nil then p.title else "",
				transitionAnimation = if p and p.transitionAnimation ~= nil
					then p.transitionAnimation
					else TransitionAnimation.SlideInFromRight,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end

	local openLink2 = React.useCallback(openLink, {
		appPolicy,
		roactService,
		dispatch,
		if FFlagEnablePioneerLandingPageLayout then disableExternalLinks else nil,
	})

	local ctx = if data then data.ctx else nil
	local state = if data then data.state else nil
	local origin = if data then data.origin else nil

	local openTerms = React.useCallback(function()
		if ctx then
			authFormInteraction(ctx, EventStreamConstants.Field.TermsOfService, state, origin)
		end
		openLink2(UrlBuilder.static.about.terms())
	end, { openLink2, ctx, state, origin })

	local openPrivacy = React.useCallback(function()
		if ctx then
			authFormInteraction(ctx, EventStreamConstants.Field.PrivacyPolicy, state, origin)
		end
		openLink2(UrlBuilder.static.about.privacy())
	end, { openLink2, ctx, state, origin })

	return React.useMemo(function()
		return {
			openTerms = openTerms,
			openPrivacy = openPrivacy,
			openLink = openLink2,
		}
	end, { openTerms, openPrivacy, openLink2 })
end

return useOpenDisclaimerLinks