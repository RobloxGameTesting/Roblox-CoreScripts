local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent
local Navigation = require(parent.Navigation)

local function getFromPropsOrNavigationParams(props, key: string) -- 3 equivalent calls inferred from this helper
	local param = props.navigation and props.navigation.getParam("extraProps")
	return props[key] or param and param[key]
end

local function getUniverseId(p)
	local universeId = getFromPropsOrNavigationParams(p, "universeId") -- inferred equivalent call
	if universeId then
		return universeId
	end
	return p.navigation and p.navigation.getParam("detail")
end

local function getAnalyticsSource(p)
	return getFromPropsOrNavigationParams(p, "source") or "None" -- inferred equivalent call
end

local function getTilePositionIndex(p)
	local result = getFromPropsOrNavigationParams(p, "index") -- inferred equivalent call
	if type(result) == "number" then
		return result
	end
	if type(result) == "string" then
		local number = tonumber(result)
		if number then
			return number
		end
	end

	return -1
end

local function getResolvedIdentifier(a: string, b: string): string
	return a .. "_" .. b
end

return {
	getFromPropsOrNavigationParams = getFromPropsOrNavigationParams,
	getUniverseId = getUniverseId,
	getAnalyticsSource = getAnalyticsSource,
	getTilePositionIndex = getTilePositionIndex,
	getResolvedIdentifier = getResolvedIdentifier,
}