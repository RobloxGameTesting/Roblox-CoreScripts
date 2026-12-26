local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local ChatSheetView = require(BuildExperience.Components.ChatSheet.ChatSheetView)
local useChatSheetViewModel = require(BuildExperience.Components.ChatSheet.useChatSheetViewModel)
local GetLibraryStore = require(BuildExperience.Stores.GetLibraryStore)
local FFlagBuildExperienceLibraryAppTheme = require(parent.SharedFlags).FFlagBuildExperienceLibraryAppTheme

local getLaunchFoundationTheme =
	if FFlagBuildExperienceLibraryAppTheme then require(script.Parent.getLaunchFoundationTheme) else nil

local LibraryChatSheetOverlay = require(script.Parent.LibraryChatSheetOverlay)
local useLibraryChatSheetViewModel = require(script.Parent.useLibraryChatSheetViewModel)

local tokenOverrides = { ["Color.Common.Backdrop"] = "Color.None" }

local function onBoundsChanged(worldChatTop: number?, worldChatLeft: number?)
	local libraryStore = GetLibraryStore()
	libraryStore.setWorldChatTop(worldChatTop)
	libraryStore.setWorldChatLeft(worldChatLeft)
end

local computed = Signals.createComputed(function(p)
	local worldViewportRect = GetLibraryStore().getWorldViewportRect(p)
	return if worldViewportRect ~= nil then worldViewportRect.Min.Y else nil
end)

local function ViewportTopOverlay(p)
	local top = SignalsReact.useSignalState(computed)
	local clone = table.clone(p)
	clone.top = top
	return React.createElement(LibraryChatSheetOverlay, clone)
end

local function LibraryChatSheet(p)
	local selectedTheme = RoactUtils.Hooks.useSelectedTheme()
	local overlay = Foundation.Hooks.useOverlay()
	local screenGui = if overlay ~= nil then overlay:FindFirstAncestorWhichIsA("ScreenGui") else nil
	local libraryChatSheetViewModel = useLibraryChatSheetViewModel(p)
	local launchFoundationTheme
	if FFlagBuildExperienceLibraryAppTheme then
		launchFoundationTheme = getLaunchFoundationTheme(selectedTheme)
	end
	return React.createElement(Foundation.FoundationProvider, {
		colorMode = if launchFoundationTheme ~= nil
			then launchFoundationTheme.colorMode
			elseif selectedTheme == "light" then Foundation.Enums.ColorMode.Light
			else Foundation.Enums.ColorMode.Dark,
		themeName = if launchFoundationTheme ~= nil then launchFoundationTheme.themeName else nil,
		overlayGui = { DisplayOrder = if screenGui ~= nil then screenGui.DisplayOrder else nil },
		tokenOverrides = tokenOverrides,
	}, {
		Overlay = React.createElement(ViewportTopOverlay, {
			isOpen = libraryChatSheetViewModel.isOpen,
			snapPoints = libraryChatSheetViewModel.snapPoints,
			onBoundsChanged = onBoundsChanged,
			renderSheet = function(snapPoints, onFramesChanged, onSnapPointChanged)
				local clone = table.clone(libraryChatSheetViewModel)
				clone.snapPoints = snapPoints
				clone.onFramesChanged = onFramesChanged
				clone.onSnapPointChanged = onSnapPointChanged
				return React.createElement(ChatSheetView, clone)
			end,
		}),
	})
end

return LibraryChatSheet