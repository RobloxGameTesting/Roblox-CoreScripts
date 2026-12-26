local CoreGui = game:GetService("CoreGui")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local ReactRoblox = require(parent.ReactRoblox)

local FFlagBuildExperienceLibraryAppTheme = require(parent.SharedFlags).FFlagBuildExperienceLibraryAppTheme
local LibraryThemeProvider = require(BuildExperience.Components.Library.LibraryThemeProvider)
local WorldTouchControlsContainer = require(BuildExperience.Components.WorldTouchControls.WorldTouchControlsContainer)
local createWorldTouchInput = require(BuildExperience.WorldTouchControls.createWorldTouchInput)

local function mountWorldTouchControls(touchInput)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BuildExperienceWorldTouchControls"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.DisplayOrder = 8
	screenGui.Parent = CoreGui

	local root = ReactRoblox.createRoot(screenGui)

	local focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
	root:render(React.createElement(LibraryThemeProvider, {
		displayOrder = 8,
		keepDark = if FFlagBuildExperienceLibraryAppTheme then true else nil,
	}, {
		FocusNavigation = React.createElement(
			ReactFocusNavigation.FocusNavigationContext.Provider,
			{ value = focusNavigationService },
			{
				Registry = React.createElement(FocusNavigationUtils.FocusNavigableSurfaceRegistry.Provider, nil, {
					Controls = React.createElement(WorldTouchControlsContainer, {
						touchInput = touchInput,
						screen = screenGui,
					}),
				}),
			}
		),
	}))
	return root
end

return mountWorldTouchControls