local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local CorePackages = game:GetService("CorePackages")

local UserGameSettings = UserSettings():GetService("UserGameSettings")
local onScreenProfilerEnabled = UserGameSettings:GetPropertyChangedSignal("OnScreenProfilerEnabled")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local DevConsoleMaster = require(CoreGui.RobloxGui.Modules.DevConsoleMaster)

local Package = script.Parent.Parent.Parent

local Divider = require(Package.Components.Divider)
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)
local Page = require(script.Parent.Parent.Page)

local CategoryHeader = require(script.Parent.CategoryHeader)
local ToggleEntry = require(script.Parent.ToggleEntry)
local VersionReporter = require(script.Parent.VersionReporter)

local CloseMenu = require(Package.Thunks.CloseMenu)

local FocusHandler = require(script.Parent.Parent.Connection.FocusHandler)

local withLocalization = require(Package.Localization.withLocalization)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local Flags = Package.Flags
local GetFFlagIGMGamepadSelectionHistory = require(Flags.GetFFlagIGMGamepadSelectionHistory)

local AdvancedPage = Roact.PureComponent:extend("AdvancedPage")

AdvancedPage.validateProps = t.strictInterface({
	canCaptureFocus = t.boolean,
	closeMenu = t.callback,
	pageTitle = t.string,
	currentPage = GetFFlagIGMGamepadSelectionHistory() and t.string or nil,
	currentZone = GetFFlagIGMGamepadSelectionHistory() and t.optional(t.number) or nil,
})

function AdvancedPage:init()
	self:setState({
		microProfilerEnabled = UserGameSettings.OnScreenProfilerEnabled,
		performanceStatsEnabled = UserGameSettings.PerformanceStatsVisible,
	})

	self.backButtonRef = Roact.createRef()
	self.performanceToggleRef = Roact.createRef()
end

if not GetFFlagIGMGamepadSelectionHistory() then
	function AdvancedPage:didUpdate(p)
		if self.props.canCaptureFocus and not p.canCaptureFocus then
			GuiService.SelectedCoreObject = self.performanceToggleRef:getValue()
		end
	end
end

function AdvancedPage:renderWithSelectionCursor(callback)
	return withFoundationOrUIBloxStyle(function(tokens)
		return {
			Tokens = tokens,
			Theme = {
				TextEmphasis = {
					Color = tokens.Color.Content.Emphasis.Color3,
					Transparency = tokens.Color.Content.Emphasis.Transparency,
				},
			},
			Font = {
				BaseSize = 1,
				Header2 = {
					Font = tokens.Typography.TitleLarge.Font,
					RelativeSize = tokens.Typography.TitleLarge.FontSize,
				},
			},
		}
	end, function(props)
		return Roact.createElement(Page, {
			pageTitle = self.props.pageTitle,
			zIndex = 2,
			position = self.props.position,
			buttonRef = self.backButtonRef,
			NextSelectionDown = self.performanceToggleRef,
		}, {
			FocusHandler = GetFFlagIGMGamepadSelectionHistory() and Roact.createElement(FocusHandler, {
				isFocused = self.props.canCaptureFocus,
				shouldForgetPreviousSelection = self.props.currentPage ~= Constants.advancedSettingsPageKey
					or self.props.currentZone == 0,
				didFocus = function(selectedCoreObject)
					GuiService.SelectedCoreObject = selectedCoreObject or self.performanceToggleRef:getValue()
				end,
			}) or nil,

			Layout = Roact.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			}),
			AdvancedHeader = Roact.createElement(CategoryHeader, {
				LayoutOrder = 1,
				localizationKey = "CoreScripts.InGameMenu.GameSettings.AdvancedSettingsTitle",
			}),
			PerformanceStats = Roact.createElement(ToggleEntry, {
				LayoutOrder = 2,
				labelKey = "CoreScripts.InGameMenu.GameSettings.ShowPerfStats",
				checked = self.state.performanceStatsEnabled,
				onToggled = function()
					UserGameSettings.PerformanceStatsVisible = not UserGameSettings.PerformanceStatsVisible
					SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
				end,
				buttonRef = self.performanceToggleRef,
				NextSelectionUp = self.backButtonRef,
			}),
			MicroProfiler = Roact.createElement(ToggleEntry, {
				LayoutOrder = 3,
				labelKey = "CoreScripts.InGameMenu.GameSettings.ShowMicroProfiler",
				checked = self.state.microProfilerEnabled,
				onToggled = function()
					UserGameSettings.OnScreenProfilerEnabled = not UserGameSettings.OnScreenProfilerEnabled
					SendAnalytics(Constants.AnalyticsSettingsChangeName, nil, {}, true)
				end,
			}),
			DeveloperConsole = withLocalization({ text = "CoreScripts.InGameMenu.GameSettings.DeveloperConsole" })(function(p)
				return Roact.createElement("TextButton", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 54),
					Text = p.text,
					TextColor3 = props.Theme.TextEmphasis.Color,
					FontFace = normalizeFontFace(props.Tokens.Typography.TitleLarge.Font),
					TextSize = props.Font.Header2.RelativeSize * props.Font.BaseSize,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 4,
					SelectionImageObject = callback(v.Square),
					[Roact.Event.Activated] = function()
						DevConsoleMaster:SetVisibility(true)
						self.props.closeMenu()
					end,
				}, {
					Padding = Roact.createElement("UIPadding", { PaddingLeft = UDim.new(0, 24) }),
				})
			end),
			Divider = Roact.createElement(Divider, {
				Size = UDim2.new(1, -24, 0, 1),
				LayoutOrder = 5,
			}),
			VersionReporter = Roact.createElement(VersionReporter, { LayoutOrder = 6 }),

			MicroProfilerVisibilityListener = Roact.createElement(ExternalEventConnection, {
				event = onScreenProfilerEnabled,
				callback = function()
					self:setState({
						microProfilerEnabled = UserGameSettings.OnScreenProfilerEnabled,
					})
				end,
			}),
			PerformanceStatsVisibilityListener = Roact.createElement(ExternalEventConnection, {
				event = UserGameSettings.PerformanceStatsVisibleChanged,
				callback = function()
					self:setState({
						performanceStatsEnabled = UserGameSettings.PerformanceStatsVisible,
					})
				end,
			}),
		})
	end)
end

function AdvancedPage:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

return RoactRodux.UNSTABLE_connect2(function(data)
	local canCaptureFocus = data.menuPage == "AdvancedGameSettings"
		and data.displayOptions.inputType == Constants.InputType.Gamepad
		and not data.respawn.dialogOpen
		and data.currentZone == 1

	local currentZone
	if GetFFlagIGMGamepadSelectionHistory() then
		currentZone = data.currentZone
	end

	return {
		canCaptureFocus = canCaptureFocus,
		currentPage = GetFFlagIGMGamepadSelectionHistory() and data.menuPage or nil,
		currentZone = currentZone,
	}
end, function(callback)
	return {
		closeMenu = function()
			callback(CloseMenu)
		end,
	}
end)(AdvancedPage)