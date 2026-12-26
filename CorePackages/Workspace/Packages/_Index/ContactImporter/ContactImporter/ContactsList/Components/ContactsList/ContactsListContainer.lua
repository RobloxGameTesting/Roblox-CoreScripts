local Package = script.Parent.Parent.Parent.Parent
local dependencies = require(Package.dependencies)

local Roact = dependencies.Roact
local RoactRodux = dependencies.RoactRodux
local LocalTypes = require(Package.Common.LocalTypes)
local Constants = require(Package.Common.Constants)
local Promise = dependencies.Promise
local Analytics = require(Package.Analytics)
local FieldNames = Analytics.FieldNames
local EventNames = Analytics.EventNames
local setupFireAnalyticsEvents = require(Package.Analytics.setupFireAnalyticsEvents)

local formatContacts = require(Package.Utils.formatContacts)
local ContactsProtocol = dependencies.ContactsProtocol
local Dash = dependencies.Dash

local enumScreens = dependencies.SocialModalsCommon.EnumScreens
local ampApiProvider = dependencies.AmpUpsell.AmpApiProvider
local accessResponseEnum = dependencies.AmpUpsell.AmpEnums.AccessResponseEnum
local getFFlagFindFriendsClickedEventEnabled = require(Package.Flags.getFFlagFindFriendsClickedEventEnabled)
local ContactsList = require(script.Parent.ContactsList)
local ContactsListMapDispatchToProps = require(script.Parent.ContactsListMapDispatchToProps)
local ContactsListMapStateToProps = require(script.Parent.ContactsListMapStateToProps)
local getDeepValue = dependencies.SocialLibraries.Dictionary.getDeepValue
local UploadContactsSources = require(Package.Analytics.Enums.UploadContactsSources)
local getFIntContactImporterUploadContactsMin = require(Package.Flags.getFIntContactImporterUploadContactsMin)

local DiscoverabilityAnalytics = dependencies.DiscoverabilityAnalytics

local ContactsListContainer = Roact.PureComponent:extend("ContactsListContainer")

ContactsListContainer.defaultProps = { contactsProtocol = ContactsProtocol.default }

function ContactsListContainer:init()
	self.entryPoint = self.props.navigation.getParam("entryPoint")

	self.fireAnalyticsEvent = setupFireAnalyticsEvents({
		analytics = Analytics.AnalyticsService,
		defaultAnalyticsInfo = { entry = self.entryPoint },
	})

	self.state = {
		hasUploadError = false,
		isFetching = true,
		showMatchedContacts = false,
	}

	function self.getPropOrParam(p)
		if self.props.navigation and self.props.navigation.getParam(p) or self.props.navigation then
			return self.props.navigation.getParam(p)
		end
		return getDeepValue(self.props, p)
	end

	self.contactsCount = nil

	self.numTotalNumbersOnDevice = nil
	self.numTotalContactsOnDevice = nil
	self.numContactsWithMultipleNumbers = nil
	self.startTime = os.clock()
	self.ampApiProvider = if self.props.ampApiProvider ~= nil then self.props.ampApiProvider else ampApiProvider

	local function makeErrorFunction(failedStep: string) -- 5 equivalent calls inferred from this helper
		return function(p)
			if type(p) == "table" and p.hasAlreadyErrored then
				return Promise.reject({ hasAlreadyErrored = true })
			end
			self:setState({
				hasUploadError = true,
				isFetching = false,
			})

			self.fireAnalyticsEvent(failedStep, { failedStep = failedStep })

			self.fireContactImportingTimeEvent({
				isSuccessfulUpload = false,
				failedStep = failedStep,
			})

			return Promise.reject({ hasAlreadyErrored = true })
		end
	end

	local function fn(options) -- 1 equivalent call inferred from this helper
		local deepValue = getDeepValue(options or {}, "responseBody.userContactsEntities")

		return if deepValue then #deepValue else 0
	end

	local function fn2() -- 1 equivalent call inferred from this helper
		if self.props.navigation then
			self.props.navigation.pop()
		elseif self.props.onClose then
			self.props.onClose()
		end
	end

	function self.requestFriendship(p)
		local props = self.props

		self.fireAnalyticsEvent(EventNames.RequestFriendship, { requestedId = p })

		props.requestFriendship({
			currentUserId = props.localUserId,
			contactId = p,
		}):andThen(function()
			props.requestSent(p)
		end)
	end

	function self.fireContactImportingTimeEvent(p)
		self.fireAnalyticsEvent(EventNames.ContactImportingTime, {
			[FieldNames.NumTotalContactsImported] = self.contactsCount,
			[FieldNames.NumMatchedContacts] = p.numMatchedContacts,
			[FieldNames.NumTotalContactsOnDevice] = self.numTotalContactsOnDevice,
			[FieldNames.NumMaxContacts] = true,
			[FieldNames.NumMinContacts] = true,
			[FieldNames.NumTotalNumbersOnDevice] = self.numTotalNumbersOnDevice,
			[FieldNames.NumContactsWithMultipleNumbers] = self.numContactsWithMultipleNumbers,
			loadingTime = os.clock() - self.startTime,
			isSuccessfulUpload = p.isSuccessfulUpload,
		})
	end

	function self.getContactsFromDevice()
		local props = self.props

		return props.contactsProtocol:supportsContacts()
			:andThen(function(flag)
				if not flag then
					return Promise.reject()
				end

				return props.contactsProtocol:getContacts()
			end)
			:catch(function()
				return Promise.reject()
			end)
	end

	function self.formatContactsFromDevice(p)
		local props = self.props
		local contacts = p.contacts or {}
		if #contacts == 0 then
			return {
				contacts = {},
				contactsCount = 0,
				countryCode = nil,
			}
		end

		props.deviceContactsReceived(p.contacts)

		local formattedContacts = formatContacts(p)

		self.contactsCount = #formattedContacts.contacts
		self.numTotalContactsOnDevice = formattedContacts.contactsCount
		local numTotalNumbersOnDevice = 0
		local numContactsWithMultipleNumbers = 0
		for _, contact in ipairs(p.contacts) do
			local len = #contact.phonenumber
			if len > 1 then
				numContactsWithMultipleNumbers += 1
			end
			numTotalNumbersOnDevice += len
		end

		self.numTotalNumbersOnDevice = numTotalNumbersOnDevice
		self.numContactsWithMultipleNumbers = numContactsWithMultipleNumbers

		return formattedContacts
	end

	function self.uploadDeviceContacts(state)
		state.source = UploadContactsSources.CI
		local props = self.props
		if #state.contacts == 0 or #state.contacts < getFIntContactImporterUploadContactsMin() then
			return Promise.resolve({ shouldFindContacts = false })
		end

		return props.uploadContacts(state):andThen(function()
			return Promise.resolve({ shouldFindContacts = true })
		end, function()
			self.fireAnalyticsEvent(EventNames.FailedUploadContactsFromDevice, {
				failedStep = EventNames.FailedUploadContactsFromDevice,
			})

			self.fireContactImportingTimeEvent({
				isSuccessfulUpload = false,
				failedStep = EventNames.FailedUploadContactsFromDevice,
			})
			return Promise.resolve({ shouldFindContacts = true })
		end)
	end

	function self.findContacts(p)
		local props = self.props
		if p.shouldFindContacts then
			return props.findContacts()
		end
		return Promise.resolve()
	end

	function self.getContactEntities(p)
		local props = self.props

		if p then
			return props.getContactEntities(p)
		end
		return Promise.resolve()
	end

	function self.fireHasLoaded(options)
		local nummatchedContacts = fn(options) -- inferred equivalent call
		self.fireAnalyticsEvent(EventNames.ContactsListLoaded, {
			[FieldNames.NumTotalContactsImported] = self.contactsCount,
			[FieldNames.NumMatchedContacts] = nummatchedContacts,
			[FieldNames.NumMaxContacts] = true,
			[FieldNames.NumMinContacts] = true,
			[FieldNames.NumTotalContactsOnDevice] = self.numTotalContactsOnDevice,
		})

		self:setState({ isFetching = false })
		self.fireContactImportingTimeEvent({
			isSuccessfulUpload = true,
			nummatchedContacts = nummatchedContacts,
		})

		return Promise.resolve()
	end

	function self.failedToUpload(_)
		self:setState({
			hasUploadError = true,
			isFetching = false,
		})

		self.fireContactImportingTimeEvent({ isSuccessfulUpload = false })
	end

	function self.getContacts()
		self:setState({ isFetching = true })
		local featureAccess = self.ampApiProvider.getFeatureAccess({ Constants.SHOW_MATCHED_CONTACTS })
		local showMatchedContacts = (if #featureAccess.featureAccessList > 0 then featureAccess.featureAccessList[1].access else accessResponseEnum.Actionable) == accessResponseEnum.Granted
		self:setState({ showMatchedContacts = showMatchedContacts })
		self.getContactsFromDevice()
			:andThen(self.formatContactsFromDevice, makeErrorFunction(EventNames.FailedGetContactsFromDevice)) -- inferred equivalent call
			:andThen(self.uploadDeviceContacts, makeErrorFunction(EventNames.FailedFormatContactsFromDevice)) -- inferred equivalent call
			:andThen(self.findContacts, makeErrorFunction(EventNames.FailedUploadContactsFromDevice)) -- inferred equivalent call
			:andThen(self.getContactEntities, makeErrorFunction(EventNames.FailedFindContacts)) -- inferred equivalent call
			:andThen(self.fireHasLoaded, makeErrorFunction(EventNames.FailedGetContactEntities)) -- inferred equivalent call
			:catch(self.failedToUpload)
	end

	function self.closeModal(p)
		local state = self.state

		self.fireAnalyticsEvent(p, {
			isLoading = self.state.isFetching,
			loadingTime = if state.isFetching then os.clock() - self.startTime else nil,
		})
		fn2() -- inferred equivalent call
	end

	function self.onAddFriendsActivated()
		local props = self.props

		props.navigation.replace(enumScreens.AddFriendsPage)
	end

	self.isFetching = nil

	function self.openDiscoverabilityModal()
		local props = self.props
		local navigation = props.navigation

		navigation.replace(enumScreens.DiscoverabilityOverlay, {
			isStandaloneDiscoverabilityModal = true,
			entryPoint = DiscoverabilityAnalytics.EntryPoints.ContactsList,
			navigateOnActivated = function()
				navigation.replace(enumScreens.ContactsList, {
					[Constants.SHOULD_UPDATE_USER_SETTINGS] = true,
					[Constants.IS_PHONE_VERIFIED] = self.getPropOrParam(Constants.IS_PHONE_VERIFIED),
					openAmpUpsell = self.getPropOrParam(Constants.OPEN_AMP_UPSELL),
					entryPoint = self.entryPoint,
				})
			end,
		})

		local propOrParam = self.getPropOrParam(Constants.OPEN_AMP_UPSELL)
		if propOrParam then
			self.openAmpUpsell = function()
				local function fn3(granted, _)
					if granted == accessResponseEnum.Granted then
						self.getContacts()
						self.openDiscoverabilityModal()
					end
				end

				if getFFlagFindFriendsClickedEventEnabled() then
					self.fireAnalyticsEvent(EventNames.FindFriendsButtonClicked)
				end
				propOrParam(Constants.SHOW_MATCHED_CONTACTS, fn3)
			end
		else
			self.openAmpUpsell = Dash.noop
		end
	end
end

function ContactsListContainer:didMount()
	self.getContacts()
end

function ContactsListContainer:render()
	local props = self.props
	local entryPoint = self.entryPoint

	return Roact.createElement(ContactsList, {
		deviceContacts = props.deviceContacts,
		matchedContacts = props.matchedContacts,
		isFetching = self.state.isFetching,
		requestFriendship = self.requestFriendship,
		screenSize = props.screenSize,
		hasUploadError = self.state.hasUploadError,
		onAddFriendsActivated = self.onAddFriendsActivated,
		closeModal = self.closeModal,
		showAddFriendsButton = entryPoint == Analytics.EntryPoints.HomePage,
		openProfilePeekView = self.props.openProfilePeekView,
		showMatchedContacts = self.state.showMatchedContacts,
		openAmpUpsell = self.openAmpUpsell,
	})
end

return RoactRodux.connect(ContactsListMapStateToProps, ContactsListMapDispatchToProps)(ContactsListContainer)