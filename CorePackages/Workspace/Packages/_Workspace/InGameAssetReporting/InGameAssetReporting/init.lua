local script2 = script
local parent = script2.Parent
local CoreGui = game:GetService("CoreGui")

local ExperienceStateCaptureService = game:GetService("ExperienceStateCaptureService")
local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)
local Roact = require(parent.Roact)
local Style = require(parent.Style)
local StyleProviderWithDefaultTheme = Style.StyleProviderWithDefaultTheme
local layerCollectorProvider = require(parent.UIBlox).Core.Layout.LayerCollector.LayerCollectorProvider
local FoundationProvider = require(parent.Foundation).FoundationProvider

local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local SharedFlags = require(parent.SharedFlags)
local FFlagHighlightModePreciseSelectionEnabled = SharedFlags.FFlagHighlightModePreciseSelectionEnabled

local MessageBusService = game:GetService("MessageBusService")
local messageId = MessageBusService:GetMessageId("CaptureMode", "sceneSelectionExitReason")

local SceneAnalysis = require(script.Analysis.SceneAnalysis)
local InGameAssetReportMode = require(script.InGameAssetReportUI.Components.InGameAssetReportMode)

local InGameAssetReportModePreciseSelection = require(script.InGameAssetReportUI.Components.PreciseSelection.InGameAssetReportModePreciseSelection)
local getHighlightModeVariant = require(script.Utility.getHighlightModeVariant)
local HighlightModeVariants = require(script.InGameAssetReportUI.Resources.Constants).HighlightModeVariants

local dict = {
	[HighlightModeVariants.Default] = InGameAssetReportMode,
	[HighlightModeVariants.NoPreview] = InGameAssetReportModePreciseSelection,
}

local function initialize()
	local v = InGameAssetReportMode

	if FFlagHighlightModePreciseSelectionEnabled then
		local highlightModeVariant = getHighlightModeVariant()

		if highlightModeVariant ~= HighlightModeVariants.Default and dict[highlightModeVariant] ~= nil then
			local ExperienceStateCaptureService2 = game:GetService("ExperienceStateCaptureService")
			ExperienceStateCaptureService2.SelectionMode = Enum.ExperienceStateCaptureSelectionMode.SafetyHighlightMode

			v = dict[highlightModeVariant]
		end
	end

	local element = React.createElement("ScreenGui", {
		IgnoreGuiInset = true,
		OnTopOfCoreBlur = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		LayerCollectorProvider = React.createElement(layerCollectorProvider, {}, {
			FoundationProvider = React.createElement(
				FoundationProvider,
				{ colorMode = "Dark" },
				{
					LocalizationProvider = Roact.createElement(
						LocalizationProvider,
						{
							localization = Localization.new(LocalizationService.RobloxLocaleId),
						},
						{
							StyleProvider = React.createElement(
								StyleProviderWithDefaultTheme,
								{ withDarkTheme = true },
								{
									InGameAssetReportUI = Roact.createElement(v, {
										backAction = function()
											MessageBusService:Publish(messageId, { reason = "back" })
											ExperienceStateCaptureService:ToggleCaptureMode()
										end,
										onReportComplete = function()
											MessageBusService:Publish(messageId, { reason = "submit" })
											ExperienceStateCaptureService:ToggleCaptureMode()
										end,
										getIsSmallPortraitMode = function(vector): boolean
											return vector.X < vector.Y and vector.X < 800
										end,
									}),
								}
							),
						}
					),
				}
			),
		}),
	})

	if game:GetEngineFeature("ExperienceStateCaptureHiddenSelection") then
		ExperienceStateCaptureService.HiddenSelectionEnabled = true
	end
	Roact.mount(element, CoreGui, "InGameAssetReportMode")
end

return {
	interpretAnnotation = SceneAnalysis.interpretAnnotation,
	extractItemsFromInterpretations = SceneAnalysis.extractItemsFromInterpretations,
	__setRandomGenerator = SceneAnalysis.__setRandomGenerator,
	initialize = initialize,
	getHighlightModeVariant = getHighlightModeVariant,
	HighlightModeVariants = HighlightModeVariants,
	["jest.config"] = script["jest.config"],
}