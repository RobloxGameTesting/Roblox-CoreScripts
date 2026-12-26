local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiTelemetryHandlerNameRegistry = SduiCoreSystem.getSduiTelemetryHandlerNameRegistry

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiSearchPeoplePlayerTileTelemetry = SharedFlags.FFlagSduiSearchPeoplePlayerTileTelemetry
local FFlagSduiSocialUpsellButtonClickTelemetry = SharedFlags.FFlagSduiSocialUpsellButtonClickTelemetry
local function registerSocialActionTelemetryHandlers()
	getSduiTelemetryHandlerNameRegistry().registerTelemetryHandlers({
		PlayerTileClick = if FFlagSduiSearchPeoplePlayerTileTelemetry
			then {
				lazyHandler = function()
					return require(script.Parent.SduiPlayerTileClickTelemetryHandler)
				end,
			}
			else nil,

		SocialUpsellButtonClick = if FFlagSduiSocialUpsellButtonClickTelemetry
			then {
				lazyHandler = function()
					return require(script.Parent.SduiSocialUpsellButtonClickTelemetryHandler)
				end,
			}
			else nil,

		SocialProofTextClick = {
			lazyHandler = function()
				return require(script.Parent.SduiSocialProofTextClickTelemetryHandler)
			end,
		},
	})
end

return registerSocialActionTelemetryHandlers