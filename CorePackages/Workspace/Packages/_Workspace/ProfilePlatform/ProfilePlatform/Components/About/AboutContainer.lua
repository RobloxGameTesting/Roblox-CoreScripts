local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local NavigationRodux = require(parent.NavigationRodux)
local AppPage = require(parent.RobloxAppEnums).AppPage
local RoactUtils = require(parent.RoactUtils)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(ProfilePlatform.Common.TextKeys)

local useAboutSections = require(ProfilePlatform.Hooks.useAboutSections)
local Enums = require(ProfilePlatform.Common.Enums)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local Description = require(ProfilePlatform.Components.Description)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local parseSectionsFromData = require(script.Parent.parseSectionsFromData)

local NavigateDown = NavigationRodux.Thunks.NavigateDown
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local SharedFlags = require(parent.SharedFlags)
local FFlagProfilePlatformNewProfileHeader = SharedFlags.FFlagProfilePlatformNewProfileHeader
local FFlagProfileAboutDetailsUseSheet = SharedFlags.FFlagProfileAboutDetailsUseSheet
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function AboutDescriptionContainer(props)
	local dispatch = useDispatch()
	local v, sections

	if FFlagProfilePlatformNewProfileHeader then
		local aboutSections = useAboutSections()
		v = aboutSections.aboutDetails
		sections = aboutSections.aboutSections
	else
		local profileType = useProfileWrapperContext().profileType
		v = useProfileJsonComponent(Enums.Components.About)
		sections = React.useMemo(function()
			return parseSectionsFromData(
				v,
				profileType,
				if profileType == Enums.ProfileTypes.User then `@{v.name}` else v.name
			)
		end, { v, profileType, v.name })
	end

	local profileName = if FFlagProfileAboutDetailsUseSheet
		then (if useProfileWrapperContext().profileType == Enums.ProfileTypes.User then `@{v.name}` else v.name)
		else nil

	local description = v.description
	local localization = useLocalization({ noBioYet = TextKeys.NoBioYet })

	if description == nil or description == "" then
		if FFlagProfilePlatformNewProfileHeader then
			description = nil
		else
			description = localization.noBioYet
		end
	end

	local onActivateMoreButton = React.useCallback(function()
		local v = {
			name = AppPage.AboutDetailsSheet,
			extraProps = {
				sections = sections,
				profileName = profileName,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v))
		end
	end, { dispatch, sections, profileName })

	return React.createElement(Description, {
		description = description,
		layoutOrder = props.layoutOrder,
		onActivateMoreButton = onActivateMoreButton,
	})
end

return AboutDescriptionContainer