local AppStorageService = game:GetService("AppStorageService")

local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Style = require(parent.Style)
local FullscreenPageWithSafeArea = require(parent.AppBlox).FullscreenPageWithSafeArea
local AuthCommon = require(parent.AuthCommon)
local AuthBackgroundContainer = AuthCommon.Components.AuthBackgroundContainer
local useOpenDisclaimerLinks = AuthCommon.Hooks.useOpenDisclaimerLinks
local isLoggedOutUserId = AuthCommon.Utils.isLoggedOutUserId
local updateLoginEntryData = AuthCommon.Utils.updateLoginEntryData
local User = AuthCommon.Thunks.User
local AuthLocalStorageKeys = AuthCommon.Enums.AuthLocalStorageKeys
local LogoutReasonNames = AuthCommon.Enums.LogoutReasonNames
local FFlagAccountUpgradeHideAccountOnSignOut = require(AccountUpgrade.Flags.FFlagAccountUpgradeHideAccountOnSignOut)
local FFlagAccountUpgradeOAuthDialogFitsContent = require(AccountUpgrade.Flags.FFlagAccountUpgradeOAuthDialogFitsContent)
local FFlagAccountUpgradeDialogDarkTheme = require(AccountUpgrade.Flags.FFlagAccountUpgradeDialogDarkTheme)

local AccountUpgradeAppShellFlow = require(AccountUpgrade.AppShell.AccountUpgradeAppShellFlow)
local AccountUpgradeFlow = require(AccountUpgrade.AccountUpgradeFlow)
local AccountUpgradePage = require(AccountUpgrade.MobilePage.AccountUpgradePage)
local FFlagAccountUpgradeFullPageOnPhone = require(AccountUpgrade.MobilePage.FFlagAccountUpgradeFullPageOnPhone)
local useMobilePage = require(AccountUpgrade.MobilePage.useMobilePage)
local useAccountUpgradeViewModel = require(AccountUpgrade.Components.useAccountUpgradeViewModel)
local OAuth = AccountUpgradeFlow.OAuth

local View = Foundation.View

local style = {
	themeName = Foundation.Enums.ColorMode.Dark,
	fontName = Style.Constants.FontName.Gotham,
}

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useStore = RoactUtils.Hooks.RoactRodux.useStore
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)

local function renderLandingArt()
	return React.createElement(AuthBackgroundContainer)
end

local function BirthdayCompliancePage(props)
	local dispatch = useDispatch()
	local roactService = useRoactService(RoactServiceTags.RoactNetworking)
	local roactService2 = useRoactService(RoactServiceTags.AppGuiService)

	local currentUsername = useSelector(function(p)
		local user = if p.Users and p.LocalUserId then p.Users[p.LocalUserId] else nil
		return if user then user.name else nil
	end)

	local refreshUserAccess = props.refreshUserAccess
	local onUnrecoverableFailure = React.useCallback(function()
		dispatch(refreshUserAccess(roactService))
	end, { dispatch, refreshUserAccess, roactService })

	local refreshUserAccessAfterUpgrade = props.refreshUserAccessAfterUpgrade or refreshUserAccess
	local onComplete = React.useCallback(function()
		dispatch(refreshUserAccessAfterUpgrade(roactService))
	end, { dispatch, refreshUserAccessAfterUpgrade, roactService })

	local store = useStore()
	local logoutThunk = props.LogoutThunk
	local onSignOut = React.useMemo(function()
		if logoutThunk == nil then
			return nil
		end
		return function()
			local localUserId = store:getState().LocalUserId
			local username = if FFlagAccountUpgradeHideAccountOnSignOut then User.fromLocalStorage().username else nil
			dispatch(logoutThunk(roactService, roactService2, LogoutReasonNames.Moderation))
			if FFlagAccountUpgradeHideAccountOnSignOut then
				updateLoginEntryData(tostring(localUserId), { showInAccountPicker = false })

				if AppStorageService:GetItem(AuthLocalStorageKeys.CredentialValue) == username then
					AppStorageService:SetItem(AuthLocalStorageKeys.CredentialValue, "")
					AppStorageService:Flush()
				end
			end
		end
	end, { dispatch, logoutThunk, roactService, roactService2, store })

	local onLegalLinkSelected
	if FFlagAccountUpgradeOAuthDialogFitsContent then
		local openDisclaimerLinks = useOpenDisclaimerLinks()
		onLegalLinkSelected = React.useCallback(function(kind)
			if kind == "terms" then
				openDisclaimerLinks.openTerms()
			else
				openDisclaimerLinks.openPrivacy()
			end
		end, { openDisclaimerLinks })
	end

	local setDarkThemeOverride = props.setDarkThemeOverride
	local clearThemeOverride = props.clearThemeOverride
	React.useEffect(function()
		if setDarkThemeOverride then
			setDarkThemeOverride()
		end
		return function()
			if clearThemeOverride and not isLoggedOutUserId(store:getState().LocalUserId) then
				clearThemeOverride()
			end
		end
	end, { store, setDarkThemeOverride, clearThemeOverride })

	local mobilePage
	if FFlagAccountUpgradeFullPageOnPhone then
		mobilePage = useMobilePage()
	end
	if mobilePage then
		return React.createElement(AccountUpgradePage, {
			flow = OAuth,
			currentUsername = currentUsername,
			onSignOut = onSignOut,
			onLegalLinkSelected = onLegalLinkSelected,
			onComplete = onComplete,
			onUnrecoverableFailure = onUnrecoverableFailure,
		})
	end

	local flow = React.createElement(AccountUpgradeAppShellFlow, {
		flow = OAuth,
		currentUsername = currentUsername,
		hasBackdrop = true,
		onSignOut = onSignOut,
		onLegalLinkSelected = onLegalLinkSelected,
		onComplete = onComplete,
		onUnrecoverableFailure = onUnrecoverableFailure,
	})
	if FFlagAccountUpgradeDialogDarkTheme then
		flow = React.createElement(View, { tag = "size-full" }, {
			Theme = React.createElement(Style.UiModeStyleProvider, { style = style }, { Flow = flow }),
		})
	end

	return React.createElement(FullscreenPageWithSafeArea, {
		includeStatusBar = true,
		renderFullscreenBackground = renderLandingArt,
	}, { Flow = flow })
end

return BirthdayCompliancePage