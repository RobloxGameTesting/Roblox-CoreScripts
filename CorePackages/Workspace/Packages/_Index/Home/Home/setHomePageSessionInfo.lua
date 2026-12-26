local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local SessionType = require(parent.RobloxAppSessionization).SessionType

local function setHomePageSessionInfo(object, p: string?, value: string?)
	if object == nil then
		return
	end

	object:SetSession(
		SessionType.StructuralIdentifier.Level1,
		SessionType.StructuralIdentifier.HomePageSessionInfo,
		SessionType.StructuralIdentifier.HomePageSessionInfo
	)

	if p then
		object:SetMetadata(
			SessionType.StructuralIdentifier.HomePageSessionInfo,
			SessionType.Metadata.HomePageSessionInfo.RequestId,
			p
		)
	end
	if value then
		object:SetMetadata(
			SessionType.StructuralIdentifier.HomePageSessionInfo,
			SessionType.Metadata.HomePageSessionInfo.OmniSessionId,
			value
		)
	end
end

return setHomePageSessionInfo