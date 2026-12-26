local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local parent = Package.Parent

local enumScreens = dependencies.SocialModalsCommon.EnumScreens
local TextKeys = require(Package.Common.TextKeys)
local Constants = require(Package.Common.Constants)
local Analytics = Package.Analytics
local useAnalytics = require(Analytics.useAnalytics)
local EventNames = require(Analytics.Enums.EventNames)

local updateOptedInUsers = dependencies.SocialModalsCommon.Utils.updateOptedInUsers
local updateContactImporterModalLogic = dependencies.SocialModalsCommon.Actions.UpdateContactImporterModalLogic
local updateIsDiscoverabilityUnset = dependencies.SocialModalsCommon.Actions.UpdateIsDiscoverabilityUnset

local NetworkingUserSettings = dependencies.NetworkingUserSettings
local PermissionsProtocol = dependencies.PermissionsProtocol
local Promise = dependencies.Promise
local Dash = dependencies.Dash
local AppStorageService = dependencies.AppStorageService
local SocialLibraries = dependencies.SocialLibraries
local React = dependencies.React
local useSelector = dependencies.Hooks.useSelector
local useDispatch = dependencies.Hooks.useDispatch

local getDeepValue = SocialLibraries.Dictionary.getDeepValue

local DiscoverabilityOverlay = require(script.Parent.DiscoverabilityOverlay)

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local ToastRodux = require(parent.ToastRodux)

local functions = {
	checkOrRequestPermissions = function(p)
		local default = PermissionsProtocol.default
		return default:checkOrRequestPermissions(p)
	end,
}

local function DiscoverabilityOverlayContainer(options)
	local joined = Dash.join(functions, options or {})
	local function fn(p) -- 2 equivalent calls inferred from this helper
		if joined.navigation then
			return joined.navigation.getParam(p)
		end
		return getDeepValue(joined, p)
	end

	local result = fn(Constants.IS_STANDALONE_DISCOVERABILITY_MODAL) -- inferred equivalent call
	local dispatch = useDispatch()
	local analytics = useAnalytics()
	local screenSize = useSelector(function(p)
		return p.ScreenSize
	end)
	local result2 = useSelector(function(p)
		return p.LocalUserId
	end)

	local callback = React.useCallback(function()
		if joined.navigation then
			joined.navigation.pop()
		elseif joined.onClose then
			joined.onClose()
		end
	end, { joined })

	local result3 = useSelector(function(p)
		return getDeepValue(p, "DiscoverabilityModal.UserPermissions.userSettingsMetadata")
	end)

	React.useEffect(function()
		local version
		if result3.prefillDiscoverabilitySetting then
			version = Constants.NON_GDPR_VERSION_CHECKBOX
		else
			version = Constants.GDPR_VERSION
		end

		analytics.fireAnalyticsEvent(EventNames.DiscoverabilityModalLoad, {
			version = version,
			wordingVersion = Constants.WORDING_VERSION_1,
		})
	end, {})

	local callback2 = React.useCallback(function(toastMessage)
		dispatch(ToastRodux.Actions.SetCurrentToastMessage({ toastMessage = toastMessage }))
	end, { dispatch })

	local function onCloseClicked(selected: string)
		analytics.fireAnalyticsEvent(EventNames.DiscoverabilityModalClose, { selected = selected })
		callback()
	end

	local function onLearnMoreClick()
		local v = {
			name = AppPage.GenericWebPage,
			detail = "https://en.help.roblox.com/hc/articles/7416652004884",
			extraProps = { title = "" },
		}

		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v, nil))
		end
	end

	local function fn2(_)
		callback2(TextKeys.CI_FAILED)
	end

	local function fn3() -- 1 equivalent call inferred from this helper
		return dispatch(updateContactImporterModalLogic({
			hasOSPermissions = true,
			shouldShowContactImporterUpsellModal = false,
		}))
	end

	local function fn4() -- 2 equivalent calls inferred from this helper
		return dispatch(updateIsDiscoverabilityUnset({ isDiscoverabilityUnset = false }))
	end

	local function fn5(phoneNumberDiscoverability: string) -- 3 equivalent calls inferred from this helper
		return dispatch(NetworkingUserSettings.UpdateUserSettings.API({
			phoneNumberDiscoverability = phoneNumberDiscoverability,
		}))
	end

	local function onActivated(selected: string)
		analytics.fireAnalyticsEvent(EventNames.DiscoverabilityModalContinue, {
			selected = selected,
		})

		if result then
			fn5(selected):andThen(function() -- inferred equivalent call
				fn4() -- inferred equivalent call
				local fn6 = fn(Constants.NAVIGATE_ON_ACTIVATED) -- inferred equivalent call
				callback()
				fn6()
				callback2(TextKeys.SETTING_SAVED)
			end)
		else
			joined.checkOrRequestPermissions({ PermissionsProtocol.Permissions.CONTACTS_ACCESS }):andThen(function(p)
				if p == PermissionsProtocol.Status.AUTHORIZED then
					updateOptedInUsers:addUserToLocalStorage(AppStorageService, result2)
					fn3() -- inferred equivalent call
					fn5(selected):andThen(function() -- inferred equivalent call
						fn4() -- inferred equivalent call

						joined.navigation.replace(enumScreens.ContactsList, {
							[Constants.IS_PHONE_VERIFIED] = true,
							entryPoint = joined.navigation.getParam("entryPoint"),
						})
					end)
				elseif p == PermissionsProtocol.Status.DENIED then
					fn5(selected):andThen(function() -- inferred equivalent call
						joined.navigation.replace(enumScreens.ContactsRevokedAccessDialog, {
							screenSize = screenSize,
							closeModal = function()
								joined.navigation.pop()
							end,
						})
					end)
				else
					return Promise.reject()
				end
			end)
				:catch(fn2)
		end
	end

	return React.createElement(DiscoverabilityOverlay, {
		screenSize = screenSize,
		onCloseClicked = onCloseClicked,
		onLearnMoreClick = onLearnMoreClick,
		onActivated = onActivated,
		prefillDiscoverabilitySetting = result3.prefillDiscoverabilitySetting,
		analytics = analytics,
	})
end

return DiscoverabilityOverlayContainer