local CoreGui = game:GetService("CoreGui")
local parent = script.Parent

local UIBlox = require(parent.UIBlox)
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")
local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.InExperienceLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local Images = UIBlox.App.ImageSet.Images
local NotificationModalsManager = require(parent.NotificationModalsManager)
local Roact = require(parent.Roact)
local Foundation = require(parent.Foundation)
local appStyleProvider = require(parent.UIBlox).App.Style.AppStyleProvider
local layerCollectorProvider = require(parent.UIBlox).Core.Layout.LayerCollector.LayerCollectorProvider
local InExperienceInterventionContainer = require(script.InExperienceInterventionContainer)
local FoundationProvider = Foundation.FoundationProvider
local interventionPlacement = require(parent.InterventionShared).Contexts.InterventionPlacement
local constants = require(parent.InterventionShared).Utils.Constants

local class = {}

local defineFastFlag = game:DefineFastFlag("FFlagTimeoutRemoteEvent", false)
local displayOrder = game:DefineFastInt("InExperienceInterventionDisplayOrder", 6)

if defineFastFlag then
	local timeoutChatAttempt = RobloxReplicatedStorage:WaitForChild("TimeoutChatAttempt", math.huge)
	timeoutChatAttempt.OnClientEvent:Connect(function(a, b)
		NotificationModalsManager.SetUIBloxToast({
			iconImage = Images["icons/status/error_large"],
			toastTitle = "Test Chat Timeout RemoteEvent",
			toastSubtitle = `startTime: {a}, duration: {b}`,
			sequenceNumber = DateTime.now().UnixTimestamp,
			iconSize = Vector2.new(36, 36),
		})
	end)
end

function class.new()
	local self = setmetatable({}, class)

	self.root = Roact.createElement("ScreenGui", { DisplayOrder = displayOrder }, {
		LayerCollectorProvider = Roact.createElement(layerCollectorProvider, {}, {
			LocalizationProvider = Roact.createElement(
				LocalizationProvider,
				{
					localization = Localization.new(LocalizationService.RobloxLocaleId),
				},
				{
					InterventionPlacementProvider = Roact.createElement(
						interventionPlacement.Provider,
						{ value = constants.InterventionPlacementType.InExperience },
						{
							FoundationProvider = Roact.createElement(
								FoundationProvider,
								{ colorMode = "Dark" },
								{
									StyleProvider = Roact.createElement(
										appStyleProvider,
										{
											style = { themeName = "dark", fontName = "gotham" },
										},
										{
											Container = Roact.createElement(InExperienceInterventionContainer, {}),
										}
									),
								}
							),
						}
					),
				}
			),
		}),
	})
	self.element = Roact.mount(self.root, CoreGui, "InExperienceInterventionApp")

	return self
end

return class.new()