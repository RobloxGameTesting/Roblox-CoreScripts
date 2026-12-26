local CorePackages = game:GetService("CorePackages")
local gameSettings = UserSettings().GameSettings

local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = require(CorePackages.Packages.Roact)
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local Package = script.Parent.Parent.Parent
local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local vrSafetyBubbleMode = gameSettings:GetPropertyChangedSignal("VRSafetyBubbleMode")
local ExternalEventConnection = require(Package.Utility.ExternalEventConnection)

local InputLabel = require(script.Parent.InputLabel)
local RadioButtonList = UIBlox.App.InputButton.RadioButtonList
local withLocalization = require(Package.Localization.withLocalization)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local fFlagFixSafetyBubbleWidth = require(Package.Flags.FFlagFixSafetyBubbleWidth)()

local v = {
	Title = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeTitle",
	Description = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeDescription",
	["Enum.VRSafetyBubbleMode.NoOne"] = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeNoOne",
	["Enum.VRSafetyBubbleMode.OnlyFriends"] = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeOnlyFriends",
	["Enum.VRSafetyBubbleMode.Anyone"] = "CoreScripts.InGameMenu.GameSettings.SafetyBubbleModeAnyone",
}

local enumItems = Enum.VRSafetyBubbleMode:GetEnumItems()
local function getSafetyBubbleModeIndex(vrSafetyBubbleMode) -- 2 equivalent calls inferred from this helper
	return LuauPolyfill.Array.indexOf(enumItems, vrSafetyBubbleMode)
end

local function setSafetyBubbleModeByIndex(safetyBubbleModeByIndex) -- 1 equivalent call inferred from this helper
	local enumItem = enumItems[safetyBubbleModeByIndex]
	gameSettings.VRSafetyBubbleMode = enumItem
	SendAnalytics(Constants.AnalyticsSettingsChangeName, Constants.AnalyticsSettingsSafetyBubbleModeChangeName, {
		mode = tostring(enumItem),
	})
end

local SafetyBubbleModeEntry = Roact.PureComponent:extend("SafetyBubbleModeEntry")
SafetyBubbleModeEntry.validateProps = t.strictInterface({ LayoutOrder = t.optional(t.integer) })

function SafetyBubbleModeEntry:init()
	self:setState({
		selectedMode = getSafetyBubbleModeIndex(gameSettings.VRSafetyBubbleMode), -- inferred equivalent call
	})
end

function SafetyBubbleModeEntry:render()
	return withLocalization(v)(function(labels)
		return Roact.createFragment({
			VRSafetyBubbleModeListener = Roact.createElement(ExternalEventConnection, {
				event = vrSafetyBubbleMode,
				callback = function()
					self:setState({
						selectedMode = getSafetyBubbleModeIndex(gameSettings.VRSafetyBubbleMode), -- inferred equivalent call
					})
				end,
			}),
			SafetyBubbleModeEntrySelector = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = self.props.LayoutOrder,
				ZIndex = 2,
			}, {
				Padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 24),
					PaddingRight = UDim.new(0, 24),
					PaddingBottom = UDim.new(0, 15),
					PaddingTop = UDim.new(0, 15),
				}),
				ListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 20),
				}),
				InputLabel = Roact.createElement(InputLabel, {
					localizationKey = v.Title,
					Size = UDim2.new(1, 0, 0, 0),
					Position = UDim2.new(0, 0, 0, 0),
					AnchorPoint = Vector2.new(0, 0),
					LayoutOrder = 1,
				}),
				InputDescription = Roact.createElement(ThemedTextLabel, {
					themeKey = "TextDefault",
					fontKey = "CaptionHeader",
					Text = labels.Description,
					Size = UDim2.new(0.9, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					LayoutOrder = 2,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				RadioList = Roact.createElement(RadioButtonList, {
					layoutOrder = 3,
					radioButtons = LuauPolyfill.Array.map(enumItems, function(enumItem, _)
						return { label = labels[tostring(enumItem)] }
					end),
					onActivated = function(safetyBubbleModeByIndex)
						setSafetyBubbleModeByIndex(safetyBubbleModeByIndex) -- inferred equivalent call
					end,
					currentValue = self.state.selectedMode,
					automaticSize = true,
					padding = UDim.new(0, 20),
					elementSize = if fFlagFixSafetyBubbleWidth then UDim2.new(1, 0, 0, 20) else UDim2.new(0, 0, 0, 20),
				}),
			}),
		})
	end)
end

return SafetyBubbleModeEntry