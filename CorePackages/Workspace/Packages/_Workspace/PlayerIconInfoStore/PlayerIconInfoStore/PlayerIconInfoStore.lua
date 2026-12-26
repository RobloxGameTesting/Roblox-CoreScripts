local parent = script.Parent
local parent2 = parent.Parent
local Signals = require(parent2.Signals)
local createSignal = Signals.createSignal

local dict = {}

local function createDefaultPlayerIconInfo(key: number) -- 1 equivalent call inferred from this helper
	return {
		isPlaceOwner = game.CreatorType == Enum.CreatorType.User and key == game.CreatorId,
		avatarIcon = nil,
		specialGroupIcon = nil,
	}
end

local function getOrCreatePlayerSignal(key: number) -- 3 equivalent calls inferred from this helper
	if not dict[key] then
		local signal, setter = createSignal(createDefaultPlayerIconInfo(key)) -- inferred equivalent call
		dict[key] = { getter = signal, setter = setter }
	end
	return dict[key]
end

local function getPlayerIconInfoReactive(value: number)
	local playerSignal = getOrCreatePlayerSignal(value) -- inferred equivalent call
	return playerSignal.getter
end

local function setPlayerIconInfo(p: number, playerIconInfo)
	local playerSignal = getOrCreatePlayerSignal(p) -- inferred equivalent call
	playerSignal.setter(playerIconInfo)
end

local function addPlayer(p: number)
	getOrCreatePlayerSignal(p) -- inferred equivalent call
end

local function removePlayer(key: number)
	dict[key] = nil
end

local function cleanUp()
	dict = {}
end

return {
	getPlayerIconInfoReactive = getPlayerIconInfoReactive,
	setPlayerIconInfo = setPlayerIconInfo,
	addPlayer = addPlayer,
	removePlayer = removePlayer,
	cleanUp = cleanUp,
}