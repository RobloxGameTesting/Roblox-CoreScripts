local LocalizationService = game:GetService("LocalizationService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local Motion = require(parent.Motion)
local React = require(parent.React)
local RobloxAppLocales = require(parent.RobloxAppLocales)
local FFlagBuildExperienceLibrary = require(parent.SharedFlags).FFlagBuildExperienceLibrary
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local BuildExperienceCompositionStyleSheet = require(BuildExperience.Components.BuildExperienceCompositionStyleSheet)
local LibraryBrowserView = require(script.Parent.LibraryBrowser.LibraryBrowserView)
local LibraryExperienceView = require(script.Parent.LibraryExperienceView)
local LibraryThemeProvider = require(script.Parent.LibraryThemeProvider)
local useLibraryStrings = require(script.Parent.useLibraryStrings)

local function noop() end

local function useSlideIn()
	local tokens = Foundation.Hooks.useTokens()
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion or UserGameSettings.ReducedMotion
	local flag = not reducedMotion
	local state, setState = React.useState(flag)
	local motion, fn = Motion.useMotion({ offset = if flag then 1 else 0 })
	React.useEffect(function()
		if not flag then
			return nil
		end
		local flag2 = false

		local default = Motion.transition({ duration = tokens.Time.Time_400, easingStyle = tokens.Ease.StandardOut })
		fn(Motion.createState({ offset = 0 }, { default = default }), {
			onAnimationComplete = function()
				if not flag2 then
					setState(false)
				end
			end,
		})
		return function()
			flag2 = true
		end
	end, { flag, fn, tokens })
	if not flag then
		return nil, false
	end
	return motion.offset:map(function(xScale: number)
		return UDim2.fromScale(xScale, 0)
	end), state
end

local function LibraryPregameContent(props)
	local strings = useLibraryStrings()
	local props2 = {
		categories = {},
		status = "Loading",
		strings = strings,
		worldCutout = {
			title = strings.world,
			onActivated = noop,
			onRectChanged = noop,
		},
	}
	local experience = React.createElement(LibraryExperienceView, {
		isOpen = true,
		assetLabel = strings.title,
		worldLabel = strings.world,
		title = strings.title,
		searchPlaceholder = strings.searchPlaceholder,
		onShowLibrary = noop,
		onShowWorld = noop,
		onLeave = props.onCancel,
	}, {
		Browser = React.createElement(LibraryBrowserView, props2),
	})
	if not FFlagBuildExperienceLibrary then
		return experience
	end

	local position, clipsDescendants = useSlideIn()
	return React.createElement(Foundation.View, {
		Position = position,
		ClipsDescendants = clipsDescendants,
		tag = "size-full",
		backgroundStyle = { Transparency = 1 },
		testId = "Library.Pregame.Page",
	}, { Experience = experience })
end

local function LibraryPregameSkeleton(props)
	local localization = React.useMemo(function()
		return RobloxAppLocales.Localization.new(LocalizationService.RobloxLocaleId)
	end, {})
	return React.createElement("ScreenGui", {
		DisplayOrder = props.displayOrder,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ClipToDeviceSafeArea = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		Localization = React.createElement(Localization.LocalizationProvider, {
			localization = localization,
		}, {
			Theme = React.createElement(LibraryThemeProvider, { displayOrder = props.displayOrder }, {
				CompositionStyleSheet = React.createElement(BuildExperienceCompositionStyleSheet),
				Content = React.createElement(LibraryPregameContent, props),
			}),
		}),
	})
end

return LibraryPregameSkeleton