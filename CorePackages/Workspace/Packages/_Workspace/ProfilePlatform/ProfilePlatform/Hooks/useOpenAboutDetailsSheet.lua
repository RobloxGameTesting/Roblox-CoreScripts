local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useAboutSections = require(ProfilePlatform.Hooks.useAboutSections)

local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FFlagProfileAboutDetailsUseSheet = SharedFlags.FFlagProfileAboutDetailsUseSheet

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

return function()
	local dispatch = useDispatch()
	local aboutSections = useAboutSections()

	return React.useCallback(function()
		local v = {
			name = AppPage.AboutDetailsSheet,
			extraProps = {
				sections = aboutSections.aboutSections,
				profileName = if FFlagProfileAboutDetailsUseSheet then aboutSections.profileName else nil,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end, { dispatch, aboutSections.aboutSections, aboutSections.profileName })
end