local parent = script.Parent.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local createSignal = Signals.createSignal

local dict = {}

local function defaultRelationship() -- 1 equivalent call inferred from this helper
	return { isBlocked = false, friendStatus = nil, isFollowing = false }
end

local function getOrCreate(key: number) -- 2 equivalent calls inferred from this helper
	if not dict[key] then
		local signal, setter = createSignal(defaultRelationship()) -- inferred equivalent call
		dict[key] = { getter = signal, setter = setter }
	end
	return dict[key]
end

local function getPlayerRelationshipReactive(value: number)
	return getOrCreate(value).getter -- inferred equivalent call
end

local function patchPlayerRelationship(p: number, data)
	local result = getOrCreate(p) -- inferred equivalent call
	local getter = result.getter(false)
	local v = {
		isBlocked = if data.isBlocked ~= nil then data.isBlocked else getter.isBlocked,
		friendStatus = if data.friendStatus ~= nil then data.friendStatus else getter.friendStatus,
		isFollowing = if data.isFollowing ~= nil then data.isFollowing else getter.isFollowing,
	}
	result.setter(v)
end

local function removePlayer(key: number)
	dict[key] = nil
end

local function cleanUp()
	dict = {}
end

return {
	getPlayerRelationshipReactive = getPlayerRelationshipReactive,
	patchPlayerRelationship = patchPlayerRelationship,
	removePlayer = removePlayer,
	cleanUp = cleanUp,
}