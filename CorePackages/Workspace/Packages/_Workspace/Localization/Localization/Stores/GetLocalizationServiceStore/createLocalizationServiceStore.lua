local LocalizationService = game:GetService("LocalizationService")
local Localization = script:FindFirstAncestor("Localization")
local parent = Localization.Parent

local Signals = require(parent.Signals)

return function()
	local connections = {}

	local signal, fn = Signals.createSignal(LocalizationService.RobloxLocaleId)
	connections.robloxLocaleId = LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"):Connect(function()
		fn(LocalizationService.RobloxLocaleId)
	end)

	return {
		getRobloxLocaleId = signal,
		cleanUp = function()
			for _, connection in connections do
				connection:Disconnect()
			end
			connections = {}
		end,
	}
end