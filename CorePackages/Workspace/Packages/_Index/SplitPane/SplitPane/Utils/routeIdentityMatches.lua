local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage

local function getProfileType(p) -- 2 equivalent calls inferred from this helper
	local extraProps = if p ~= nil then p.extraProps else nil
	local profileType = if extraProps ~= nil then extraProps.profileType else nil
	return profileType == nil and "User" or profileType
end

local function routeIdentityMatches(p, routeName: string, p2): boolean
	if p.routeName ~= routeName then
		return false
	end
	local params = p.params
	local detail = if p2 ~= nil then p2.detail else nil
	local detail2 = if params ~= nil then params.detail else nil
	if tostring(detail) ~= tostring(detail2) then
		return false
	end
	if routeName == AppPage.ProfilePlatform and getProfileType(p2) ~= getProfileType(params) then -- inferred equivalent call
		return false
	end
	return true
end

return routeIdentityMatches