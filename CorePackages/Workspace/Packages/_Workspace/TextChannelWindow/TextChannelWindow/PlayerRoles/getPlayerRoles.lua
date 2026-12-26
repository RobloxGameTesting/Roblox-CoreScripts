local IdentityRoleTypes = require(script.Parent.IdentityRoleTypes)
local getMockPlayerRoles = require(script.Parent.getMockPlayerRoles)

local FFlagDebugExpChatTextChannelWindowMockPlayerRoles = require(script.Parent.Parent.Flags.FFlagDebugExpChatTextChannelWindowMockPlayerRoles)

local EngineFeatureTextChatPlayerRolesSnapshot = require(script.Parent.Parent.Flags.EngineFeatureTextChatPlayerRolesSnapshot)

local function getPlayerRoles(object)
	if FFlagDebugExpChatTextChannelWindowMockPlayerRoles then
		return getMockPlayerRoles(object)
	end
	if not EngineFeatureTextChatPlayerRolesSnapshot then
		return {}
	end

	return object:GetPlayerRolesInternal()
end

return getPlayerRoles