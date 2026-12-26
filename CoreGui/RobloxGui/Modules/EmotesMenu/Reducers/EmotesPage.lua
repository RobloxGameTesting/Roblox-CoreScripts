local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)

local parent = script.Parent
local parent2 = parent.Parent

local actions = parent2.Actions

local EmotesChanged = require(actions.EmotesChanged)
local EquippedEmotesChanged = require(actions.EquippedEmotesChanged)
local NumberEmotesLoadedChanged = require(actions.NumberEmotesLoadedChanged)

local v = {
	emotesInfo = {},
	equippedEmotes = {},
	numberEmotesLoaded = -1,

	currentEmotes = {},
}

local function createCurrentEmotes(byName, equippedEmotes)
	local namesBySlot = {}

	for _, equippedEmote in ipairs(equippedEmotes) do
		local slot = equippedEmote.Slot
		local name = equippedEmote.Name

		if slot and name and byName[name] then
			namesBySlot[slot] = name
		end
	end

	return namesBySlot
end

return Rodux.createReducer(v, {
	[EmotesChanged.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			emotesInfo = p2.emotes,
			currentEmotes = createCurrentEmotes(p2.emotes, p.equippedEmotes),
		})
	end,

	[EquippedEmotesChanged.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			equippedEmotes = p2.equippedEmotes,
			currentEmotes = createCurrentEmotes(p.emotesInfo, p2.equippedEmotes),
		})
	end,

	[NumberEmotesLoadedChanged.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { numberEmotesLoaded = p2.numberEmotesLoaded })
	end,
})