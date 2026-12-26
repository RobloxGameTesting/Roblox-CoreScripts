local Package = script.Parent.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local parent = Package.Parent

local TextKeys = require(Package.Common.TextKeys)
local contactImporterModalInfoUpdater = require(Package.Utils.contactImporterModalInfoUpdater)
local updateOptedInUsers = dependencies.SocialModalsCommon.Utils.updateOptedInUsers

local enumScreens = dependencies.SocialModalsCommon.EnumScreens
local Constants = require(Package.Common.Constants)
local Analytics = require(Package.Analytics)

local Roact = dependencies.Roact
local RoactRodux = dependencies.RoactRodux
local PermissionsProtocol = dependencies.PermissionsProtocol
local Promise = dependencies.Promise

local ContactsImporterOverlay = require(script.Parent.ContactsImporterOverlay)
local mapDispatchToProps = require(script.Parent.mapDispatchToProps)
local RoduxContacts = dependencies.RoduxContacts
local Selectors = RoduxContacts.Selectors
local AppStorageService = dependencies.AppStorageService
local DiscoverabilityAnalytics = dependencies.DiscoverabilityAnalytics

local ContactsImporterOverlayContainer = Roact.PureComponent:extend("ContactsImporterOverlayContainer")

ContactsImporterOverlayContainer.defaultProps = {
	checkOrRequestPermissions = function(p)
		local default = PermissionsProtocol.default
		return default:checkOrRequestPermissions(p)
	end,
	localUserId = "",
	handleShowToastForTests = nil,
}

function ContactsImporterOverlayContainer:init()
	self.isFromAddFriendsPage = self.props.navigation.getParam(Constants.IS_FROM_ADD_FRIENDS_PAGE, false)

	if self.isFromAddFriendsPage then
		self.entryPoint = DiscoverabilityAnalytics.EntryPoints.AddFriends
	else
		self.entryPoint = DiscoverabilityAnalytics.EntryPoints.HomePage
	end

	self.fireAnalyticsEvent = Analytics.setupFireAnalyticsEvents({
		analytics = Analytics.AnalyticsService,
		defaultAnalyticsInfo = { entry = self.entryPoint },
	})

	local param = self.props.navigation.getParam(Constants.OPEN_AMP_UPSELL)
	function self.checkOrRequestContactsPermissions()
		local props = self.props
		return props.checkOrRequestPermissions({ PermissionsProtocol.Permissions.CONTACTS_ACCESS })
	end

	function self.failedToUpload(_)
		local props = self.props
		local showToast = props.showToast

		showToast(TextKeys.CI_FAILED)
	end

	function self.closeModal()
		self.props.navigation.pop()
	end

	function self.permissionsFlowToContactImporter()
		local props = self.props
		local navigation = props.navigation
		local param2 = navigation.getParam(Constants.IS_FROM_SIGNUP)

		self.checkOrRequestContactsPermissions()
			:andThen(function(p)
				if p == PermissionsProtocol.Status.AUTHORIZED then
					updateOptedInUsers:addUserToLocalStorage(AppStorageService, props.localUserId)

					if param2 then
						props.updateUserSettings()
						props.navigation.pop()
					else
						props.hideContactImporterModal()
						navigation.replace(enumScreens.ContactsList, {
							[Constants.SHOULD_UPDATE_USER_SETTINGS] = true,
							[Constants.IS_PHONE_VERIFIED] = navigation.getParam(Constants.IS_PHONE_VERIFIED),
							[Constants.OPEN_LEARN_MORE_LINK] = navigation.getParam(Constants.OPEN_LEARN_MORE_LINK),
							openAmpUpsell = param,
							entryPoint = self.entryPoint,
						})
					end
					return Promise.resolve()
				elseif p == PermissionsProtocol.Status.DENIED then
					navigation.replace(enumScreens.ContactsRevokedAccessDialog, {
						screenSize = props.screenSize,
						closeModal = self.closeModal,
					})
					return Promise.resolve()
				end
				return Promise.reject()
			end)
			:catch(self.failedToUpload)
	end

	function self.checkDiscoverability(param)
		local props = self.props
		local param2 = props.navigation.getParam(Constants.IS_PHONE_VERIFIED)
		return param and param2
	end

	function self.onConnectContacts()
		local props = self.props
		local param = props.navigation.getParam("isDiscoverabilityUnset")
		self.fireAnalyticsEvent(Analytics.EventNames.ContactImportModalContinue)

		if self.checkDiscoverability(param) then
			self.navigateToDiscoverabilityModal()
		else
			self.permissionsFlowToContactImporter()
		end
	end

	function self.navigateToDiscoverabilityModal()
		local props = self.props
		local navigation = props.navigation

		props.getUserSettingsMetadata():andThen(function()
			navigation.replace(enumScreens.DiscoverabilityOverlay, { entryPoint = self.entryPoint })
		end)
	end

	function self.onAddFriendsActivated()
		local props = self.props
		self.fireAnalyticsEvent(Analytics.EventNames.ContactImportModalAddFriends)

		props.navigation.replace(enumScreens.AddFriendsPage)
	end

	function self.onCloseClicked()
		local props = self.props
		self.fireAnalyticsEvent(Analytics.EventNames.ContactImportModalClose)
		props.navigation.pop()
	end

	function self.onLearnMoreClick()
		local props = self.props

		props.openLearnMoreLink()
	end
end

function ContactsImporterOverlayContainer:didMount()
	self.fireAnalyticsEvent(Analytics.EventNames.ContactImportModalPageLoad)

	contactImporterModalInfoUpdater:addSeenCount(AppStorageService, self.props.localUserId)
	contactImporterModalInfoUpdater:updateTimestamp(
		AppStorageService,
		self.props.localUserId,
		DateTime.now().UnixTimestampMillis
	)
end

function ContactsImporterOverlayContainer:render()
	local props = self.props
	local navigation = props.navigation
	local param = navigation.getParam(Constants.IS_FROM_ADD_FRIENDS_PAGE, false)
	local param2 = self.props.navigation.getParam(Constants.IS_FROM_SIGNUP)
	local param3 = navigation.getParam(Constants.IS_FROM_SOCIAL_ONBOARDING_BUTTONS)

	return Roact.createElement(ContactsImporterOverlay, {
		screenSize = props.screenSize,
		onCloseClicked = self.onCloseClicked,
		onAddFriendsActivated = self.onAddFriendsActivated,
		onConnectContacts = self.onConnectContacts,
		onLearnMoreClick = self.onLearnMoreClick,
		isFromAddFriendsPage = param,
		isFromSignup = if param3 then true else param2,
	})
end

return RoactRodux.connect(function(p)
	return {
		contacts = Selectors.sortContacts(p),
		localUserId = p.LocalUserId,
		screenSize = p.ScreenSize,
	}
end, mapDispatchToProps)(ContactsImporterOverlayContainer)