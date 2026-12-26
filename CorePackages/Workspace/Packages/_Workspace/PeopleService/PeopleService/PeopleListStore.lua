local Players = game:GetService("Players")

local parent = script.Parent
local parent2 = parent.Parent

local Cryo = require(parent2.Cryo)
local Signals = require(parent2.Signals)

local PeopleUtility = require(parent.PeopleUtility)

local function createPeopleListStore()
	local players = Players:GetPlayers()

	players = PeopleUtility.sortPeople(players)

	local signal, fn = Signals.createSignal(players)
	local signal2, fn2 = Signals.createSignal({})

	local v = {}
	local v2 = {}

	local mapped = Cryo.List.map(players, function(player)
		return player.UserId
	end)

	local function fetchProfiles(items)
		local texts = {}

		for _, item in items do
			local text = tostring(item)
			if not v[text] then
				table.insert(texts, text)
			end
		end

		if #texts > 0 then
			local result = PeopleUtility.getInExperienceCombinedName(texts)

			v = Cryo.Dictionary.join(v, result)

			fn2(v)
		end
	end

	local function fetchPlatformData(items)
		local texts = {}

		for _, item in items do
			local text = tostring(item)
			if not v2[text] then
				table.insert(texts, text)
			end
		end

		if #texts > 0 then
			local platformData = PeopleUtility.getPlatformData(texts)

			v2 = Cryo.Dictionary.join(v2, platformData)
		end
	end

	local function addPerson(player)
		local v = 1
		for i, player2 in players do
			if PeopleUtility.comparePeople(player, player2) then
				v = i
				break
			end
			v = i + 1
		end

		local joined
		if v > #players then
			joined = Cryo.List.join(players, { player })
		else
			joined = Cryo.List.join(
				Cryo.List.getRange(players, 1, v - 1),
				{ player },
				Cryo.List.getRange(players, v, #players)
			)
		end

		players = joined
		fn(players)

		mapped = Cryo.List.join(mapped, { player.UserId })

		fetchProfiles({ player.UserId })
		fetchPlatformData({ player.UserId })
	end

	local function removePerson(player)
		local filtered = Cryo.List.filter(players, function(player2)
			return player2 ~= player
		end)

		if #filtered == #players then
			return
		end

		players = filtered
		fn(players)

		local userId = player.UserId
		mapped = Cryo.List.filter(mapped, function(p: number)
			return p ~= userId
		end)

		local text = tostring(userId)
		v[text] = nil
		v2[text] = nil
		fn2(v)
	end

	local function getProfile(p: number)
		local text = tostring(p)

		if not v[text] then
			fetchProfiles({ p })
		end

		return v[text]
	end

	local function getPlatformName(p: number)
		local text = tostring(p)

		if not v2[text] then
			fetchPlatformData({ p })
		end

		return v2[text].platformName
	end

	local function getPlatformProfileId(p: number)
		local text = tostring(p)
		if not v2[text] then
			fetchPlatformData({ p })
		end

		return v2[text].platformProfileId
	end

	fetchProfiles(mapped)
	fetchPlatformData(mapped)

	Players.PlayerAdded:Connect(addPerson)
	Players.PlayerRemoving:Connect(removePerson)

	return {
		people = signal,
		peopleProfiles = signal2,
		getProfile = getProfile,
		getPlatformName = getPlatformName,
		getPlatformProfileId = getPlatformProfileId,
	}
end

return createPeopleListStore()