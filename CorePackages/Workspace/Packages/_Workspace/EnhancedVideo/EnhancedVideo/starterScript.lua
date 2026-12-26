local CoreGui = game:GetService("CoreGui")
local LocalizationService = game:GetService("LocalizationService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parent = script.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local ReactRoblox = require(parent2.ReactRoblox)
local Foundation = require(parent2.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local Enums = Foundation.Enums

local AdLabel = require(parent.interactivity.AdLabel)

local Localization = require(parent2.InExperienceLocales).Localization
local LocalizationProvider = require(parent2.Localization).LocalizationProvider

local EnhancedVideoStore = require(parent.EnhancedVideoStore)

local dispatchEnhancedVideoConfig = require(parent.dispatchEnhancedVideoConfig)

local requestInternalWrapper = require(parent2.Http).NetworkLayers.requestInternalWrapper

local internalWrapper = requestInternalWrapper(nil)
local function starterScript()
	if game.CreatorType ~= Enum.CreatorType.Group or game.CreatorId ~= 427968160 then
		return
	end

	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	EnhancedVideoStore(false).fetchInitialData(internalWrapper, game.GameId):andThen(function(p)
		if p then
			dispatchEnhancedVideoConfig(p)
		end
	end)

	local adDisclosurePauseEvent = ReplicatedStorage:WaitForChild("AdDisclosurePauseEvent")

	local folder = Instance.new("Folder")
	folder.Name = "EnhancedVideoInteractivityControls"
	folder.Parent = CoreGui
	local root = ReactRoblox.createRoot(folder)

	root:render(React.createElement(
		"ScreenGui",
		{ DisplayOrder = -5 },
		{
			LocalizationProvider = React.createElement(LocalizationProvider, {
				localization = localization,
			}, {
				FoundationProvider = React.createElement(FoundationProvider, {
					colorMode = Enums.ColorMode.Dark,
				}, {
					AdLabel = React.createElement(AdLabel, {
						sendPauseEvent = function()
							adDisclosurePauseEvent:Fire()
						end,
					}),
				}),
			}),
		}
	))
end

return starterScript