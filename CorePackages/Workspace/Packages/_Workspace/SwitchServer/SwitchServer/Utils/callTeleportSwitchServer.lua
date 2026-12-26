local TeleportService = game:GetService("TeleportService")

local function callTeleportSwitchServer(player)
	if player ~= nil then
		TeleportService:TeleportSwitchServer(player)
	else
		TeleportService:TeleportSwitchServer()
	end
end

return callTeleportSwitchServer