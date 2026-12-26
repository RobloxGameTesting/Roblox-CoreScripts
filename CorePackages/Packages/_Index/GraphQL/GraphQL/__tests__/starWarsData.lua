local parent = script.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Array = require(parent2.LuauPolyfill).Array

local Promise = require(parent2.Promise)

local v = {
	type = "Human",
	id = "1000",
	name = "Luke Skywalker",
	friends = { "1002", "1003", "2000", "2001" },
	appearsIn = { 4, 5, 6 },
	homePlanet = "Tatooine",
}

local v2 = {
	type = "Human",
	id = "1001",
	name = "Darth Vader",
	friends = { "1004" },
	appearsIn = { 4, 5, 6 },
	homePlanet = "Tatooine",
}

local v3 = {
	type = "Human",
	id = "1002",
	name = "Han Solo",
	friends = { "1000", "1003", "2001" },
	appearsIn = { 4, 5, 6 },
}

local v4 = {
	type = "Human",
	id = "1003",
	name = "Leia Organa",
	friends = { "1000", "1002", "2000", "2001" },
	appearsIn = { 4, 5, 6 },
	homePlanet = "Alderaan",
}

local v5 = {
	type = "Human",
	id = "1004",
	name = "Wilhuff Tarkin",
	friends = { "1001" },
	appearsIn = { 4 },
}

local dict = {
	[v.id] = v,
	[v2.id] = v2,
	[v3.id] = v3,
	[v4.id] = v4,
	[v5.id] = v5,
}

local v6 = {
	type = "Droid",
	id = "2000",
	name = "C-3PO",
	friends = { "1000", "1002", "1003", "2001" },
	appearsIn = { 4, 5, 6 },
	primaryFunction = "Protocol",
}

local v7 = {
	type = "Droid",
	id = "2001",
	name = "R2-D2",
	friends = { "1000", "1002", "1003" },
	appearsIn = { 4, 5, 6 },
	primaryFunction = "Astromech",
}

local dict2 = {
	[v6.id] = v6,
	[v7.id] = v7,
}

local function getCharacter(friend: string)
	return Promise.resolve(dict[friend] or dict2[friend])
end

local function getFriends(p)
	return Array.map(p.friends, function(friend)
		return getCharacter(friend)
	end)
end

local function getHero(p: number)
	if p == 5 then
		return v
	end

	return v7
end

local function getHuman(key: string)
	return dict[key]
end

local function getDroid(key: string)
	return dict2[key]
end

return {
	getHuman = getHuman,
	getCharacter = getCharacter,
	getDroid = getDroid,
	getFriends = getFriends,
	getHero = getHero,
}