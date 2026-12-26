local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local DiscoveryAnalytics = script:FindFirstAncestor("DiscoveryAnalytics")
local parent = DiscoveryAnalytics.Parent
local ArgCheck = require(parent.ArgCheck)
local FFlagLuaAppEdpBottomSheetPeekViewEvents = require(parent.SharedFlags).FFlagLuaAppEdpBottomSheetPeekViewEvents

return function(object, p, universeId, source, index, p2: string?)
	ArgCheck.isType(p, "string", "eventName")
	ArgCheck.isType(universeId, "string", "universeId")
	ArgCheck.isType(source, "string", "source")
	ArgCheck.isType(index, "number", "index")
	if FFlagLuaAppEdpBottomSheetPeekViewEvents and p2 ~= nil then
		ArgCheck.isType(p2, "string", "surface")
	end

	if Players.LocalPlayer then
		local userId = tostring(Players.LocalPlayer.UserId)
		local robloxLocaleId = LocalizationService.RobloxLocaleId

		object:setRBXEventStream("GameDetailsPeekView", p, {
			uid = userId,
			locale = robloxLocaleId,
			universeId = universeId,
			source = source,
			index = index,
			surface = if FFlagLuaAppEdpBottomSheetPeekViewEvents then p2 else nil,
		})
	end
end