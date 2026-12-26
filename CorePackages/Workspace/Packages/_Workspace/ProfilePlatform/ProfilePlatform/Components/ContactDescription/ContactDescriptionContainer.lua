local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Enums = require(ProfilePlatform.Common.Enums)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local parseSectionsFromData = require(ProfilePlatform.Components.About).parseSectionsFromData

local useLocalization = require(parent.Localization).Hooks.useLocalization
local Description = require(ProfilePlatform.Components.Description)
local NavigationRodux = require(parent.NavigationRodux)
local RoactUtils = require(parent.RoactUtils)
local AppPage = require(parent.RobloxAppEnums).AppPage

local NavigateDown = NavigationRodux.Thunks.NavigateDown
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function ContactDescriptionContainer(props)
	local dispatch = useDispatch()
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.ContactDescription)
	local localization = useLocalization({
		contactsProfileDescription = { TextKeys.ContactsProfileBody, contactName = profileJsonComponent.contactName },
	})
	local contactsProfileDescription = localization.contactsProfileDescription

	local sections = React.useMemo(function()
		return parseSectionsFromData({ description = contactsProfileDescription }, Enums.ProfileTypes.Contact)
	end, { contactsProfileDescription })

	local onActivateMoreButton = React.useCallback(function()
		local v = {
			name = AppPage.AboutDetailsSheet,
			extraProps = { sections = sections },
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v))
		end
	end, { dispatch, sections })

	return React.createElement(Description, {
		description = contactsProfileDescription,
		layoutOrder = props.layoutOrder,
		onActivateMoreButton = onActivateMoreButton,
	})
end

return ContactDescriptionContainer