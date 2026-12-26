local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useSelectedTheme = require(parent.RoactUtils).Hooks.useSelectedTheme
local FFlagBuildExperienceLibraryAppTheme = require(parent.SharedFlags).FFlagBuildExperienceLibraryAppTheme

local getLaunchFoundationTheme =
	if FFlagBuildExperienceLibraryAppTheme then require(script.Parent.getLaunchFoundationTheme) else nil

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local function useReducedMotion()
	local state, setState = React.useState(UserGameSettings.ReducedMotion)
	React.useEffect(function()
		setState(UserGameSettings.ReducedMotion)
		local reducedMotionChangedConnection = UserGameSettings:GetPropertyChangedSignal("ReducedMotion")
			:Connect(function()
				setState(UserGameSettings.ReducedMotion)
			end)
		return function()
			reducedMotionChangedConnection:Disconnect()
		end
	end, {})
	return state
end

local function LibraryThemeProvider(props)
	local selectedTheme = useSelectedTheme()
	local reducedMotion = useReducedMotion()
	local keepDark = FFlagBuildExperienceLibraryAppTheme and props.keepDark == true

	local launchFoundationTheme
	if FFlagBuildExperienceLibraryAppTheme and not keepDark then
		launchFoundationTheme = getLaunchFoundationTheme(selectedTheme)
	end

	return React.createElement(Foundation.FoundationProvider, {
		colorMode = if keepDark then Foundation.Enums.ColorMode.Dark
			elseif launchFoundationTheme ~= nil then launchFoundationTheme.colorMode
			elseif selectedTheme == "light" then Foundation.Enums.ColorMode.Light
			else Foundation.Enums.ColorMode.Dark,
		themeName = if launchFoundationTheme ~= nil then launchFoundationTheme.themeName else nil,
		overlayGui = { DisplayOrder = props.displayOrder },
		preferences = { reducedMotion = reducedMotion },
	}, props.children)
end

return LibraryThemeProvider